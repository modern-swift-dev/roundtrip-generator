#!/bin/zsh
set -euo pipefail

script_dir="${0:A:h}"

# build the cli, then generate the api
swift build --package-path "$script_dir/cli" -c release
cd "$script_dir"
"$script_dir/cli/.build/release/cli"

# compile the generated TypeScript sample: the v2 client and, on its runtime, the catalog's v1 client
# (after a change to the generated package.json: npm install --package-lock-only --prefix samples/typescript)
npm ci --prefix "$script_dir/typescript" --ignore-scripts
npm run --prefix "$script_dir/typescript" build
node --test "$script_dir/typescript/tests/runtime.test.mjs" "$script_dir/typescript/tests/redirect.test.mjs" "$script_dir/typescript/tests/message-channel.test.mjs"

# compile and exercise the standalone TypeScript backend sample
npm ci --prefix "$script_dir/typescript-backend" --ignore-scripts
server_checksum_before=$(shasum "$script_dir/typescript-backend/src/server.ts")
fixture_checksum_before=$(shasum "$script_dir/typescript-backend/src/compatibility-fixture.ts")
test_checksum_before=$(shasum "$script_dir/typescript-backend/test.mjs")
"$script_dir/cli/.build/release/cli" --backend-only
generated_checksum_before=$(shasum "$script_dir/typescript-backend/src/generated/routes.ts")
"$script_dir/cli/.build/release/cli" --backend-only
server_checksum_after=$(shasum "$script_dir/typescript-backend/src/server.ts")
fixture_checksum_after=$(shasum "$script_dir/typescript-backend/src/compatibility-fixture.ts")
test_checksum_after=$(shasum "$script_dir/typescript-backend/test.mjs")
generated_checksum_after=$(shasum "$script_dir/typescript-backend/src/generated/routes.ts")
[[ "$server_checksum_before" == "$server_checksum_after" ]]
[[ "$fixture_checksum_before" == "$fixture_checksum_after" ]]
[[ "$test_checksum_before" == "$test_checksum_after" ]]
[[ "$generated_checksum_before" == "$generated_checksum_after" ]]
npm run --prefix "$script_dir/typescript-backend" build
node "$script_dir/typescript-backend/test.mjs"

# compare the backend's traffic with its OpenAPI document
npm ci --prefix "$script_dir/openapi-tests" --ignore-scripts
node --test "$script_dir/openapi-tests/"

# the generated TypeScript client talks to the generated backend over the showcase message channel;
# the script imports both builds, so neither package depends on the other
node --test "$script_dir/typescript-e2e/message-channel.test.mjs"

# validate each major's OpenAPI YAML and build browsable documentation
for major in v1 v2; do
    redocly lint --extends spec "$script_dir/openapi/$major/openapi.yaml"
    redocly build-docs "$script_dir/openapi/$major/openapi.yaml" --output "$script_dir/openapi/$major/index.html"
done

import Foundation
import GeneratorModels
import Testing
import TypeScriptApiGenerator

struct TypeScriptMappingTests {
    /// A type that the contract declares, with a model that only it uses.
    private static let money = ApiTypeSchema.object("Money") {
        ApiModelProperty.string("minor_units")
        ApiModelProperty.object("currency", of: .object("Currency") { ApiModelProperty.string("code") })
    }

    private static let mapping = TypeScriptTypeMapping(
        apiTypeName: "Money", typeScriptType: "Money", imports: ["import type { Money } from \"../money.js\";"],
    )

    private func package(references: [ApiTypeSchema] = [money], @ApiCollectionBuilder<ApiOperation> operations: () -> [ApiOperation]) -> ApiPackage {
        ApiPackage(name: "Mapped", targetDirUrl: URL(fileURLWithPath: "/unused")) {
            ApiModule(name: "Shop") {
                ApiService(name: "Orders", operations: operations(), references: references)
            }
        }
    }

    private func file(_ name: String, of package: ApiPackage, options: TypeScriptGeneratorOptions = .init()) throws -> String {
        let files = try TypeScriptApiPackageGenerator(package: package, options: options).generatedFiles()
        return try #require(files.first { $0.relativePath == "src/generated/\(name).ts" }?.contents)
    }

    @Test func `a mapped type has no model and is imported where it is used`() throws {
        let package = package {
            ApiOperation.post(name: "pay", path: .relative("/pay"), request: Self.money.asRef, response: Self.money.asRef, acceptableStatuses: [200])
        }
        let options = TypeScriptGeneratorOptions().mapping(Self.mapping)
        let models = try file("models", of: package, options: options)
        let operations = try file("operations", of: package, options: options)

        #expect(!models.contains("Money"))
        #expect(!models.contains("Currency"))
        #expect(operations.contains("import type { Money } from \"../money.js\";"))
        #expect(operations.contains("body: Money;"))
        #expect(!operations.contains("Models.Money"))
    }

    @Test func `an array of a type mapped to a union has parentheses`() throws {
        let status = ApiTypeSchema.reference(typeName: "Status")
        let operations = try file(
            "operations",
            of: package { ApiOperation.get(name: "list", path: .relative("/statuses"), response: .array(status)) },
            options: .init().mapping(.init(apiTypeName: "Status", typeScriptType: "string | number")),
        )

        #expect(operations.contains("ApiOperationResult<(string | number)[]>"))
    }

    @Test(arguments: ["DateInterval", "LocalizedData", "PagedResults", "PatchableValue"])
    func `a declared model takes the place of the default mapping of its name`(name: String) throws {
        let model = ApiTypeSchema.object(name) { ApiModelProperty.string("title") }
        let package = package(references: [model]) {
            ApiOperation.get(name: "get", path: .relative("/value"), response: model.asRef)
        }

        #expect(try file("models", of: package).contains("export interface \(name) {"))
        #expect(try file("operations", of: package).contains("ApiOperationResult<Models.\(name)>"))
    }

    @Test func `a mapping given for a declared model with a default name is used`() throws {
        let model = ApiTypeSchema.object("DateInterval") { ApiModelProperty.string("title") }
        let package = package(references: [model]) {
            ApiOperation.get(name: "get", path: .relative("/value"), response: model.asRef)
        }
        let models = try file("models", of: package, options: .init().mapping(.init(apiTypeName: "DateInterval", typeScriptType: "string")))

        #expect(!models.contains("DateInterval"))
    }

    @Test(.enabled(if: ProcessInfo.processInfo.environment["ROUNDTRIP_TYPESCRIPT_RUNTIME_TEST"] != nil))
    func `values of a mapped type are passed on without conversion`() throws {
        let order = ApiTypeSchema.object("Order") {
            ApiModelProperty.object("total", of: Self.money)
            ApiModelProperty.date("made_at")
        }
        let package = package(references: [Self.money, order]) {
            ApiOperation.post(name: "pay", path: .relative("/pay"), security: .unsecured, request: Self.money.asRef, response: Self.money.asRef, acceptableStatuses: [200])
            ApiOperation.post(name: "order", path: .relative("/order"), security: .unsecured, request: order.asRef, response: order.asRef, acceptableStatuses: [200])
        }
        try runTypeScriptClient(
            of: package,
            options: .init().mapping(Self.mapping),
            sources: ["src/money.ts": """
            export class Money {
                constructor(readonly minorUnits: string) {}
                toJSON(): unknown { return { minor_units: this.minorUnits }; }
            }
            """],
            script: """
            import assert from "node:assert/strict";
            import { ApiClient, ShopOrdersApiService } from "./dist/generated/index.js";
            import { Money } from "./dist/money.js";

            const instant = "2026-01-02T03:04:05.000Z";
            const money = { minor_units: "100", made_at: instant, unknown: [1] };
            const orderWire = { total: money, made_at: instant };
            const sent = [];
            globalThis.fetch = async (url, options) => {
                sent.push(JSON.parse(options.body));
                return Response.json(String(url).endsWith("/pay") ? money : orderWire);
            };
            const client = new ApiClient({ baseUrl: "https://api.invalid" });
            const service = new ShopOrdersApiService(client);

            assert.deepEqual((await service.pay({ body: new Money("100") })).value, money);
            assert.deepEqual((await service.pay({ body: money })).value, money);
            const order = (await service.order({ body: { total: new Money("5"), madeAt: new Date(instant) } })).value;
            assert.deepEqual(order, { total: money, madeAt: new Date(instant) });
            assert.deepEqual(sent, [{ minor_units: "100" }, money, { total: { minor_units: "5" }, made_at: instant }]);
            """,
        )
    }
}

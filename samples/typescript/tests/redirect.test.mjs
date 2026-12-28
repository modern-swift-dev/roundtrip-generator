// A redirect to another origin, such as another port, does not carry the app's headers.
import assert from "node:assert/strict";
import http from "node:http";
import { afterEach, beforeEach, test } from "node:test";
import { ShowcaseEventStreamsApiService } from "../dist/generated/operations.js";
import { ApiClient, ApiError } from "../dist/generated/runtime.js";

const credentials = { authorization: "Bearer test", cookie: "session=1", "x-api-key": "key", "x-default": "default" };

/** Starts a server that redirects by path and answers every other request with success. */
async function start() {
    const redirects = {};
    const requests = [];
    const server = http.createServer(async (request, response) => {
        const chunks = [];
        for await (const chunk of request) {
            chunks.push(chunk);
        }
        requests.push({ method: request.method, path: request.url, headers: request.headers, body: Buffer.concat(chunks).toString() });
        const redirect = redirects[request.url];
        if (redirect) {
            response.writeHead(redirect[0], { Location: redirect[1] }).end("moved");
        } else if (request.headers.accept === "text/event-stream") {
            response.writeHead(200, { "Content-Type": "text/event-stream" }).end('event: progress\ndata: {"percent":50}\n\n');
        } else {
            response.writeHead(200, { "Content-Type": "application/json" }).end("{}");
        }
    });
    await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
    return { server, redirects, requests, url: `http://127.0.0.1:${server.address().port}` };
}

let api;
let foreign;
let client;

beforeEach(async () => {
    [api, foreign] = await Promise.all([start(), start()]);
    client = new ApiClient({ baseUrl: api.url, apiKey: "Bearer test", defaultHeaders: { "X-Default": "default" } });
});

afterEach(() => {
    for (const { server } of [api, foreign]) {
        server.closeAllConnections();
        server.close();
    }
});

function request(method = "GET", rest = {}) {
    return {
        method,
        path: { kind: "relative", path: "/start" },
        headers: { Authorization: "Bearer test", Cookie: "session=1", "X-Api-Key": "key", "Accept-Language": "fr", "User-Agent": "sample/1" },
        accept: "application/json",
        ...rest
    };
}

function assertCredentials({ headers }, sent) {
    for (const [name, value] of Object.entries(credentials)) {
        assert.equal(headers[name], sent ? value : undefined, name);
    }
}

test("a redirect to another origin drops the headers of the app", async () => {
    for (const status of [301, 302, 303, 307, 308]) {
        api.redirects["/start"] = [status, `${foreign.url}/end`];
        await client.execute(request(), [200]);

        assertCredentials(api.requests.pop(), true);
        const redirected = foreign.requests.pop();
        assertCredentials(redirected, false);
        assert.equal(redirected.path, "/end");
        assert.equal(redirected.headers.accept, "application/json");
        assert.equal(redirected.headers["accept-language"], "fr");
        assert.equal(redirected.headers["user-agent"], "sample/1");
        assert.equal(redirected.headers.host, new URL(foreign.url).host);
    }
});

test("a redirect on the same origin keeps every header", async () => {
    for (const location of ["/end", `${api.url}/end`, "end"]) {
        api.redirects["/start"] = [302, location];
        await client.execute(request(), [200]);
    }
    assert.deepEqual(api.requests.map(({ path }) => path), ["/start", "/end", "/start", "/end", "/start", "/end"]);
    for (const received of api.requests) {
        assertCredentials(received, true);
    }
});

test("headers stay dropped when the chain returns", async () => {
    api.redirects["/start"] = [302, `${foreign.url}/away`];
    foreign.redirects["/away"] = [302, `${api.url}/end`];
    await client.execute(request(), [200]);

    assert.deepEqual(api.requests.map(({ path }) => path), ["/start", "/end"]);
    assertCredentials(api.requests[0], true);
    assertCredentials(foreign.requests[0], false);
    assertCredentials(api.requests[1], false);
});

test("the method and body follow the rules of fetch", async () => {
    const becomesGet = [[301, "POST"], [302, "post"], [303, "POST"], [303, "PUT"]];
    const staysTheSame = [[301, "PUT"], [302, "DELETE"], [307, "POST"], [308, "POST"], [303, "HEAD"]];
    for (const [status, method] of [...becomesGet, ...staysTheSame]) {
        for (const server of [api, foreign]) {
            api.redirects["/start"] = [status, `${server.url}/end`];
            const body = method === "HEAD" ? {} : { body: "hello", contentType: "application/json" };
            await client.execute(request(method, { ...body, headers: { ...request().headers, "Content-Language": "fr" } }), [200]);

            const redirected = server.requests.pop();
            const keeps = !becomesGet.some(([otherStatus, other]) => otherStatus === status && other === method);
            const label = `${status} ${method}`;
            assertCredentials(redirected, server === api);
            assert.equal(redirected.method, keeps ? method : "GET", label);
            assert.equal(redirected.body, keeps && method !== "HEAD" ? '"hello"' : "", label);
            assert.equal(redirected.headers["content-type"], keeps && method !== "HEAD" ? "application/json" : undefined, label);
            assert.equal(redirected.headers["content-language"], keeps ? "fr" : undefined, label);
        }
    }
});

test("a multipart upload is sent again without the headers of the app", async () => {
    api.redirects["/start"] = [307, `${foreign.url}/end`];
    const form = { file: { blob: new Blob(["payload"]), fileName: "a.txt", contentType: "text/csv" } };
    await client.execute(request("POST", { body: form }), [200]);

    const [sent, redirected] = [api.requests[0], foreign.requests[0]].map(({ headers, body }) => {
        const [type, boundary] = headers["content-type"].split("boundary=");
        return `${type}${body.replaceAll(boundary, "limit")}`;
    });
    assert.match(sent, /payload/);
    assert.equal(redirected, sent);
    assertCredentials(foreign.requests[0], false);
});

test("an event stream drops the headers of the app", async () => {
    api.redirects["/showcase/events/reports"] = [307, `${foreign.url}/end`];
    const events = await new ShowcaseEventStreamsApiService(client).generateReport({ body: { query: "sales" } });

    assert.deepEqual(await Array.fromAsync(events), [{ type: "progress", data: { percent: 50 } }]);
    assert.equal(api.requests[0].headers.authorization, "Bearer test");
    const { headers, body } = foreign.requests[0];
    assert.equal(headers.authorization, undefined);
    assert.equal(headers["x-default"], undefined);
    assert.equal(headers.accept, "text/event-stream");
    assert.equal(body, '{"query":"sales"}');
});

test("redirects that fetch refuses fail", async () => {
    api.redirects["/start"] = [302, "/start"];
    await assert.rejects(client.execute(request(), [200]), TypeError);
    assert.equal(api.requests.length, 21);

    for (const location of ["ftp://example.com/", "http://[", foreign.url.replace("//", "//user:password@")]) {
        api.redirects["/start"] = [302, location];
        await assert.rejects(client.execute(request(), [200]), TypeError, location);
    }
    assert.equal(foreign.requests.length, 0);
});

test("a location is read as UTF-8", async () => {
    // Node writes each character of a header as one byte.
    api.redirects["/start"] = [302, Buffer.from("/é").toString("latin1")];
    await client.execute(request(), [200]);
    assert.equal(api.requests[1].path, "/%C3%A9");
});

test("aborting the signal cancels a redirected request", async () => {
    const controller = new AbortController();
    api.redirects["/start"] = [302, `${foreign.url}/end`];
    foreign.server.prependListener("request", () => controller.abort());
    await assert.rejects(client.execute(request(), [200], undefined, controller.signal), { name: "AbortError" });
});

test("a browser follows redirects itself, so nothing is sent twice", async () => {
    // A browser drops the headers that only it may set, and hides the response of a manual redirect.
    const { fetch, Request } = globalThis;
    const calls = [];
    globalThis.Request = class extends Request {
        constructor(input, init) {
            super(input, init);
            this.headers.delete("Cookie");
        }
    };
    globalThis.fetch = async (url, init) => {
        calls.push([url, init.redirect]);
        return new Response("{}");
    };
    try {
        await client.execute(request(), [200]);
    } finally {
        Object.assign(globalThis, { fetch, Request });
    }
    assert.deepEqual(calls, [[`${api.url}/start`, undefined]]);
});

test("a redirect without a location is the response", async () => {
    const received = [];
    api.server.removeAllListeners("request").on("request", (incoming, response) => {
        received.push(incoming.url);
        response.writeHead(302).end("moved");
    });
    await assert.rejects(client.execute(request(), [200]), (error) => error instanceof ApiError && error.response.statusCode === 302);
    assert.deepEqual(received, ["/start"]);
});

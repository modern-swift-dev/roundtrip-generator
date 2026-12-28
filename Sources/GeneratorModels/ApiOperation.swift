import Foundation
import GeneratorBuilder

/// A public, non-success response that is part of an operation's wire contract.
///
/// Generated clients treat these statuses as failures while retaining their raw
/// response for application-owned error handling. The TypeScript backend validates
/// the declared body for the matching status, and the OpenAPI target describes it.
public struct ApiPublicError: Sendable {
    /// The HTTP status of the error.
    public let status: Int
    /// The body returned with ``status``.
    public let response: ApiResponseBody

    /// Creates a public error for one status.
    public init(status: Int, response: ApiResponseBody) {
        self.status = status
        self.response = response
    }
}

/// A successful status whose body or required headers differ from the operation default.
public struct ApiSuccessResponse: Sendable {
    /// The status this override applies to. List it in the operation's ``ApiOperation/acceptableStatuses`` too.
    public let status: Int
    /// The body returned with ``status``, in place of the operation's response. The TypeScript backend and
    /// OpenAPI targets apply it.
    public let response: ApiResponseBody
    /// Response header names that must accompany ``status``. The TypeScript backend checks them and the
    /// OpenAPI document declares them.
    public let requiredHeaders: [String]

    /// Creates an override for one successful status.
    public init(status: Int, response: ApiResponseBody, requiredHeaders: [String] = []) {
        self.status = status
        self.response = response
        self.requiredHeaders = requiredHeaders
    }
}

/// Which generated code exposes an operation.
public enum ApiOperationAudience: Sendable {
    /// Every target, clients included. The default.
    case all
    /// Server and OpenAPI targets only; client targets leave the operation out.
    case backendOnly
}

/// One HTTP operation: its method, path, inputs, outputs and accepted statuses.
///
/// Create one with a helper such as ``get(name:path:security:parameters:response:acceptableStatuses:publicErrors:extraImports:)``,
/// then refine the copy with methods such as ``adding(_:)`` or ``backendOnly()``.
public struct ApiOperation: Sendable {
    /// Controls whether client targets expose this operation.
    public internal(set) var audience: ApiOperationAudience

    /// Whether the OpenAPI target leaves this operation out. Server and client targets generate it as usual.
    public internal(set) var isInternal: Bool

    /// The API majors serving this operation. Empty when the operation is unversioned.
    ///
    /// > Resolve majors with ``ApiPackage/major(_:pathPrefix:)`` or ``ApiPackage/allMajors(pathPrefix:)`` before generating code.
    public internal(set) var majors: Set<ApiMajor>

    /// The API major this operation was resolved for. `nil` for an unversioned operation.
    package internal(set) var resolvedMajor: ApiMajor?

    /// The name of the operation
    ///
    /// > This is used to derive the name of the method in Swift
    public internal(set) var name: String

    /// The http method
    public internal(set) var method: HttpMethod

    /// The query path
    public internal(set) var path: ApiOperationPath

    /// The parameters
    public internal(set) var parameters: [ApiParameter]

    /// The request type
    public internal(set) var request: ApiRequestBody

    /// Multipart names a request may carry several times. Generated servers read them as lists.
    public internal(set) var repeatedMultipartParts: Set<String>

    /// Multipart names that may be omitted from a request. All others remain required.
    public internal(set) var optionalMultipartParts: Set<String>

    /// Multipart names whose wire content is text rather than binary.
    public internal(set) var textMultipartParts: Set<String>

    /// Maximum number of parts permitted for each repeated multipart name. Generated servers refuse more.
    public internal(set) var maxMultipartParts: [String: Int]

    /// The response type
    public internal(set) var response: ApiResponseBody

    /// The acceptable status
    public internal(set) var acceptableStatuses: [Int]

    /// Additional statuses accepted by clients after HTTP redirects, not declared endpoint responses.
    public internal(set) var clientOnlyAcceptableStatuses: [Int]

    /// Statuses accepted when a generated client observes the final HTTP response.
    public var clientAcceptableStatuses: [Int] {
        acceptableStatuses + clientOnlyAcceptableStatuses
    }

    /// Status-specific overrides for successful response bodies and required headers.
    public internal(set) var successResponses: [ApiSuccessResponse]

    /// Public errors, each with its declared HTTP status and response body.
    public internal(set) var publicErrors: [ApiPublicError]

    /// The extra imports for this operation
    public internal(set) var extraImports: [ApiImport]

    /// The security
    public internal(set) var security: ApiAuthorizationHeaderPolicy

    /// The expanded parameters
    public var expandedParameters: [ApiParameter] {
        var params: [ApiParameter] = parameters
        security.append(to: &params)
        return params
    }

    /// Creates an operation from all of its parts.
    ///
    /// The static helpers such as `get` and `post` capitalize the name; this initializer uses it as given.
    /// Each parameter sets the property of the same name.
    public init(
        name: String,
        method: HttpMethod,
        path: ApiOperationPath,
        security: ApiAuthorizationHeaderPolicy,
        parameters: [ApiParameter],
        request: ApiRequestBody,
        repeatedMultipartParts: Set<String> = [],
        optionalMultipartParts: Set<String> = [],
        textMultipartParts: Set<String> = [],
        maxMultipartParts: [String: Int] = [:],
        response: ApiResponseBody,
        acceptableStatuses: [Int],
        clientOnlyAcceptableStatuses: [Int] = [],
        successResponses: [ApiSuccessResponse] = [],
        publicErrors: [ApiPublicError] = [],
        extraImports: [ApiImport],
        audience: ApiOperationAudience = .all,
        isInternal: Bool = false,
        majors: Set<ApiMajor> = [],
    ) {
        self.audience = audience
        self.isInternal = isInternal
        self.majors = majors
        self.name = name
        self.method = method
        self.path = path
        self.parameters = parameters
        self.request = request
        self.repeatedMultipartParts = repeatedMultipartParts
        self.optionalMultipartParts = optionalMultipartParts
        self.textMultipartParts = textMultipartParts
        self.maxMultipartParts = maxMultipartParts
        self.response = response
        self.acceptableStatuses = acceptableStatuses
        self.clientOnlyAcceptableStatuses = clientOnlyAcceptableStatuses
        self.successResponses = successResponses
        self.publicErrors = publicErrors
        self.extraImports = extraImports
        self.security = security
    }
}

extension ApiOperation {
    /// Returns a copy with one field replaced.
    func with<Value>(_ field: WritableKeyPath<ApiOperation, Value>, _ value: Value) -> ApiOperation {
        var copy = self
        copy[keyPath: field] = value
        return copy
    }
}

// MARK: - Extending Sugar Syntax

public extension ApiOperation {
    /// Retains this operation in backend and OpenAPI targets, excluding client targets.
    func backendOnly() -> ApiOperation {
        with(\.audience, .backendOnly)
    }

    /// Leaves this operation out of the OpenAPI document, keeping it in every server and client target.
    ///
    /// Schemas only internal operations use are left out too. Independent of ``backendOnly()``.
    func `internal`() -> ApiOperation {
        with(\.isInternal, true)
    }

    /// A utility method allowing to get a copy of an existing operation with appended array of `ApiParameter`
    /// - parameter parameters: The list of api parameter to add
    /// - returns: The copied operation
    ///
    /// > Note this is useful for operation extension
    func adding(_ parameters: [ApiParameter]) -> ApiOperation {
        with(\.parameters, self.parameters + parameters)
    }

    /// A utility method allowing to get a copy of an existing operation with a new request `ApiTypeSchema`
    /// - parameter handler: A method returning the new data-type
    /// - returns: The copied operation
    ///
    /// > Note this is useful for operation extension
    func adaptingRequest(_ handler: (ApiTypeSchema?) -> ApiTypeSchema?) -> ApiOperation {
        let adaptedRequest: ApiRequestBody = switch request {
            case let .json(type):
                .json(handler(type))
            case .none:
                if let type = handler(nil) {
                    .json(type)
                } else {
                    .none
                }
            case .binary,
                 .file,
                 .multiPart:
                request
        }

        return with(\.request, adaptedRequest)
    }

    /// A utility method allowing to get a copy of an existing operation with a new response `ApiTypeSchema`
    /// - parameter handler: A method returning the new data-type
    /// - returns: The copied operation
    ///
    /// > Note this is useful for operation extension
    func adaptingResponse(_ handler: (ApiTypeSchema?) -> ApiTypeSchema?) -> ApiOperation {
        let adaptedResponse: ApiResponseBody = switch response {
            case let .json(type):
                .json(handler(type))
            case .none:
                if let type = handler(nil) {
                    .json(type)
                } else {
                    .none
                }
            case .binary,
                 .eventStream,
                 .messageChannel:
                response
        }

        return with(\.response, adaptedResponse)
    }

    /// A utility method allowing to get a copy of an existing operation with a new name
    /// - parameter newName: The new name
    /// - returns: The copied operation
    ///
    /// > Note this is useful for operation extension
    func renaming(to newName: String) -> ApiOperation {
        with(\.name, newName)
    }

    /// Returns a copy of this operation with appended extra imports.
    /// - parameter extras: Imports to append to the operation.
    /// - returns: The copied operation.
    func withExtraImports(_ extras: [ApiImport]) -> ApiOperation {
        with(\.extraImports, extraImports + extras)
    }

    /// Returns a copy with a status-specific successful response contract.
    func withSuccessResponse(status: Int, response: ApiResponseBody, requiredHeaders: [String] = []) -> ApiOperation {
        with(\.successResponses, successResponses + [.init(status: status, response: response, requiredHeaders: requiredHeaders)])
    }

    /// Marks declared multipart names that may occur more than once on the wire.
    func withRepeatedMultipartParts(_ names: Set<String>) -> ApiOperation {
        with(\.repeatedMultipartParts, names)
    }

    /// Marks declared multipart names that may be omitted from a request.
    func withOptionalMultipartParts(_ names: Set<String>) -> ApiOperation {
        with(\.optionalMultipartParts, names)
    }

    /// Marks declared multipart names whose wire content is text rather than binary.
    func withTextMultipartParts(_ names: Set<String>) -> ApiOperation {
        with(\.textMultipartParts, names)
    }

    /// Sets maximum counts for repeated multipart names.
    func withMaxMultipartParts(_ maximums: [String: Int]) -> ApiOperation {
        with(\.maxMultipartParts, maximums)
    }

    /// Accepts additional client-observed statuses without declaring endpoint responses.
    func withClientOnlyAcceptableStatuses(_ statuses: [Int]) -> ApiOperation {
        with(\.clientOnlyAcceptableStatuses, statuses)
    }
}

// MARK: - Creation-Time Syntax

/// The `statuses` an operation accepts by default: a typed response leaves out those without a body.
private func defaultStatuses(_ statuses: [Int], hasTypedResponse: Bool) -> [Int] {
    hasTypedResponse ? statuses.filter { $0 != 204 && $0 != 205 } : statuses
}

public extension ApiOperation {
    /// Create a json `GET` operation
    ///
    /// - parameter name: The name of the operation. Ex: `getUsers`
    /// - parameter path: The request path of the operation. Ex: `.relative("/user")`
    /// - parameter security: The security level of the operation. Defaults to `secured`
    /// - parameter parameters: The list of `path`, `query` or `header` parameters for the operation
    /// - parameter response: The response `ApiTypeSchema` of the operation.
    /// - parameter acceptableStatuses: The list of acceptable http status code for this operation. Defaults to 200
    /// - parameter publicErrors: Declared error responses, each with its status and body. The TypeScript backend and OpenAPI targets apply them.
    /// - parameter extraImports: Imports added to the generated operation file.
    static func get(
        name: String,
        path: ApiOperationPath,
        security: ApiAuthorizationHeaderPolicy = .secured,
        parameters: [ApiParameter] = [],
        response: ApiTypeSchema? = nil,
        acceptableStatuses: [Int] = [200],
        publicErrors: [ApiPublicError] = [],
        extraImports: [ApiImport] = [],
    ) -> ApiOperation {
        .init(
            name: name.capitalCased,
            method: .get,
            path: path,
            security: security,
            parameters: parameters,
            request: .none,
            response: response != nil ? .json(response) : .none,
            acceptableStatuses: acceptableStatuses,
            publicErrors: publicErrors,
            extraImports: extraImports,
        )
    }

    /// Create a json `POST` operation
    ///
    /// - parameter name: The name of the operation. Ex: `createUser`
    /// - parameter path: The request path of the operation. Ex: `.relative("/user")`
    /// - parameter security: The security level of the operation. Defaults to `secured`
    /// - parameter parameters: The list of `path`, `query` or `header` parameters for the operation
    /// - parameter request: The request `ApiTypeSchema` of the operation.
    /// - parameter response: The response `ApiTypeSchema` of the operation. Defaults to `nil`
    /// - parameter acceptableStatuses: The list of acceptable http status code for this operation. Defaults to 200, 201 and 204, or to 200 and 201 with a typed response, because a 204 has no body.
    /// - parameter publicErrors: Declared error responses, each with its status and body. The TypeScript backend and OpenAPI targets apply them.
    /// - parameter extraImports: Imports added to the generated operation file.
    static func post(
        name: String,
        path: ApiOperationPath,
        security: ApiAuthorizationHeaderPolicy = .secured,
        parameters: [ApiParameter] = [],
        request: ApiTypeSchema?,
        response: ApiTypeSchema? = nil,
        acceptableStatuses: [Int]? = nil,
        publicErrors: [ApiPublicError] = [],
        extraImports: [ApiImport] = [],
    ) -> ApiOperation {
        .init(
            name: name.capitalCased,
            method: .post,
            path: path,
            security: security,
            parameters: parameters,
            request: .json(request),
            response: response.map { .json($0) } ?? .none,
            acceptableStatuses: acceptableStatuses ?? defaultStatuses([200, 201, 204], hasTypedResponse: response != nil),
            publicErrors: publicErrors,
            extraImports: extraImports,
        )
    }

    /// Create a `POST` operation
    ///
    /// - parameter name: The name of the operation. Ex: `createUser`
    /// - parameter path: The request path of the operation. Ex: `.relative("/user")`
    /// - parameter security: The security level of the operation. Defaults to `secured`
    /// - parameter parameters: The list of `path`, `query` or `header` parameters for the operation
    /// - parameter requestType: The request body of the operation. Defaults to `none`
    /// - parameter responseType: The response body of the operation. Defaults to `none`
    /// - parameter acceptableStatuses: The list of acceptable http status code for this operation. Defaults to 200, 201 and 204, or to 200 and 201 with a typed response, because a 204 has no body.
    /// - parameter publicErrors: Declared error responses, each with its status and body. The TypeScript backend and OpenAPI targets apply them.
    /// - parameter extraImports: Imports added to the generated operation file.
    static func post(
        name: String,
        path: ApiOperationPath,
        security: ApiAuthorizationHeaderPolicy = .secured,
        parameters: [ApiParameter] = [],
        requestType: ApiRequestBody = .none,
        responseType: ApiResponseBody = .none,
        acceptableStatuses: [Int]? = nil,
        publicErrors: [ApiPublicError] = [],
        extraImports: [ApiImport] = [],
    ) -> ApiOperation {
        .init(
            name: name.capitalCased,
            method: .post,
            path: path,
            security: security,
            parameters: parameters,
            request: requestType,
            response: responseType,
            acceptableStatuses: acceptableStatuses ?? defaultStatuses([200, 201, 204], hasTypedResponse: responseType.dataType != nil),
            publicErrors: publicErrors,
            extraImports: extraImports,
        )
    }

    /// Create a multipart `POST` operation
    ///
    /// - parameter name: The name of the operation. Ex: `sendPicture`
    /// - parameter path: The request path of the operation. Ex: `.relative("/attachment/pictures")`
    /// - parameter security: The security level of the operation. Defaults to `secured`
    /// - parameter parameters: The list of `path`, `query` or `header` parameters for the operation
    /// - parameter multiParts: The list of parts. Ex: `["file", "metadata"]`
    /// - parameter response: The response type of the operation. Defaults to nil
    /// - parameter acceptableStatuses: The list of acceptable http status code for this operation. Defaults to 200, 201 and 204, or to 200 and 201 with a typed response, because a 204 has no body.
    /// - parameter publicErrors: Declared error responses, each with its status and body. The TypeScript backend and OpenAPI targets apply them.
    /// - parameter extraImports: Imports added to the generated operation file.
    static func postMultipart(
        name: String,
        path: ApiOperationPath,
        security: ApiAuthorizationHeaderPolicy = .secured,
        parameters: [ApiParameter] = [],
        multiParts: [String],
        response: ApiTypeSchema? = nil,
        acceptableStatuses: [Int]? = nil,
        publicErrors: [ApiPublicError] = [],
        extraImports: [ApiImport] = [],
    ) -> ApiOperation {
        .init(
            name: name.capitalCased,
            method: .post,
            path: path,
            security: security,
            parameters: parameters,
            request: .multiPart(multiParts),
            response: response.map { .json($0) } ?? .none,
            acceptableStatuses: acceptableStatuses ?? defaultStatuses([200, 201, 204], hasTypedResponse: response != nil),
            publicErrors: publicErrors,
            extraImports: extraImports,
        )
    }

    /// Create a `PATCH` operation
    ///
    /// - parameter name: The name of the operation. Ex: `updateUser`
    /// - parameter path: The request path of the operation. Ex: `.relative("/user/{id}")`
    /// - parameter security: The security level of the operation. Defaults to `secured`
    /// - parameter parameters: The list of `path`, `query` or `header` parameters for the operation
    /// - parameter request: The request type of the operation
    /// - parameter response: The response type of the operation. Defaults to nil
    /// - parameter acceptableStatuses: The list of acceptable http status code for this operation. Defaults to 200
    /// - parameter publicErrors: Declared error responses, each with its status and body. The TypeScript backend and OpenAPI targets apply them.
    /// - parameter extraImports: Imports added to the generated operation file.
    static func patch(
        name: String,
        path: ApiOperationPath,
        security: ApiAuthorizationHeaderPolicy = .secured,
        parameters: [ApiParameter] = [],
        request: ApiTypeSchema,
        response: ApiTypeSchema? = nil,
        acceptableStatuses: [Int] = [200],
        publicErrors: [ApiPublicError] = [],
        extraImports: [ApiImport] = [],
    ) -> ApiOperation {
        .init(
            name: name.capitalCased,
            method: .patch,
            path: path,
            security: security,
            parameters: parameters,
            request: .json(request),
            response: response.map { .json($0) } ?? .none,
            acceptableStatuses: acceptableStatuses,
            publicErrors: publicErrors,
            extraImports: extraImports,
        )
    }

    /// Create a `PUT` operation
    ///
    /// - parameter name: The name of the operation. Ex: `updateUser`
    /// - parameter path: The request path of the operation. Ex: `.relative("/user/{id}")`
    /// - parameter security: The security level of the operation. Defaults to `secured`
    /// - parameter parameters: The list of `path`, `query` or `header` parameters for the operation
    /// - parameter request: The request type of the operation
    /// - parameter response: The response type of the operation. Defaults to nil
    /// - parameter acceptableStatuses: The list of acceptable http status code for this operation. Defaults to 200
    /// - parameter publicErrors: Declared error responses, each with its status and body. The TypeScript backend and OpenAPI targets apply them.
    /// - parameter extraImports: Imports added to the generated operation file.
    static func put(
        name: String,
        path: ApiOperationPath,
        security: ApiAuthorizationHeaderPolicy = .secured,
        parameters: [ApiParameter] = [],
        request: ApiTypeSchema,
        response: ApiTypeSchema? = nil,
        acceptableStatuses: [Int] = [200],
        publicErrors: [ApiPublicError] = [],
        extraImports: [ApiImport] = [],
    ) -> ApiOperation {
        .init(
            name: name.capitalCased,
            method: .put,
            path: path,
            security: security,
            parameters: parameters,
            request: .json(request),
            response: response.map { .json($0) } ?? .none,
            acceptableStatuses: acceptableStatuses,
            publicErrors: publicErrors,
            extraImports: extraImports,
        )
    }

    /// Create a `DELETE` operation
    ///
    /// - parameter name: The name of the operation. Ex: `deleteUser`
    /// - parameter path: The request path of the operation. Ex: `.relative("/user/{id}")`
    /// - parameter security: The security level of the operation. Defaults to `secured`
    /// - parameter parameters: The list of `path`, `query` or `header` parameters for the operation
    /// - parameter request: The optional request body data type.
    /// - parameter response: The response type of the operation. Defaults to nil
    /// - parameter acceptableStatuses: The list of acceptable http status code for this operation. Defaults to 200, 204 and 205, or to 200 with a typed response, because a 204 or 205 has no body.
    /// - parameter publicErrors: Declared error responses, each with its status and body. The TypeScript backend and OpenAPI targets apply them.
    /// - parameter extraImports: Imports added to the generated operation file.
    static func delete(
        name: String,
        path: ApiOperationPath,
        security: ApiAuthorizationHeaderPolicy = .secured,
        parameters: [ApiParameter] = [],
        request: ApiTypeSchema? = nil,
        response: ApiTypeSchema? = nil,
        acceptableStatuses: [Int]? = nil,
        publicErrors: [ApiPublicError] = [],
        extraImports: [ApiImport] = [],
    ) -> ApiOperation {
        .init(
            name: name.capitalCased,
            method: .delete,
            path: path,
            security: security,
            parameters: parameters,
            request: request == nil ? .none : .json(request),
            response: response.map { .json($0) } ?? .none,
            acceptableStatuses: acceptableStatuses ?? defaultStatuses([200, 204, 205], hasTypedResponse: response != nil),
            publicErrors: publicErrors,
            extraImports: extraImports,
        )
    }
}

// MARK: - Event-Stream Creation-Time Syntax

public extension ApiOperation {
    /// Create an event-stream `GET` operation
    ///
    /// - parameter name: The name of the operation. Ex: `watchOrders`
    /// - parameter path: The request path of the operation. Ex: `.relative("/orders/events")`
    /// - parameter security: The security level of the operation. Defaults to `secured`
    /// - parameter parameters: The list of `path`, `query` or `header` parameters for the operation
    /// - parameter events: The stream events of the response. Ex: `.eventStream { ApiStreamEvent("delta", delta.asRef) }`
    /// - parameter acceptableStatuses: The list of acceptable http status code for this operation. Defaults to 200
    /// - parameter publicErrors: Declared error responses, each with its status and body. The TypeScript backend and OpenAPI targets apply them.
    /// - parameter extraImports: Imports added to the generated operation file.
    static func get(
        name: String,
        path: ApiOperationPath,
        security: ApiAuthorizationHeaderPolicy = .secured,
        parameters: [ApiParameter] = [],
        events: ApiEventStream,
        acceptableStatuses: [Int] = [200],
        publicErrors: [ApiPublicError] = [],
        extraImports: [ApiImport] = [],
    ) -> ApiOperation {
        .init(
            name: name.capitalCased,
            method: .get,
            path: path,
            security: security,
            parameters: parameters,
            request: .none,
            response: .eventStream(events),
            acceptableStatuses: acceptableStatuses,
            publicErrors: publicErrors,
            extraImports: extraImports,
        )
    }

    /// Create an event-stream `POST` operation
    ///
    /// - parameter name: The name of the operation. Ex: `generate`
    /// - parameter path: The request path of the operation. Ex: `.relative("/completions")`
    /// - parameter security: The security level of the operation. Defaults to `secured`
    /// - parameter parameters: The list of `path`, `query` or `header` parameters for the operation
    /// - parameter request: The request `ApiTypeSchema` of the operation.
    /// - parameter events: The stream events of the response. Ex: `.eventStream { ApiStreamEvent("delta", delta.asRef) }`
    /// - parameter acceptableStatuses: The list of acceptable http status code for this operation. Defaults to 200
    /// - parameter publicErrors: Declared error responses, each with its status and body. The TypeScript backend and OpenAPI targets apply them.
    /// - parameter extraImports: Imports added to the generated operation file.
    static func post(
        name: String,
        path: ApiOperationPath,
        security: ApiAuthorizationHeaderPolicy = .secured,
        parameters: [ApiParameter] = [],
        request: ApiTypeSchema?,
        events: ApiEventStream,
        acceptableStatuses: [Int] = [200],
        publicErrors: [ApiPublicError] = [],
        extraImports: [ApiImport] = [],
    ) -> ApiOperation {
        .init(
            name: name.capitalCased,
            method: .post,
            path: path,
            security: security,
            parameters: parameters,
            request: .json(request),
            response: .eventStream(events),
            acceptableStatuses: acceptableStatuses,
            publicErrors: publicErrors,
            extraImports: extraImports,
        )
    }

    /// Create an event-stream `PUT` operation
    ///
    /// - parameter name: The name of the operation. Ex: `replaceDraft`
    /// - parameter path: The request path of the operation. Ex: `.relative("/drafts/{id}")`
    /// - parameter security: The security level of the operation. Defaults to `secured`
    /// - parameter parameters: The list of `path`, `query` or `header` parameters for the operation
    /// - parameter request: The request `ApiTypeSchema` of the operation.
    /// - parameter events: The stream events of the response. Ex: `.eventStream { ApiStreamEvent("delta", delta.asRef) }`
    /// - parameter acceptableStatuses: The list of acceptable http status code for this operation. Defaults to 200
    /// - parameter publicErrors: Declared error responses, each with its status and body. The TypeScript backend and OpenAPI targets apply them.
    /// - parameter extraImports: Imports added to the generated operation file.
    static func put(
        name: String,
        path: ApiOperationPath,
        security: ApiAuthorizationHeaderPolicy = .secured,
        parameters: [ApiParameter] = [],
        request: ApiTypeSchema,
        events: ApiEventStream,
        acceptableStatuses: [Int] = [200],
        publicErrors: [ApiPublicError] = [],
        extraImports: [ApiImport] = [],
    ) -> ApiOperation {
        .init(
            name: name.capitalCased,
            method: .put,
            path: path,
            security: security,
            parameters: parameters,
            request: .json(request),
            response: .eventStream(events),
            acceptableStatuses: acceptableStatuses,
            publicErrors: publicErrors,
            extraImports: extraImports,
        )
    }

    /// Create an event-stream `PATCH` operation
    ///
    /// - parameter name: The name of the operation. Ex: `amendDraft`
    /// - parameter path: The request path of the operation. Ex: `.relative("/drafts/{id}")`
    /// - parameter security: The security level of the operation. Defaults to `secured`
    /// - parameter parameters: The list of `path`, `query` or `header` parameters for the operation
    /// - parameter request: The request `ApiTypeSchema` of the operation.
    /// - parameter events: The stream events of the response. Ex: `.eventStream { ApiStreamEvent("delta", delta.asRef) }`
    /// - parameter acceptableStatuses: The list of acceptable http status code for this operation. Defaults to 200
    /// - parameter publicErrors: Declared error responses, each with its status and body. The TypeScript backend and OpenAPI targets apply them.
    /// - parameter extraImports: Imports added to the generated operation file.
    static func patch(
        name: String,
        path: ApiOperationPath,
        security: ApiAuthorizationHeaderPolicy = .secured,
        parameters: [ApiParameter] = [],
        request: ApiTypeSchema,
        events: ApiEventStream,
        acceptableStatuses: [Int] = [200],
        publicErrors: [ApiPublicError] = [],
        extraImports: [ApiImport] = [],
    ) -> ApiOperation {
        .init(
            name: name.capitalCased,
            method: .patch,
            path: path,
            security: security,
            parameters: parameters,
            request: .json(request),
            response: .eventStream(events),
            acceptableStatuses: acceptableStatuses,
            publicErrors: publicErrors,
            extraImports: extraImports,
        )
    }

    /// Create an event-stream `DELETE` operation
    ///
    /// - parameter name: The name of the operation. Ex: `purgeDrafts`
    /// - parameter path: The request path of the operation. Ex: `.relative("/drafts")`
    /// - parameter security: The security level of the operation. Defaults to `secured`
    /// - parameter parameters: The list of `path`, `query` or `header` parameters for the operation
    /// - parameter request: The optional request body data type.
    /// - parameter events: The stream events of the response. Ex: `.eventStream { ApiStreamEvent("delta", delta.asRef) }`
    /// - parameter acceptableStatuses: The list of acceptable http status code for this operation. Defaults to 200
    /// - parameter publicErrors: Declared error responses, each with its status and body. The TypeScript backend and OpenAPI targets apply them.
    /// - parameter extraImports: Imports added to the generated operation file.
    static func delete(
        name: String,
        path: ApiOperationPath,
        security: ApiAuthorizationHeaderPolicy = .secured,
        parameters: [ApiParameter] = [],
        request: ApiTypeSchema? = nil,
        events: ApiEventStream,
        acceptableStatuses: [Int] = [200],
        publicErrors: [ApiPublicError] = [],
        extraImports: [ApiImport] = [],
    ) -> ApiOperation {
        .init(
            name: name.capitalCased,
            method: .delete,
            path: path,
            security: security,
            parameters: parameters,
            request: request == nil ? .none : .json(request),
            response: .eventStream(events),
            acceptableStatuses: acceptableStatuses,
            publicErrors: publicErrors,
            extraImports: extraImports,
        )
    }
}

public extension ApiOperation {
    /// Create an operation that upgrades to a WebSocket message channel
    ///
    /// The operation is a `GET` handshake without a request body, accepting only `101 Switching Protocols`.
    ///
    /// - parameter name: The name of the operation. Ex: `chat`
    /// - parameter path: The request path of the operation. Ex: `.relative("/rooms/{roomId}/chat")`
    /// - parameter security: The security level of the operation. Defaults to `secured`
    /// - parameter parameters: The list of `path` or `query` parameters for the operation
    /// - parameter clientMessages: The messages the client may send. Ex: `[ApiChannelMessage("say", draft.asRef)]`
    /// - parameter serverMessages: The messages the server may send. Ex: `[ApiChannelMessage("message", chatMessage.asRef)]`
    /// - parameter extraImports: Imports added to the generated operation file.
    static func webSocket(
        name: String,
        path: ApiOperationPath,
        security: ApiAuthorizationHeaderPolicy = .secured,
        parameters: [ApiParameter] = [],
        clientMessages: [ApiChannelMessage],
        serverMessages: [ApiChannelMessage],
        extraImports: [ApiImport] = [],
    ) -> ApiOperation {
        .init(
            name: name.capitalCased,
            method: .get,
            path: path,
            security: security,
            parameters: parameters,
            request: .none,
            response: .messageChannel(ApiMessageChannel(clientMessages: clientMessages, serverMessages: serverMessages)),
            acceptableStatuses: [101],
            extraImports: extraImports,
        )
    }

    /// Create an operation that upgrades to a WebSocket message channel, using typed collections of messages
    ///
    /// The operation is a `GET` handshake without a request body, accepting only `101 Switching Protocols`.
    ///
    /// - parameter name: The name of the operation. Ex: `chat`
    /// - parameter path: The request path of the operation. Ex: `.relative("/rooms/{roomId}/chat")`
    /// - parameter security: The security level of the operation. Defaults to `secured`
    /// - parameter parameters: The list of `path` or `query` parameters for the operation
    /// - parameter extraImports: Imports added to the generated operation file.
    /// - parameter clientMessages: The messages the client may send.
    /// - parameter serverMessages: The messages the server may send.
    static func webSocket(
        name: String,
        path: ApiOperationPath,
        security: ApiAuthorizationHeaderPolicy = .secured,
        parameters: [ApiParameter] = [],
        extraImports: [ApiImport] = [],
        @ApiCollectionBuilder<ApiChannelMessage> clientMessages: () -> [ApiChannelMessage],
        @ApiCollectionBuilder<ApiChannelMessage> serverMessages: () -> [ApiChannelMessage],
    ) -> ApiOperation {
        webSocket(
            name: name,
            path: path,
            security: security,
            parameters: parameters,
            clientMessages: clientMessages(),
            serverMessages: serverMessages(),
            extraImports: extraImports,
        )
    }
}

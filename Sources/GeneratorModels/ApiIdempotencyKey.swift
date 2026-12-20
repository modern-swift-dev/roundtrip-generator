import Foundation

/// Whether an idempotent operation requires its `Idempotency-Key` request header.
///
/// The server keeps each key with its first response and answers a repeat with that stored response.
/// A client generates the key once per user intent and sends the same key on every retry.
public enum ApiIdempotencyKeyRequirement: Sendable {
    /// Requests without the header are refused.
    case required

    /// Requests may omit the header.
    case optional
}

public extension ApiParameter.predefined {
    /// Required `Idempotency-Key` HTTP header, exposed as `idempotencyKey`.
    static let idempotencyKey: ApiParameter = .header("Idempotency-Key", .string(), propertyName: "idempotencyKey")

    /// Optional `Idempotency-Key` HTTP header, exposed as `idempotencyKey`.
    static let optionalIdempotencyKey: ApiParameter = idempotencyKey.optional
}

public extension ApiOperation {
    /// Returns a copy that takes an `Idempotency-Key` request header, exposed to clients and servers as `idempotencyKey`.
    ///
    /// Marking an operation again replaces its key.
    ///
    /// - parameter requirement: Whether requests must carry the header.
    func idempotent(_ requirement: ApiIdempotencyKeyRequirement = .required) -> ApiOperation {
        let parameter: ApiParameter = switch requirement {
            case .required:
                .predefined.idempotencyKey
            case .optional:
                .predefined.optionalIdempotencyKey
        }
        let otherParameters = parameters.filter {
            !($0.location == .header && $0.rawName.caseInsensitiveCompare(parameter.rawName) == .orderedSame)
        }
        return .init(
            name: name,
            method: method,
            path: path,
            security: security,
            parameters: otherParameters + [parameter],
            request: request,
            repeatedMultipartParts: repeatedMultipartParts,
            optionalMultipartParts: optionalMultipartParts,
            textMultipartParts: textMultipartParts,
            maxMultipartParts: maxMultipartParts,
            response: response,
            acceptableStatuses: acceptableStatuses,
            clientOnlyAcceptableStatuses: clientOnlyAcceptableStatuses,
            successResponses: successResponses,
            publicErrors: publicErrors,
            extraImports: extraImports,
            audience: audience,
            majors: majors,
        )
    }
}

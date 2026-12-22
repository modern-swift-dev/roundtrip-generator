import Foundation
import GeneratorBuilder
import GeneratorModels

struct ApiOperationValidator {
    let operation: ApiOperation

    func validate() throws {
        let requestParameters = operation.swiftRequestParameters
        let paramNames = requestParameters.map(\.propertyName)
        if Set(paramNames).count != paramNames.count {
            throw ApiValidationError.failed("Duplicate parameter found in operation \(operation.name)")
        }

        let reservedGeneratedNames = generatedRequestMemberNames(parameters: requestParameters)
        let generatedNameCollisions = Set(paramNames).intersection(reservedGeneratedNames)
        if !generatedNameCollisions.isEmpty {
            throw ApiValidationError.failed("Operation \(operation.name) has parameter names that collide with generated request members: \(generatedNameCollisions.sorted())")
        }

        if operation.response.swiftDecodableDataType != nil {
            let decodableStatuses = operation.clientAcceptableStatuses.filter(Self.statusCodeCanCarryResponseBody)
            guard !decodableStatuses.isEmpty else {
                throw ApiValidationError.failed("Operation \(operation.name) has a typed response but no acceptable status can carry a response body")
            }
        }

        if operation.response.eventStream != nil, operation.request.isMultipart || operation.request.isFile {
            throw ApiValidationError.failed("Operation \(operation.name) cannot stream events in response to a multipart or file upload in the Swift client")
        }

        if let parameter = requestParameters.first(where: \.hasUnresolvedEnumDefault) {
            throw ApiValidationError.failed("Operation \(operation.name) has a default for parameter \(parameter.rawName), whose enum is not resolved")
        }

        try operation.request.validate()
        try operation.response.validate()
    }

    private static func statusCodeCanCarryResponseBody(_ statusCode: Int) -> Bool {
        !(100 ..< 200 ~= statusCode || statusCode == 204 || statusCode == 205 || statusCode == 304)
    }

    private func generatedRequestMemberNames(parameters: [ApiParameter]) -> Set<String> {
        var names: Set = [
            "buildRequest",
            "requestPath"
        ]
        if operationDeclaresBody {
            names.insert("body")
        }
        if parameters.contains(where: { $0.location == .query }) {
            names.insert("queryParameters")
        }
        if parameters.contains(where: { $0.location == .header || $0.location == .cookie }) {
            names.insert("httpHeaders")
        }
        if parameters.contains(where: { $0.location == .cookie }) {
            names.insert("httpCookies")
        }
        if operation.request.isMultipart {
            names.insert("multiPartBody")
            for partName in operation.request.multiPartNames {
                names.insert("setBodyPart\(partName.capitalCased)")
            }
        }
        return names
    }

    private var operationDeclaresBody: Bool {
        switch operation.request {
            case .binary,
                 .file,
                 .multiPart:
                true
            case let .json(type):
                type != nil
            case .none:
                false
        }
    }
}

private extension ApiParameter {
    /// Whether the parameter declares an enum default whose Swift case cannot be named, because its enum is an unresolved reference.
    var hasUnresolvedEnumDefault: Bool {
        switch dataType {
            case .stringEnumValue(_, .some),
                 .stringEnumArray(_, .some),
                 .intEnumValue(_, .some),
                 .intEnumArray(_, .some):
                dataType.getDefaultValue(isRequired: true) == nil
            default:
                false
        }
    }
}

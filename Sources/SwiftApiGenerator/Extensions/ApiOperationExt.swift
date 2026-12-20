import Foundation
import GeneratorBuilder
import GeneratorModels

extension ApiOperation {
    /// The Type name as will be written on disk
    var typeName: String {
        "\(name.capitalCased)Operation".swiftTypeName
    }

    /// The parameters of the generated `Request`: the expanded parameters, plus the optional
    /// `Last-Event-ID` header of a resumable event stream.
    var swiftRequestParameters: [ApiParameter] {
        guard response.eventStream?.resumable == true else {
            return expandedParameters
        }
        return expandedParameters + [.header(Self.lastEventIdHeader, .string(), propertyName: "lastEventId").optional]
    }

    /// Whether `parameter` is the `Last-Event-ID` header synthesized for a resumable event stream.
    /// The validator rejects declared parameters that collide with it.
    func isLastEventIdHeader(_ parameter: ApiParameter) -> Bool {
        response.eventStream?.resumable == true && parameter.location == .header && parameter.rawName == Self.lastEventIdHeader
    }

    private static let lastEventIdHeader = "Last-Event-ID"

    var allDataTypes: [ApiTypeSchema] {
        var types = [ApiTypeSchema]()
        if let requestType = request.dataType {
            types.append(requestType)
        }

        types.append(contentsOf: response.dataTypes)
        return types
    }

    var allReferences: [ApiTypeSchema] {
        let requestReferences: [ApiTypeSchema] = request.dataType?.referenceDataTypes ?? []
        let responseReferences: [ApiTypeSchema] = response.dataTypes.flatMap(\.referenceDataTypes)
        var paramReferences: [ApiTypeSchema] = []
        for param in parameters {
            switch param.dataType {
                case let .intEnumValue(type, _),
                     let .intEnumArray(type, _),
                     let .stringEnumValue(type, _),
                     let .stringEnumArray(type, _):
                    if !type.isReference {
                        paramReferences.append(type)
                    }
                    paramReferences.append(contentsOf: type.referenceDataTypes)
                default:
                    break
            }
        }

        return requestReferences + responseReferences + paramReferences
    }

    var allImports: [ApiImport] {
        let bodyImports = allDataTypes.flatMap(\.allImports)
        let parameterImports = parameters.flatMap { param -> [ApiImport] in
            switch param.dataType {
                case let .intEnumValue(type, _),
                     let .intEnumArray(type, _),
                     let .stringEnumValue(type, _),
                     let .stringEnumArray(type, _):
                    type.allImports
                default:
                    []
            }
        }
        return bodyImports + parameterImports
    }
}

extension ApiStreamEvent {
    /// The `Event` enum case name, from the mapped name
    var swiftCaseName: String {
        propertyName.swiftEnumValueDeclaration
    }
}

extension ApiChannelMessage {
    /// The `ClientMessage` or `ServerMessage` enum case name, from the mapped name
    var swiftCaseName: String {
        propertyName.swiftEnumValueDeclaration
    }
}

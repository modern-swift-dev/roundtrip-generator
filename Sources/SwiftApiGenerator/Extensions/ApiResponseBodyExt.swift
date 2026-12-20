import Foundation
import GeneratorModels

extension ApiResponseBody {
    var swiftDecodableDataType: ApiTypeSchema? {
        switch self {
            case let .json(type):
                type
            default:
                nil
        }
    }

    func validate() throws {
        switch self {
            case let .json(type):
                guard let type else {
                    throw ApiValidationError.failed("Typed JSON response must have a data type")
                }
                try ApiTypeSchemaValidator(dataType: type).validate()
            case let .eventStream(stream):
                for dataType in stream.events.compactMap(\.dataType) {
                    try ApiTypeSchemaValidator(dataType: dataType).validate()
                }
            case let .messageChannel(channel):
                for dataType in channel.dataTypes {
                    try ApiTypeSchemaValidator(dataType: dataType).validate()
                }
            default:
                break
        }
    }
}

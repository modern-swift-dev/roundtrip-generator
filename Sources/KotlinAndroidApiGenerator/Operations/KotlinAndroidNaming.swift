import GeneratorBuilder
import GeneratorModels
import KotlinSupport

extension ApiModule {
    var kotlinApiModuleTypeName: String {
        "\(name.capitalCased)ApiModule".kotlinTypeName
    }

    var kotlinModulePropertyName: String {
        "\(name)Module".kotlinPropertyName
    }
}

extension ApiService {
    func kotlinApiTypeName(moduleName: String) -> String {
        "\(moduleName.capitalCased)\(name.capitalCased)Api".kotlinTypeName
    }

    func kotlinApiServiceTypeName(moduleName: String) -> String {
        "\(kotlinApiTypeName(moduleName: moduleName))Service".kotlinTypeName
    }

    var kotlinApiPropertyName: String {
        "\(name)Api".kotlinPropertyName
    }
}

extension ApiOperation {
    var kotlinOperationTypeName: String {
        "\(name.capitalCased)Operation".kotlinTypeName
    }

    var kotlinMethodName: String {
        name.kotlinPropertyName
    }

    /// Stream operations return a cold flow instead of suspending.
    var kotlinAndroidIsSuspending: Bool {
        response.eventStream == nil
    }

    func kotlinAndroidServiceReturnType(options: KotlinAndroidGeneratorOptions) -> String {
        if response.messageChannel != nil {
            return "MessageChannel<\(kotlinOperationTypeName).ClientMessage, \(kotlinOperationTypeName).ServerMessage>"
        }
        if let stream = response.eventStream {
            let event = "\(kotlinOperationTypeName).Event"
            return stream.resumable ? "Flow<StreamMessage<\(event)>>" : "Flow<\(event)>"
        }
        guard let dataType = response.dataType else {
            return "ApiResponse"
        }
        return "ApiOperationResult<\(dataType.kotlinTypeDeclaration(mappings: options.typeMappings))>"
    }
}

extension ApiStreamEvent {
    var kotlinTypeName: String {
        propertyName.kotlinNestedTypeName
    }
}

extension ApiChannelMessage {
    /// The nested class or object generated for this message inside the operation's `ClientMessage` or `ServerMessage` interface.
    var kotlinTypeName: String {
        propertyName.kotlinNestedTypeName
    }
}

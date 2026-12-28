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

    /// Prefixes the Swift names of the module's shared models.
    var kotlinObjCNameScope: String {
        name.capitalCased.kotlinTypeName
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

    /// Prefixes the Swift names of the service's operations and models, as it prefixes the API type names.
    func kotlinObjCNameScope(moduleName: String) -> String {
        "\(moduleName.capitalCased)\(name.capitalCased)".kotlinTypeName
    }
}

extension ApiOperation {
    var kotlinOperationTypeName: String {
        "\(name.capitalCased)Operation".kotlinTypeName
    }

    var kotlinMethodName: String {
        name.kotlinPropertyName
    }
}

extension ApiStreamEvent {
    /// The nested class or object generated for this event inside the operation's nested `Event` interface.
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

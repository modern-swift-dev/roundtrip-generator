import GeneratorModels

package extension [ApiModule] {
    /// Why two services of different modules cannot be generated together, or nil if they can: their generated types would have the
    /// same name, like those of `User.GroupItems` and `UserGroup.Items`.
    ///
    /// - Parameter typeName: The name of the type generated for a service.
    func kotlinServiceNameClash(typeName: (ApiModule, ApiService) -> String) -> String? {
        var servicesByTypeName: [String: String] = [:]
        for module in self {
            for service in module.definitions {
                let typeName = typeName(module, service)
                let name = "\(module.name).\(service.name)"
                if let other = servicesByTypeName.updateValue(name, forKey: typeName) {
                    return "services \(other) and \(name) both generate the type \(typeName); rename one of them"
                }
            }
        }
        return nil
    }
}

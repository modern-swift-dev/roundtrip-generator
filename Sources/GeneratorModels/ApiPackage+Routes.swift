import Foundation

extension ApiPackage {
    /// Requires every operation a server routes to have its own method and path. Servers route by position, so the names
    /// of placeholders and a slash at the end make no difference. A message channel may share its path with an ordinary
    /// `GET`: some servers tell them apart, and the generators of the others refuse the pair.
    func validateRoutes() throws {
        var routes: [String: (name: String, path: String)] = [:]
        for module in allMajors().modules {
            for definition in module.definitions {
                for operation in definition.operations {
                    guard case let .relative(path) = operation.path else {
                        continue
                    }
                    let method = operation.method.httpMethod
                    let kind = operation.response.messageChannel == nil ? method : "channel"
                    let key = "\(kind) \(ApiRoutePath(path).route)"
                    let route = (name: "\(module.name).\(definition.name).\(operation.name)", path: "\(method) \(path)")
                    if let other = routes[key] {
                        throw ApiValidationError.failed(
                            "Operations \(other.name) and \(route.name) have the same route: \(other.path) and \(route.path)",
                        )
                    }
                    routes[key] = route
                }
            }
        }
    }
}

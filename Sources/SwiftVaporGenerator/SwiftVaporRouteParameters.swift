import GeneratorModels

/// The names of the path parameters in Vapor's routes.
///
/// Vapor refuses to start when two routes of one method have the same path up to a parameter, but name that parameter
/// differently. A parameter keeps its contract name unless an earlier operation already named its position.
struct SwiftVaporRouteParameters {
    /// Keyed by method and path up to the parameter, without the names of other parameters.
    private var nameByPosition: [String: String] = [:]

    init(_ operations: [ApiOperation]) {
        for operation in operations {
            var used: Set<String> = []
            for (position, name) in Self.positions(of: operation) {
                let routeName = nameByPosition[position] ?? Self.unused(name, in: used)
                nameByPosition[position] = routeName
                used.insert(routeName)
            }
        }
    }

    /// The name of each of the operation's path parameters in its route, by contract name.
    func names(for operation: ApiOperation) -> [String: String] {
        Dictionary(uniqueKeysWithValues: Self.positions(of: operation).map { position, name in
            (name, nameByPosition[position, default: name])
        })
    }

    private static func positions(of operation: ApiOperation) -> [(position: String, name: String)] {
        guard case let .relative(path) = operation.path else {
            return []
        }
        var position = operation.method.httpMethod
        // Vapor's segments are either text or a parameter.
        return ApiRoutePath(path).segments.joined().compactMap { piece in
            switch piece {
                case let .literal(text):
                    position += "/\(text)"
                    return nil
                case let .placeholder(name):
                    position += "/{}"
                    return (position, name)
            }
        }
    }

    private static func unused(_ name: String, in used: Set<String>) -> String {
        var candidate = name
        var suffix = 2
        while used.contains(candidate) {
            candidate = "\(name)_\(suffix)"
            suffix += 1
        }
        return candidate
    }
}

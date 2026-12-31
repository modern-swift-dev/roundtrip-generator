import GeneratorModels

/// How the package's operations are registered in Vapor's router, which has two limits:
///
/// - It refuses to start when two routes of one method have the same path up to a parameter, but name that parameter
///   differently. A parameter keeps its contract name unless an earlier operation already named its position.
/// - It does not go back to a parameter once a fixed segment matched: `/users/me` hides `/users/{id}/posts` from
///   `/users/me/posts`. The second operation gets an additional path, with `me` in place of its parameter.
struct SwiftVaporRoutes {
    /// One segment of a path to register.
    enum Segment {
        case text(String)
        /// A parameter with its name in Vapor's routes.
        case parameter(String)
        /// Text in place of a parameter, which Vapor then does not set.
        case fixedParameter(String, text: String)
    }

    private struct Route {
        let method: HttpMethod
        /// Vapor's segments are either text or a parameter.
        let segments: [ApiRoutePath.Piece]
        var parameterNames: [String: String] = [:]
        /// The ``Match/fixedTexts`` of each path to register besides the route's own.
        var additionalPaths: [[String?]] = []
    }

    /// The parameter in one segment of a route.
    private struct Parameter: Hashable {
        let route: Int
        let segment: Int
    }

    /// A route that matches the segments visited so far.
    private struct Match {
        let route: Int
        /// The text of each visited segment that is a parameter in the route, or `nil` where Vapor matches the route's own segment.
        var fixedTexts: [String?] = []
    }

    private var routes: [Route] = []
    private var indexByOperation: [String: Int] = [:]
    /// The parameters that share a position in Vapor's router, and so their name.
    private var positions: [Set<Parameter>] = []

    init(_ operations: [ApiOperation]) {
        for operation in operations {
            if let key = Self.key(operation), case let .relative(path) = operation.path {
                indexByOperation[key] = routes.count
                routes.append(Route(method: operation.method, segments: Array(ApiRoutePath(path).segments.joined())))
            }
        }
        for matches in Dictionary(grouping: routes.indices, by: { routes[$0].method }).values {
            visit(matches.sorted(by: isMoreSpecific).map { Match(route: $0) }, segment: 0)
        }
        nameParameters()
    }

    /// The name of each of the operation's path parameters in its routes, by contract name.
    func parameterNames(of operation: ApiOperation) -> [String: String] {
        route(of: operation)?.parameterNames ?? [:]
    }

    /// The path to register for the operation, and the additional paths that Vapor needs to reach it.
    func paths(of operation: ApiOperation) -> (own: [Segment], additional: [[Segment]])? {
        guard let route = route(of: operation) else {
            return nil
        }
        func path(_ fixedTexts: [String?]) -> [Segment] {
            zip(route.segments, fixedTexts).map { segment, fixedText in
                switch segment {
                    case let .literal(text):
                        return .text(text)
                    case let .placeholder(contractName):
                        let name = route.parameterNames[contractName, default: contractName]
                        return fixedText.map { .fixedParameter(name, text: $0) } ?? .parameter(name)
                }
            }
        }
        return (path(route.segments.map { _ in nil }), route.additionalPaths.map(path))
    }

    private func route(of operation: ApiOperation) -> Route? {
        Self.key(operation).flatMap { indexByOperation[$0] }.map { routes[$0] }
    }

    private static func key(_ operation: ApiOperation) -> String? {
        guard case let .relative(path) = operation.path else {
            return nil
        }
        return "\(operation.method.httpMethod) \(ApiRoutePath(path).route)"
    }

    /// Follows every path through Vapor's router. The matches are ordered from the most to the least specific.
    private mutating func visit(_ matches: [Match], segment: Int) {
        var reachable: [Match] = []
        for match in matches where !reachable.contains(where: { covers($0.route, match.route, from: segment) }) {
            reachable.append(match)
        }
        if let match = reachable.first(where: { routes[$0.route].segments.count == segment }), match.fixedTexts.contains(where: { $0 != nil }) {
            routes[match.route].additionalPaths.append(match.fixedTexts)
        }

        let ongoing = reachable.filter { routes[$0.route].segments.count > segment }
        let texts = Set(ongoing.compactMap { routes[$0.route].segments[segment].literalText })
        for text in texts.sorted() {
            visit(ongoing.compactMap { match in
                switch routes[match.route].segments[segment] {
                    case .literal(text): Match(route: match.route, fixedTexts: match.fixedTexts + [nil])
                    case .literal: nil
                    case .placeholder: Match(route: match.route, fixedTexts: match.fixedTexts + [text])
                }
            }, segment: segment + 1)
        }

        let parameters = ongoing.filter { routes[$0.route].segments[segment].placeholderName != nil }
        if !parameters.isEmpty {
            share(Set(parameters.map { Parameter(route: $0.route, segment: segment) }))
            visit(parameters.map { Match(route: $0.route, fixedTexts: $0.fixedTexts + [nil]) }, segment: segment + 1)
        }
    }

    /// Whether the first segment where only one of the routes has a parameter is fixed in the first route.
    private func isMoreSpecific(_ first: Int, _ second: Int) -> Bool {
        routes[first].segments.map { $0.placeholderName == nil ? 0 : 1 }
            .lexicographicallyPrecedes(routes[second].segments.map { $0.placeholderName == nil ? 0 : 1 })
    }

    /// Whether the first route matches everything that the second one matches, from the segment on.
    private func covers(_ first: Int, _ second: Int, from segment: Int) -> Bool {
        let (first, second) = (routes[first].segments, routes[second].segments)
        return first.count == second.count
            && zip(first, second).dropFirst(segment).allSatisfy { $0.placeholderName != nil || $0 == $1 }
    }

    private mutating func share(_ position: Set<Parameter>) {
        let shared = positions.filter { !$0.isDisjoint(with: position) }
        positions.removeAll { !$0.isDisjoint(with: position) }
        positions.append(shared.reduce(position) { $0.union($1) })
    }

    private mutating func nameParameters() {
        let ordered = positions.map { position in position.sorted { ($0.route, $0.segment) < ($1.route, $1.segment) } }
            .sorted { ($0[0].route, $0[0].segment) < ($1[0].route, $1[0].segment) }
        for position in ordered {
            let used = Set(position.flatMap { routes[$0.route].parameterNames.values })
            let name = Self.unused(contractName(of: position[0]), in: used)
            for parameter in position {
                routes[parameter.route].parameterNames[contractName(of: parameter)] = name
            }
        }
    }

    private func contractName(of parameter: Parameter) -> String {
        routes[parameter.route].segments[parameter.segment].placeholderName ?? ""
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

private extension ApiRoutePath.Piece {
    var literalText: String? {
        switch self {
            case let .literal(text): text
            case .placeholder: nil
        }
    }
}

import Foundation
import GeneratorModels

/// A relative path as a Spring path pattern. Spring matches the decoded segments of a request.
struct KotlinSpringBootRoutePattern {
    let text: String
    private let variableNames: [String: String]

    init(_ path: String) {
        let route = ApiRoutePath(path)
        var used = Set(route.placeholderNames)
        func unusedName(_ prefix: String) -> String {
            var index = 0
            while !used.insert("\(prefix)\(index)").inserted {
                index += 1
            }
            return "\(prefix)\(index)"
        }
        // Spring refuses to start with a variable that is not named like a Java identifier.
        let variableNames = Dictionary(uniqueKeysWithValues: route.placeholderNames.map { name in
            (name, name.wholeMatch(of: /[A-Za-z_][A-Za-z0-9_-]*/) == nil ? unusedName("parameter") : name)
        })
        text = "/" + route.segments.map { segment in
            segment.map { piece in
                switch piece {
                    case let .literal(encoded):
                        // A pattern has no escapes for these, and `${` and `#{` start a property or an expression.
                        // A variable whose expression only matches the text itself stands for them.
                        (encoded.removingPercentEncoding ?? encoded).replacing(#/[*?{}\/\\$#]+/#) { match in
                            "{\(unusedName("literal")):\(match.output.utf8.map { #"\x"# + String($0, radix: 16) }.joined())}"
                        }
                    case let .placeholder(name): "{\(variableNames[name, default: name])}"
                }
            }
            .joined()
        }
        .joined(separator: "/") + (route.endsWithSlash ? "/" : "")
        self.variableNames = variableNames
    }

    /// The name of the pattern's variable that holds a path parameter.
    func variableName(of parameter: ApiParameter) -> String {
        variableNames[parameter.rawName, default: parameter.rawName]
    }
}

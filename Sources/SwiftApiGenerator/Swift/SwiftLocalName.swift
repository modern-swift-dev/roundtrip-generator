import Foundation
import GeneratorBuilder

package extension String {
    /// A property name as a parameter of an initializer: `name`, or for `self`, which would hide the instance, `self self_`.
    var swiftInitParameterName: String {
        self == Self.selfProperty ? "self \(swiftInitArgumentName)" : self
    }

    /// The parameter declared by ``swiftInitParameterName``.
    var swiftInitArgumentName: String {
        self == Self.selfProperty ? "self_" : self
    }

    /// The property that is assigned the parameter of the same name, as the statement of an initializer.
    var swiftInitAssignment: String {
        "self.\(self) = \(swiftInitArgumentName)"
    }

    /// The name of a property named `self`, which no variable can have next to a use of `self`.
    static let selfProperty = "`self`"

    /// The first of `name`, `name1`, `name2`, … that is not in `usedNames`.
    func swiftUniqueName(besides usedNames: Set<String>) -> String {
        guard usedNames.contains(self) else {
            return self
        }
        let name = replacingOccurrences(of: "`", with: "")
        return (1...).lazy.map { "\(name)\($0)" }.first { !usedNames.contains($0) } ?? name
    }
}

/// The names of the coding keys of a dynamic object, besides those of its extra properties.
package struct SwiftDynamicObjectKeys {
    package let objectType: String
    package let objectData: String
    package let alternateObjectData: String

    package init(extraPropertyNames: [String]) {
        let usedNames = Set(extraPropertyNames)
        objectType = "contentType".swiftUniqueName(besides: usedNames)
        objectData = "extras".swiftUniqueName(besides: usedNames)
        alternateObjectData = "extra".swiftUniqueName(besides: usedNames)
    }
}

import Foundation
import GeneratorModels

/// Refuses models that hold a value of their own type, directly or through other models. Swift gives a struct or an enum a
/// fixed size, so only an array, a map or a class can lead back to it.
struct SwiftRecursionValidator {
    private let declarations: [UUID: ApiTypeSchema]
    private let types: [ApiTypeSchema]

    init(package: ApiPackage) {
        declarations = package.declarationsByID
        let services = package.modules.flatMap(\.definitions)
        let operations = services.flatMap(\.operations)
        let roots = package.references + package.modules.flatMap(\.references) + services.flatMap(\.referencedTypes) + operations.flatMap(\.allDataTypes)
        types = roots.flatMap(\.withInlineTypes)
    }

    func validate() throws {
        var finished: Set<UUID> = []
        for type in types {
            try validate(type, path: [], finished: &finished)
        }
    }

    /// - parameter path: The models that hold each other's value, up to `type`.
    private func validate(_ type: ApiTypeSchema, path: [HeldValue], finished: inout Set<UUID>) throws {
        guard let id = type.uuid, !finished.contains(id) else {
            return
        }
        if let start = path.firstIndex(where: { $0.ownerID == id }) {
            let cycle = path[start...].map(\.description).joined(separator: ", ")
            throw ApiValidationError.failed(
                "Model \(path[start].owner) contains itself (\(cycle)), which a Swift value type cannot do. Put one of these values in an array or a map, or make one of the models that is an object a class with isValueType: false",
            )
        }
        for value in heldValues(of: type, id: id) {
            try validate(value.type, path: path + [value], finished: &finished)
        }
        finished.insert(id)
    }

    private func heldValues(of type: ApiTypeSchema, id: UUID) -> [HeldValue] {
        let members: [(name: String, type: ApiTypeSchema)] = switch type {
            case let .object(_, properties, _, _, true, _):
                properties.filter(\.publishedAsField).map { ($0.propertyName, $0.dataType) }
            case let .dynamicObject(_, _, _, _, objectTypes, _, _, _, extraProperties):
                objectTypes.map { ($0.objectTypeName, $0.objectType) } + extraProperties.map { ($0.propertyName, $0.dataType) }
            default:
                []
        }
        return members.compactMap { member in
            heldType(of: member.type).map { HeldValue(ownerID: id, owner: type.typeName ?? "", member: member.name, type: $0) }
        }
    }

    /// The declared model whose value a value of `type` holds.
    private func heldType(of type: ApiTypeSchema) -> ApiTypeSchema? {
        switch type {
            case .object,
                 .dynamicObject:
                type
            case let .reference(_, _, _, id, _):
                declarations[id]
            case let .genericReference("PatchableValue", types):
                types.first.flatMap(heldType)
            default:
                nil
        }
    }
}

private struct HeldValue: CustomStringConvertible {
    let ownerID: UUID
    let owner: String
    let member: String
    let type: ApiTypeSchema

    var description: String {
        "\(owner).\(member) is a \(type.typeName ?? "")"
    }
}

import Foundation
import GeneratorModels
import Testing

struct ApiReferenceResolutionTests {
    private func package(references: [ApiTypeSchema]) -> ApiPackage {
        ApiPackage(name: "Test", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [], references: references)
    }

    /// Models that each have one property for every model they lead to.
    private func models(_ links: [String: [String]]) -> [ApiTypeSchema] {
        let ids = links.mapValues { _ in UUID() }
        return links.sorted { $0.key < $1.key }.map { name, targets in
            .object(typeName: name, properties: targets.map { .array($0, of: .reference(typeName: $0, uuid: ids[$0] ?? UUID())) }, uuid: ids[name] ?? UUID())
        }
    }

    private func declaration(of property: ApiModelProperty) -> ApiTypeSchema? {
        guard case let .array(.reference(_, _, _, _, declaration)) = property.dataType else {
            return nil
        }
        return declaration
    }

    @Test func `a reference by identifier or by name gets its declaration`() {
        let id = UUID()
        let color = ApiTypeSchema.stringEnum(typeName: "Color", values: [(name: "red", rawName: "red")], uuid: id)
        let package = package(references: [
            .object(typeName: "Pen", properties: [.array("byID", of: .reference(typeName: "Color", uuid: id)), .array("byName", of: .reference(typeName: "Color"))]),
            color
        ])
        guard case let .object(_, properties, _, _, _, _) = package.references[0] else {
            Issue.record("Expected an object")
            return
        }
        #expect(properties.map { $0.dataType } == [.array(color.asRef), .array(color.asRef)])
    }

    @Test(arguments: [
        ["A": ["A"]],
        ["A": ["B"], "B": ["A"]],
        ["A": ["B", "C"], "B": ["C"], "C": ["A", "D"], "D": []],
        ["A": ["B", "B2"], "B": ["C"], "B2": ["C"], "C": ["D"], "D": ["B", "E"], "E": ["E"]],
        ["Root": ["A"], "A": ["B"], "B": ["C", "A"], "C": ["D"], "D": ["A", "Leaf"], "Leaf": []]
    ])
    func `every declaration a recursive model leads to is reachable from it`(links: [String: [String]]) {
        for model in package(references: models(links)).references {
            guard case let .object(name, properties, _, _, _, _) = model else {
                Issue.record("Expected an object")
                return
            }
            #expect(properties.allSatisfy { declaration(of: $0) != nil })

            var expected: Set = [name]
            var pending = [name]
            while let next = pending.popLast() {
                pending += (links[next] ?? []).filter { expected.insert($0).inserted }
            }
            #expect(Set(model.reachableDeclarations.values.compactMap(\.typeName)) == expected)
        }
    }

    @Test(.timeLimit(.minutes(1))) func `many models that all lead to each other are resolved quickly`() {
        let names = (0 ..< 40).map { "Model\($0)" }
        let package = package(references: models(Dictionary(uniqueKeysWithValues: names.map { ($0, names) })))

        #expect(package.recursiveTypeIDs.count == names.count)
        #expect(package.references[0].reachableDeclarations.count == names.count)
    }
}

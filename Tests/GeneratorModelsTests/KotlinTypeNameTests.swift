import Foundation
import GeneratorModels
import KotlinAndroidApiGenerator
import KotlinApiGenerator
import KotlinSpringBootGenerator
import Testing

enum KotlinTarget: CaseIterable {
    case multiplatform
    case android
    case springBoot

    /// The generated Kotlin files by path below the base package `com.example.api`.
    func files(_ package: ApiPackage) throws -> [String: String] {
        let files = switch self {
            case .multiplatform:
                try KotlinApiPackageGenerator(package: package).generatedFiles().map { ($0.relativePath, $0.contents) }
            case .android:
                try KotlinAndroidApiPackageGenerator(package: package).generatedFiles().map { ($0.relativePath, $0.contents) }
            case .springBoot:
                try KotlinSpringBootApiPackageGenerator(package: package).generatedFiles().map { ($0.relativePath, $0.contents) }
        }
        return Dictionary(uniqueKeysWithValues: files.compactMap { path, contents in
            path.range(of: "com/example/api/").map { (String(path[$0.upperBound...]), contents) }
        })
    }
}

/// The edge-case contracts compile these shapes; the tests check that each name means the type the contract refers to.
struct KotlinTypeNameTests {
    private func package(references: [ApiTypeSchema] = [], moduleReferences: [ApiTypeSchema] = [], _ operations: [ApiOperation], serviceReferences: [ApiTypeSchema] = []) -> ApiPackage {
        ApiPackage(
            name: "Test",
            targetDirUrl: URL(fileURLWithPath: "/unused"),
            modules: [
                ApiModule(
                    name: "Orders",
                    definitions: [ApiService(name: "Lines", operations: operations, references: serviceReferences)],
                    references: moduleReferences,
                )
            ],
            references: references,
        )
    }

    @Test(arguments: KotlinTarget.allCases)
    func `a property has the type its contract refers to when a model of another scope has the same name`(target: KotlinTarget) throws {
        let shared = ApiTypeSchema.object(typeName: "Item", properties: [.string("name")])
        let item = ApiTypeSchema.object(typeName: "Item", properties: [
            .ref("parent", of: shared),
            .arrayOfRef("parts", of: shared)
        ])
        let files = try target.files(package(
            moduleReferences: [shared],
            [.get(name: "get", path: .relative("/item"), response: item.asRef)],
            serviceReferences: [item],
        ))
        let model = try #require(files["orders/lines/models/Item.kt"])
        #expect(model.contains("import com.example.api.orders.shared.Item as SharedItem\n"))
        #expect(model.contains("data class Item(\n    val parent: SharedItem,\n    val parts: List<SharedItem>,\n)"))
    }

    @Test(arguments: KotlinTarget.allCases)
    func `a file imports the models it names and not those of their properties`(target: KotlinTarget) throws {
        let part = ApiTypeSchema.object(typeName: "Part", properties: [.string("name")])
        let item = ApiTypeSchema.object(typeName: "Item", properties: [.ref("part", of: part)])
        let files = try target.files(package(
            [.post(name: "add", path: .relative("/item"), request: item.asRef, response: item.asRef, acceptableStatuses: [200])],
            serviceReferences: [part, item],
        ))
        let operations = files.filter { !$0.key.contains("models/") }.values.joined()
        #expect(operations.contains("import com.example.api.orders.lines.models.Item\n"))
        #expect(!operations.contains("import com.example.api.orders.lines.models.Part"))
    }

    @Test(arguments: KotlinTarget.allCases)
    func `a model named like a Kotlin type does not change what other files mean by it`(target: KotlinTarget) throws {
        let list = ApiTypeSchema.object(typeName: "List", properties: [.arrayOfString("titles")])
        let files = try target.files(package(references: [list], [.get(name: "get", path: .relative("/list"), response: .array(list.asRef))]))
        let model = try #require(files["List.kt"])
        #expect(model.contains("import kotlin.collections.List as CollectionsList\n"))
        #expect(model.contains("data class List(\n    val titles: CollectionsList<String>,\n)"))
        // The runtime is in the same package, whose names win over the ones Kotlin imports by default.
        #expect(try #require(files["ApiRuntime.kt"]).contains("import kotlin.collections.List\n"))
        #expect(files.values.contains { $0.contains("import com.example.api.List as ApiList\n") && $0.contains("List<ApiList>") })
    }

    @Test(arguments: KotlinTarget.allCases)
    func `an event named like its data holds the model`(target: KotlinTarget) throws {
        let progress = ApiTypeSchema.object(typeName: "Progress", properties: [.double("percent")])
        let files = try target.files(package(
            [.get(name: "watch", path: .relative("/progress"), events: .eventStream { ApiStreamEvent("progress", progress.asRef) })],
            serviceReferences: [progress],
        ))
        #expect(files.values.contains { contents in
            contents.contains("import com.example.api.orders.lines.models.Progress as ModelsProgress\n")
                && contents.contains("data class Progress(")
                && contents.contains("val data: ModelsProgress,")
        })
    }
}

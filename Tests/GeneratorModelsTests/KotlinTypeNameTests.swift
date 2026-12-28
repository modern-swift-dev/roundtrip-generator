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
    func `a reference to an inline type uses the one nested in the model that declares it`(target: KotlinTarget) throws {
        let status = ApiTypeSchema.stringEnum(typeName: "Status", values: [(name: "open", rawName: "open")])
        let order = ApiTypeSchema.object(typeName: "Order", properties: [ApiModelProperty.object("status", of: status)])
        let change = ApiTypeSchema.object(typeName: "Change", properties: [.ref("status", of: status)])
        // Its own inline type has the same name as the one it refers to.
        let event = ApiTypeSchema.object(typeName: "Event", properties: [
            .ref("before", of: status),
            ApiModelProperty.object("status", of: .stringEnum(typeName: "Status", values: [(name: "sent", rawName: "sent")]))
        ])
        let files = try target.files(package([], serviceReferences: [order, change, event]))
        #expect(try #require(files["orders/lines/models/Change.kt"]).contains("import com.example.api.orders.lines.models.Order.Status\n"))
        let eventModel = try #require(files["orders/lines/models/Event.kt"])
        #expect(eventModel.contains("import com.example.api.orders.lines.models.Order.Status as OrderStatus\n"))
        #expect(eventModel.contains("val before: OrderStatus,"))
        #expect(eventModel.contains("val status: Status,"))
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

    @Test(arguments: KotlinTarget.allCases)
    func `a variant named like a type holds its payload`(target: KotlinTarget) throws {
        let circle = ApiTypeSchema.object(typeName: "Circle", properties: [.double("radius")])
        let square = ApiTypeSchema.object(typeName: "Square", properties: [.double("side")])
        let shape = ApiTypeSchema.dynamicObject(typeName: "Shape", objectTypes: [
            ("Circle", "circle", circle.asRef),
            ("Box", "box", square.asRef),
            ("Square", "square", circle.asRef),
            ("string", "string", .string())
        ])
        let model = try #require(target.files(package([], serviceReferences: [circle, square, shape]))["orders/lines/models/Shape.kt"])
        #expect(model.contains("import com.example.api.orders.lines.models.Circle as ModelsCircle\n"))
        let payloads = ["Circle": "ModelsCircle", "Box": "ModelsSquare", "Square": "ModelsCircle", "String": "KotlinString"]
        for (variant, payload) in payloads {
            #expect(model.contains("""
                data class \(variant)(
                    @SerialName("extras")
                    val payload: \(payload),
                ) : Shape()
            """))
        }
    }

    @Test(arguments: KotlinTarget.allCases)
    func `an inline type that several properties use is declared once`(target: KotlinTarget) throws {
        let color = ApiTypeSchema.stringEnum(typeName: "Color", values: [(name: "red", rawName: "red")])
        let theme = ApiTypeSchema.object(typeName: "Theme", properties: [.object("text", of: color), .object("accents", of: .array(color))])
        let model = try #require(target.files(package([], serviceReferences: [theme]))["orders/lines/models/Theme.kt"])
        #expect(model.components(separatedBy: "enum class Color(").count == 2)
        #expect(model.contains("val text: Color,\n    val accents: List<Color>,"))
    }

    @Test(arguments: KotlinTarget.allCases)
    func `different inline types of one name are refused`(target: KotlinTarget) {
        let line = ApiTypeSchema.object(typeName: "Line", properties: [
            .object("start", of: .object(typeName: "Point", properties: [.int32("x")])),
            .object("end", of: .object(typeName: "Point", properties: [.double("y")]))
        ])
        expect(target, refuses: package([], serviceReferences: [line]), with: #"model Line has different inline types with the same name: ["Point"]"#)
    }

    @Test(arguments: KotlinTarget.allCases)
    func `services of different modules that generate the same type are refused`(target: KotlinTarget) {
        let list = ApiOperation.get(name: "list", path: .relative("/user"))
        let find = ApiOperation.get(name: "find", path: .relative("/group"))
        let package = ApiPackage(name: "Test", targetDirUrl: URL(fileURLWithPath: "/unused"), modules: [
            ApiModule(name: "User", definitions: [ApiService(name: "GroupItems", operations: [list])]),
            ApiModule(name: "UserGroup", definitions: [ApiService(name: "Items", operations: [find])])
        ])
        expect(target, refuses: package, with: "services User.GroupItems and UserGroup.Items both generate the type UserGroupItems")
    }

    @Test(arguments: KotlinTarget.allCases)
    func `a dynamic object is identified by its own id property where a garbage value can have one`(target: KotlinTarget) throws {
        let label = ApiTypeSchema.object(typeName: "Label", properties: [.int64("id")], protocols: ["Identifiable"])
        func declaration(of id: ApiModelProperty, supportGarbage: Bool) throws -> String {
            let tag = ApiTypeSchema.dynamicObject(typeName: "Tag", objectTypes: [("text", "text", label.asRef)], supportGarbage: supportGarbage, extraProperties: [id])
            let model = try #require(target.files(package([], serviceReferences: [label, tag]))["orders/lines/models/Tag.kt"])
            return try #require(model.split(separator: "\n").first { $0.hasPrefix("sealed class ") }).description
        }
        #expect(try declaration(of: .string("id"), supportGarbage: true) == "sealed class Tag : Identifiable<String> {")
        #expect(try declaration(of: .string("id").optional, supportGarbage: true) == "sealed class Tag : Identifiable<String?> {")
        #expect(try declaration(of: .int64("id"), supportGarbage: false) == "sealed class Tag : Identifiable<Long> {")
        #expect(try declaration(of: .int64("id"), supportGarbage: true) == "sealed class Tag {")
    }

    private func expect(_ target: KotlinTarget, refuses package: ApiPackage, with reason: String) {
        #expect {
            try target.files(package)
        } throws: { error in
            error.localizedDescription.contains(reason)
        }
    }
}

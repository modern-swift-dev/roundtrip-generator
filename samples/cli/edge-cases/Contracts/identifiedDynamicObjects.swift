import Foundation
import GeneratorModels

private let account = ApiTypeSchema.object("Account", protocols: ["Identifiable"]) { ApiModelProperty.string("id") }
private let team = ApiTypeSchema.object("Team", protocols: ["Identifiable"]) { ApiModelProperty.int64("id") }

private func envelope(_ typeName: String, id: ApiModelProperty, supportGarbage: Bool) -> ApiTypeSchema {
    .dynamicObject(
        typeName: typeName,
        objectTypePropertyName: "kind",
        objectDataPropertyName: "value",
        objectTypes: [
            (objectTypeName: "Account", objectTypeRawName: "account", objectType: account.asRef),
            (objectTypeName: "Team", objectTypeRawName: "team", objectType: team.asRef)
        ],
        supportGarbage: supportGarbage,
        extraProperties: [id],
    )
}

private let envelopes = [true, false].flatMap { supportGarbage in
    let prefix = supportGarbage ? "Open" : "Closed"
    return [
        envelope("\(prefix)Text", id: .string("id"), supportGarbage: supportGarbage),
        envelope("\(prefix)Number", id: .int64("id"), supportGarbage: supportGarbage),
        envelope("\(prefix)Optional", id: .string("id").optional, supportGarbage: supportGarbage)
    ]
}

extension EdgeCase {
    /// Dynamic objects of identifiable payloads with an `id` of their own.
    static let identifiedDynamicObjects = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Feed") {
                ApiService(name: "Entries", references: [account, team] + envelopes) {
                    for envelope in envelopes {
                        ApiOperation.post(
                            name: "send\(envelope.typeName ?? "")",
                            path: .relative("/entries/\(envelope.typeName ?? "")"),
                            request: envelope.asRef,
                            response: envelope.asRef,
                        )
                    }
                }
            }
        },
        // The TypeScript client does not compile dynamic objects of identifiable payloads without a garbage value.
        targets: .all(except: .typescript),
    )
}

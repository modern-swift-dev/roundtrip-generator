import Foundation
import GeneratorModels

private let email = ApiTypeSchema.object("EmailNotification") { ApiModelProperty.string("subject") }
private let push = ApiTypeSchema.object("PushNotification") { ApiModelProperty.int32("badge").optional }
private let envelope = ApiTypeSchema.dynamicObject(
    typeName: "NotificationEnvelope",
    objectTypePropertyName: "channel",
    objectDataPropertyName: "payload",
    alternateObjectDataPropertyName: "data",
    objectTypes: [
        (objectTypeName: "Email", objectTypeRawName: "e-mail", objectType: email.asRef),
        (objectTypeName: "Push", objectTypeRawName: "push", objectType: push.asRef)
    ],
    extraProperties: [.string("sender").optional, .string("value")],
)
private let embedded = ApiTypeSchema.dynamicObject(
    typeName: "EmbeddedNotification",
    objectTypePropertyName: "channel",
    objectDataPropertyName: "__self__",
    objectTypes: [
        (objectTypeName: "Email", objectTypeRawName: "e-mail", objectType: email.asRef),
        (objectTypeName: "Push", objectTypeRawName: "push", objectType: push.asRef)
    ],
)
private let inbox = ApiTypeSchema.object("Inbox") {
    ApiModelProperty.ref("latest", of: envelope).optional
    ApiModelProperty.arrayOfRef("all", of: envelope)
    ApiModelProperty.ref("embedded", of: embedded)
}

extension EdgeCase {
    /// Dynamic objects as a body, a property and an array element, with a payload and embedded.
    static let dynamicObjects = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Messaging") {
            ApiService(name: "Notifications", references: [email, push, envelope, embedded, inbox]) {
                ApiOperation.post(name: "send", path: .relative("/notifications"), request: envelope.asRef, response: envelope.asRef, acceptableStatuses: [200])
                ApiOperation.get(name: "inbox", path: .relative("/inbox"), response: inbox.asRef)
            }
        }
    })
}

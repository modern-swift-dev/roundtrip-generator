import Foundation
import GeneratorModels

private func color(_ name: String) -> ApiTypeSchema {
    .stringEnum(typeName: name, values: [(name: "red", rawName: "red"), (name: "blue", rawName: "blue")])
}

private func swatch(_ name: String) -> ApiTypeSchema {
    .object(name) {
        ApiModelProperty.string("label")
        ApiModelProperty.object("color", of: color("\(name)Color"))
    }
}

private let shade = color("Shade")
private let tone = ApiTypeSchema.object("Tone") { ApiModelProperty.int32("depth") }
private let palette = ApiTypeSchema.object("Palette") {
    ApiModelProperty.object("shade", of: shade)
    ApiModelProperty.object("tones", of: .array(tone))
}

extension EdgeCase {
    /// Enums and objects declared inline in requests, responses, events and channel messages, and references to the inline types
    /// of a registered model.
    static let operationInlineTypes = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Studio") {
                ApiService(name: "Palettes", references: [palette]) {
                    ApiOperation.put(name: "replace", path: .relative("/palette"), request: palette.asRef, response: palette.asRef)
                    ApiOperation.put(name: "swap", path: .relative("/swatch"), request: swatch("SwapRequest"), response: swatch("SwapResponse"))
                    ApiOperation.put(name: "mix", path: .relative("/mix"), request: .array(swatch("MixRequest")), response: .array(swatch("MixResponse")))
                    ApiOperation.get(name: "list", path: .relative("/swatches"), response: .genericReference(typeName: "PagedResults", genericTypes: [swatch("Listed")]))
                    ApiOperation.get(name: "shade", path: .relative("/shade"), response: shade.asRef)
                    ApiOperation.put(name: "tones", path: .relative("/tones"), request: .array(tone.asRef), response: .keyedByString(tone.asRef))
                    ApiOperation.get(name: "watch", path: .relative("/events"), events: .eventStream {
                        ApiStreamEvent("painted", swatch("PaintedSwatch"))
                        ApiStreamEvent("shaded", shade.asRef)
                    })
                    ApiOperation.webSocket(
                        name: "paint",
                        path: .relative("/paint"),
                        clientMessages: [ApiChannelMessage("draw", swatch("Stroke"))],
                        serverMessages: [ApiChannelMessage("tone_changed", tone.asRef, propertyName: "toneChanged"), ApiChannelMessage("drawn", .array(swatch("Stroked")))],
                    )
                }
            }
        },
        kotlinFeatures: [.koinModule, .mocks],
    )
}

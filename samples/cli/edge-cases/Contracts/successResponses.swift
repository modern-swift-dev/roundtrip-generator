import Foundation
import GeneratorModels

private let report = ApiTypeSchema.object("Report") { ApiModelProperty.string("text") }
private let progress = ApiTypeSchema.object("Progress") { ApiModelProperty.int32("percent_done", propertyName: "percentDone") }
private let failure = ApiTypeSchema.object("Failure") { ApiModelProperty.string("reason") }

extension EdgeCase {
    /// Successful statuses with a model, raw bytes and no body of their own, next to public errors and a client-only status.
    static let successResponses = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Work") {
            ApiService(name: "Reports", references: [report, progress, failure]) {
                ApiOperation.get(
                    name: "read",
                    path: .relative("/reports/{id}"),
                    security: .unsecured,
                    parameters: [.path("id", .string())],
                    response: report.asRef,
                    acceptableStatuses: [200, 202, 203, 303],
                    publicErrors: [.init(status: 404, response: .none), .init(status: 409, response: .json(failure.asRef))],
                )
                .withSuccessResponse(status: 202, response: .json(progress.asRef), requiredHeaders: ["Retry-After"])
                .withSuccessResponse(status: 203, response: .binary(mimeType: "image/png"))
                .withSuccessResponse(status: 303, response: .none, requiredHeaders: ["Location", "Retry-After"])
                .withClientOnlyAcceptableStatuses([206])
            }
        }
    })
}

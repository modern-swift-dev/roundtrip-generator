import Foundation
import GeneratorModels

private let conflict = ApiTypeSchema.object("PurgeConflict") { ApiModelProperty.string("reason") }
private let report = ApiTypeSchema.object("Report") { ApiModelProperty.string("text") }

private func report(_ name: String, path: ApiOperationPath) -> ApiOperation {
    .get(name: name, path: path, security: .unsecured, response: report.asRef)
}

extension EdgeCase {
    /// Sub-operations of a nested REST resource with public errors, upload options, and absolute, runtime and backend-only paths.
    static let subOperations = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiRestResourceGroup(name: "Work", references: [conflict, report], resources: [
            ApiRestResource(dataType: .object("Project") { ApiModelProperty.string("name") }, subResources: [
                ApiRestResource(dataType: .object("Task") { ApiModelProperty.string("title") }, subOperations: [
                    ApiOperation.post(
                        name: "purge",
                        path: .relative("/purge"),
                        security: .secured,
                        request: nil,
                        response: report.asRef,
                        acceptableStatuses: [200, 202],
                        publicErrors: [.init(status: 409, response: .json(conflict.asRef))],
                    )
                    .withSuccessResponse(status: 202, response: .none, requiredHeaders: ["Location"]),
                    ApiOperation.postMultipart(name: "attach", path: .relative("/files"), security: .unsecured, multiParts: ["file", "note"])
                        .withRepeatedMultipartParts(["file"])
                        .withMaxMultipartParts(["file": 3])
                        .withOptionalMultipartParts(["note"])
                        .withTextMultipartParts(["note"]),
                    report("externalReport", path: .absolute("https://reports.example.com/latest")),
                    report("linkedReport", path: .runtime),
                    report("internalReport", path: .relative("/internal")).backendOnly()
                ])
            ])
        ]).module()
    })
}

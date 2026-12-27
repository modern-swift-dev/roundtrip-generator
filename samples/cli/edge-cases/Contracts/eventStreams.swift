import Foundation
import GeneratorModels

private let request = ApiTypeSchema.object("ReportRequest") { ApiModelProperty.string("title") }
private let progress = ApiTypeSchema.object("ReportProgress") { ApiModelProperty.double("percent") }

extension EdgeCase {
    /// Event streams with and without a request body, data and resumption.
    static let eventStreams = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Reports") {
                ApiService(name: "Streams", references: [request, progress]) {
                    ApiOperation.get(
                        name: "watch",
                        path: .relative("/reports/{report_id}/events"),
                        parameters: [.path("report_id", .string(), propertyName: "reportId"), .query("verbose", .bool()).optional],
                        events: .eventStream(resumable: true) {
                            ApiStreamEvent("progress", progress.asRef)
                            ApiStreamEvent("heartbeat")
                        },
                    )
                    // TanStack Query helpers do not compile for a contract without ordinary operations yet.
                    ApiOperation.get(name: "latest", path: .relative("/reports/latest"), response: progress.asRef)
                    ApiOperation.post(
                        name: "generate",
                        path: .relative("/reports"),
                        security: .secured,
                        request: request.asRef,
                        events: .eventStream {
                            ApiStreamEvent("progress_changed", progress.asRef, propertyName: "progressChanged")
                            ApiStreamEvent("rows", .array(progress.asRef))
                        },
                    )
                }
            }
        },
        kotlinFeatures: [.mocks],
    )
}

import Foundation
import GeneratorModels

private let types: [(name: String, type: ApiParameter.DataType)] = [("date_time", .dateTime), ("date", .date), ("time", .time)]

extension EdgeCase {
    /// Date parameters in the path, the query and a header, required and optional.
    static let dateParameters = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Values") {
                ApiService(name: "Dates") {
                    for (name, type) in types {
                        ApiOperation.get(name: "\(name)_path", path: .relative("/\(name)/{value}"), parameters: [.path("value", type)])
                        ApiOperation.get(name: "\(name)_others", path: .relative("/\(name)"), parameters: [
                            .query("in_query", type, propertyName: "inQuery"),
                            .query("maybe_in_query", type, propertyName: "maybeInQuery").optional,
                            .header("X-Value", type, propertyName: "inHeader")
                        ])
                    }
                }
            }
        },
        // The Swift client does not compile date parameters yet.
        targets: [.vapor, .typescript, .express, .openapi],
    )
}

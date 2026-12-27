import Foundation
import GeneratorModels

private let types: [(name: String, type: ApiParameter.DataType)] = [("date_time", .dateTime), ("date", .date), ("time", .time)]

extension EdgeCase {
    /// Date parameters in every location, required and optional.
    static let dateParameters = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused) {
        ApiModule(name: "Values") {
            ApiService(name: "Dates") {
                for (name, type) in types {
                    ApiOperation.get(name: "\(name)_path", path: .relative("/\(name)/{value}"), parameters: [.path("value", type)])
                    ApiOperation.get(name: "\(name)_others", path: .relative("/\(name)"), parameters: [
                        .query("in_query", type, propertyName: "inQuery"),
                        .query("maybe_in_query", type, propertyName: "maybeInQuery").optional,
                        .header("X-Value", type, propertyName: "inHeader"),
                        .header("X-Maybe", type, propertyName: "maybeInHeader").optional,
                        .cookie("in_cookie", type, propertyName: "inCookie"),
                        .cookie("maybe_in_cookie", type, propertyName: "maybeInCookie").optional
                    ])
                }
            }
        }
    })
}

import Foundation
import GeneratorModels

private let accented = ApiTypeSchema.object("Café") { ApiModelProperty.string("name") }
private let plain = ApiTypeSchema.object("Cafe") { ApiModelProperty.int32("tables") }

extension EdgeCase {
    /// Models whose names only differ in an accent, which the names of OpenAPI components cannot have.
    static let clashingNonAsciiTypeNames = EdgeCase(
        ApiPackage(name: "Example", targetDirUrl: .unused) {
            ApiModule(name: "Places") {
                ApiService(name: "Names", references: [accented, plain]) {
                    ApiOperation.get(name: "accented", path: .relative("/accented"), response: accented.asRef)
                    ApiOperation.get(name: "plain", path: .relative("/plain"), response: plain.asRef)
                }
            }
        },
        refusals: [.openapi: "Café and Cafe would both be the OpenAPI component Cafe"],
    )
}

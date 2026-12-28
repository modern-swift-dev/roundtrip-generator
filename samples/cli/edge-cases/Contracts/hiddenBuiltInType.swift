import Foundation
import GeneratorModels

private let request = ApiTypeSchema.object("URLRequest") { ApiModelProperty.url("url") }

extension EdgeCase {
    /// A package model with the name of a type that Swift code cannot write with its module on every platform.
    static let hiddenBuiltInType = EdgeCase(ApiPackage(name: "Example", targetDirUrl: .unused, modules: [
        ApiModule(name: "Shop", definitions: [
            ApiService(name: "Items", operations: [.get(name: "get", path: .relative("/item"), response: request.asRef)])
        ])
    ], references: [request]), refusals: [.swift: "uses the type URLRequest of FoundationNetworking, which a type of the contract hides"])
}

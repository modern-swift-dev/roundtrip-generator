// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct IdObject: Codable, Sendable, Equatable, Hashable {
    public var id: Int64
    public init(id: Int64) {
        self.id = id
    }
    public static func == (lhs: IdObject, rhs: IdObject) -> Bool {
        lhs.id == rhs.id
    }
    public func hash(into hasher: inout Hasher) {
        hasher.combine(self.id)
    }
}

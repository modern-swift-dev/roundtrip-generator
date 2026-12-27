// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public enum StructureType: String, Codable, Sendable, CaseIterable, Identifiable {
    case plant
    case productionLine = "production_line"
    case workstation
    case equipment
    case garbage = "__garbage__"
    public var id: String {
        rawValue
    }
    public init(from decoder: Decoder) throws {
        do {
            let container = try decoder.singleValueContainer()
            let value = try container.decode(String.self)
            self = Self(rawValue: value) ?? .garbage
        } catch {
            self = .garbage
        }
    }
}

// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public enum TenantStatus: String, Codable, Sendable, CaseIterable, Identifiable {
    case trial
    case active
    case suspended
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

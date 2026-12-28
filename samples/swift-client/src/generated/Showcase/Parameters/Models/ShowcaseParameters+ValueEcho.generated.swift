// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension ShowcaseParametersApi {
    struct ValueEcho: Codable, Sendable {
        public var pathNumbers: [Int64]
        public var count: Int32
        public var signed: Int32?
        public var unsigned: UInt32?
        public var wide: UInt64?
        public var whole: Int?
        public var flag: Bool?
        public var visibility: ShowcaseApi.SampleVisibility?
        public var text: String?
        public var filterName: String?
        public var numbers: [Int64]?
        public var unsignedNumbers: [UInt32]?
        public var texts: [String]?
        public var defaulted: [String]?
        public var headerNumber: Int32?
        public var headerText: String?
        public var headerNumbers: [Int64]?
        public var headerTexts: [String]?
        public var cookieNumber: Int32?
        public var cookieNumbers: [Int64]?
        public init(pathNumbers: [Int64], count: Int32, signed: Int32? = nil, unsigned: UInt32? = nil, wide: UInt64? = nil, whole: Int? = nil, flag: Bool? = false, visibility: ShowcaseApi.SampleVisibility? = nil, text: String? = nil, filterName: String? = nil, numbers: [Int64]? = nil, unsignedNumbers: [UInt32]? = nil, texts: [String]? = nil, defaulted: [String]? = nil, headerNumber: Int32? = nil, headerText: String? = nil, headerNumbers: [Int64]? = nil, headerTexts: [String]? = nil, cookieNumber: Int32? = nil, cookieNumbers: [Int64]? = nil) {
            self.pathNumbers = pathNumbers
            self.count = count
            self.signed = signed
            self.unsigned = unsigned
            self.wide = wide
            self.whole = whole
            self.flag = flag
            self.visibility = visibility
            self.text = text
            self.filterName = filterName
            self.numbers = numbers
            self.unsignedNumbers = unsignedNumbers
            self.texts = texts
            self.defaulted = defaulted
            self.headerNumber = headerNumber
            self.headerText = headerText
            self.headerNumbers = headerNumbers
            self.headerTexts = headerTexts
            self.cookieNumber = cookieNumber
            self.cookieNumbers = cookieNumbers
        }
        public enum CodingKeys: String, CodingKey {
            case pathNumbers = "path_numbers"
            case count
            case signed
            case unsigned
            case wide
            case whole
            case flag
            case visibility
            case text
            case filterName = "filter_name"
            case numbers
            case unsignedNumbers = "unsigned_numbers"
            case texts
            case defaulted
            case headerNumber = "header_number"
            case headerText = "header_text"
            case headerNumbers = "header_numbers"
            case headerTexts = "header_texts"
            case cookieNumber = "cookie_number"
            case cookieNumbers = "cookie_numbers"
        }
    }
}
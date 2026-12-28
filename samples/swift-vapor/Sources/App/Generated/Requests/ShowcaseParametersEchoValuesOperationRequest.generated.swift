// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct ShowcaseParametersEchoValuesOperationRequest: Sendable {
    public var pathNumbers: [Int64]
    public var count: Int32
    public var signed: Int32?
    public var unsigned: UInt32?
    public var wide: UInt64?
    public var whole: Int?
    public var flag: Bool?
    public var visibility: ShowcaseSampleVisibility?
    public var text: String?
    public var filterName: String?
    public var numbers: [Int64]?
    public var unsignedNumbers: [UInt32]?
    public var texts: [String]?
    public var defaulted: [String]
    public var headerNumber: Int32?
    public var headerText: String?
    public var headerNumbers: [Int64]?
    public var headerTexts: [String]?
    public var cookieNumber: Int32?
    public var cookieNumbers: [Int64]?
    public init(pathNumbers: [Int64], count: Int32, signed: Int32?, unsigned: UInt32?, wide: UInt64?, whole: Int?, flag: Bool?, visibility: ShowcaseSampleVisibility?, text: String?, filterName: String?, numbers: [Int64]?, unsignedNumbers: [UInt32]?, texts: [String]?, defaulted: [String], headerNumber: Int32?, headerText: String?, headerNumbers: [Int64]?, headerTexts: [String]?, cookieNumber: Int32?, cookieNumbers: [Int64]?) {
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
}

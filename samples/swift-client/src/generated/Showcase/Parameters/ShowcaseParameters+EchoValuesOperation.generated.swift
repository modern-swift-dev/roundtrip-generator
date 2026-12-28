// ☠️☠️☠️ This is generated code, modify at your own risk
import Foundation
#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif
import RoundTrip
import RoundTripREST
public extension ShowcaseParametersApi {
    struct EchoValuesOperation: Sendable {
        public struct Request: URLRequestConvertible, Equatable, Sendable {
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
            public var requestPath: String {
                let pathSegmentAllowedCharacters = CharacterSet.urlPathAllowed.subtracting(CharacterSet(charactersIn: "/:"))
                var path = "/showcase/parameters/values/{path_numbers}"
                path = path.replacingOccurrences(
                    of: "{path_numbers}",
                    with: self.pathNumbers.map({
                        String($0)
                    }).joined(separator: ",").addingPercentEncoding(withAllowedCharacters: pathSegmentAllowedCharacters) ?? self.pathNumbers.map({
                        String($0)
                    }).joined(separator: ",")
                )
                return path
            }
            public var httpHeaders: [String: String] {
                var values: [String: String] = [:]
                if let __api0HeaderNumberValue = self.headerNumber {
                    values["X-Number"] = String(describing: __api0HeaderNumberValue)
                }
                if let __api1HeaderTextValue = self.headerText {
                    values["X-Text"] = __api1HeaderTextValue
                }
                if let __api2HeaderNumbersValue = self.headerNumbers {
                    values["X-Numbers"] = __api2HeaderNumbersValue.map {
                    String(describing: $0)
                } .joined(separator: ",")
                }
                if let __api3HeaderTextsValue = self.headerTexts {
                    values["X-Texts"] = __api3HeaderTextsValue.joined(separator: ",")
                }
                let cookieAllowedCharacters = CharacterSet.urlQueryAllowed.subtracting(CharacterSet(charactersIn: ";,= "))
                let cookieValues = httpCookies
                let cookies = cookieValues.keys.sorted().compactMap { name -> String? in
                    guard let encodedName = name.addingPercentEncoding(withAllowedCharacters: cookieAllowedCharacters),
                          let encodedValue = cookieValues[name]?.formEncodableValue().addingPercentEncoding(withAllowedCharacters: cookieAllowedCharacters) else {
                        return nil
                    }
                    return "\(encodedName)=\(encodedValue)"
                } .joined(separator: "; ")
                if !cookies.isEmpty {
                    values["Cookie"] = cookies
                }
                return values
            }
            public var httpCookies: [String: any FormEncodable] {
                var values: [String: any FormEncodable] = [:]
                if let __api0CookieNumberValue = self.cookieNumber {
                    values["cookie_number"] = String(describing: __api0CookieNumberValue)
                }
                if let __api1CookieNumbersValue = self.cookieNumbers {
                    values["cookie_numbers"] = __api1CookieNumbersValue.map {
                    String(describing: $0)
                } .joined(separator: ",")
                }
                return values
            }
            public var queryParameters: [String: any FormEncodable] {
                var values: [String: any FormEncodable] = [:]
                let __api0CountValue = self.count
                values["count"] = String(describing: __api0CountValue)
                if let __api1SignedValue = self.signed {
                    values["signed"] = String(describing: __api1SignedValue)
                }
                if let __api2UnsignedValue = self.unsigned {
                    values["unsigned"] = String(describing: __api2UnsignedValue)
                }
                if let __api3WideValue = self.wide {
                    values["wide"] = String(describing: __api3WideValue)
                }
                if let __api4WholeValue = self.whole {
                    values["whole"] = String(describing: __api4WholeValue)
                }
                if let __api5FlagValue = self.flag {
                    values["flag"] = String(describing: __api5FlagValue)
                }
                if let __api6VisibilityValue = self.visibility {
                    values["visibility"] = __api6VisibilityValue.rawValue
                }
                if let __api7TextValue = self.text {
                    values["text"] = __api7TextValue
                }
                if let __api8FilterNameValue = self.filterName {
                    values["filter[name]"] = __api8FilterNameValue
                }
                if let __api9NumbersValue = self.numbers {
                    values["numbers"] = __api9NumbersValue.map {
                    String(describing: $0)
                } .joined(separator: ",")
                }
                if let __api10UnsignedNumbersValue = self.unsignedNumbers {
                    values["unsigned_numbers"] = __api10UnsignedNumbersValue.map {
                    String(describing: $0)
                } .joined(separator: ",")
                }
                if let __api11TextsValue = self.texts {
                    values["texts"] = __api11TextsValue.joined(separator: ",")
                }
                if let __api12DefaultedValue = self.defaulted {
                    values["defaulted"] = __api12DefaultedValue.joined(separator: ",")
                }
                return values
            }
            public init(pathNumbers: [Int64], count: Int32, signed: Int32? = nil, unsigned: UInt32? = nil, wide: UInt64? = nil, whole: Int? = nil, flag: Bool? = nil, visibility: ShowcaseApi.SampleVisibility? = nil, text: String? = nil, filterName: String? = nil, numbers: [Int64]? = nil, unsignedNumbers: [UInt32]? = nil, texts: [String]? = nil, defaulted: [String]? = ["a", "b"], headerNumber: Int32? = nil, headerText: String? = nil, headerNumbers: [Int64]? = nil, headerTexts: [String]? = nil, cookieNumber: Int32? = nil, cookieNumbers: [Int64]? = nil) {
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
            public func buildRequest(baseUrl: URL?, encoder _: JSONEncoder) throws -> URLRequest {
                // An empty value, "." or ".." would make the request reach another endpoint, even percent-encoded.
                guard Set(["", ".", ".."]).isDisjoint(with: [self.pathNumbers.map({ String($0)
                            }).joined(separator: ",")]) else {
                    throw ApiError.invalidURL
                }
                guard let baseUrl else {
                    throw ApiError.invalidURL
                }
                guard var components = URLComponents(url: baseUrl, resolvingAgainstBaseURL: true) else {
                    throw ApiError.invalidURL
                }
                if components.percentEncodedPath.hasSuffix("/") {
                    components.percentEncodedPath.removeLast()
                }
                components.percentEncodedPath += requestPath
                guard let url = components.url else {
                    throw ApiError.invalidURL
                }
                var request = try URLRequest(url: url, queryParams: queryParameters)
                    request.httpMethod = "GET"
                    let httpHeaders = self.httpHeaders
                    let hasExplicitAccept = httpHeaders.keys.contains {
                        $0.lowercased() == "accept"
                    }
                    if !hasExplicitAccept {
                        request.accept(mimeType: "application/json")
                    }
                try request.addHeaders(httpHeaders)


                    return request
            }
        }
        public typealias Response = ValueEcho
    }
}
// Generated code. Do not edit. Generator: SwiftVaporGenerator.
import Foundation
import Vapor

public struct ShowcaseParametersController: Sendable {
    private let service: any ShowcaseParametersService
    private let security: any GeneratedSecurityMiddleware
    public init(service: any ShowcaseParametersService, security: any GeneratedSecurityMiddleware) {
        self.service = service
        self.security = security
    }
    public func register(routes: RoutesBuilder) throws {
            routes.on(.GET, .constant("showcase"), .constant("parameters"), .constant("dates"), .parameter("path_day"), .parameter("path_instant"), use: echoDates)
            routes.on(.GET, .constant("showcase"), .constant("parameters"), .constant("values"), .parameter("path_numbers"), use: echoValues)
            routes.on(.POST, .constant("showcase"), .constant("parameters"), .constant("times"), .parameter("path_time"), body: .stream, use: echoTimes)
            routes.on(.GET, .constant("showcase"), .constant("parameters"), .constant("names"), .parameter("service"), use: echoNames)
            routes.on(.POST, .constant("showcase"), .constant("parameters"), .constant("names"), body: .stream, use: echoParts)

    }
    private func echoDates(req: Request) async throws -> Response {
            let requestHeaders = try GeneratedRequestHeaders(request: req)
            try GeneratedRequestEncoding.validate(req.url.path)
            let requestQuery = try GeneratedRequestQuery(request: req)
            let pathDay = try GeneratedRequestValueParser.requiredDateOnly(req.parameters.get("path_day"), name: "path_day")
            let pathInstant = try GeneratedRequestValueParser.requiredDate(req.parameters.get("path_instant"), name: "path_instant")
            let queryDay = try GeneratedRequestValueParser.requiredDateOnly(requestQuery.value("query_day"), name: "query_day")
            let queryInstant = try GeneratedRequestValueParser.optionalDate(requestQuery.value("query_instant"), name: "query_instant")
            let headerDay = try GeneratedRequestValueParser.optionalDateOnly(requestHeaders["X-Day"], name: "X-Day")
            let headerInstant = try GeneratedRequestValueParser.requiredDate(requestHeaders["X-Instant"], name: "X-Instant")
            let cookieDay = try GeneratedRequestValueParser.requiredDateOnly(requestHeaders.cookies["cookie_day"], name: "cookie_day")
            let cookieInstant = try GeneratedRequestValueParser.optionalDate(requestHeaders.cookies["cookie_instant"], name: "cookie_instant")
            let serviceRequest = ShowcaseParametersEchoDatesOperationRequest(
                pathDay: pathDay,
                pathInstant: pathInstant,
                queryDay: queryDay,
                queryInstant: queryInstant,
                headerDay: headerDay,
                headerInstant: headerInstant,
                cookieDay: cookieDay,
                cookieInstant: cookieInstant
            )
            let serviceResponse = try await self.service.echoDates(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func echoValues(req: Request) async throws -> Response {
            let requestHeaders = try GeneratedRequestHeaders(request: req)
            try GeneratedRequestEncoding.validate(req.url.path)
            let requestQuery = try GeneratedRequestQuery(request: req)
            let pathNumbers = try GeneratedRequestValueParser.requiredArray(req.parameters.get("path_numbers"), name: "path_numbers", as: Int64.self)
            let count = try GeneratedRequestValueParser.required(requestQuery.value("count"), name: "count", as: Int32.self)
            let signed = try GeneratedRequestValueParser.optional(requestQuery.value("signed"), name: "signed", as: Int32.self)
            let unsigned = try GeneratedRequestValueParser.optional(requestQuery.value("unsigned"), name: "unsigned", as: UInt32.self)
            let wide = try GeneratedRequestValueParser.optional(requestQuery.value("wide"), name: "wide", as: UInt64.self)
            let whole = try GeneratedRequestValueParser.optional(requestQuery.value("whole"), name: "whole", as: Int.self)
            let flag = try GeneratedRequestValueParser.optional(requestQuery.value("flag"), name: "flag", as: Bool.self)
            let visibility = try GeneratedRequestValueParser.optionalStringRawEnum(requestQuery.value("visibility"), name: "visibility", as: ShowcaseSampleVisibility.self)
            let text = try GeneratedRequestValueParser.optionalString(requestQuery.value("text"))
            let filterName = try GeneratedRequestValueParser.optionalString(requestQuery.value("filter[name]"))
            let numbers = try GeneratedRequestValueParser.optionalArray(requestQuery.value("numbers"), name: "numbers", as: Int64.self)
            let unsignedNumbers = try GeneratedRequestValueParser.optionalArray(requestQuery.value("unsigned_numbers"), name: "unsigned_numbers", as: UInt32.self)
            let texts = try GeneratedRequestValueParser.optionalStringArray(requestQuery.value("texts"))
            let defaulted = (try GeneratedRequestValueParser.optionalStringArray(requestQuery.value("defaulted"))) ?? ["a", "b"]
            let headerNumber = try GeneratedRequestValueParser.optional(requestHeaders["X-Number"], name: "X-Number", as: Int32.self)
            let headerText = GeneratedRequestValueParser.optionalString(requestHeaders["X-Text"])
            let headerNumbers = try GeneratedRequestValueParser.optionalArray(requestHeaders["X-Numbers"], name: "X-Numbers", as: Int64.self)
            let headerTexts = GeneratedRequestValueParser.optionalStringArray(requestHeaders["X-Texts"])
            let cookieNumber = try GeneratedRequestValueParser.optional(requestHeaders.cookies["cookie_number"], name: "cookie_number", as: Int32.self)
            let cookieNumbers = try GeneratedRequestValueParser.optionalArray(requestHeaders.cookies["cookie_numbers"], name: "cookie_numbers", as: Int64.self)
            let serviceRequest = ShowcaseParametersEchoValuesOperationRequest(
                pathNumbers: pathNumbers,
                count: count,
                signed: signed,
                unsigned: unsigned,
                wide: wide,
                whole: whole,
                flag: flag,
                visibility: visibility,
                text: text,
                filterName: filterName,
                numbers: numbers,
                unsignedNumbers: unsignedNumbers,
                texts: texts,
                defaulted: defaulted,
                headerNumber: headerNumber,
                headerText: headerText,
                headerNumbers: headerNumbers,
                headerTexts: headerTexts,
                cookieNumber: cookieNumber,
                cookieNumbers: cookieNumbers
            )
            let serviceResponse = try await self.service.echoValues(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func echoTimes(req: Request) async throws -> Response {
            try await GeneratedBodyReader.collect(req, limit: req.application.generatedBodyLimits.json)
            let requestHeaders = try GeneratedRequestHeaders(request: req)
            try GeneratedRequestEncoding.validate(req.url.path)
            let requestQuery = try GeneratedRequestQuery(request: req)
            let pathTime = try GeneratedRequestValueParser.requiredTime(req.parameters.get("path_time"), name: "path_time")
            let queryTime = try GeneratedRequestValueParser.requiredTime(requestQuery.value("query_time"), name: "query_time")
            let headerTime = try GeneratedRequestValueParser.requiredTime(requestHeaders["X-Time"], name: "X-Time")
            let cookieTime = try GeneratedRequestValueParser.optionalTime(requestHeaders.cookies["cookie_time"], name: "cookie_time")
            let body = try GeneratedBodyReader.json(ShowcaseParametersTimeEcho.self, from: req)
            let serviceRequest = ShowcaseParametersEchoTimesOperationRequest(
                pathTime: pathTime,
                queryTime: queryTime,
                headerTime: headerTime,
                cookieTime: cookieTime,
                body: body
            )
            let serviceResponse = try await self.service.echoTimes(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
    private func echoNames(req: Request) async throws -> Response {
            let requestHeaders = try GeneratedRequestHeaders(request: req)
            let securityRequest = GeneratedSecurityRequest(request: req, headers: requestHeaders, operationID: "Showcase.Parameters.EchoNames")
            try await self.security.requireAuthorization(securityRequest)
            try GeneratedRequestEncoding.validate(req.url.path)
            let requestQuery = try GeneratedRequestQuery(request: req)
            let service = try GeneratedRequestValueParser.requiredString(req.parameters.get("service"), name: "service")
            let values = try GeneratedRequestValueParser.requiredStringArray(requestQuery.value("values"), name: "values")
            let security = try GeneratedRequestValueParser.requiredString(requestQuery.value("security"), name: "security")
            let request = try GeneratedRequestValueParser.optionalString(requestQuery.value("request"))
            let eventStreams = try GeneratedRequestValueParser.requiredString(requestHeaders["X-Event-Streams"], name: "X-Event-Streams")
            let client = GeneratedRequestValueParser.optionalString(requestHeaders["X-Client"])
            let cookies = try GeneratedRequestValueParser.requiredString(requestHeaders.cookies["cookies"], name: "cookies")
            let headers = GeneratedRequestValueParser.optionalString(requestHeaders.cookies["headers"])
            let apiKey = try GeneratedRequestValueParser.requiredString(requestHeaders["Authorization"], name: "Authorization")
            let serviceRequest = ShowcaseParametersEchoNamesOperationRequest(
                service: service,
                values: values,
                security: security,
                request: request,
                eventStreams: eventStreams,
                client: client,
                cookies: cookies,
                headers: headers,
                apiKey: apiKey
            )
            let serviceResponse = try await self.service.echoNames(serviceRequest)
            return try GeneratedResponseEncoder.eventStream(serviceResponse, request: req, validStatusCodes: [200])
    }
    private func echoParts(req: Request) async throws -> Response {
            try await GeneratedBodyReader.collect(req, limit: req.application.generatedBodyLimits.upload)
            let requestHeaders = try GeneratedRequestHeaders(request: req)
            let securityRequest = GeneratedSecurityRequest(request: req, headers: requestHeaders, operationID: "Showcase.Parameters.EchoParts")
            try await self.security.requireAuthorization(securityRequest)
            let apiKey = try GeneratedRequestValueParser.requiredString(requestHeaders["Authorization"], name: "Authorization")
            let multipartForm = try GeneratedMultipartForm(request: req)
            let body = ShowcaseParametersEchoPartsOperationMultipartBody(
                service: multipartForm.part("service"),
                security: multipartForm.part("security"),
                eventStreams: multipartForm.part("eventStreams")
            )
            let serviceRequest = ShowcaseParametersEchoPartsOperationRequest(
                apiKey: apiKey,
                body: body
            )
            let serviceResponse = try await self.service.echoParts(serviceRequest)
            return try GeneratedResponseEncoder.json(serviceResponse, validStatusCodes: [200])
    }
}

import Foundation

/// A relative operation path as every target sees it: the same text, however the contract percent-encodes it.
package struct ApiRoutePath {
    package enum Piece: Equatable {
        /// Percent-encoded text, in the one form that clients send and servers match. See ``ApiRoutePath/encoded``.
        case literal(String)
        /// The name between the braces of a `{placeholder}`.
        case placeholder(String)
    }

    /// The text between the slashes of the path, without a slash at the end.
    package let segments: [[Piece]]
    package let endsWithSlash: Bool

    package init(_ path: String) {
        var segments: [[Piece]] = [[]]
        var rest = path[...]
        while let start = rest.firstIndex(where: { "/{".contains($0) }) {
            segments[segments.count - 1].append(literal: rest[..<start])
            guard rest[start] == "{", let end = rest[start...].firstIndex(of: "}") else {
                segments.append([])
                rest = rest[rest.index(after: start)...]
                continue
            }
            segments[segments.count - 1].append(.placeholder(String(rest[rest.index(after: start) ..< end])))
            rest = rest[rest.index(after: end)...]
        }
        segments[segments.count - 1].append(literal: rest)
        if segments.count > 1, segments[0].isEmpty {
            segments.removeFirst()
        }
        endsWithSlash = segments.last?.isEmpty == true && segments.count > 1
        if segments.last?.isEmpty == true {
            segments.removeLast()
        }
        self.segments = segments
    }

    /// The path from its first slash, with its `{placeholders}`. Its literal text is percent-encoded the same way for every
    /// contract: the characters that RFC 3986 allows in a path stay as they are, and all others are encoded with uppercase
    /// digits. `;` is encoded too, because some servers cut a segment at it.
    package var encoded: String {
        "/" + segments.map { Self.text($0) { "{\($0)}" } }.joined(separator: "/") + (endsWithSlash ? "/" : "")
    }

    /// The path without the names of its placeholders. Two paths with the same route answer the same requests, because
    /// servers match placeholders by position, and most of them ignore a slash at the end.
    package var route: String {
        "/" + segments.map { Self.text($0) { _ in "{}" } }.joined(separator: "/")
    }

    /// The names of the placeholders, in order.
    package var placeholderNames: [String] {
        segments.joined().compactMap(\.placeholderName)
    }

    private static func text(_ segment: [Piece], placeholder: (String) -> String) -> String {
        segment.map { piece in
            switch piece {
                case let .literal(text): text
                case let .placeholder(name): placeholder(name)
            }
        }
        .joined()
    }
}

package extension ApiRoutePath.Piece {
    var placeholderName: String? {
        switch self {
            case .literal: nil
            case let .placeholder(name): name
        }
    }
}

private extension [ApiRoutePath.Piece] {
    mutating func append(literal text: Substring) {
        if !text.isEmpty {
            append(.literal(text.percentEncodedPathText))
        }
    }
}

private extension Substring {
    /// The text with every valid `%XX` decoded, then percent-encoded again. A `%` without two digits stands for itself.
    var percentEncodedPathText: String {
        var bytes: [UInt8] = []
        var rest = utf8[...]
        while let byte = rest.popFirst() {
            if byte == UInt8(ascii: "%"), let digits = String(rest.prefix(2)), digits.count == 2, digits.allSatisfy(\.isHexDigit),
               let decoded = UInt8(digits, radix: 16) {
                bytes.append(decoded)
                rest = rest.dropFirst(2)
            } else {
                bytes.append(byte)
            }
        }
        let unencoded = Set("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~!$&'()*+,=:@".utf8)
        return bytes.map { unencoded.contains($0) ? String(UnicodeScalar($0)) : String(format: "%%%02X", $0) }.joined()
    }
}

extension ApiOperation {
    /// Refuses the segments of a relative path that a URL would change, or that servers cannot match.
    func validateSegments(of path: String) throws {
        let segments = ApiRoutePath(path).segments
        if segments.contains(where: \.isEmpty) {
            throw fail("has an empty segment in its path \(path)")
        }
        for segment in segments {
            if zip(segment, segment.dropFirst()).contains(where: { $0.placeholderName != nil && $1.placeholderName != nil }) {
                throw fail("has two placeholders without text between them in its path \(path)")
            }
            for case let .literal(encoded) in segment {
                guard let text = encoded.removingPercentEncoding, !text.unicodeScalars.contains(where: { $0.properties.generalCategory == .control }) else {
                    throw fail("has text in its path \(path) that is not valid UTF-8, or a control character")
                }
                if segment.count == 1, [".", ".."].contains(text) {
                    throw fail("has a segment \(text) in its path \(path), which a URL resolves to another path")
                }
            }
        }
    }
}

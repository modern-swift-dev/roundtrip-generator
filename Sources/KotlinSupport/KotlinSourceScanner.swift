import Foundation

/// A name in Kotlin code.
struct KotlinSourceName {
    enum Kind: Equatable {
        /// A name the generators write themselves.
        case plain
        /// A name from the contract, marked by `KotlinContractName`.
        case declaration
        case constant
        case reference(UUID)
        case outerReference(UUID)
        case referenceByName(String)
    }

    let kind: Kind
    let name: String
    /// The bytes of the name, with its marks.
    let range: Range<Int>
    /// Whether the name is a member of what stands before it, as in `Map.Entry`.
    let isMember: Bool
    /// Whether the name is text in a string.
    let isText: Bool
    /// Whether the name is that of a type declared at the top level of the file.
    let isTopLevelType: Bool
}

/// Finds the names in Kotlin code, leaving out comments and plain text in strings.
struct KotlinSourceScanner {
    private(set) var names: [KotlinSourceName] = []

    private let bytes: [UInt8]
    private var index = 0
    private var depth = 0
    private var previousByte: UInt8 = 0
    private var previousName = ""

    init(_ bytes: [UInt8]) {
        self.bytes = bytes
        scanCode(untilClosingBrace: false)
    }

    /// Scans code up to the end, or up to the brace that closes a string template.
    private mutating func scanCode(untilClosingBrace: Bool) {
        let startDepth = depth
        while index < bytes.count {
            let byte = bytes[index]
            switch byte {
                case Self.slash where peek(1) == Self.slash,
                     Self.slash where peek(1) == Self.star:
                    scanComment()
                    continue
                case Self.quote:
                    scanString()
                    previousName = ""
                    previousByte = Self.quote
                    continue
                case Self.apostrophe:
                    index += peek(1) == Self.backslash ? 3 : 2
                    while index < bytes.count, bytes[index] != Self.apostrophe {
                        index += 1
                    }
                case UInt8(ascii: "{"),
                     UInt8(ascii: "("):
                    depth += 1
                case UInt8(ascii: "}"),
                     UInt8(ascii: ")"):
                    if untilClosingBrace, depth == startDepth {
                        return
                    }
                    depth -= 1
                case UInt8(ascii: "0") ... UInt8(ascii: "9"):
                    while index < bytes.count, Self.isWord(bytes[index]) {
                        index += 1
                    }
                    previousByte = byte
                    continue
                case _ where isMark(at: index):
                    scanMark(isText: false)
                    continue
                case _ where Self.isWord(byte) || byte == Self.backtick:
                    scanWord()
                    continue
                default:
                    break
            }
            if byte > Self.space {
                previousByte = byte
                previousName = ""
            }
            index += 1
        }
    }

    private mutating func scanWord() {
        let start = index
        if bytes[index] == Self.backtick {
            index += 1
            while index < bytes.count, bytes[index] != Self.backtick {
                index += 1
            }
            index += 1
        } else {
            while index < bytes.count, Self.isWord(bytes[index]), !isMark(at: index) {
                index += 1
            }
        }
        append(kind: .plain, name: text(start ..< index), range: start ..< index, isText: false)
    }

    private mutating func scanMark(isText: Bool) {
        let start = index
        let separator = firstIndex(of: Self.separator, from: index)
        let end = firstIndex(of: Self.end, from: separator)
        let kind = text(start + Self.start.count ..< separator)
        let name = text(separator + Self.separator.count ..< end)
        index = end + Self.end.count
        append(kind: Self.kind(kind), name: name, range: start ..< index, isText: isText)
    }

    private static func kind(_ mark: String) -> KotlinSourceName.Kind {
        switch mark.first {
            case "c":
                .constant
            case "n":
                .referenceByName(String(mark.dropFirst()))
            case "o":
                UUID(uuidString: String(mark.dropFirst())).map { .outerReference($0) } ?? .declaration
            case "r":
                UUID(uuidString: String(mark.dropFirst())).map { .reference($0) } ?? .declaration
            default:
                .declaration
        }
    }

    private mutating func append(kind: KotlinSourceName.Kind, name: String, range: Range<Int>, isText: Bool) {
        let isDeclared = depth == 0 && ["class", "interface", "object", "typealias"].contains(previousName)
        names.append(KotlinSourceName(
            kind: kind,
            name: name,
            range: range,
            isMember: previousByte == UInt8(ascii: "."),
            isText: isText,
            isTopLevelType: isDeclared && !isText,
        ))
        guard !isText else {
            return
        }
        // `X::class` does not declare what follows it.
        previousName = previousByte == UInt8(ascii: ":") && name == "class" ? "" : name
        previousByte = UInt8(ascii: "a")
    }

    private mutating func scanString() {
        let isRaw = peek(1) == Self.quote && peek(2) == Self.quote
        index += isRaw ? 3 : 1
        while index < bytes.count {
            if isMark(at: index) {
                scanMark(isText: true)
            } else if bytes[index] == Self.backslash, !isRaw {
                index += 2
            } else if bytes[index] == Self.quote {
                if !isRaw {
                    index += 1
                    return
                }
                if peek(1) == Self.quote, peek(2) == Self.quote {
                    while index < bytes.count, bytes[index] == Self.quote {
                        index += 1
                    }
                    return
                }
                index += 1
            } else if bytes[index] == UInt8(ascii: "$"), peek(1) == UInt8(ascii: "{") {
                index += 2
                previousByte = 0
                previousName = ""
                scanCode(untilClosingBrace: true)
                index += 1
            } else {
                index += 1
            }
        }
    }

    private mutating func scanComment() {
        let isBlock = peek(1) == Self.star
        index += 2
        while index < bytes.count {
            if isBlock, bytes[index] == Self.star, peek(1) == Self.slash {
                index += 2
                return
            }
            if !isBlock, bytes[index] == UInt8(ascii: "\n") {
                return
            }
            index += 1
        }
    }

    private func peek(_ offset: Int) -> UInt8 {
        index + offset < bytes.count ? bytes[index + offset] : 0
    }

    private func isMark(at position: Int) -> Bool {
        bytes[position] == Self.start[0] && matches(Self.start, at: position)
    }

    private func matches(_ mark: [UInt8], at position: Int) -> Bool {
        position + mark.count <= bytes.count && bytes[position ..< position + mark.count].elementsEqual(mark)
    }

    private func firstIndex(of mark: [UInt8], from position: Int) -> Int {
        var position = position
        while position < bytes.count, !matches(mark, at: position) {
            position += 1
        }
        return position
    }

    private func text(_ range: Range<Int>) -> String {
        String(bytes: bytes[range], encoding: .utf8) ?? ""
    }

    private static func isWord(_ byte: UInt8) -> Bool {
        switch byte {
            case UInt8(ascii: "a") ... UInt8(ascii: "z"),
                 UInt8(ascii: "A") ... UInt8(ascii: "Z"),
                 UInt8(ascii: "0") ... UInt8(ascii: "9"),
                 UInt8(ascii: "_"),
                 0x80...:
                true
            default:
                false
        }
    }

    private static let start = Array(KotlinContractName.start.utf8)
    private static let separator = Array(KotlinContractName.separator.utf8)
    private static let end = Array(KotlinContractName.end.utf8)
    private static let slash = UInt8(ascii: "/")
    private static let star = UInt8(ascii: "*")
    private static let quote = UInt8(ascii: "\"")
    private static let apostrophe = UInt8(ascii: "'")
    private static let backslash = UInt8(ascii: "\\")
    private static let backtick = UInt8(ascii: "`")
    private static let space = UInt8(ascii: " ")
}

import Foundation

public struct InlineFormat: OptionSet, Sendable {
    public let rawValue: UInt8

    public init(rawValue: UInt8) {
        self.rawValue = rawValue
    }

    public static let highlight = Self(rawValue: 1 << 0)
    public static let strike = Self(rawValue: 1 << 1)
}

public struct MarkedText: Sendable {
    public let text: String
    // A nil array preserves Word's normal format inheritance for an unmarked run.
    public let formats: [InlineFormat]?

    public init(plain source: String) {
        text = TypingPlan.normalize(source)
        formats = nil
    }

    public init(marked source: String) throws {
        let input = Array(TypingPlan.normalize(source))
        var output: [Character] = []
        var styles: [InlineFormat] = []
        var active: InlineFormat = []
        var squareStarts: [Character: Int] = [:]
        var tildeStrike = false
        var foundMarker = false
        var index = 0

        while index < input.count {
            let character = input[index]
            if character == "🟨" || character == "🟥" {
                let style: InlineFormat = character == "🟨" ? .highlight : .strike
                foundMarker = true
                index += 1
                if let start = squareStarts.removeValue(forKey: character) {
                    // A single space inside the delimiter is its optional padding.
                    if output.count > start, output.last == " " {
                        output.removeLast()
                        styles.removeLast()
                    }
                    active.remove(style)
                } else {
                    squareStarts[character] = output.count
                    active.insert(style)
                    if index < input.count, input[index] == " " { index += 1 }
                }
            } else if character == "~", index + 1 < input.count, input[index + 1] == "~" {
                foundMarker = true
                tildeStrike.toggle()
                index += 2
            } else {
                output.append(character)
                styles.append(tildeStrike ? active.union(.strike) : active)
                index += 1
            }
        }

        if active.contains(.highlight) { throw InputError.unclosedHighlight }
        if active.contains(.strike) { throw InputError.unclosedRedSquare }
        if tildeStrike { throw InputError.unclosedTildes }
        let text = String(output)
        guard styles.count == text.count else { throw InputError.splitCharacter }
        self.text = text
        self.formats = foundMarker ? styles : nil
    }

    private enum InputError: LocalizedError {
        case unclosedHighlight
        case unclosedRedSquare
        case unclosedTildes
        case splitCharacter

        var errorDescription: String? {
            switch self {
            case .unclosedHighlight: return "Add the closing 🟨 to the highlighted passage."
            case .unclosedRedSquare: return "Add the closing 🟥 to the strikethrough passage."
            case .unclosedTildes: return "Add the closing ~~ to the strikethrough passage."
            case .splitCharacter: return "Move the formatting marker so it comes between whole characters."
            }
        }
    }
}

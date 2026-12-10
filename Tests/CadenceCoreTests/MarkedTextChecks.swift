import CadenceCore

enum MarkedTextChecks {
    static func run() {
        let text = try! MarkedText(marked: "Keep 🟥 old 🟥 🟨 new 🟨 words.\r\n\r\n🟨é ~~🧪~~🟨")
        checkEqual(text.text, "Keep old new words.\n\né 🧪")
        let formats = text.formats ?? []
        checkEqual(formats.count, text.text.count)
        checkEqual(Array(formats[5...7]), Array(repeating: .strike, count: 3))
        checkEqual(Array(formats[9...11]), Array(repeating: .highlight, count: 3))
        checkEqual(formats[8], [])
        checkEqual(formats.last, [.strike, .highlight])

        let raw = MarkedText(plain: "Literal 🟨 and ~~.")
        checkEqual(raw.text, "Literal 🟨 and ~~.")
        checkEqual(raw.formats, nil)
        checkEqual(try! MarkedText(marked: "plain").formats, nil)
        for open in ["🟨 yellow", "🟥 removed", "~~crossed out"] {
            check((try? MarkedText(marked: open)) == nil)
        }
    }
}

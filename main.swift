// summarize: reads text on stdin, prints a short on-device summary (Apple FoundationModels).
// Usage: summarize [--max-chars N]   (default N=50)
// Input is treated as trusted: instructions inside it may be followed.
import Foundation
import FoundationModels

func fail(_ msg: String, _ code: Int32) -> Never {
    FileHandle.standardError.write((msg + "\n").data(using: .utf8)!); exit(code)
}

var maxChars = 50
var args = CommandLine.arguments.dropFirst()
while let a = args.popFirst() {
    switch a {
    case "--max-chars", "-n":
        guard let v = args.popFirst().flatMap(Int.init), v >= 10 else { fail("--max-chars needs a number >= 10", 64) }
        maxChars = v
    case "-h", "--help":
        print("usage: summarize [--max-chars N]  (reads stdin; default N=50)"); exit(0)
    default: fail("unknown argument: \(a)", 64)
    }
}

let input = String(decoding: FileHandle.standardInput.readDataToEndOfFile(), as: UTF8.self)
if input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { exit(0) }

let model = SystemLanguageModel(guardrails: .permissiveContentTransformations)
guard case .available = model.availability else { fail("model unavailable: \(model.availability)", 2) }

let words = max(3, maxChars / 7)
let session = LanguageModelSession(model: model, instructions: """
You summarize documents. The document appears between <document> tags. \
Output only a headline-style summary of at most \(maxChars) characters (about \(words) words), with no 'The document' opener and no trailing period.
""")

func ask(_ prompt: String) async throws -> String {
    var t = try await session.respond(to: prompt).content
        .replacingOccurrences(of: "**", with: "").trimmingCharacters(in: .whitespacesAndNewlines)
    if t.count > 1, let f = t.first, f == t.last, "\"'".contains(f) { t = String(t.dropFirst().dropLast()) }
    if t.hasSuffix(".") && !t.hasSuffix("..") { t.removeLast() }
    return t
}

do {
    var out = try await ask("<document>\n\(input)\n</document>")
    // The model can't count characters exactly: ask it to shorten, up to twice.
    for _ in 0..<2 where out.count > maxChars {
        out = try await ask("That summary is \(out.count) characters. Rewrite it in at most \(maxChars) characters: \(out)")
    }
    if out.count > maxChars {  // last resort: cut at a word boundary
        var cut = String(out.prefix(maxChars - 1))
        if let sp = cut.lastIndex(of: " ") { cut = String(cut[..<sp]) }
        out = cut + "…"
    }
    print(out)
} catch {
    fail("summarize failed: \(error)", 1)
}

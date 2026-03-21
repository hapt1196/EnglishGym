import Foundation

// MARK: - Word Token

struct WordToken: Identifiable {
    let id = UUID()
    let text: String
    let isWhitespace: Bool
    let rangeInOriginal: Range<String.Index>
}

// MARK: - String Tokenizer Extension

extension String {
    /// Tách chuỗi thành array token (word | whitespace/punct).
    /// Giữ nguyên khoảng trắng và dấu câu để rebuild chuỗi gốc chính xác.
    func tokenized() -> [WordToken] {
        var tokens: [WordToken] = []
        let pattern = #"(\s+|[^\s]+)"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return tokens
        }
        let nsStr = self as NSString
        regex.enumerateMatches(in: self, range: NSRange(self.startIndex..., in: self)) { match, _, _ in
            guard let match else { return }
            let range = Range(match.range, in: self)!
            let text = String(self[range])
            let isWS = text.allSatisfy(\.isWhitespace)
            tokens.append(WordToken(text: text, isWhitespace: isWS, rangeInOriginal: range))
        }
        return tokens
    }
}

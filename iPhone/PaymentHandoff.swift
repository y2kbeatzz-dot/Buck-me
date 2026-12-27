import Foundation

/// Only a public Cashtag URL. No provider credentials, charge, or success state.
enum PaymentHandoff {
    static func tag(_ input: String) -> String? {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        let value = trimmed.hasPrefix("$") ? String(trimmed.dropFirst()) : trimmed
        guard value.range(of: #"\A(?=.*[A-Za-z])[A-Za-z0-9]{1,20}\z"#, options: .regularExpression) != nil else { return nil }
        return value
    }

    static func url(_ input: String) -> URL? {
        guard let value = tag(input) else { return nil }
        return URL(string: "https://cash.app/$" + value)
    }
}

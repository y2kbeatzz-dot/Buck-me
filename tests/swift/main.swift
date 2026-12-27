import Foundation
precondition(PaymentHandoff.url(" $Buck42 ")?.absoluteString == "https://cash.app/$Buck42")
for input in ["", "123", "$$foo", "foo/bar", "foo?x=1", "https://evil.test", "éfoo", "foo%2fbar", "abcdefghijklmnopqrstu", "foo\nbar"] {
    precondition(PaymentHandoff.url(input) == nil, "Invalid tag accepted")
}
print("Payment handoff tests passed")

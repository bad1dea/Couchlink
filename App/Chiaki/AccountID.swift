import Foundation

/// The account ID a PS5 links with: the 64-bit account number as 8 little-endian bytes, which chiaki-ng
/// shows as base64. A PSN sign-in looks it up; a jailbroken console activated offline has whatever number
/// was activated on it, so it can also be typed in or made up here.
enum AccountID {
	/// Reads chiaki-ng's base64 ("AbCdEfGhIjk="), the decimal account number, or hex with a 0x prefix
	/// (or containing a-f). Digits only always count as decimal.
	static func parse(_ text: String) -> Data? {
		let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
		guard !trimmed.isEmpty else { return nil }
		if trimmed.allSatisfy(\.isASCIIDigit) {
			guard let value = UInt64(trimmed), value != 0 else { return nil }
			return bytes(value)
		}
		var hex = trimmed.lowercased()
		if hex.hasPrefix("0x") { hex.removeFirst(2) }
		if (1...16).contains(hex.count), hex.allSatisfy(\.isHexDigit), let value = UInt64(hex, radix: 16), value != 0,
			trimmed.lowercased().hasPrefix("0x") || hex.contains(where: { $0.isLetter })
		{
			return bytes(value)
		}
		if let data = Data(base64Encoded: trimmed), data.count == 8, number(data) != 0 { return data }
		return nil
	}

	static func bytes(_ value: UInt64) -> Data { withUnsafeBytes(of: value.littleEndian) { Data($0) } }

	static func number(_ data: Data) -> UInt64 {
		data.prefix(8).enumerated().reduce(UInt64(0)) { $0 | UInt64($1.element) << (8 * UInt64($1.offset)) }
	}

	static func base64(_ data: Data) -> String { data.base64EncodedString() }
	static func hex(_ data: Data) -> String { "0x" + String(format: "%016llX", number(data)) }
	static func decimal(_ data: Data) -> String { String(number(data)) }

	/// A random account number for a console with no PSN account: activate the same number on the PS5
	/// (an offline account activation tool on a jailbroken console), then link with it.
	static func generateOffline() -> Data {
		var value: UInt64 = 0
		while value < 1 << 40 { value = UInt64.random(in: 1...UInt64.max) }
		return bytes(value)
	}
}

private extension Character {
	var isASCIIDigit: Bool { isASCII && isNumber }
}

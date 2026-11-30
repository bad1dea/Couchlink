import Foundation

/// The internet address this network is seen from, to fill in (and keep up to date) a console's remote address.
/// Asks api.ipify.org, which only sees the request itself.
enum PublicIP {
	static func current() async -> String? {
		var request = URLRequest(url: URL(string: "https://api.ipify.org")!)
		request.timeoutInterval = 8
		guard let (data, response) = try? await URLSession.shared.data(for: request),
			(response as? HTTPURLResponse)?.statusCode == 200,
			let text = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines),
			isIPv4(text)
		else { return nil }
		return text
	}

	static func isIPv4(_ text: String) -> Bool {
		let parts = text.split(separator: ".", omittingEmptySubsequences: false)
		return parts.count == 4 && parts.allSatisfy { UInt8($0) != nil }
	}
}

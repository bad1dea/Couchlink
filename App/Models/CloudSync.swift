import Foundation

/// Keeps linked consoles (with their keys) and settings the same on every iPhone and iPad signed in to one iCloud
/// account, through iCloud key-value storage. It needs the iCloud capability in the signing profile; without it
/// iCloud never delivers anything and the app works as before.
///
/// Each blob carries the time it was written; the newer side wins, so removing a console on one device removes it
/// everywhere. The first time a device syncs, its consoles and iCloud's are merged instead, so linking on a new
/// device before iCloud arrives loses nothing.
final class CloudSync {
	static let shared = CloudSync()
	static let enabledKey = "iCloudSync"

	private let kvs = NSUbiquitousKeyValueStore.default
	private let defaults = UserDefaults.standard
	private weak var consoles: ConsoleStore?
	private weak var settings: SettingsStore?
	/// Writing what iCloud sent: don't push it straight back
	private var applying = false

	var enabled: Bool { defaults.object(forKey: Self.enabledKey) as? Bool ?? true }

	/// iCloud answers for this app (account signed in and the capability present)
	var available: Bool { FileManager.default.ubiquityIdentityToken != nil && kvs.synchronize() }

	func start(consoles: ConsoleStore, settings: SettingsStore) {
		self.consoles = consoles
		self.settings = settings
		consoles.onSave = { [weak self] list in self?.push(list) }
		settings.onSave = { [weak self] value in self?.push(value) }
		NotificationCenter.default.addObserver(
			forName: NSUbiquitousKeyValueStore.didChangeExternallyNotification, object: kvs, queue: .main
		) { [weak self] _ in self?.pull() }
		kvs.synchronize()
		pull()
	}

	/// Turning sync back on: push what this device has now
	func enabledChanged() {
		guard enabled, let consoles, let settings else { return }
		pull()
		push(consoles.consoles)
		push(settings.settings)
	}

	// MARK: Push

	private func push(_ list: [Console]) {
		guard enabled, !applying, let data = try? JSONEncoder().encode(list) else { return }
		let now = Date().timeIntervalSince1970
		kvs.set(data, forKey: "consoles")
		kvs.set(now, forKey: "consolesAt")
		defaults.set(now, forKey: "cloudConsolesAt")
		kvs.synchronize()
	}

	private func push(_ value: StreamSettings) {
		guard enabled, !applying, let data = try? JSONEncoder().encode(value) else { return }
		let now = Date().timeIntervalSince1970
		kvs.set(data, forKey: "streamSettings")
		kvs.set(now, forKey: "streamSettingsAt")
		defaults.set(now, forKey: "cloudSettingsAt")
		kvs.synchronize()
	}

	// MARK: Pull

	private func pull() {
		guard enabled, let consoles, let settings else { return }
		applying = true
		defer { applying = false }

		if let data = kvs.data(forKey: "consoles"), let remote = try? JSONDecoder().decode([Console].self, from: data) {
			let remoteAt = kvs.double(forKey: "consolesAt")
			if !defaults.bool(forKey: "cloudConsolesMerged") {
				// First sync on this device: keep both sides, matching consoles by id or MAC
				var merged = remote
				for local in consoles.consoles where !merged.contains(where: { $0.id == local.id || (!local.mac.isEmpty && $0.mac == local.mac) }) {
					merged.append(local)
				}
				consoles.replaceAll(merged)
				defaults.set(true, forKey: "cloudConsolesMerged")
				applying = false
				push(merged)
				applying = true
			} else if remoteAt > defaults.double(forKey: "cloudConsolesAt") {
				consoles.replaceAll(remote)
				defaults.set(remoteAt, forKey: "cloudConsolesAt")
			}
		} else if !defaults.bool(forKey: "cloudConsolesMerged") && !consoles.consoles.isEmpty {
			// Nothing in iCloud yet: this device starts it
			defaults.set(true, forKey: "cloudConsolesMerged")
			applying = false
			push(consoles.consoles)
			applying = true
		}

		if let data = kvs.data(forKey: "streamSettings"), let remote = try? JSONDecoder().decode(StreamSettings.self, from: data) {
			let remoteAt = kvs.double(forKey: "streamSettingsAt")
			if remoteAt > defaults.double(forKey: "cloudSettingsAt"), remote != settings.settings {
				settings.settings = remote
				defaults.set(remoteAt, forKey: "cloudSettingsAt")
			}
		}
	}
}

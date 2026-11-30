import AppIntents
import Foundation
import Observation

/// A console for Shortcuts and Siri
struct ConsoleEntity: AppEntity {
	let id: UUID
	let name: String

	static let typeDisplayRepresentation: TypeDisplayRepresentation = "Console"
	static let defaultQuery = ConsoleQuery()
	var displayRepresentation: DisplayRepresentation { DisplayRepresentation(title: "\(name)") }
}

struct ConsoleQuery: EntityQuery {
	private func all() -> [ConsoleEntity] { ConsoleStore().consoles.map { ConsoleEntity(id: $0.id, name: $0.name) } }
	func entities(for identifiers: [UUID]) async throws -> [ConsoleEntity] { all().filter { identifiers.contains($0.id) } }
	func suggestedEntities() async throws -> [ConsoleEntity] { all() }
}

/// Opens Couchlink and plays a console: wakes it from rest mode first, home or away as usual
struct PlayConsoleIntent: AppIntent {
	static let title: LocalizedStringResource = "Play console"
	static let description = IntentDescription("Wakes the console if it's resting and starts Remote Play.")
	static let openAppWhenRun = true

	@Parameter(title: "Console", description: "Leave empty for the first console")
	var console: ConsoleEntity?

	@MainActor
	func perform() async throws -> some IntentResult {
		PendingPlay.shared.ask(console?.id)
		return .result()
	}
}

struct CouchlinkShortcuts: AppShortcutsProvider {
	static var appShortcuts: [AppShortcut] {
		AppShortcut(
			intent: PlayConsoleIntent(),
			phrases: ["Play \(.applicationName)", "Play my PS5 with \(.applicationName)", "Start \(.applicationName)"],
			shortTitle: "Play",
			systemImageName: "gamecontroller")
	}
}

/// A play request from Shortcuts, picked up by the console list
@Observable
final class PendingPlay {
	static let shared = PendingPlay()
	struct Request: Equatable {
		let id = UUID()
		let console: UUID?
	}
	private(set) var request: Request?

	@MainActor func ask(_ console: UUID?) { request = Request(console: console) }
	@MainActor func take() -> Request? {
		defer { request = nil }
		return request
	}
}

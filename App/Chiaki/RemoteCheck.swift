import ChiakiKit
import Foundation
import Network

/// Tries a console's remote address the way Play would: the Remote Play status port (UDP 9302) and the
/// session port (TCP 9295). From inside the home network this only works if the router loops traffic to
/// its own public address back in (NAT loopback), so the real test is from mobile data or another network.
enum RemoteCheck {
	struct Result: Equatable {
		/// What the console said on UDP 9302, nil when nothing answered
		var status: HostStatus.State?
		var consoleName: String?
		/// TCP 9295 accepted a connection
		var sessionPortOpen: Bool
	}

	static func run(host: String) async -> Result {
		async let status = statusProbe(host: host, timeout: 6)
		async let tcp = tcpProbe(host: host, port: 9295, timeout: 5)
		let (s, open) = await (status, tcp)
		return Result(status: s?.state, consoleName: s?.name, sessionPortOpen: open)
	}

	private final class Box {
		var continuation: CheckedContinuation<HostStatus?, Never>?
		let lock = NSLock()
		func finish(_ value: HostStatus?) {
			lock.lock(); let c = continuation; continuation = nil; lock.unlock()
			c?.resume(returning: value)
		}
	}

	/// One status answer from the console's discovery port, or nil after the timeout
	private static func statusProbe(host: String, timeout: Double) async -> HostStatus? {
		let box = Box()
		let user = Unmanaged.passRetained(box)
		let result: HostStatus? = await withCheckedContinuation { continuation in
			box.continuation = continuation
			let handle = ck_host_monitor_start(host, { user, status in
				guard let user, let status else { return }
				let box = Unmanaged<Box>.fromOpaque(user).takeUnretainedValue()
				var copy = status.pointee
				let state: HostStatus.State =
					switch copy.state {
					case CK_HOST_STATE_READY: .ready
					case CK_HOST_STATE_STANDBY: .standby
					default: .unknown
					}
				guard state != .unknown else { return }
				let name = withUnsafeBytes(of: &copy.host_name) { String(cString: $0.bindMemory(to: CChar.self).baseAddress!) }
				box.finish(HostStatus(state: state, name: name, runningApp: ""))
			}, user.toOpaque())
			guard let handle else { box.finish(nil); return }
			DispatchQueue.global().asyncAfter(deadline: .now() + timeout) { box.finish(nil) }
			// Stop on a background queue once there is an answer or the time is up (stop joins the thread)
			Task.detached {
				while true {
					box.lock.lock(); let done = box.continuation == nil; box.lock.unlock()
					if done { break }
					try? await Task.sleep(nanoseconds: 100_000_000)
				}
				ck_host_monitor_stop(handle)
				user.release()
			}
		}
		return result
	}

	private static func tcpProbe(host: String, port: UInt16, timeout: Double) async -> Bool {
		await withCheckedContinuation { continuation in
			let connection = NWConnection(host: NWEndpoint.Host(host), port: NWEndpoint.Port(rawValue: port)!, using: .tcp)
			let lock = NSLock()
			var done = false
			func finish(_ ok: Bool) {
				lock.lock(); defer { lock.unlock() }
				guard !done else { return }
				done = true
				connection.cancel()
				continuation.resume(returning: ok)
			}
			connection.stateUpdateHandler = { state in
				switch state {
				case .ready: finish(true)
				case .failed, .cancelled: finish(false)
				default: break
				}
			}
			connection.start(queue: .global())
			DispatchQueue.global().asyncAfter(deadline: .now() + timeout) { finish(false) }
		}
	}
}

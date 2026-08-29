import Foundation
import Network

@MainActor
final class BonjourDiscoveryService: ObservableObject {
    @Published private(set) var isDiscovering = false

    var onHostDiscovered: ((String, String, Double) -> Void)?

    private var browsers: [NWBrowser] = []
    private var pingTasks: [String: Task<Void, Never>] = [:]
    private let maxTrackedHosts = 20

    private let serviceTypes = [
        "_http._tcp",
        "_airplay._tcp",
        "_googlecast._tcp",
        "_hap._tcp"
    ]

    func startDiscovery() {
        guard browsers.isEmpty else { return }
        isDiscovering = true

        for type in serviceTypes {
            let parameters = NWParameters.tcp
            parameters.includePeerToPeer = true

            let browser = NWBrowser(for: .bonjour(type: type, domain: nil), using: parameters)
            browser.stateUpdateHandler = { [weak self] state in
                if case .failed = state {
                    Task { @MainActor in self?.isDiscovering = false }
                }
            }
            browser.browseResultsChangedHandler = { [weak self] results, _ in
                Task { @MainActor in
                    self?.handleResults(results)
                }
            }
            browser.start(queue: .main)
            browsers.append(browser)
        }
    }

    func stopDiscovery() {
        browsers.forEach { $0.cancel() }
        browsers.removeAll()
        pingTasks.values.forEach { $0.cancel() }
        pingTasks.removeAll()
        isDiscovering = false
    }

    private func handleResults(_ results: Set<NWBrowser.Result>) {
        var seen = Set<String>()

        for result in results.prefix(maxTrackedHosts) {
            let endpoint = result.endpoint
            guard case let .service(name, type, domain, _) = endpoint else { continue }
            let id = "\(name).\(type)\(domain)"
            seen.insert(id)
            let label = name.replacingOccurrences(of: "-", with: " ")
            schedulePing(id: id, endpoint: endpoint, label: label)
        }

        for id in pingTasks.keys where !seen.contains(id) {
            pingTasks[id]?.cancel()
            pingTasks.removeValue(forKey: id)
        }
    }

    private func schedulePing(id: String, endpoint: NWEndpoint, label: String) {
        guard pingTasks.count < maxTrackedHosts else { return }
        guard pingTasks[id] == nil else { return }

        pingTasks[id] = Task { [weak self] in
            while !Task.isCancelled {
                let latency = await Self.measureLatency(to: endpoint)
                guard !Task.isCancelled else { break }
                await MainActor.run {
                    self?.onHostDiscovered?(id, label, latency)
                }
                try? await Task.sleep(nanoseconds: 3_000_000_000)
            }
        }
    }

    private static func measureLatency(to endpoint: NWEndpoint) async -> Double {
        await withCheckedContinuation { continuation in
            final class ResumeOnce: @unchecked Sendable {
                private var finished = false
                private let lock = NSLock()

                func resume(_ continuation: CheckedContinuation<Double, Never>, with value: Double) {
                    lock.lock()
                    defer { lock.unlock() }
                    guard !finished else { return }
                    finished = true
                    continuation.resume(returning: value)
                }
            }

            let resumeOnce = ResumeOnce()
            let connection = NWConnection(to: endpoint, using: .tcp)
            let start = Date()

            connection.stateUpdateHandler = { state in
                switch state {
                case .ready:
                    let ms = Date().timeIntervalSince(start) * 1000
                    connection.cancel()
                    resumeOnce.resume(continuation, with: ms)
                case .failed:
                    connection.cancel()
                    resumeOnce.resume(continuation, with: 450)
                case .cancelled:
                    resumeOnce.resume(continuation, with: 500)
                default:
                    break
                }
            }

            connection.start(queue: .global(qos: .utility))

            DispatchQueue.global().asyncAfter(deadline: .now() + 1.5) {
                connection.cancel()
                resumeOnce.resume(continuation, with: 500)
            }
        }
    }
}

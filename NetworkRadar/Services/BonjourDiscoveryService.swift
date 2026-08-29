import Foundation
import Network

@MainActor
final class BonjourDiscoveryService: ObservableObject {
    @Published private(set) var isDiscovering = false

    var onHostDiscovered: ((String, String, Double) -> Void)?

    private var browsers: [NWBrowser] = []
    private var pingTasks: [String: Task<Void, Never>] = [:]

    private let serviceTypes = [
        "_http._tcp",
        "_airplay._tcp",
        "_googlecast._tcp",
        "_hap._tcp",
        "_smb._tcp",
        "_printer._tcp"
    ]

    func startDiscovery() {
        guard browsers.isEmpty else { return }
        isDiscovering = true

        for type in serviceTypes {
            let browser = NWBrowser(for: .bonjour(type: type, domain: nil), using: .tcp)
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
        for result in results {
            let endpoint = result.endpoint
            guard case let .service(name, type, domain, _) = endpoint else { continue }
            let id = "\(name).\(type)\(domain)"
            let label = name.replacingOccurrences(of: "-", with: " ")
            schedulePing(id: id, endpoint: endpoint, label: label)
        }
    }

    private func schedulePing(id: String, endpoint: NWEndpoint, label: String) {
        guard pingTasks[id] == nil else { return }

        pingTasks[id] = Task { [weak self] in
            while !Task.isCancelled {
                let latency = await Self.measureLatency(to: endpoint)
                await MainActor.run {
                    self?.onHostDiscovered?(id, label, latency)
                }
                try? await Task.sleep(nanoseconds: 2_500_000_000)
            }
        }
    }

    private static func measureLatency(to endpoint: NWEndpoint) async -> Double {
        await withCheckedContinuation { continuation in
            let connection = NWConnection(to: endpoint, using: .tcp)
            let start = Date()

            connection.stateUpdateHandler = { state in
                switch state {
                case .ready:
                    let ms = Date().timeIntervalSince(start) * 1000
                    connection.cancel()
                    continuation.resume(returning: ms)
                case .failed, .cancelled:
                    connection.cancel()
                    continuation.resume(returning: 450)
                default:
                    break
                }
            }

            connection.start(queue: .global(qos: .utility))

            DispatchQueue.global().asyncAfter(deadline: .now() + 1.5) {
                if connection.state != .ready {
                    connection.cancel()
                    continuation.resume(returning: 500)
                }
            }
        }
    }
}

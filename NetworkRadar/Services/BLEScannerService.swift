import CoreBluetooth
import Foundation

@MainActor
final class BLEScannerService: NSObject, ObservableObject {
    @Published private(set) var isScanning = false
    @Published private(set) var bluetoothReady = false
    @Published private(set) var permissionDenied = false

    var onSignalUpdate: ((String, String, Int) -> Void)?

    private var central: CBCentralManager?

    override init() {
        super.init()
        central = CBCentralManager(delegate: self, queue: nil)
    }

    func startScanning() {
        guard let central, central.state == .poweredOn else { return }
        guard !isScanning else { return }
        central.scanForPeripherals(withServices: nil, options: [
            CBCentralManagerScanOptionAllowDuplicatesKey: true
        ])
        isScanning = true
    }

    func stopScanning() {
        central?.stopScan()
        isScanning = false
    }
}

extension BLEScannerService: CBCentralManagerDelegate {
    nonisolated func centralManagerDidUpdateState(_ central: CBCentralManager) {
        Task { @MainActor in
            switch central.state {
            case .poweredOn:
                bluetoothReady = true
                permissionDenied = false
                startScanning()
            case .unauthorized:
                bluetoothReady = false
                permissionDenied = true
            case .poweredOff, .unsupported, .resetting:
                bluetoothReady = false
                stopScanning()
            default:
                break
            }
        }
    }

    nonisolated func centralManager(
        _ central: CBCentralManager,
        didDiscover peripheral: CBPeripheral,
        advertisementData: [String: Any],
        rssi RSSI: NSNumber
    ) {
        let rssiValue = RSSI.intValue
        guard rssiValue != 127, rssiValue != 0 else { return }

        let name = peripheral.name
            ?? advertisementData[CBAdvertisementDataLocalNameKey] as? String
            ?? "Appareil inconnu"
        let id = peripheral.identifier.uuidString

        Task { @MainActor in
            onSignalUpdate?(id, name, rssiValue)
        }
    }
}

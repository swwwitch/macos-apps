import CoreBluetooth
import Foundation

/// 体重計が Bluetooth で周囲に知らせている体重を受け取る。接続・ログイン・送信はしない
final class ScaleReceiver: NSObject, CBCentralManagerDelegate {
    enum State: Equatable { case starting, listening, off, denied, unsupported }
    private let queue = DispatchQueue(label: "jp.dtp-transit.daystrip.scale", qos: .utility)
    private var central: CBCentralManager?
    private var known = Set<UUID>()   // 名前を含まない知らせもあるので、一度わかった体重計を覚える（queue の中だけで使う）
    private let onState: @MainActor (State) -> Void
    private let onPacket: @MainActor (ScalePacket) -> Void

    init(onState: @escaping @MainActor (State) -> Void, onPacket: @escaping @MainActor (ScalePacket) -> Void) {
        self.onState = onState; self.onPacket = onPacket
        super.init()
        // 作った時点で、初回は Bluetooth の許可の確認が出る
        central = CBCentralManager(delegate: self, queue: queue, options: [CBCentralManagerOptionShowPowerAlertKey: false])
    }
    func stop() { queue.sync { if central?.state == .poweredOn { central?.stopScan() }; central?.delegate = nil; central = nil } }
    /// スリープからの復帰後
    func restart() { queue.async { [weak self] in if let central = self?.central, central.state == .poweredOn { central.stopScan(); self?.scan(central) } } }
    private func scan(_ central: CBCentralManager) {
        // 測っている間、同じ機器の知らせの中身が変わっていくので、重複も受け取る
        central.scanForPeripherals(withServices: nil, options: [CBCentralManagerScanOptionAllowDuplicatesKey: true])
    }
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        let state: State
        switch central.state {
        case .poweredOn: scan(central); state = .listening
        case .poweredOff: state = .off
        case .unauthorized: state = .denied
        case .unsupported: state = .unsupported
        default: state = .starting
        }
        let report = onState
        DispatchQueue.main.async { MainActor.assumeIsolated { report(state) } }
    }
    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String: Any], rssi: NSNumber) {
        guard let data = advertisementData[CBAdvertisementDataManufacturerDataKey] as? Data, let packet = ScalePacket(data) else { return }
        if !known.contains(peripheral.identifier) {
            guard [advertisementData[CBAdvertisementDataLocalNameKey] as? String, peripheral.name].contains(where: { ScalePacket.isScale($0) }) else { return }
            known.insert(peripheral.identifier)
        }
        let report = onPacket
        DispatchQueue.main.async { MainActor.assumeIsolated { report(packet) } }
    }
}

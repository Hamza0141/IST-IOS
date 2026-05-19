//
//  MosqueBLEManager.swift
//  IST
//
//  Created by hamzamac on 5/4/26.
//

import Foundation
import CoreBluetooth
import Combine

@MainActor
final class MosqueBLEManager: NSObject, ObservableObject {
    static let shared = MosqueBLEManager()

    @Published var isBluetoothReady = false
    @Published var isScanning = false
    @Published var isInsideMosque = false
    @Published var statusText = "BLE not started"

    private var centralManager: CBCentralManager?
    private var lastSeenDate: Date?
    private var exitTimer: Timer?

    private let targetBeaconName = "IST-ENTRY"
    private let minimumRSSI = -85

    private override init() {
        super.init()
    }

    func prepare() {
        if centralManager == nil {
            centralManager = CBCentralManager(delegate: self, queue: nil)
        }

        startExitMonitor()
    }

    func startScanning() {
        prepare()
        startScanningIfReady()
    }

    func stopScanning() {
        centralManager?.stopScan()
        isScanning = false
        isInsideMosque = false
        lastSeenDate = nil
        statusText = "BLE scan paused"
        print("🛑 BLE scan paused")
    }

    func updateScanningWindow(
        schedule: [ScheduledAdhan],
        currentDate: Date
    ) {
        let shouldScan = schedule.contains { item in
            let secondsUntilPrayer = item.time.timeIntervalSince(currentDate)

            // 10 minutes before to 10 minutes after
            return secondsUntilPrayer <= 600 && secondsUntilPrayer >= -600
        }

        if shouldScan {
            if !isScanning {
                startScanning()
            }
        } else {
            if isScanning {
                stopScanning()
            }
        }
    }

    private func startScanningIfReady() {
        guard let centralManager else { return }

        guard centralManager.state == .poweredOn else {
            isBluetoothReady = false
            statusText = "Bluetooth is not ready"
            return
        }

        guard !isScanning else { return }

        isBluetoothReady = true
        isScanning = true
        statusText = "Scanning for mosque beacon..."

        centralManager.scanForPeripherals(
            withServices: nil,
            options: [
                CBCentralManagerScanOptionAllowDuplicatesKey: true
            ]
        )

       
    }

    private func handleBeaconDetected(name: String, rssi: Int) {
        guard rssi >= minimumRSSI else {
            
            return
        }

        lastSeenDate = Date()

        if !isInsideMosque {
            isInsideMosque = true
            statusText = "Inside mosque"
            

            MosquePresenceNotificationManager.shared.showEnteredMosqueNotification()
        } else {
            statusText = "Inside mosque · RSSI \(rssi)"
        }
    }

    private func startExitMonitor() {
        exitTimer?.invalidate()

        exitTimer = Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { _ in
            Task { @MainActor in
                self.checkExitState()
            }
        }
    }

    private func checkExitState() {
        guard isInsideMosque else { return }

        guard let lastSeenDate else {
            isInsideMosque = false
            statusText = "Outside mosque"
            return
        }

        let secondsSinceSeen = Date().timeIntervalSince(lastSeenDate)

        if secondsSinceSeen > 20 {
            isInsideMosque = false
            statusText = "Outside mosque"
            
        }
    }
}

extension MosqueBLEManager: CBCentralManagerDelegate {
    nonisolated func centralManagerDidUpdateState(_ central: CBCentralManager) {
        Task { @MainActor in
            switch central.state {
            case .poweredOn:
                self.statusText = "Bluetooth ready"
                if self.isScanning {
                    self.startScanningIfReady()
                }

            case .poweredOff:
                self.isBluetoothReady = false
                self.isScanning = false
                self.isInsideMosque = false
                self.statusText = "Bluetooth is off"

            case .unauthorized:
                self.statusText = "Bluetooth permission denied"

            case .unsupported:
                self.statusText = "Bluetooth unsupported"

            case .resetting:
                self.statusText = "Bluetooth resetting"

            case .unknown:
                self.statusText = "Bluetooth state unknown"

            @unknown default:
                self.statusText = "Bluetooth unknown state"
            }
        }
    }

    nonisolated func centralManager(
        _ central: CBCentralManager,
        didDiscover peripheral: CBPeripheral,
        advertisementData: [String : Any],
        rssi RSSI: NSNumber
    ) {
        Task { @MainActor in
            let peripheralName = peripheral.name ?? ""
            let localName = advertisementData[CBAdvertisementDataLocalNameKey] as? String ?? ""
            let detectedName = localName.isEmpty ? peripheralName : localName

            guard !detectedName.isEmpty else { return }

         

            if detectedName == self.targetBeaconName {
                self.handleBeaconDetected(
                    name: detectedName,
                    rssi: RSSI.intValue
                )
            }
        }
    }
}

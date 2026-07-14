//
//  BluetoothService.swift
//  DeviceNetworkMonitor
//
//  Created by Pravin on 10/07/2026.
//

import Foundation
import Combine
import CoreBluetooth

class BluetoothService: NSObject,
                        ObservableObject,
                        CBCentralManagerDelegate {

    // MARK: - Published Properties

    @Published var bluetoothStatus = "Unknown"
    @Published var authorizationStatus = "Unknown"
    @Published var isScanning = false
    @Published var nearbyDevicesCount = 0

    @Published var nearbyDevices: [String] = []

    private var centralManager: CBCentralManager!

    override init() {

        super.init()

        centralManager = CBCentralManager(delegate: self,
                                          queue: nil)

    }

    // MARK: - Refresh

    func refresh() {

        updateAuthorizationStatus()

        guard centralManager.state == .poweredOn else {

            return

        }

        clearDevices()

        startScan()

    }

    // MARK: - Central Manager Delegate

    func centralManagerDidUpdateState(_ central: CBCentralManager) {

        switch central.state {

        case .unknown:
            bluetoothStatus = "Unknown"

        case .resetting:
            bluetoothStatus = "Resetting"
            
            stopScan()
            nearbyDevices.removeAll()
            nearbyDevicesCount = 0

        case .unsupported:
            bluetoothStatus = "Unsupported"
            
            stopScan()
            nearbyDevices.removeAll()
            nearbyDevicesCount = 0

        case .unauthorized:
            bluetoothStatus = "Unauthorized"
            
            stopScan()

        case .poweredOff:
            bluetoothStatus = "Powered Off"

            stopScan()
            clearDevices()

        case .poweredOn:
            bluetoothStatus = "Powered On"

            updateAuthorizationStatus()
            startScan()

        @unknown default:
            bluetoothStatus = "Unknown"

        }

        updateAuthorizationStatus()

    }
    
    // MARK: - clearDevices
    
    private func clearDevices() {

        nearbyDevices.removeAll()

        nearbyDevicesCount = 0

    }

    // MARK: - Scan

    private func startScan() {

        guard !isScanning else {

            return

        }

        nearbyDevices.removeAll()

        nearbyDevicesCount = 0

        isScanning = true

        centralManager.scanForPeripherals(
            withServices: nil,
            options: [
                CBCentralManagerScanOptionAllowDuplicatesKey: false
            ]
        )

        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {

            self.stopScan()

        }

    }

    private func stopScan() {

        guard isScanning else {
            nearbyDevices.removeAll()
            nearbyDevicesCount = 0
            return
        }

        centralManager.stopScan()
        isScanning = false
    }

    // MARK: - Discover Devices

    func centralManager(_ central: CBCentralManager,
                        didDiscover peripheral: CBPeripheral,
                        advertisementData: [String : Any],
                        rssi RSSI: NSNumber) {

        let name = peripheral.name ??
                   (advertisementData[CBAdvertisementDataLocalNameKey] as? String) ??
                   "Unknown Device"

        if !nearbyDevices.contains(name) {

            nearbyDevices.append(name)

            nearbyDevices.sort()

            nearbyDevicesCount = nearbyDevices.count

        }

    }

    // MARK: - Authorization

    private func updateAuthorizationStatus() {

        if #available(iOS 13.1, *) {

            switch CBCentralManager.authorization {

            case .allowedAlways:
                authorizationStatus = "Allowed"

            case .restricted:
                authorizationStatus = "Restricted"

            case .denied:
                authorizationStatus = "Denied"

            case .notDetermined:
                authorizationStatus = "Not Determined"

            @unknown default:
                authorizationStatus = "Unknown"

            }

        } else {

            authorizationStatus = "Supported"

        }

    }

}

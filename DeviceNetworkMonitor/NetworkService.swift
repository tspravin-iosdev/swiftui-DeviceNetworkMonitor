//
//  NetworkService.swift
//  DeviceNetworkMonitor
//
//  Created by Pravin on 08/07/2026.
//

import Foundation
import Combine
import Network
import NetworkExtension
import SystemConfiguration.CaptiveNetwork
import Darwin


class NetworkService: ObservableObject {


    // MARK: - Published Properties

    @Published var connectionType = "Unknown"

    @Published var ssid = "Unavailable"

    @Published var publicIPAddress = "Loading..."

    @Published var vpnStatus = "Not Connected"

    @Published var lastUpdated = "-"


    // MARK: - Network Speed

    @Published var downloadSpeed = "0 KB/s"

    @Published var uploadSpeed = "0 KB/s"

    @Published var totalDownload = "0 B"

    @Published var totalUpload = "0 B"



    // MARK: - Private Properties


    private let monitor = NWPathMonitor()


    private var networkSpeedTimer: DispatchSourceTimer?


    private var previousReceivedBytes: UInt64 = 0

    private var previousSentBytes: UInt64 = 0



    // MARK: - Init


    init() {

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(refreshSSID),
            name: .locationAuthorizationGranted,
            object: nil
        )

    }



    deinit {

        networkSpeedTimer?.cancel()

        monitor.cancel()

        NotificationCenter.default.removeObserver(self)

    }
    
    
    // MARK: - Manual Refresh

    func refresh() {

        DispatchQueue.main.async {

            self.connectionType = self.currentConnectionType()

            self.ssid = self.fetchSSID()

            self.checkVPN()

            self.fetchPublicIP()

            self.updateTimestamp()
        }

    }





    // MARK: - Start Monitoring

    func startMonitoring() {

        monitor.pathUpdateHandler = { [weak self] path in

            guard let self else {
                return
            }

            DispatchQueue.main.async {

                if path.usesInterfaceType(.wifi) {

                    self.connectionType = "WiFi"

                }
                else if path.usesInterfaceType(.cellular) {

                    self.connectionType = "Cellular"

                }
                else if path.status == .satisfied {

                    self.connectionType = "Connected"

                }
                else {

                    self.connectionType = "No Network"

                }

                self.ssid = self.fetchSSID()

                self.checkVPN()

                self.updateTimestamp()

            }

        }


        monitor.start(
            queue: DispatchQueue.global()
        )

        startNetworkSpeedMonitoring()

    }



    // MARK: - Live Network Speed Monitoring

    private func startNetworkSpeedMonitoring() {

        networkSpeedTimer?.cancel()

        let timer = DispatchSource.makeTimerSource(
            queue: DispatchQueue.global(qos: .background)
        )

        timer.schedule(
            deadline: .now(),
            repeating: 1.0
        )

        timer.setEventHandler { [weak self] in

            self?.updateNetworkTraffic()

        }

        timer.resume()

        networkSpeedTimer = timer

    }

    // MARK: - Network Traffic

    private func updateNetworkTraffic() {

        var receivedBytes: UInt64 = 0

        var sentBytes: UInt64 = 0

        var pointer: UnsafeMutablePointer<ifaddrs>?

        guard getifaddrs(&pointer) == 0,

              let first = pointer else {

            return

        }

        defer {

            freeifaddrs(pointer)

        }

        var current = first


        while true {

            let interface = current.pointee

            let flags = Int32(interface.ifa_flags)

            if (flags & IFF_UP) == IFF_UP,

               let data = interface.ifa_data {

                let networkData =
                data.assumingMemoryBound(
                    to: if_data.self
                ).pointee

                receivedBytes += UInt64(
                    networkData.ifi_ibytes
                )

                sentBytes += UInt64(
                    networkData.ifi_obytes
                )
            }

            guard let next = interface.ifa_next else {
                break
            }

            current = next
        }

        if previousReceivedBytes != 0 {

            let download =
            receivedBytes - previousReceivedBytes

            let upload =
            sentBytes - previousSentBytes

            DispatchQueue.main.async {
                self.downloadSpeed =
                self.formatSpeed(download)

                self.uploadSpeed =
                self.formatSpeed(upload)
            }
        }
        
        DispatchQueue.main.async {

            self.totalDownload =
            self.formatBytes(receivedBytes)

            self.totalUpload =
            self.formatBytes(sentBytes)
        }

        previousReceivedBytes = receivedBytes

        previousSentBytes = sentBytes
    }


    // MARK: - Format Speed
    private func formatSpeed(
        _ bytes: UInt64
    ) -> String {

        let formatter = ByteCountFormatter()

        formatter.allowedUnits =
        [
            .useKB,
            .useMB,
            .useGB
        ]

        formatter.countStyle = .binary

        return formatter.string(
            fromByteCount: Int64(bytes)
        ) + "/s"

    }

    // MARK: - Format Bytes

    private func formatBytes(
        _ bytes: UInt64
    ) -> String {

        let formatter = ByteCountFormatter()

        formatter.allowedUnits =
        [
            .useKB,
            .useMB,
            .useGB,
            .useTB
        ]

        formatter.countStyle = .binary

        return formatter.string(
            fromByteCount: Int64(bytes)
        )

    }

    // MARK: - Current Connection Type

    private func currentConnectionType() -> String {

        let path = monitor.currentPath

        if path.usesInterfaceType(.wifi) {
            return "WiFi"
        }

        if path.usesInterfaceType(.cellular) {
            return "Cellular"
        }

        if path.status == .satisfied {
            return "Connected"
        }

        return "No Network"
    }


    // MARK: - Public IP

    private func fetchPublicIP() {

        guard let url =
                URL(
                    string:
                    "https://api.ipify.org?format=text"
                )
        else {
            return
        }

        URLSession.shared.dataTask(
            with: url
        ) { data, _, error in

            guard error == nil,

                  let data,

                  let ip =
                    String(
                        data: data,
                        encoding: .utf8
                    )
            else {
                return
            }

            DispatchQueue.main.async {
                self.publicIPAddress = ip
            }
        }
        .resume()

    }


    // MARK: - VPN Detection
    private func checkVPN() {

        let interface =
        IPAddressHelper.getActiveInterface()
        ?? ""

        if interface.hasPrefix("utun") || interface.hasPrefix("ppp") || interface.hasPrefix("ipsec") {

            vpnStatus = "Connected"
        }
        else {
            vpnStatus = "Not Connected"
        }

    }


    // MARK: - Timestamp

    private func updateTimestamp() {
        let formatter = DateFormatter()

        formatter.timeStyle = .medium

        lastUpdated =
        formatter.string(
            from: Date()
        )

    }


    // MARK: - SSID

    private func fetchSSID() -> String {

        guard let interfaces =
                CNCopySupportedInterfaces()
                as? [String]
        else {
            return "Unavailable"
        }

        for interface in interfaces {

            if let dict =
                CNCopyCurrentNetworkInfo(
                    interface as CFString
                )
                as NSDictionary?

            {
                if let ssid =
                    dict[
                        kCNNetworkInfoKeySSID as String
                    ]
                    as? String {
                    return ssid
                }
            }
        }

        return "Unavailable"

    }


    @objc
    private func refreshSSID() {
        DispatchQueue.main.async {
            self.ssid =
            self.fetchSSID()
            self.updateTimestamp()
        }
    }
}

//
//  IPAddressHelper.swift
//  DeviceNetworkMonitor
//
//  Created by Pravin on 08/07/2026.
//

import Foundation

class IPAddressHelper {

    // MARK: - IPv4 Address

    static func getIPv4Address() -> String? {

        return getIPAddress(for: AF_INET)

    }

    // MARK: - IPv6 Address

    static func getIPv6Address() -> String? {

        return getIPAddress(for: AF_INET6)

    }

    // MARK: - Interface Name

    static func getActiveInterface() -> String? {

        var ifaddr: UnsafeMutablePointer<ifaddrs>?

        defer {
            if ifaddr != nil {
                freeifaddrs(ifaddr)
            }
        }

        guard getifaddrs(&ifaddr) == 0 else {
            return nil
        }

        var ptr = ifaddr

        while ptr != nil {

            defer {
                ptr = ptr?.pointee.ifa_next
            }

            let interface = ptr!.pointee

            let flags = Int32(interface.ifa_flags)

            let isRunning = (flags & IFF_UP) == IFF_UP
            let isLoopback = (flags & IFF_LOOPBACK) == IFF_LOOPBACK

            guard isRunning && !isLoopback else {
                continue
            }

            let name = String(cString: interface.ifa_name)

            if name == "en0" ||
                name == "pdp_ip0" ||
                name.hasPrefix("utun") {

                return name

            }

        }

        return nil

    }

    // MARK: - Private

    private static func getIPAddress(for family: Int32) -> String? {

        var address: String?

        var ifaddr: UnsafeMutablePointer<ifaddrs>?

        defer {
            if ifaddr != nil {
                freeifaddrs(ifaddr)
            }
        }

        guard getifaddrs(&ifaddr) == 0 else {

            return nil

        }

        var ptr = ifaddr

        while ptr != nil {

            defer {
                ptr = ptr?.pointee.ifa_next
            }

            let interface = ptr!.pointee

            let addrFamily = interface.ifa_addr.pointee.sa_family

            guard addrFamily == UInt8(family) else {

                continue

            }

            let flags = Int32(interface.ifa_flags)

            let isRunning = (flags & IFF_UP) == IFF_UP
            let isLoopback = (flags & IFF_LOOPBACK) == IFF_LOOPBACK

            guard isRunning && !isLoopback else {

                continue

            }

            let name = String(cString: interface.ifa_name)

            guard name == "en0" ||
                    name == "pdp_ip0" ||
                    name.hasPrefix("utun") else {

                continue

            }

            var hostname = [CChar](repeating: 0,
                                   count: Int(NI_MAXHOST))

            let result = getnameinfo(
                interface.ifa_addr,
                socklen_t(interface.ifa_addr.pointee.sa_len),
                &hostname,
                socklen_t(hostname.count),
                nil,
                0,
                NI_NUMERICHOST
            )

            if result == 0 {

                address = String(cString: hostname)

                break

            }

        }

        return address

    }

}

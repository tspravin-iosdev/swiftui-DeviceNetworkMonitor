//
//  DeviceInfo.swift
//  DeviceNetworkMonitor
//
//  Created by Pravin on 08/07/2026.
//


import UIKit

class DeviceInfo {

    // MARK: - Device

    static var deviceName: String {
        UIDevice.current.name
    }
    
    static var hostName: String {

        var hostname = ProcessInfo.processInfo.hostName

        if hostname.hasSuffix(".local") {
            hostname.removeLast(".local".count)
        }

        if hostname.isEmpty {
            hostname = UIDevice.current.name
        }

        return hostname
    }

    static var systemName: String {
        UIDevice.current.systemName
    }

    static var systemVersion: String {
        UIDevice.current.systemVersion
    }

    // MARK: - Model Identifier

    static var modelIdentifier: String {

        var systemInfo = utsname()
        uname(&systemInfo)

        return withUnsafePointer(to: &systemInfo.machine) {
            $0.withMemoryRebound(to: CChar.self, capacity: 1) {
                String(cString: $0)
            }
        }

    }

    // MARK: - Human Readable Model
    
    static var modelName: String {

        let identifier = modelIdentifier
        
        let models: [String: String] = [

            // MARK: - iPhone 6 Series
            "iPhone7,2": "iPhone 6",
            "iPhone7,1": "iPhone 6 Plus",

            // MARK: - iPhone 6s Series
            "iPhone8,1": "iPhone 6s",
            "iPhone8,2": "iPhone 6s Plus",

            // MARK: - iPhone SE (1st Generation)
            "iPhone8,4": "iPhone SE (1st generation)",

            // MARK: - iPhone 7 Series
            "iPhone9,1": "iPhone 7",
            "iPhone9,3": "iPhone 7",
            "iPhone9,2": "iPhone 7 Plus",
            "iPhone9,4": "iPhone 7 Plus",

            // MARK: - iPhone 8 Series
            "iPhone10,1": "iPhone 8",
            "iPhone10,4": "iPhone 8",
            "iPhone10,2": "iPhone 8 Plus",
            "iPhone10,5": "iPhone 8 Plus",

            // MARK: - iPhone X
            "iPhone10,3": "iPhone X",
            "iPhone10,6": "iPhone X",

            // MARK: - iPhone XS Series
            "iPhone11,2": "iPhone XS",
            "iPhone11,4": "iPhone XS Max",
            "iPhone11,6": "iPhone XS Max",
            "iPhone11,8": "iPhone XR",
            
            // MARK: - iPhone 11 Series
            "iPhone12,1": "iPhone 11",
            "iPhone12,3": "iPhone 11 Pro",
            "iPhone12,5": "iPhone 11 Pro Max",

            // MARK: - iPhone SE
            "iPhone12,8": "iPhone SE (2nd generation)",
            "iPhone14,6": "iPhone SE (3rd generation)",

            // MARK: - iPhone 12 Series
            "iPhone13,1": "iPhone 12 mini",
            "iPhone13,2": "iPhone 12",
            "iPhone13,3": "iPhone 12 Pro",
            "iPhone13,4": "iPhone 12 Pro Max",

            // MARK: - iPhone 13 Series
            "iPhone14,4": "iPhone 13 mini",
            "iPhone14,5": "iPhone 13",
            "iPhone14,2": "iPhone 13 Pro",
            "iPhone14,3": "iPhone 13 Pro Max",

            // MARK: - iPhone 14 Series
            "iPhone14,7": "iPhone 14",
            "iPhone14,8": "iPhone 14 Plus",
            "iPhone15,2": "iPhone 14 Pro",
            "iPhone15,3": "iPhone 14 Pro Max",

            // MARK: - iPhone 15 Series
            "iPhone15,4": "iPhone 15",
            "iPhone15,5": "iPhone 15 Plus",
            "iPhone16,1": "iPhone 15 Pro",
            "iPhone16,2": "iPhone 15 Pro Max",

            // MARK: - iPhone 16 Series
            "iPhone17,3": "iPhone 16",
            "iPhone17,4": "iPhone 16 Plus",
            "iPhone17,1": "iPhone 16 Pro",
            "iPhone17,2": "iPhone 16 Pro Max",

            // MARK: - iPad (5th Generation)
            "iPad6,11": "iPad (5th generation)",
            "iPad6,12": "iPad (5th generation)",

            // MARK: - iPad (6th Generation)
            "iPad7,5": "iPad (6th generation)",
            "iPad7,6": "iPad (6th generation)",

            // MARK: - iPad (7th Generation)
            "iPad7,11": "iPad (7th generation)",
            "iPad7,12": "iPad (7th generation)",

            // MARK: - iPad (8th Generation)
            "iPad11,6": "iPad (8th generation)",
            "iPad11,7": "iPad (8th generation)",
            
            // MARK: - iPad (9th Generation)
            "iPad12,1": "iPad (9th generation)",
            "iPad12,2": "iPad (9th generation)",

            // MARK: - iPad (10th Generation)
            "iPad13,18": "iPad (10th generation)",
            "iPad13,19": "iPad (10th generation)",

            // MARK: - iPad (A16)
            "iPad15,7": "iPad (A16)",
            "iPad15,8": "iPad (A16)",
            
            // MARK: - iPad mini (4th Generation)
            "iPad5,1": "iPad mini 4",
            "iPad5,2": "iPad mini 4",

            // MARK: - iPad mini (5th Generation)
            "iPad11,1": "iPad mini (5th generation)",
            "iPad11,2": "iPad mini (5th generation)",

            // MARK: - iPad mini (6th Generation)
            "iPad14,1": "iPad mini (6th generation)",
            "iPad14,2": "iPad mini (6th generation)",

            // MARK: - iPad mini (A17 Pro)
            "iPad16,1": "iPad mini (A17 Pro)",
            "iPad16,2": "iPad mini (A17 Pro)",

            // MARK: - iPad Air 2
            "iPad5,3": "iPad Air 2",
            "iPad5,4": "iPad Air 2",

            // MARK: - iPad Air (3rd Generation)
            "iPad11,3": "iPad Air (3rd generation)",
            "iPad11,4": "iPad Air (3rd generation)",
            
            // MARK: - iPad Air (4th Generation)
            "iPad13,1": "iPad Air (4th generation)",
            "iPad13,2": "iPad Air (4th generation)",

            // MARK: - iPad Air (5th Generation)
            "iPad13,16": "iPad Air (5th generation)",
            "iPad13,17": "iPad Air (5th generation)",

            // MARK: - iPad Air 11-inch (M2)
            "iPad14,8": "iPad Air 11-inch (M2)",
            "iPad14,9": "iPad Air 11-inch (M2)",

            // MARK: - iPad Air 13-inch (M2)
            "iPad14,10": "iPad Air 13-inch (M2)",
            "iPad14,11": "iPad Air 13-inch (M2)",

            // MARK: - iPad Air 11-inch (M3)
            "iPad15,3": "iPad Air 11-inch (M3)",
            "iPad15,4": "iPad Air 11-inch (M3)",

            // MARK: - iPad Air 13-inch (M3)
            "iPad15,5": "iPad Air 13-inch (M3)",
            "iPad15,6": "iPad Air 13-inch (M3)",

            // MARK: - iPad Pro 9.7-inch
            "iPad6,3": "iPad Pro 9.7-inch",
            "iPad6,4": "iPad Pro 9.7-inch",

            // MARK: - iPad Pro 12.9-inch
            "iPad6,7": "iPad Pro 12.9-inch",
            "iPad6,8": "iPad Pro 12.9-inch",

            // MARK: - iPad Pro 10.5-inch
            "iPad7,3": "iPad Pro 10.5-inch",
            "iPad7,4": "iPad Pro 10.5-inch",

            // MARK: - iPad Pro 12.9-inch (2nd Generation)
            "iPad7,1": "iPad Pro 12.9-inch (2nd generation)",
            "iPad7,2": "iPad Pro 12.9-inch (2nd generation)",

            // MARK: - iPad Pro 11-inch (1st Generation)
            "iPad8,1": "iPad Pro 11-inch",
            "iPad8,2": "iPad Pro 11-inch",
            "iPad8,3": "iPad Pro 11-inch",
            "iPad8,4": "iPad Pro 11-inch",

            // MARK: - iPad Pro 12.9-inch (3rd Generation)
            "iPad8,5": "iPad Pro 12.9-inch (3rd generation)",
            "iPad8,6": "iPad Pro 12.9-inch (3rd generation)",
            "iPad8,7": "iPad Pro 12.9-inch (3rd generation)",
            "iPad8,8": "iPad Pro 12.9-inch (3rd generation)",
            
            // MARK: - iPad Pro 11-inch (2nd Generation)
            "iPad8,9": "iPad Pro 11-inch (2nd generation)",
            "iPad8,10": "iPad Pro 11-inch (2nd generation)",

            // MARK: - iPad Pro 12.9-inch (4th Generation)
            "iPad8,11": "iPad Pro 12.9-inch (4th generation)",
            "iPad8,12": "iPad Pro 12.9-inch (4th generation)",

            // MARK: - iPad Pro 11-inch (3rd Generation, M1)
            "iPad13,4": "iPad Pro 11-inch (3rd generation)",
            "iPad13,5": "iPad Pro 11-inch (3rd generation)",
            "iPad13,6": "iPad Pro 11-inch (3rd generation)",
            "iPad13,7": "iPad Pro 11-inch (3rd generation)",

            // MARK: - iPad Pro 12.9-inch (5th Generation, M1)
            "iPad13,8": "iPad Pro 12.9-inch (5th generation)",
            "iPad13,9": "iPad Pro 12.9-inch (5th generation)",
            "iPad13,10": "iPad Pro 12.9-inch (5th generation)",
            "iPad13,11": "iPad Pro 12.9-inch (5th generation)",

            // MARK: - iPad Pro 11-inch (4th Generation, M2)
            "iPad14,3": "iPad Pro 11-inch (4th generation)",
            "iPad14,4": "iPad Pro 11-inch (4th generation)",

            // MARK: - iPad Pro 12.9-inch (6th Generation, M2)
            "iPad14,5": "iPad Pro 12.9-inch (6th generation)",
            "iPad14,6": "iPad Pro 12.9-inch (6th generation)",

            // MARK: - iPad Pro 11-inch (M4)
            "iPad16,3": "iPad Pro 11-inch (M4)",
            "iPad16,4": "iPad Pro 11-inch (M4)",

            // MARK: - iPad Pro 13-inch (M4)
            "iPad16,5": "iPad Pro 13-inch (M4)",
            "iPad16,6": "iPad Pro 13-inch (M4)",

            // MARK: - Simulator
            "i386": "Simulator",
            "x86_64": "Simulator",
            "arm64": "Simulator"
        ]

        return models[identifier] ?? identifier

    }

    // MARK: - Battery

    static var batteryLevel: String {

        UIDevice.current.isBatteryMonitoringEnabled = true

        let level = UIDevice.current.batteryLevel

        if level < 0 {
            return "Unknown"
        }

        return "\(Int(level * 100))%"
    }

    static var batteryState: String {

        UIDevice.current.isBatteryMonitoringEnabled = true

        switch UIDevice.current.batteryState {

        case .charging:
            return "Charging"

        case .full:
            return "Full"

        case .unplugged:
            return "Unplugged"

        default:
            return "Unknown"

        }

    }

    // MARK: - Storage

    static var totalStorage: String {

        storageInfo().total

    }

    static var usedStorage: String {

        storageInfo().used

    }

    static var freeStorage: String {

        storageInfo().free

    }

    private static func storageInfo()
    -> (total: String, used: String, free: String) {

        do {

            let attributes = try FileManager.default.attributesOfFileSystem(
                forPath: NSHomeDirectory()
            )

            let total = attributes[.systemSize] as? NSNumber ?? 0
            let free = attributes[.systemFreeSize] as? NSNumber ?? 0

            let used = total.int64Value - free.int64Value

            return (
                ByteCountFormatter.string(
                    fromByteCount: total.int64Value,
                    countStyle: .file
                ),
                ByteCountFormatter.string(
                    fromByteCount: used,
                    countStyle: .file
                ),
                ByteCountFormatter.string(
                    fromByteCount: free.int64Value,
                    countStyle: .file
                )
            )

        }
        catch {

            return ("Unknown", "Unknown", "Unknown")

        }

    }

    // MARK: - Uptime

    static var uptime: String {

        let interval = ProcessInfo.processInfo.systemUptime

        let days = Int(interval) / 86400
        let hours = (Int(interval) % 86400) / 3600
        let minutes = (Int(interval) % 3600) / 60

        if days > 0 {
            return "\(days)d \(hours)h \(minutes)m"
        }

        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }

        return "\(minutes)m"

    }

}

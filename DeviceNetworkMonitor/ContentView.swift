//
//  ContentView.swift
//  DeviceNetworkMonitor
//
//  Created by Pravin on 08/07/2026.
//


import SwiftUI

struct ContentView: View {

    @StateObject private var locationService = LocationService()
    @StateObject private var networkService = NetworkService()
    @StateObject private var bluetoothService = BluetoothService()
    
    private func refreshData() {
        locationService.refresh()
        networkService.refresh()
        bluetoothService.refresh()
    }

    var body: some View {

        NavigationView {

            ScrollView {

                VStack(spacing: 20) {

                    InfoCard(title: "📱 Device") {

                        InfoRow(title: "Device Name",
                                value: DeviceInfo.deviceName)

                        Divider()
                        
                        InfoRow(title: "Host Name",
                                value: DeviceInfo.hostName)
                        
                        Divider()

                        InfoRow(title: "Model",
                                value: DeviceInfo.modelName)

                        Divider()
                        
                        InfoRow(title: "Model Identifier",
                                value: DeviceInfo.modelIdentifier)

                        Divider()

                        InfoRow(title: "System",
                                value: DeviceInfo.systemName)

                        Divider()

                        InfoRow(title: "Version",
                                value: DeviceInfo.systemVersion)

                        Divider()

                        InfoRow(title: "Battery",
                                value: DeviceInfo.batteryLevel)
                        Divider()
                        

                        InfoRow(title: "Battery State",
                                value: DeviceInfo.batteryState)

                        Divider()

                        InfoRow(title: "Storage Total",
                                value: DeviceInfo.totalStorage)

                        Divider()

                        InfoRow(title: "Storage Used",
                                value: DeviceInfo.usedStorage)

                        Divider()

                        InfoRow(title: "Storage Free",
                                value: DeviceInfo.freeStorage)

                        Divider()

                        InfoRow(title: "Uptime",
                                value: DeviceInfo.uptime)

                    }

                    InfoCard(title: "🌐 Network") {

                        InfoRow(title: "Connection",
                                value: networkService.connectionType)

                        Divider()

                        InfoRow(title: "SSID",
                                value: networkService.ssid)

                        Divider()
                        
                        InfoRow(title: "IPv4",
                                value: IPAddressHelper.getIPv4Address() ?? "Unavailable")

                        Divider()

                        InfoRow(title: "IPv6",
                                value: IPAddressHelper.getIPv6Address() ?? "Unavailable")

                        Divider()

                        InfoRow(title: "Interface",
                                value: IPAddressHelper.getActiveInterface() ?? "Unknown")
                        Divider()
                        
                        InfoRow(title: "Public IP",
                                value: networkService.publicIPAddress)

                        Divider()
                        
                        InfoRow(
                            title: "Download Speed",
                            value: networkService.downloadSpeed
                        )

                        Divider()

                        InfoRow(
                            title: "Upload Speed",
                            value: networkService.uploadSpeed
                        )

                        Divider()

                        InfoRow(
                            title: "Total Download",
                            value: networkService.totalDownload
                        )

                        Divider()

                        InfoRow(
                            title: "Total Upload",
                            value: networkService.totalUpload
                        )

                        Divider()
                        
                        InfoRow(title: "VPN",
                                value: networkService.vpnStatus)

                        Divider()

                        InfoRow(title: "Last Updated",
                                value: networkService.lastUpdated)

                    }
                    
                    InfoCard(title: "🔵 Bluetooth") {

                        InfoRow(title: "Status",
                                value: bluetoothService.bluetoothStatus)

                        Divider()

                        InfoRow(title: "Authorization",
                                value: bluetoothService.authorizationStatus)

                        Divider()

                        InfoRow(title: "Scanning",
                                value: bluetoothService.isScanning ? "Yes" : "No")

                        Divider()

                        InfoRow(title: "Nearby Devices",
                                value: "\(bluetoothService.nearbyDevicesCount)")

                        if !bluetoothService.nearbyDevices.isEmpty {

                            Divider()

                            VStack(alignment: .leading,
                                   spacing: 8) {

                                Text("Discovered Devices")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)

                                ForEach(bluetoothService.nearbyDevices,
                                        id: \.self) { device in

                                    HStack {

                                        Image(systemName: "dot.radiowaves.left.and.right")

                                        Text(device)

                                    }

                                }

                            }

                        }

                    }

                    InfoCard(title: "📍 Location") {

                        InfoRow(title: "Permission",
                                value: locationService.authorizationStatus)

                        Divider()

                        InfoRow(title: "Latitude",
                                value: locationService.latitude)

                        Divider()

                        InfoRow(title: "Longitude",
                                value: locationService.longitude)
                        Divider()

                        InfoRow(title: "Country",
                                value: locationService.country)

                        Divider()

                        InfoRow(title: "State",
                                value: locationService.state)

                        Divider()

                        InfoRow(title: "City",
                                value: locationService.city)

                        Divider()

                        InfoRow(title: "Area",
                                value: locationService.area)

                        Divider()

                        InfoRow(title: "Postal Code",
                                value: locationService.postalCode)

                        Divider()

                        InfoRow(title: "Altitude",
                                value: locationService.altitude)

                        Divider()

                        InfoRow(title: "Accuracy",
                                value: locationService.horizontalAccuracy)

                        Divider()

                        InfoRow(title: "Speed",
                                value: locationService.speed)

                        Divider()

                        InfoRow(title: "Last Updated",
                                value: locationService.lastUpdated)

                    }
                    
                    
                    InfoCard(title: "🗺️ Current Location") {

                        if let lat = Double(locationService.latitude),
                           let lon = Double(locationService.longitude) {

                            LocationMapView(
                                latitude: lat,
                                longitude: lon,
                                accuracy: locationService.horizontalAccuracyValue
                            )
                            .frame(height: 300)
                            .cornerRadius(20)
                             
                            .frame(height: 300)
                            .cornerRadius(15)

                        } else {

                            Text("Waiting for location...")
                                .foregroundColor(.secondary)

                        }

                    }

                }
                .padding()
                .frame(maxWidth: 700)
                .frame(maxWidth: .infinity)

            }
            .navigationBarTitle("Device Monitor", displayMode: .inline)
            .navigationBarItems(
                trailing:
                    Button(action: {

                        refreshData()

                    }) {

                        Image(systemName: "arrow.clockwise")

                    }
            )
            .background(Color(.systemGroupedBackground))
            .onAppear {

                locationService.requestPermission()
                networkService.startMonitoring()
                bluetoothService.refresh()
                refreshData()

            }

        }
        .navigationViewStyle(StackNavigationViewStyle())

    }

}

struct InfoCard<Content: View>: View {

    let title: String

    let content: Content

    init(title: String,
         @ViewBuilder content: () -> Content) {

        self.title = title
        self.content = content()

    }

    var body: some View {

        VStack(alignment: .leading, spacing: 15) {

            Text(title)
                .font(.headline)

            content

        }
        .padding()
        .frame(maxWidth: .infinity,
               alignment: .leading)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(18)
        .shadow(color: Color.black.opacity(0.08),
                radius: 5,
                x: 0,
                y: 2)

    }

}

struct InfoRow: View {

    let title: String
    let value: String

    var body: some View {

        HStack(alignment: .top) {

            Text(title)
                .fontWeight(.medium)

            Spacer(minLength: 20)

            Text(value)
                .foregroundColor(.secondary)
                .font(.system(.body,
                              design: .monospaced))
                .multilineTextAlignment(.trailing)

        }

    }

}

struct ContentView_Previews: PreviewProvider {

    static var previews: some View {
        ContentView()
    }

}

//
//  LocationService.swift
//  DeviceNetworkMonitor
//
//  Created by Pravin on 08/07/2026.
//

import Foundation
import Combine
import CoreLocation

class LocationService: NSObject,
                       ObservableObject,
                       CLLocationManagerDelegate {

    private let manager = CLLocationManager()
    private let geocoder = CLGeocoder()

    // MARK: - Coordinates

    @Published var latitude = "Unknown"
    @Published var longitude = "Unknown"

    // MARK: - Permission

    @Published var authorizationStatus = "Unknown"

    // MARK: - Address

    @Published var country = "Unknown"
    @Published var state = "Unknown"
    @Published var city = "Unknown"
    @Published var area = "Unknown"
    @Published var postalCode = "Unknown"

    // MARK: - GPS Details

    @Published var altitude = "Unknown"
    @Published var horizontalAccuracy = "Unknown"
    @Published var horizontalAccuracyValue: CLLocationDistance = 0
    @Published var speed = "Unknown"

    // MARK: - Timestamp

    @Published var lastUpdated = "-"

    override init() {

        super.init()

        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.distanceFilter = 10

    }

    // MARK: - Permission

    func requestPermission() {

        manager.requestWhenInUseAuthorization()

    }

    // MARK: - Refresh

    func refresh() {

        guard manager.authorizationStatus == .authorizedAlways ||
              manager.authorizationStatus == .authorizedWhenInUse else {

            return

        }

        manager.requestLocation()
        //manager.startUpdatingLocation()

    }

    // MARK: - Authorization

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {

        switch manager.authorizationStatus {

        case .authorizedAlways,
             .authorizedWhenInUse:

            authorizationStatus = "Authorized"

            manager.startUpdatingLocation()

            NotificationCenter.default.post(
                name: .locationAuthorizationGranted,
                object: nil
            )

        case .denied:

            authorizationStatus = "Denied"

        case .restricted:

            authorizationStatus = "Restricted"

        case .notDetermined:

            authorizationStatus = "Not Determined"

        @unknown default:

            authorizationStatus = "Unknown"

        }

    }

    // MARK: - Location Updates

    func locationManager(_ manager: CLLocationManager,
                         didUpdateLocations locations: [CLLocation]) {

        guard let location = locations.last else {

            return

        }

        latitude = String(format: "%.6f",
                          location.coordinate.latitude)

        longitude = String(format: "%.6f",
                           location.coordinate.longitude)

        altitude = String(format: "%.2f m",
                          location.altitude)

        horizontalAccuracyValue = location.horizontalAccuracy

        horizontalAccuracy = String(
            format: "%.2f m",
            location.horizontalAccuracy
        )

        // Speed
        if location.speed < 0 {
            speed = "Not Available"
        } else if location.speed < 0.5 {
            speed = "0.00 km/h"
        } else {
            let kmph = location.speed * 3.6
            speed = String(format: "%.2f km/h", kmph)
        }

        let formatter = DateFormatter()

        formatter.dateStyle = .medium
        formatter.timeStyle = .medium

        //lastUpdated = formatter.string(from: location.timestamp)
        lastUpdated = formatter.string(from: Date())

        reverseGeocode(location)

    }

    // MARK: - Reverse Geocoding

    private func reverseGeocode(_ location: CLLocation) {

        geocoder.cancelGeocode()

        geocoder.reverseGeocodeLocation(location) { placemarks, error in

            guard error == nil,
                  let place = placemarks?.first else {
                return
            }

            DispatchQueue.main.async {
                self.country = place.country ?? "Unknown"
                self.state = place.administrativeArea ?? "Unknown"
                self.city = place.locality ??
                            place.subAdministrativeArea ??
                            "Unknown"
                self.area = place.subLocality ?? "Unknown"
                self.postalCode = place.postalCode ?? "Unknown"

            }

        }

    }

    // MARK: - Error

    func locationManager(_ manager: CLLocationManager,
                         didFailWithError error: Error) {

        print("Location Error: \(error.localizedDescription)")

    }

}

extension Notification.Name {

    static let locationAuthorizationGranted =
        Notification.Name("locationAuthorizationGranted")

}

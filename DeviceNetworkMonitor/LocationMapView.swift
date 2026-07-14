//
//  LocationMapView.swift
//  DeviceNetworkMonitor
//
//  Created by Pravin on 09/07/2026.
//

import SwiftUI
import MapKit

struct LocationMapView: UIViewRepresentable {

    let latitude: Double
    let longitude: Double
    let accuracy: CLLocationDistance

    func makeUIView(context: Context) -> MKMapView {

        let map = MKMapView()

        map.showsUserLocation = true

        map.mapType = .standard

        return map

    }

    func updateUIView(_ map: MKMapView,
                      context: Context) {

        let coordinate = CLLocationCoordinate2D(
            latitude: latitude,
            longitude: longitude
        )

        map.removeAnnotations(map.annotations)

        map.removeOverlays(map.overlays)

        let annotation = MKPointAnnotation()

        annotation.coordinate = coordinate

        annotation.title = "Current Location"

        map.addAnnotation(annotation)

        let circle = MKCircle(
            center: coordinate,
            radius: accuracy
        )

        map.addOverlay(circle)

        let region = MKCoordinateRegion(
            center: coordinate,
            latitudinalMeters: max(accuracy * 8, 500),
            longitudinalMeters: max(accuracy * 8, 500)
        )

        map.setRegion(region,
                      animated: true)

        map.delegate = context.coordinator

    }

    func makeCoordinator() -> Coordinator {

        Coordinator()

    }

    class Coordinator: NSObject,
                       MKMapViewDelegate {

        func mapView(_ mapView: MKMapView,
                     rendererFor overlay: MKOverlay)
        -> MKOverlayRenderer {

            guard let circle = overlay as? MKCircle else {

                return MKOverlayRenderer()

            }

            let renderer = MKCircleRenderer(circle: circle)

            renderer.fillColor = UIColor.systemBlue.withAlphaComponent(0.2)

            renderer.strokeColor = UIColor.systemBlue

            renderer.lineWidth = 2

            return renderer

        }

    }

}

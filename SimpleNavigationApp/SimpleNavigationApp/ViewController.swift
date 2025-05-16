//
//  ViewController.swift
//  SimpleNavigationApp
//
//  Created by Akira Murao on 2025/02/20.
//

import UIKit
import MapboxDirections
import MapboxCoreNavigation
import MapboxMaps
import MapboxNavigation
import CoreLocation

class ViewController: UIViewController {
    
    //let mapbox = CLLocationCoordinate2D(latitude: 38.9131752, longitude: -77.0324047)
    //let mapbox = CLLocationCoordinate2D(latitude: 35.665558956725086, longitude: 139.37010151687096)
    
    //let whiteHouse = CLLocationCoordinate2D(latitude: 38.8977, longitude: -77.0365)
    //let whiteHouse = CLLocationCoordinate2D(latitude: 35.67085655082235, longitude: 139.45916492910555)
    let tokyo = CLLocationCoordinate2D(latitude: 35.68026236445641, longitude: 139.76920415134512)
    let nagoya = CLLocationCoordinate2D(latitude: 35.18063363641221, longitude: 136.89983179001408)
    
    internal var mapView: MapView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        let styleURI = StyleURI(rawValue: "mapbox://styles/mapbox/streets-v11")
        let mapInitOptions = MapInitOptions(styleURI: styleURI)
        mapView = MapView(frame: view.bounds, mapInitOptions: mapInitOptions)
        mapView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(mapView)
        
        mapView.mapboxMap.onNext(event: .mapLoaded) { _ in
            let camera = CameraOptions(center: self.tokyo, zoom: 12.0)
            self.mapView.mapboxMap.setCamera(to: camera)
            self.addPointAnnotations(coordinates: [self.tokyo, self.nagoya])
            self.calculateRoute()
        }
        
    }
    
    private func calculateRoute() {
                
        let origin = mapView.location.latestLocation?.coordinate ?? tokyo
        let originWaypoint = Waypoint(coordinate: origin, name: "user location")
        let destinationWaypoint = Waypoint(coordinate: nagoya, name: "Nagoya")
        
        // Set options
        let routeOptions = NavigationRouteOptions(waypoints: [originWaypoint, destinationWaypoint])
        
        // Request a route using MapboxDirections.swift
        Directions.shared.calculate(routeOptions) { [weak self] (session, result) in
            switch result {
            case .failure(let error):
                print(error.localizedDescription)
            case .success(let response):
                guard let self = self else { return }

                #if true
                // Pass the first generated route to the the NavigationViewController
                let viewController = NavigationViewController(for: response, routeIndex: 0, routeOptions: routeOptions)

                viewController.delegate = self
                viewController.modalPresentationStyle = .fullScreen
                self.present(viewController, animated: true, completion: nil)
                #else
                //self.fitBounds(coordinates: response.routes?.first?.shape?.coordinates)
                self.fitBounds(coordinates: [self.mapbox, self.whiteHouse])
                self.addLineAnnotation(for: response.routes?.first)
                #endif
            }
        }
    }
    
    private func addLineAnnotation(for route: Route?) {
        guard let coordinates = route?.shape?.coordinates else {
            return
        }
        
        var lineAnnotation = PolylineAnnotation(lineCoordinates: coordinates)
        
        lineAnnotation.lineColor = StyleColor(.purple)
        lineAnnotation.lineOpacity = 0.8
        lineAnnotation.lineWidth = 10.0
        
        let lineAnnnotationManager = mapView.annotations.makePolylineAnnotationManager()

        // Sync the annotation to the manager.
        lineAnnnotationManager.annotations = [lineAnnotation]
    }
    
    private func addPointAnnotations(coordinates: [CLLocationCoordinate2D]) {
        let pointAnnotationManager = mapView.annotations.makePointAnnotationManager()
        
    var annotations: [PointAnnotation] = []
        for coordinate in coordinates {
            var annotation = PointAnnotation(coordinate: coordinate)
            annotation.image = .init(image: UIImage(named: "red_pin")!, name: "red_pin")
            
            annotations.append(annotation)
        }
        
        pointAnnotationManager.annotations = annotations
    }
}

extension ViewController: NavigationViewControllerDelegate {
    
}

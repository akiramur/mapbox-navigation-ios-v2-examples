import CoreLocation
import UIKit
import MapboxCoreNavigation
import MapboxMaps

open class SimulatedRouteLocationProvider: NSObject, LocationProvider {
    /**
     Initializes the location provider with the given location manager.
     
     - parameter locationManager: A location manager that detects the user’s location as it changes.
     */
    public init(locationManager: SimulatedRouteLocationManager) {
        self.locationManager = locationManager
        self.locationProviderOptions = LocationOptions()
        
        super.init()
        locationManager.delegate = self
    }
    
    /**
     The location provider's delegate.
     */
    public weak var delegate: LocationProviderDelegate?
    
    // TODO: Consider replacing with public property.
    public func setDelegate(_ delegate: LocationProviderDelegate) {
        self.delegate = delegate
    }
    
    /**
     The location provider's location manager, which detects the user’s location as it changes.
     */
    public let locationManager: SimulatedRouteLocationManager

    public var locationProviderOptions: LocationOptions
    
    // MARK: Heading And Location Updates
    
    public var heading: CLHeading? {
        //return CLHeading()
        return locationManager.heading
    }
    
    public func startUpdatingLocation() {
        locationManager.startUpdatingLocation()
    }

    public func stopUpdatingLocation() {
        locationManager.stopUpdatingLocation()
    }

    public var headingOrientation: CLDeviceOrientation {
        get {
            locationManager.headingOrientation
        }
        set {
            locationManager.headingOrientation = newValue
        }
    }

    public func startUpdatingHeading() {
        locationManager.startUpdatingHeading()
    }

    public func stopUpdatingHeading() {
        locationManager.stopUpdatingHeading()
    }

    public func dismissHeadingCalibrationDisplay() {
        locationManager.dismissHeadingCalibrationDisplay()
    }
    
    // MARK: Authorization Process
    
    public var authorizationStatus: CLAuthorizationStatus {
        CLLocationManager.authorizationStatus()
    }

    public func requestAlwaysAuthorization() {
        locationManager.requestAlwaysAuthorization()
    }

    public func requestWhenInUseAuthorization() {
        locationManager.requestWhenInUseAuthorization()
    }
    
    public var accuracyAuthorization: CLAccuracyAuthorization {
        if #available(iOS 14.0, *) {
            return locationManager.accuracyAuthorization
        } else {
            return .fullAccuracy
        }
    }
    
    @available(iOS 14.0, *)
    public func requestTemporaryFullAccuracyAuthorization(withPurposeKey purposeKey: String) {
        // CLLocationManager.requestTemporaryFullAccuracyAuthorization(withPurposeKey:) was introduced in the iOS 14 SDK in Xcode 12, so Xcode 11 doesn’t recognize it.
        let requestTemporaryFullAccuracyAuthorization = Selector(("requestTemporaryFullAccuracyAuthorizationWithPurposeKey:" as NSString) as String)
        guard locationManager.responds(to: requestTemporaryFullAccuracyAuthorization) else {
            return
        }
        locationManager.perform(requestTemporaryFullAccuracyAuthorization, with: purposeKey)
    }
}

/*
extension SimulatedRouteLocationProvider: PassiveLocationManagerDelegate {
    @available(iOS 14.0, *)
    public func passiveLocationManagerDidChangeAuthorization(_ manager: PassiveLocationManager) {
        delegate?.locationProviderDidChangeAuthorization(self)
    }
    
    public func passiveLocationManager(_ manager: PassiveLocationManager, didUpdateLocation location: CLLocation, rawLocation: CLLocation) {
        delegate?.locationProvider(self, didUpdateLocations: [location])
    }
    
    public func passiveLocationManager(_ manager: PassiveLocationManager, didUpdateHeading newHeading: CLHeading) {
        delegate?.locationProvider(self, didUpdateHeading: newHeading)
    }
    
    public func passiveLocationManager(_ manager: PassiveLocationManager, didFailWithError error: Error) {
        delegate?.locationProvider(self, didFailWithError: error)
    }
}
*/
extension SimulatedRouteLocationProvider: CLLocationManagerDelegate {
    public func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        delegate?.locationProvider(self, didUpdateHeading: newHeading)
    }
    public func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        delegate?.locationProvider(self, didUpdateLocations: locations)
    }
}

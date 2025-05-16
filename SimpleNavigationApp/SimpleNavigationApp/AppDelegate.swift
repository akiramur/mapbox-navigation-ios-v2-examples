import UIKit
import MapboxDirections
import MapboxNavigation
import MapboxCoreNavigation
import CarPlay

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {
    
    weak var currentAppRootViewController: ViewController?
    
    var window: UIWindow?
    
    var _carPlayManager: Any? = nil
    var carPlayManager: CarPlayManager {
        if _carPlayManager == nil {
            #if false
            _carPlayManager = CarPlayManager(customRoutingProvider: MapboxRoutingProvider(.hybrid))
            #else
            NavigationSettings.shared.initialize(
                with: NavigationSettings.Values(
                    alternativeRouteDetectionStrategy: AlternativeRouteDetectionStrategy(
                        refreshesAfterPassingDeviation: true,
                        refreshesWhenNoAvailableAlternatives: .refreshesPeriodically(30)
                    )
                )
            )
            _carPlayManager = CarPlayManager(customRoutingProvider: MapboxRoutingProvider(.hybrid, settings: NavigationSettings.shared))
            #endif
        }
        
        return _carPlayManager as! CarPlayManager
    }
    
    var _carPlaySearchController: Any? = nil
    var carPlaySearchController: CarPlaySearchController {
        if _carPlaySearchController == nil {
            _carPlaySearchController = CarPlaySearchController()
        }
        
        return _carPlaySearchController as! CarPlaySearchController
    }
    
    // `CLLocationManager` instance, which is going to be used to create a location, which is used as a
    // hint when looking up the specified address in `CarPlaySearchController`.
    static let coarseLocationManager: CLLocationManager = {
        let coarseLocationManager = CLLocationManager()
        coarseLocationManager.desiredAccuracy = kCLLocationAccuracyThreeKilometers
        return coarseLocationManager
    }()
    
    var _recentSearchItems: [Any]? = nil
    var recentSearchItems: [CPListItem]? {
        get {
            _recentSearchItems as! [CPListItem]?
        }
        set {
            _recentSearchItems = newValue
        }
    }
    
    var recentItems: [RecentItem] = RecentItem.loadDefaults()
    var recentSearchText: String? = ""
        
    var locationProvider: SimulatedRouteLocationProvider!
    var simulatedLocationManager: SimulatedRouteLocationManager!
    
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let historyRecordingUrl = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("historyRecordings")
        _ = try? FileManager.default.createDirectory(at: historyRecordingUrl,
                                                     withIntermediateDirectories: true,
                                                     attributes: nil)

        PassiveLocationManager.historyDirectoryURL = historyRecordingUrl

        if isRunningTests() {
            if window == nil {
                window = UIWindow(frame: UIScreen.main.bounds)
            }
            window?.rootViewController = UIViewController()
        }
        
        listMapboxFrameworks()
        
        //----
        // let's set the current poistion here 31.985161209638754, 34.89374064306295
        let coordinates = [
            CLLocationCoordinate2D(latitude: 31.985161209638754, longitude: 34.89374064306295),
            CLLocationCoordinate2D(latitude: 31.987657664534375, longitude:34.8998566910912),
            CLLocationCoordinate2D(latitude: 31.988847345097884, longitude: 34.88828252892399)
        ]

            
        let simlulatedRouteOptions = NavigationRouteOptions(coordinates: coordinates)
        
        Directions.shared.calculate(simlulatedRouteOptions) { [weak self] (session, result) in
            switch result {
            case .failure(let error):
                print(error.localizedDescription)
            case .success(let response):
                guard let self = self else { return }
                
                guard let simulatedRoute = response.routes?.first else {return}
                print("simulatedRoute: \(simulatedRoute.description)")
                simulatedLocationManager = SimulatedRouteLocationManager(route: simulatedRoute)
                locationProvider = SimulatedRouteLocationProvider(locationManager: simulatedLocationManager)
            }
        }
        //----
        
        return true
    }

    private func isRunningTests() -> Bool {
        return NSClassFromString("XCTestCase") != nil
    }
    
    private func listMapboxFrameworks() {
        NSLog("Versions of linked Mapbox frameworks:")
        
        for framework in Bundle.allFrameworks {
            if let bundleIdentifier = framework.bundleIdentifier, bundleIdentifier.contains("mapbox") {
                let version = "CFBundleShortVersionString"
                NSLog("\(bundleIdentifier): \(framework.infoDictionary?[version] ?? "Unknown version")")
            }
        }
    }
}

// MARK: - UIWindowSceneDelegate methods

@available(iOS 13.0, *)
extension AppDelegate: UIWindowSceneDelegate {

    func application(_ application: UIApplication,
                     configurationForConnecting connectingSceneSession: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        if connectingSceneSession.role == .carTemplateApplication {
            return UISceneConfiguration(name: "ExampleCarPlayApplicationConfiguration", sessionRole: connectingSceneSession.role)
        }
        
        return UISceneConfiguration(name: "ExampleAppConfiguration", sessionRole: connectingSceneSession.role)
    }
}


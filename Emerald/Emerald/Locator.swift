// Locator.swift
import Foundation
import CoreLocation

final class Locator: NSObject, CLLocationManagerDelegate {
    static let shared = Locator()

    private let manager = CLLocationManager()
    private let geocoder = CLGeocoder()
    private var completion: ((Result<CLPlacemark, Error>) -> Void)?

    override private init() {
        super.init()
        manager.delegate = self
    }

    /// Request one location update and return a reverse–geocoded placemark.
    func requestOne(_ completion: @escaping (Result<CLPlacemark, Error>) -> Void) {
        self.completion = completion

        switch CLLocationManager.authorizationStatus() {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .denied, .restricted:
            completion(.failure(NSError(domain: "Locator", code: 1,
                                        userInfo: [NSLocalizedDescriptionKey: "Location permission denied"])))
            return
        default:
            break
        }
        manager.requestLocation()
    }

    // MARK: - CLLocationManagerDelegate

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.first else {
            completion?(.failure(NSError(domain: "Locator", code: 2,
                                         userInfo: [NSLocalizedDescriptionKey: "No location"])))
            completion = nil
            return
        }
        geocoder.reverseGeocodeLocation(loc) { [weak self] placemarks, error in
            if let error = error {
                self?.completion?(.failure(error))
            } else if let pm = placemarks?.first {
                self?.completion?(.success(pm))
            } else {
                self?.completion?(.failure(NSError(domain: "Locator", code: 3,
                                                   userInfo: [NSLocalizedDescriptionKey: "No placemark"])))
            }
            self?.completion = nil
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        completion?(.failure(error))
        completion = nil
    }
}


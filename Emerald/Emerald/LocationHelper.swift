import Foundation
import SwiftUI
import SwiftData
import CoreLocation
import Contacts

enum LocationHelper {
    @MainActor
    static func fillAddress(into client: Client, completion: @escaping () -> Void) {
        Locator.shared.requestOne { result in
            Task { @MainActor in
                switch result {
                case .success(let placemark):
                    let number  = placemark.subThoroughfare ?? ""
                    let street  = placemark.thoroughfare ?? ""
                    let line1   = [number, street].filter { !$0.isEmpty }.joined(separator: " ")

                    if !line1.isEmpty { client.street = line1 }
                    if let city  = placemark.locality           { client.city  = city  }
                    if let state = placemark.administrativeArea { client.state = state }
                    if let zip   = placemark.postalCode         { client.zip   = zip   }
                case .failure:
                    break
                }
                completion()
            }
        }
    }
}


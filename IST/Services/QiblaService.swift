//
//  QiblaService.swift
//  IST
//
//  Created by hamzamac on 4/22/26.
//

import Foundation
import CoreLocation

struct QiblaService {
    private static let kaabaLatitude = 21.4225
    private static let kaabaLongitude = 39.8262

    static func qiblaBearing(from location: CLLocationCoordinate2D) -> Double {
        let userLat = location.latitude.degreesToRadians
        let userLon = location.longitude.degreesToRadians
        let kaabaLat = kaabaLatitude.degreesToRadians
        let kaabaLon = kaabaLongitude.degreesToRadians

        let deltaLon = kaabaLon - userLon

        let y = sin(deltaLon)
        let x = cos(userLat) * tan(kaabaLat) - sin(userLat) * cos(deltaLon)

        var bearing = atan2(y, x).radiansToDegrees
        if bearing < 0 { bearing += 360 }

        return bearing
    }
}

private extension Double {
    var degreesToRadians: Double { self * .pi / 180 }
    var radiansToDegrees: Double { self * 180 / .pi }
}

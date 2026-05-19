//
//  QiblaViewModel.swift
//  IST
//
//  Created by hamzamac on 4/22/26.
//

import Foundation
import CoreLocation
import Combine

@MainActor
final class QiblaViewModel: ObservableObject {
    @Published var qiblaBearing: Double = 0
    @Published var relativeRotation: Double = 0
    @Published var statusText: String = "Finding Qibla..."
    @Published var distanceText: String = "--"

    func update(location: CLLocation?, heading: Double) {
        guard let location else {
            statusText = "Waiting for location..."
            return
        }

        let bearing = QiblaService.qiblaBearing(from: location.coordinate)
        qiblaBearing = bearing
        relativeRotation = bearing - heading

        statusText = directionText(for: relativeRotation)
        distanceText = coordinateText(for: location.coordinate)
    }

    private func directionText(for angle: Double) -> String {
        let normalized = normalizedAngle(angle)

        if abs(normalized) <= 10 {
            return "Facing Qibla"
        } else if normalized > 0 {
            return "Turn right \(Int(abs(normalized)))°"
        } else {
            return "Turn left \(Int(abs(normalized)))°"
        }
    }

    private func normalizedAngle(_ angle: Double) -> Double {
        var adjusted = angle.truncatingRemainder(dividingBy: 360)
        if adjusted > 180 { adjusted -= 360 }
        if adjusted < -180 { adjusted += 360 }
        return adjusted
    }

    private func coordinateText(for coordinate: CLLocationCoordinate2D) -> String {
        String(format: "Lat %.4f, Lon %.4f", coordinate.latitude, coordinate.longitude)
    }
}

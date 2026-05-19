//
//  PrayerTimeService.swift
//  IST
//
//  Created by hamzamac on 4/21/26.
//

import Foundation
import CoreLocation

enum PrayerServiceError: Error {
    case invalidURL
    case invalidResponse
}

final class PrayerTimeService {
    func fetchPrayerTimes(for location: CLLocation) async throws -> PrayerData {
        let now = Date()
        let formatter = DateFormatter()
        formatter.dateFormat = "dd-MM-yyyy"
        let dateString = formatter.string(from: now)

        var components = URLComponents(string: "https://api.aladhan.com/v1/timings/\(dateString)")
        components?.queryItems = [
            URLQueryItem(name: "latitude", value: "\(location.coordinate.latitude)"),
            URLQueryItem(name: "longitude", value: "\(location.coordinate.longitude)")
        ]

        guard let url = components?.url else {
            throw PrayerServiceError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              200..<300 ~= httpResponse.statusCode else {
            throw PrayerServiceError.invalidResponse
        }

        let decoded = try JSONDecoder().decode(PrayerTimesResponse.self, from: data)
        return decoded.data
    }
}

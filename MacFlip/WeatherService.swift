import CoreLocation
import Foundation

struct WeatherData: Equatable {
    let temperature: Int
}

@MainActor
final class WeatherService: ObservableObject {
    @Published private(set) var weather: WeatherData?
    @Published private(set) var isLoading = false

    private var lastFetchCoordinate: CLLocationCoordinate2D?
    private var lastFetchDate: Date?

    func fetchWeather(for coordinate: CLLocationCoordinate2D) async {
        if let last = lastFetchCoordinate,
           let date = lastFetchDate,
           abs(last.latitude - coordinate.latitude) < 0.01,
           abs(last.longitude - coordinate.longitude) < 0.01,
           Date().timeIntervalSince(date) < 600 {
            return
        }

        isLoading = true
        defer { isLoading = false }

        let lat = coordinate.latitude
        let lon = coordinate.longitude
        let urlString = "https://api.open-meteo.com/v1/forecast?latitude=\(lat)&longitude=\(lon)&current=temperature_2m&timezone=auto"

        guard let url = URL(string: urlString) else { return }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let response = try JSONDecoder().decode(OpenMeteoResponse.self, from: data)
            if let temp = response.current?.temperature2m {
                weather = WeatherData(temperature: Int(temp.rounded()))
                lastFetchCoordinate = coordinate
                lastFetchDate = Date()
            }
        } catch {
            // Keep previous value on failure.
        }
    }

    func fetchDefaultWeather() async {
        await fetchWeather(for: CLLocationCoordinate2D(latitude: 37.5665, longitude: 126.9780))
    }
}

private struct OpenMeteoResponse: Decodable {
    let current: CurrentWeather?

    struct CurrentWeather: Decodable {
        let temperature2m: Double

        enum CodingKeys: String, CodingKey {
            case temperature2m = "temperature_2m"
        }
    }
}

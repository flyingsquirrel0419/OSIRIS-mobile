import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

struct Quake: Identifiable, Sendable {
    let id: String
    let place: String
    let magnitude, latitude, longitude, depth: Double
    let time: Date
    let source: URL?

    static func load() async throws -> [Quake] {
        let url = URL(string: "https://earthquake.usgs.gov/earthquakes/feed/v1.0/summary/2.5_day.geojson")!
        let (data, response) = try await URLSession.shared.data(for: URLRequest(
            url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15
        ))
        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        return try decode(data)
    }

    static func decode(_ data: Data) throws -> [Quake] {
        struct Feed: Decodable {
            struct Feature: Decodable {
                struct Properties: Decodable {
                    let mag, time: Double?
                    let place, url: String?
                }
                struct Geometry: Decodable { let coordinates: [Double]? }
                let id: String?
                let properties: Properties?
                let geometry: Geometry?
            }
            let features: [Feature]
        }
        let feed = try JSONDecoder().decode(Feed.self, from: data)
        var events = [Quake]()
        var seen = Set<String>()
        for feature in feed.features {
            guard let id = feature.id, !id.isEmpty,
                  let p = feature.properties, let mag = p.mag, let ms = p.time,
                  let c = feature.geometry?.coordinates, c.count >= 3,
                  abs(c[0]) <= 180, abs(c[1]) <= 90, seen.insert(id).inserted else { continue }
            let link = p.url.flatMap { URL(string: $0) }
            events.append(Quake(id: id, place: p.place ?? "위치 미상", magnitude: mag,
                                latitude: c[1], longitude: c[0], depth: c[2],
                                time: Date(timeIntervalSince1970: ms / 1000),
                                source: link?.scheme == "https" && link?.host == "earthquake.usgs.gov" ? link : nil))
        }
        if !feed.features.isEmpty && events.isEmpty { throw URLError(.cannotParseResponse) }
        return events.sorted { $0.time > $1.time }
    }
}

import Foundation

@main
struct Check {
    static func main() async throws {
        let sample = """
        {"features":[
          {"id":"a","properties":{"mag":3.2,"time":1000},"geometry":{"coordinates":[129,37,10]}},
          {"id":"b","properties":{"mag":4,"time":2000},"geometry":{"coordinates":[-150,-27,6]}},
          {"id":"c","properties":{"mag":5,"time":3000},"geometry":{"coordinates":[0,99,3]}},
          {"id":"d","properties":{"mag":4,"time":4000},"geometry":{"coordinates":[]}}
        ]}
        """
        let results = try Quake.decode(Data(sample.utf8))
        precondition(results.map(\.id) == ["b","a"])
        precondition(results[1].latitude == 37 && results[1].longitude == 129)
        precondition(results[1].time.timeIntervalSince1970 == 1 && results[1].depth == 10)
        let empty = try Quake.decode(Data(#"{"features":[]}"#.utf8))
        precondition(empty.isEmpty)
        if CommandLine.arguments.contains("--live") {
            let events = try await Quake.load()
            print("USGS", events.count, events.first?.place ?? "No events")
        }
    }
}

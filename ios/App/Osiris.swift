import SwiftUI
import MapKit

@main
struct Osiris: App {
    @AppStorage("earthquakesOnly") private var earthquakesOnly = false

    var body: some Scene {
        WindowGroup {
            Group {
                if earthquakesOnly { Earthquakes() }
                else { Dashboard() }
            }.preferredColorScheme(.dark)
        }
    }
}

extension Quake {
    var coordinate: CLLocationCoordinate2D { .init(latitude: latitude, longitude: longitude) }
    var scale: String { String(format: "%.1f", magnitude) }
    var tint: Color { magnitude >= 5 ? .orange : .mint }
}

struct Earthquakes: View {
    @State private var events = [Quake]()
    @State private var selected: Quake?
    @State private var camera = MapCameraPosition.automatic
    @State private var loading = false
    @State private var failed = false
    @State private var updated: Date?

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Map(position: $camera) {
                    ForEach(events) { event in
                        Annotation(event.place, coordinate: event.coordinate) {
                            Button { selected = event } label: {
                                Text(event.scale).font(.caption.bold().monospacedDigit())
                                    .padding(7).background(event.tint, in: Circle())
                                    .foregroundStyle(.black).frame(width: 44, height: 44)
                            }.accessibilityLabel("규모 \(event.scale), \(event.place)")
                        }.annotationTitles(.hidden)
                    }
                }
                .mapStyle(.hybrid(elevation: .flat))
                .overlay(alignment: .topTrailing) {
                    Button { camera = .automatic } label: {
                        Image(systemName: "globe.asia.australia").frame(width: 44, height: 44)
                            .background(.regularMaterial, in: Circle())
                    }.accessibilityLabel("전체 보기").padding(8)
                }
                .containerRelativeFrame(.vertical) { height, _ in height * 0.43 }

                HStack {
                    Text("최근 24시간 · M2.5+").bold()
                    Spacer()
                    if loading { ProgressView() }
                    else if let updated {
                        Text(updated, style: .time)
                        Text("기준 · \(events.count)건")
                    }
                }.font(.subheadline).padding()
                if failed {
                    Button("새 데이터를 받지 못했습니다. 다시 시도") { Task { await refresh() } }
                        .padding(.bottom)
                }
                if events.isEmpty {
                    if !loading && !failed {
                        ContentUnavailableView("지진 기록 없음", systemImage: "waveform.path.ecg")
                    }
                    Spacer()
                } else {
                    List(events) { event in
                        Button { selected = event } label: {
                            HStack(spacing: 14) {
                                Text(event.scale).font(.title3.bold().monospacedDigit())
                                    .foregroundStyle(event.tint)
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(event.place).foregroundStyle(.primary)
                                    Text(event.time, style: .relative).foregroundStyle(.secondary)
                                        .font(.caption)
                                }
                                Spacer()
                                Image(systemName: "chevron.right").foregroundStyle(.secondary)
                            }.padding(.vertical, 5).contentShape(Rectangle())
                        }.buttonStyle(.plain).accessibilityIdentifier("eventRow")
                    }.listStyle(.plain).refreshable { await refresh() }
                }
            }
            .navigationTitle("OSIRIS · 지진")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                Button { Task { await refresh() } } label: { Image(systemName: "arrow.clockwise") }
                    .disabled(loading).accessibilityLabel("새로고침")
            }
            .task { await refresh() }
            .sheet(item: $selected) { event in
                Detail(event: event)
            }
        }.tint(.mint)
    }

    @MainActor private func refresh() async {
        guard !loading else { return }
        loading = true
        failed = false
        defer { loading = false }
        do {
            #if DEBUG
            if CommandLine.arguments.contains("--fixture") {
                events = try Quake.decode(Data(#"{"features":[{"id":"test","properties":{"mag":4.2,"place":"Test Coast","time":1700000000000},"geometry":{"coordinates":[129,37,12]}}]}"#.utf8))
            } else {
                events = try await Quake.load()
            }
            #else
            events = try await Quake.load()
            #endif
            updated = Date()
        } catch {
            failed = !Task.isCancelled
        }
    }
}

struct Detail: View {
    let event: Quake
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Map(initialPosition: .region(.init(center: event.coordinate,
                    latitudinalMeters: 220000, longitudinalMeters: 220000))) {
                    Marker(event.place, coordinate: event.coordinate).tint(event.tint)
                }.frame(height: 220).listRowInsets(EdgeInsets())
                Section("USGS") {
                    Text(event.place).font(.headline).accessibilityIdentifier("detailPlace")
                    LabeledContent("규모", value: event.scale)
                    LabeledContent("깊이", value: String(format: "%.1f km", event.depth))
                    LabeledContent("발생 시각", value: event.time.formatted())
                    LabeledContent("위도 · 경도", value: String(format: "%.3f°, %.3f°", event.latitude, event.longitude))
                    if let url = event.source { Link("USGS 원문 보기", destination: url) }
                }
            }
            .navigationTitle("지진 상세").navigationBarTitleDisplayMode(.inline)
            .toolbar { Button("닫기") { dismiss() }.accessibilityIdentifier("closeDetail") }
        }
    }
}

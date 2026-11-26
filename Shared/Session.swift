import Foundation

/// One finished workout or stretch, on the iPhone, iPad or Apple Watch.
/// Shared by the app and the Watch app (sent from the Watch to the phone).
struct Session: Codable, Identifiable, Hashable {
    enum Kind: String, Codable { case workout, stretch }
    enum Source: String, Codable { case phone, watch }

    var id = UUID()
    var date: Date
    var name: String
    var seconds: Int
    var kind: Kind
    var source: Source = .phone
    var level: String?

    /// Minutes it counts for in the totals: at least 1, rounded up.
    var minutes: Int { max(1, Int((Double(seconds) / 60).rounded(.up))) }

    /// For WatchConnectivity (property-list types only).
    var dictionary: [String: Any] {
        var d: [String: Any] = ["id": id.uuidString, "date": date.timeIntervalSince1970, "name": name,
                                "seconds": seconds, "kind": kind.rawValue, "source": source.rawValue]
        if let level { d["level"] = level }
        return d
    }

    init(id: UUID = UUID(), date: Date, name: String, seconds: Int, kind: Kind, source: Source = .phone, level: String? = nil) {
        self.id = id; self.date = date; self.name = name; self.seconds = seconds
        self.kind = kind; self.source = source; self.level = level
    }

    init?(dictionary d: [String: Any]) {
        guard let id = (d["id"] as? String).flatMap(UUID.init(uuidString:)),
              let time = d["date"] as? Double, let name = d["name"] as? String,
              let seconds = d["seconds"] as? Int,
              let kind = (d["kind"] as? String).flatMap(Kind.init(rawValue:))
        else { return nil }
        self.init(id: id, date: Date(timeIntervalSince1970: time), name: name, seconds: seconds, kind: kind,
                  source: (d["source"] as? String).flatMap(Source.init(rawValue:)) ?? .watch,
                  level: d["level"] as? String)
    }
}

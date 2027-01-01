import SwiftUI

@MainActor
final class AppStore: ObservableObject {
    @Published var data = StorageService.load() {
        didSet { StorageService.save(data) }
    }

    init() { NotificationService.shared.setup() }

    var balance: Double { data.entries.last?.balance ?? 0 }
    var capacity: Double {
        let base = data.entries.last(where: { $0.added > 0 }) ?? data.entries.first
        return max(base?.balance ?? 0, balance)
    }
    var fraction: Double { capacity > 0 ? balance / capacity : 0 }
    var average: Double? { EstimationService.average(data.entries) }
    var runOut: Date? { EstimationService.date(reaching: 0, data.entries) }
    var daysLeft: Double? { runOut.map { max(0, $0.timeIntervalSinceNow / EstimationService.day) } }
    var purchases: [Entry] { data.entries.filter { $0.added > 0 }.reversed() }

    var status: (text: String, color: Color) {
        if data.entries.isEmpty { return ("Belum ada data", .gray) }
        if fraction <= 0.10 { return ("Kritis", .red) }
        if fraction <= 0.30 { return ("Rendah", .yellow) }
        return ("Aman", .green)
    }

    func add(_ entry: Entry) {
        if entry.added > 0 {
            data.notified = []
            data.fireDates = [:]
        }
        data.entries.append(entry)
        refresh()
    }

    func removeLast() {
        guard !data.entries.isEmpty else { return }
        data.entries.removeLast()
        data.notified = []
        data.fireDates = [:]
        refresh()
    }

    func reset() {
        data = AppData()
        refresh()
    }

    func refresh() {
        objectWillChange.send()
        Task {
            let service = NotificationService.shared
            let allowed = await service.isAuthorized()
            service.cancelPending()
            guard allowed, !data.entries.isEmpty else { return }
            var d = data
            let now = Date()
            var crossed: [Int] = []
            for t in d.thresholds {
                if fraction * 100 <= Double(t) {
                    if let f = d.fireDates[t], f <= now { d.notified.insert(t) }
                    if !d.notified.contains(t) { crossed.append(t) }
                } else {
                    d.notified.remove(t)
                    if let date = EstimationService.date(reaching: capacity * Double(t) / 100, d.entries), date > now {
                        d.fireDates[t] = date
                        service.send(threshold: t, at: date)
                    }
                }
            }
            if let worst = crossed.min() {
                service.send(threshold: worst)
                d.notified.formUnion(crossed)
            }
            data = d
        }
    }
}

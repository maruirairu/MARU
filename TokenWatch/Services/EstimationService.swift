import Foundation

struct UsagePoint: Identifiable {
    let date: Date
    let kwh: Double
    var id: Date { date }
}

enum EstimationService {
    static let day: TimeInterval = 86_400

    private static func intervals(_ e: [Entry]) -> [(start: Date, end: Date, used: Double)] {
        zip(e, e.dropFirst()).map { a, b in
            (a.date, b.date, max(0, a.balance - (b.balance - b.added)))
        }
    }

    /// Rata-rata kWh/hari dari 30 hari terakhir. nil jika data < 1 hari.
    static func average(_ e: [Entry], now: Date = Date()) -> Double? {
        let cutoff = now.addingTimeInterval(-30 * day)
        var used = 0.0, time = 0.0
        for i in intervals(e) where i.end > cutoff {
            let total = i.end.timeIntervalSince(i.start)
            let inside = i.end.timeIntervalSince(max(i.start, cutoff))
            guard total > 0 else { continue }
            used += i.used * inside / total
            time += inside
        }
        guard time >= day, used > 0 else { return nil }
        return used / (time / day)
    }

    /// Perkiraan waktu saat saldo mencapai `level` kWh.
    static func date(reaching level: Double, _ e: [Entry]) -> Date? {
        guard let last = e.last, let avg = average(e) else { return nil }
        return last.date.addingTimeInterval((last.balance - level) / avg * day)
    }

    /// Pemakaian dibagi proporsional ke hari, lalu dikelompokkan.
    static func usage(_ e: [Entry], by unit: Calendar.Component) -> [UsagePoint] {
        let cal = Calendar.current
        var buckets: [Date: Double] = [:]
        for i in intervals(e) {
            let total = i.end.timeIntervalSince(i.start)
            guard total > 0 else { continue }
            var t = i.start
            while t < i.end {
                guard let d = cal.dateInterval(of: .day, for: t),
                      let b = cal.dateInterval(of: unit, for: t) else { break }
                let next = min(d.end, i.end)
                buckets[b.start, default: 0] += i.used * next.timeIntervalSince(t) / total
                t = next
            }
        }
        return buckets.map { UsagePoint(date: $0.key, kwh: $0.value) }.sorted { $0.date < $1.date }
    }
}

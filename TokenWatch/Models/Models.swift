import Foundation

/// Satu catatan meteran. added > 0 berarti pembelian token.
struct Entry: Codable, Identifiable {
    var id = UUID()
    var date: Date
    var balance: Double      // sisa kWh setelah catatan ini
    var added: Double = 0
    var price: Double = 0
}

struct AppData: Codable {
    var entries: [Entry] = []          // selalu urut waktu
    var power = 1300
    var thresholds: Set<Int> = [30, 20, 10, 5]
    var notified: Set<Int> = []
    var fireDates: [Int: Date] = [:]
}

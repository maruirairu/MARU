import SwiftUI

extension Double {
    var kwh: String { formatted(.number.precision(.fractionLength(0...2)).locale(.id)) + " kWh" }
    var rupiah: String { "Rp" + formatted(.number.precision(.fractionLength(0)).locale(.id)) }
}
extension Locale { static let id = Locale(identifier: "id_ID") }
extension Date {
    var short: String { formatted(.dateTime.day().month().year().locale(.id)) }
}
enum Input {
    static func decimal(_ s: String) -> Double? {
        guard let v = Double(s.replacingOccurrences(of: ",", with: ".")), v.isFinite, v >= 0, v <= 100_000 else { return nil }
        return v
    }
    static func money(_ s: String) -> Double? {
        Double(s.replacingOccurrences(of: ".", with: ""))
    }
}
extension View {
    func card() -> some View {
        padding().frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
    }
}

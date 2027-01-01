import SwiftUI
import Charts

struct StatisticsView: View {
    @EnvironmentObject var store: AppStore
    @State private var unit: Calendar.Component = .day

    var body: some View {
        NavigationStack {
            let points = Array(EstimationService.usage(store.data.entries, by: unit).suffix(unit == .day ? 14 : 8))
            List {
                Picker("Periode", selection: $unit) {
                    Text("Harian").tag(Calendar.Component.day)
                    Text("Mingguan").tag(Calendar.Component.weekOfYear)
                    Text("Bulanan").tag(Calendar.Component.month)
                }
                .pickerStyle(.segmented)
                if points.isEmpty {
                    Text("Belum ada data pemakaian. Catat meteran minimal dua kali.")
                } else {
                    Chart(points) {
                        BarMark(x: .value("Periode", $0.date, unit: unit), y: .value("kWh", $0.kwh))
                            .foregroundStyle(Color.green.gradient)
                    }
                    .frame(height: 220)
                    if let avg = store.average {
                        HStack { Text("Rata-rata harian"); Spacer(); Text(avg.kwh).bold() }
                    }
                    Section("Rincian (tanggal awal periode)") {
                        ForEach(points.reversed()) { p in
                            HStack { Text(p.date.short); Spacer(); Text(p.kwh.kwh) }
                        }
                    }
                }
            }
            .navigationTitle("Statistik")
        }
    }
}

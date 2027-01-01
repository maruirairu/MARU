import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var store: AppStore

    private var months: [(Date, [Entry])] {
        Dictionary(grouping: store.purchases) {
            Calendar.current.dateInterval(of: .month, for: $0.date)?.start ?? $0.date
        }
        .sorted { $0.key > $1.key }.map { ($0.key, $0.value) }
    }

    var body: some View {
        NavigationStack {
            List {
                if months.isEmpty { Text("Belum ada pembelian token.") }
                ForEach(months, id: \.0) { month, items in
                    Section {
                        ForEach(items) { e in
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(e.date.short)
                                    Text(e.added.kwh).font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text(e.price.rupiah).bold()
                            }
                        }
                    } header: {
                        Text(month.formatted(.dateTime.month(.wide).year().locale(.id)))
                    } footer: {
                        Text("Total bulan ini: \(items.reduce(0) { $0 + $1.price }.rupiah) • \(items.reduce(0) { $0 + $1.added }.kwh)")
                    }
                }
            }
            .navigationTitle("Riwayat")
        }
    }
}

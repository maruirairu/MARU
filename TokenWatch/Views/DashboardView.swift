import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var store: AppStore
    @State private var sheet: InputKind?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    ring
                    Label(store.status.text, systemImage: "circle.fill")
                        .font(.headline).foregroundStyle(store.status.color)
                    if let last = store.data.entries.last {
                        Text("Berdasarkan input manual \(last.date.short)")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    estimates
                    ForEach(InputKind.allCases) { kind in
                        Button { sheet = kind } label: {
                            Label(kind.title, systemImage: kind.icon).frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent).controlSize(.large)
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("TokenWatch")
            .sheet(item: $sheet) { InputSheet(kind: $0) }
        }
    }

    private var ring: some View {
        ZStack {
            Circle().stroke(store.status.color.opacity(0.15), lineWidth: 18)
            Circle().trim(from: 0, to: store.fraction)
                .stroke(store.status.color, style: StrokeStyle(lineWidth: 18, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.spring(), value: store.fraction)
            VStack {
                Text(store.balance.kwh).font(.system(.largeTitle, design: .rounded).bold())
                    .minimumScaleFactor(0.5).lineLimit(1)
                Text("\(Int(store.fraction * 100))% tersisa").foregroundStyle(.secondary)
            }
            .padding(28)
        }
        .frame(width: 240, height: 240).padding()
    }

    @ViewBuilder private var estimates: some View {
        if let avg = store.average, let end = store.runOut, let days = store.daysLeft {
            VStack(spacing: 12) {
                row("Rata-rata per hari", avg.kwh)
                row("Estimasi tersisa", days < 1 ? "< 1 hari" : "\(Int(days)) hari")
                row("Perkiraan habis", end.short)
            }.card()
            VStack(alignment: .leading, spacing: 12) {
                Text("Pembelian berikutnya").font(.headline)
                if let buy = EstimationService.date(reaching: store.capacity * 0.2, store.data.entries) {
                    row("Beli sebelum", max(buy, Date()).short)
                }
                row("Kebutuhan 30 hari", (avg * 30).kwh)
                if let p = store.purchases.first, p.price > 0 {
                    row("Perkiraan biaya", (avg * 30 * p.price / p.added).rupiah)
                }
            }.card()
        } else {
            Text("Estimasi belum tersedia. Butuh catatan meteran dengan pemakaian, berjarak minimal 1 hari.")
                .foregroundStyle(.secondary).card()
        }
    }

    private func row(_ title: String, _ value: String) -> some View {
        HStack { Text(title).foregroundStyle(.secondary); Spacer(); Text(value).bold() }
    }
}

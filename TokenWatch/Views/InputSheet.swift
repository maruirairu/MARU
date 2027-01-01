import SwiftUI

enum InputKind: String, CaseIterable, Identifiable {
    case reading, purchase
    var id: String { rawValue }
    var title: String { self == .reading ? "Catat Angka Meteran" : "Tambah Token" }
    var icon: String { self == .reading ? "gauge" : "plus.circle" }
}

struct InputSheet: View {
    let kind: InputKind
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var remaining = ""
    @State private var bought = ""
    @State private var price = ""
    @State private var date = Date()

    private var error: String? {
        guard let r = Input.decimal(remaining) else { return "Isi sisa kWh dengan angka 0 atau lebih." }
        if let last = store.data.entries.last, r > last.balance + 0.001 {
            return "Sisa melebihi catatan terakhir (\(last.balance.kwh)). Jika sudah isi token, catat lewat Tambah Token dengan sisa sebelum diisi."
        }
        if kind == .purchase {
            guard let k = Input.decimal(bought), k > 0 else { return "Jumlah kWh dibeli harus lebih dari 0." }
            guard let p = Input.money(price), p > 0 else { return "Harga harus lebih dari 0." }
        }
        return nil
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(kind == .purchase ? "Sisa kWh sebelum token diisi" : "Sisa kWh di meteran", text: $remaining)
                        .keyboardType(.decimalPad)
                    if kind == .purchase {
                        TextField("Jumlah kWh dibeli", text: $bought).keyboardType(.decimalPad)
                        TextField("Harga (Rp)", text: $price).keyboardType(.numberPad)
                        PowerPicker()
                    }
                    DatePicker(kind == .purchase ? "Tanggal beli" : "Waktu catat", selection: $date,
                               in: (store.data.entries.last?.date ?? .distantPast)...Date())
                } footer: {
                    if let error { Text(error).foregroundStyle(.red) }
                }
            }
            .navigationTitle(kind.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Batal") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Simpan", action: save).disabled(error != nil)
                }
            }
        }
    }

    private func save() {
        guard error == nil, let r = Input.decimal(remaining) else { return }
        let k = kind == .purchase ? Input.decimal(bought) ?? 0 : 0
        let p = kind == .purchase ? Input.money(price) ?? 0 : 0
        store.add(Entry(date: date, balance: r + k, added: k, price: p))
        dismiss()
    }
}

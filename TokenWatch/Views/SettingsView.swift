import SwiftUI

struct PowerPicker: View {
    @EnvironmentObject var store: AppStore
    private let options = [450, 900, 1300, 2200, 3500, 5500]
    var body: some View {
        Picker("Daya listrik", selection: $store.data.power) {
            ForEach(options, id: \.self) { Text("\($0) VA").tag($0) }
            Text("Lainnya").tag(0)
        }
    }
}

struct SettingsView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.openURL) private var openURL
    @State private var allowed = false
    @State private var confirmUndo = false
    @State private var confirmReset = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Rumah") { PowerPicker() }
                Section("Batas notifikasi") {
                    ForEach([30, 20, 10, 5], id: \.self) { t in
                        Toggle("\(t)%", isOn: Binding(
                            get: { store.data.thresholds.contains(t) },
                            set: { on in
                                if on { store.data.thresholds.insert(t) } else { store.data.thresholds.remove(t) }
                                store.refresh()
                            }))
                    }
                    if allowed {
                        Label("Notifikasi aktif", systemImage: "checkmark.circle.fill").foregroundStyle(.green)
                    } else {
                        Button("Aktifkan notifikasi") {
                            Task {
                                allowed = await NotificationService.shared.requestPermission()
                                if allowed { store.refresh() }
                                else if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                            }
                        }
                    }
                }
                Section("Data") {
                    Button("Hapus catatan terakhir") { confirmUndo = true }
                        .disabled(store.data.entries.isEmpty)
                    Button("Hapus semua data", role: .destructive) { confirmReset = true }
                }
                Section {
                    Text("TokenWatch tidak terhubung ke meteran PLN. Semua data diinput manual dan estimasi hanyalah perkiraan.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Pengaturan")
            .task { allowed = await NotificationService.shared.isAuthorized() }
            .confirmationDialog("Hapus catatan terakhir?", isPresented: $confirmUndo, titleVisibility: .visible) {
                Button("Hapus", role: .destructive) { store.removeLast() }
            }
            .confirmationDialog("Hapus semua data?", isPresented: $confirmReset, titleVisibility: .visible) {
                Button("Hapus semua", role: .destructive) { store.reset() }
            }
        }
    }
}

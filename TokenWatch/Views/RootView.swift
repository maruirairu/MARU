import SwiftUI

struct RootView: View {
    var body: some View {
        TabView {
            DashboardView().tabItem { Label("Dashboard", systemImage: "bolt.fill") }
            StatisticsView().tabItem { Label("Statistik", systemImage: "chart.bar.fill") }
            HistoryView().tabItem { Label("Riwayat", systemImage: "clock.fill") }
            SettingsView().tabItem { Label("Pengaturan", systemImage: "gearshape.fill") }
        }
        .tint(.green)
    }
}

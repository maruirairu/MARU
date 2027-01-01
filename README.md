# TokenWatch

## Struktur dan fungsi file
- TokenWatch.xcodeproj: proyek Xcode
- TokenWatch/TokenWatchApp.swift: titik masuk aplikasi
- Models/Models.swift: model catatan meteran dan data aplikasi
- ViewModels/AppStore.swift: state, status, aksi, logika ambang notifikasi
- Services/StorageService.swift: simpan data (Codable + UserDefaults)
- Services/EstimationService.swift: rata-rata, estimasi, pemakaian per periode
- Services/NotificationService.swift: notifikasi lokal
- Utilities/Format.swift: format angka/tanggal, validasi angka, gaya kartu
- Views/RootView.swift: tab navigation
- Views/DashboardView.swift: ringkasan, progress ring, prediksi pembelian
- Views/InputSheet.swift: form meteran dan token
- Views/StatisticsView.swift: grafik harian, mingguan, bulanan
- Views/HistoryView.swift: riwayat dan total bulanan
- Views/SettingsView.swift: daya, batas notifikasi, hapus data

## Menjalankan
1. Butuh Mac dengan Xcode 16 atau lebih baru. Buka TokenWatch.xcodeproj.
2. Target TokenWatch > Signing & Capabilities: pilih Team (Apple ID gratis bisa), ganti Bundle Identifier agar unik.
3. Pilih iPhone (iOS 16+) atau simulator, tekan Cmd+R.
4. Di iPhone, aktifkan Developer Mode bila diminta.
5. Di tab Pengaturan, tekan "Aktifkan notifikasi".

## Aturan perhitungan
- Pemakaian = saldo sebelumnya - saldo sebelum token diisi.
- Rata-rata = pemakaian 30 hari terakhir / jumlah hari tercatat (minimal 1 hari).
- Sisa hari = sisa kWh / rata-rata, dihitung sejak waktu catatan terakhir.
- Persentase = sisa / saldo setelah pembelian terakhir (atau catatan pertama).
- Status: Aman > 30%, Rendah > 10%, Kritis <= 10%.

## Uji cepat
Tambah Token bertanggal 2 hari lalu: sisa 10, beli 40, harga 65000 (saldo 50).
Lalu Catat Meteran sekarang: 39,6. Hasil: rata-rata 5,2 kWh/hari, 7 hari, 79%.

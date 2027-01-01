import Foundation

enum StorageService {
    private static let key = "tokenwatch.data"

    static func load() -> AppData {
        guard let raw = UserDefaults.standard.data(forKey: key),
              let data = try? JSONDecoder().decode(AppData.self, from: raw) else { return AppData() }
        return data
    }

    static func save(_ data: AppData) {
        if let raw = try? JSONEncoder().encode(data) { UserDefaults.standard.set(raw, forKey: key) }
    }
}

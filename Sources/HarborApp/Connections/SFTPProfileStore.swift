import Foundation
import HarborCore
import Observation

@MainActor
@Observable
final class SFTPProfileStore {
    private let defaults: UserDefaults
    private let key = "harbor.sftp.profiles"

    private(set) var profiles: [SFTPConnectionProfile] = []

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        load()
    }

    func add(_ profile: SFTPConnectionProfile) {
        var storedProfile = profile
        storedProfile.password = nil
        profiles.append(storedProfile)
        save()
    }

    func remove(_ profile: SFTPConnectionProfile) {
        profiles.removeAll { $0.id == profile.id }
        save()
    }

    private func load() {
        guard let data = defaults.data(forKey: key) else {
            profiles = []
            return
        }

        profiles = (try? JSONDecoder().decode([SFTPConnectionProfile].self, from: data)) ?? []
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(profiles) else {
            return
        }

        defaults.set(data, forKey: key)
    }
}

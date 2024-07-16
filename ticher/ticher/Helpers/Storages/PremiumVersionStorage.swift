
import Foundation

final class PremiumVersionStorage {
    private enum Keys {
        static let premiumVersion = "Premium Version"
    }
    
    static var isPremiumVersion: Bool {
        get {
            return UserDefaults.standard.bool(forKey: Keys.premiumVersion)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Keys.premiumVersion)
        }
    }
}


import Foundation

final class UserStorage {
    private enum Keys {
        static let isPremiumVersion = "Premium Version"
        static let isMale = "Gender"
        static let sentWeight = "Sent Weight"
    }
    
    static var isPremiumVersion: Bool {
        get {
            return UserDefaults.standard.bool(forKey: Keys.isPremiumVersion)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Keys.isPremiumVersion)
        }
    }
    
    static var isMale: Bool {
        get {
            return UserDefaults.standard.bool(forKey: Keys.isMale)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Keys.isMale)
        }
    }
    
    static var sentWeight: [String : [String]] {
        get {
            return UserDefaults.standard.dictionary(forKey: Keys.sentWeight) as? [String : [String]] ?? [String : [String]]()
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Keys.sentWeight)
        }
    }
}

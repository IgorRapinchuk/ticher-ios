//
//  TokenStorage.swift
//  Prinston
//
//  Created by LikoSoft on 26.05.2021.
//

import KeychainSwift

final class TokenKeychainStorage {
    private enum TokenKeys: String {
        case accessTokenKey = "accessToken"
        case refreshTokenKey = "refreshTokenKey"
        case isRememberMeKey = "isRememberMeKey"
        case isClearTokensKey = "isClearTokensKey"
        case userIDKey = "userIDKey"
        case cleintIDKey = "cleintIDKey"

    }
    
    private static let keychain = KeychainSwift()
    
    private (set) var savedAccessToken: String?
    
    static var userID: String? {
        get {
            guard let token = keychain.get(TokenKeys.userIDKey.rawValue) else { return nil }
            return token
        }
        set {
            if let newValue = newValue {
                keychain.set(newValue, forKey: TokenKeys.userIDKey.rawValue, withAccess: .accessibleWhenUnlocked)
            } else {
                keychain.delete(TokenKeys.userIDKey.rawValue)
            }
        }
    }
    
    static var clientID: String? {
        get {
            guard let token = keychain.get(TokenKeys.cleintIDKey.rawValue) else { return nil }
            return token
        }
        set {
            if let newValue = newValue {
                keychain.set(newValue, forKey: TokenKeys.cleintIDKey.rawValue, withAccess: .accessibleWhenUnlocked)
            } else {
                keychain.delete(TokenKeys.cleintIDKey.rawValue)
            }
        }
    }
    
    static var accessToken: String? {
        get {
            guard let token = keychain.get(TokenKeys.accessTokenKey.rawValue) else { return nil }
            return token
        }
        set {
            if let newValue = newValue {
                keychain.set(newValue, forKey: TokenKeys.accessTokenKey.rawValue, withAccess: .accessibleWhenUnlocked)
            } else {
                keychain.delete(TokenKeys.accessTokenKey.rawValue)
            }
        }
    }
    
    static var refreshToken: String? {
        get {
            guard let token = keychain.get(TokenKeys.refreshTokenKey.rawValue) else { return nil }
            return token
        }
        set {
            if let newValue = newValue {
                keychain.set(newValue, forKey: TokenKeys.refreshTokenKey.rawValue, withAccess: .accessibleWhenUnlocked)
            } else {
                keychain.delete(TokenKeys.refreshTokenKey.rawValue)
            }
        }
    }
    
    static func clearTokens() {
        accessToken = nil
        refreshToken = nil
    }
}

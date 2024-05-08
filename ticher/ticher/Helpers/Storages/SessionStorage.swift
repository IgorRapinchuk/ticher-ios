//
//  SessionStorage.swift
//  FKN
//
//  Created by Eugeni Lazakovich on 25.04.24.
//

import Foundation

final class SessionStorage {
    private var storageContainer: [String: Data] = [:]
    private let decoder = JSONDecoder()
    private let encoder = JSONEncoder()
    
    static let shared: SessionStorage = SessionStorage()
    
    private init() {}
    
    func add<T: Codable>(value: T, for key: String) {
        guard let data = try? encoder.encode(value) else { return }
        storageContainer[key] = data
    }
    
    func get<T: Codable>(for key: String) -> T? {
        guard let data = storageContainer[key] else { return nil }
        return try? decoder.decode(T.self, from: data)
    }
    
    func erase() {
        storageContainer.removeAll()
    }
}

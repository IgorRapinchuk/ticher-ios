//
//  TrainingStorage.swift
//  FKN
//
//  Created by Евгений Король on 11.11.2022.
//

import Foundation

final class FoodDiaryStorage {
    private enum Keys {
        static let infoFoodDiary = "Info Food Diary"
    }
    
    static var isInfoFoodDiaryWatched: Bool {
        get {
            return UserDefaults.standard.bool(forKey: Keys.infoFoodDiary)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Keys.infoFoodDiary)
        }
    }
}

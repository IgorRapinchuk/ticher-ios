//
//  TrainingStorage.swift
//  FKN
//
//  Created by Евгений Король on 11.11.2022.
//

import Foundation

final class ScreenInfoStorage {
    private enum Keys {
        static let infoFoodDiary = "Info Food Diary"
        static let infoMeasure = "Info Measure"
        static let infoMaterials = "Info Materials"
        static let infoPremiumMesaure = "Info Premium Measure"
        static let currentDate = "Current Date"
    }
    
    static var isInfoFoodDiaryWatched: Bool {
        get {
            return UserDefaults.standard.bool(forKey: Keys.infoFoodDiary)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Keys.infoFoodDiary)
        }
    }
    
    static var isInfoMeasureWatched: Bool {
        get {
            return UserDefaults.standard.bool(forKey: Keys.infoMeasure)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Keys.infoMeasure)
        }
    }
    
    static var isInfoMaterialsWatched: Bool {
        get {
            return UserDefaults.standard.bool(forKey: Keys.infoMaterials)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Keys.infoMaterials)
        }
    }
    
    static var isInfoPremiumMeasureWatched: Bool {
        get {
            return UserDefaults.standard.bool(forKey: Keys.infoPremiumMesaure)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Keys.infoPremiumMesaure)
        }
    }
    
    static var currentDate: Date? {
        get {
            return UserDefaults.standard.object(forKey: Keys.currentDate) as? Date
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Keys.currentDate)
        }
    }
}

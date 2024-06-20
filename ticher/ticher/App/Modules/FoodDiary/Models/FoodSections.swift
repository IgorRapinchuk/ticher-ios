
import Foundation

enum FoodSections: Int {
    case breakfast
    case lunch
    case afteernoon
    case dinner
    
    func getName() -> String {
        switch self {
        case .breakfast:
            "Завтрак"
        case .lunch:
            "Обед"
        case .afteernoon:
            "Полдник"
        case .dinner:
            "Ужин"
        }
    }
}

enum NutritionalValueType: Int {
    case calories
    case proteins
    case fats
    case carbohydrates
    
    func getName() -> String {
        switch self {
        case .calories:
            "Калории"
        case .proteins:
            "Белки"
        case .fats:
            "Жиры"
        case .carbohydrates:
            "Углеводы"
        }
    }
}

enum FoodSettings: Int {
    case edit
    case move
    case delete
}

enum FoodSearch: Int {
    case allBase
    case quickRecording
}

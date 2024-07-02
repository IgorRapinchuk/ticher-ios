

import Moya

enum FoodDiaryAPIService {
    case mealTypes
    case getNutritionalIndicators(date: String)
    case getFoodEvents(date: String)
    case foodEventsQuickRecords(model: CreateQuickFoodEventRecord)
    case editFoodEventsQuickRecords(eventId: Int, id: Int, model: CreateQuickFoodEventRecord)
    case deleteFoodEvents(id: Int)
}

extension FoodDiaryAPIService: BaseAPIService, AccessTokenAuthorizable {
    var path: String {
        switch self {
        case .mealTypes:
            return "meal-types"
        case let .getNutritionalIndicators(date):
            return "nutrition-indicators/\(date)"
        case let .getFoodEvents(date):
            return "food-events/\(date)"
        case .foodEventsQuickRecords:
            return "food-events/quick-records"
        case let .editFoodEventsQuickRecords(eventId, id, _):
            return "food-events/\(eventId)/quick-records/\(id)"
        case let .deleteFoodEvents(id):
            return "food-events/\(id)"
        }
    }
    
    var authorizationType: AuthorizationType? {
        switch self {
        case .getNutritionalIndicators, .getFoodEvents, .mealTypes, .foodEventsQuickRecords, .editFoodEventsQuickRecords, .deleteFoodEvents:
            return .bearer
        }
    }
    
    var method: Moya.Method {
        switch self {
        case .getNutritionalIndicators, .getFoodEvents, .mealTypes:
            return .get
        case .foodEventsQuickRecords:
            return .post
        case .editFoodEventsQuickRecords:
            return .put
        case .deleteFoodEvents:
            return .delete
        }
    }
        
    var task: Task {
        let deviceName = "\(UIDevice.current.name) \(UIDevice.current.model)"
        switch self {
        case .getNutritionalIndicators, .getFoodEvents, .mealTypes, .deleteFoodEvents:
            return .requestPlain
        case .foodEventsQuickRecords(let model):
            let parameters: [String : Any] = [
                "date": model.date,
                "mealTypeId": model.mealTypeId,
                "calories": model.calories,
                "proteins": model.proteins,
                "fats": model.fats,
                "carbohydrates": model.carbohydrates
            ]
            return .requestParameters(parameters: parameters, encoding: parameterEncoding)
        case let .editFoodEventsQuickRecords(_, _, model):
            let parameters: [String : Any] = [
                "date": model.date,
                "mealTypeId": model.mealTypeId,
                "calories": model.calories,
                "proteins": model.proteins,
                "fats": model.fats,
                "carbohydrates": model.carbohydrates
            ]
            return .requestParameters(parameters: parameters, encoding: parameterEncoding)
        }
    }
    
    var validationType: ValidationType { return .successCodes }
}


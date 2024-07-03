

import Moya

enum FoodDiaryAPIService {
    case mealTypes
    case getNutritionalIndicators(date: String)
    case getFoodEvents(date: String)
    case foodEventsQuickRecords(model: CreateQuickFoodEventRecord)
    case editFoodEventsQuickRecords(eventId: Int, id: Int, model: CreateQuickFoodEventRecord)
    case deleteFoodEvents(id: Int)
    case editFoodEvents(id: Int, mealTypeId: Int, amount: Int)
    case addFoodEvents(date: String, mealTypeId: Int, portionId: Int, amount: Int)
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
        case let .deleteFoodEvents(id), let .editFoodEvents(id, _, _):
            return "food-events/\(id)"
        case .addFoodEvents:
            return "food-events"
        }
    }
    
    var authorizationType: AuthorizationType? {
        switch self {
        case .getNutritionalIndicators, .getFoodEvents, .mealTypes, .foodEventsQuickRecords, .editFoodEventsQuickRecords, .deleteFoodEvents, .editFoodEvents, .addFoodEvents:
            return .bearer
        }
    }
    
    var method: Moya.Method {
        switch self {
        case .getNutritionalIndicators, .getFoodEvents, .mealTypes:
            return .get
        case .foodEventsQuickRecords, .addFoodEvents:
            return .post
        case .editFoodEventsQuickRecords, .editFoodEvents:
            return .put
        case .deleteFoodEvents:
            return .delete
        }
    }
        
    var task: Task {
        let deviceName = "\(UIDevice.current.name) \(UIDevice.current.model)"
        switch self {
        case .getNutritionalIndicators, .getFoodEvents, .mealTypes:
            return .requestPlain
        case .deleteFoodEvents:
            return .requestParameters(parameters: [:], encoding: parameterEncoding)
        case .foodEventsQuickRecords(let model):
            let parameters: [String : Any] = [
                "name": model.name,
                "date": model.date,
                "mealTypeId": (model.mealTypeId ?? .zero) + 1,
                "calories": model.calories,
                "proteins": model.proteins,
                "fats": model.fats,
                "carbohydrates": model.carbohydrates
            ]
            return .requestParameters(parameters: parameters, encoding: parameterEncoding)
        case .editFoodEvents(_, let mealTypeId, let amount):
            let parameters: [String : Any] = [
                "mealTypeId": mealTypeId + 1,
                "amount": amount
            ]
            return .requestParameters(parameters: parameters, encoding: parameterEncoding)
        case let .addFoodEvents(date, mealTypeId, portionId, amount):
            let parameters: [String : Any] = [
                "date": date,
                "mealTypeId": mealTypeId + 1,
                "portionId": portionId,
                "amount": amount
            ]
            return .requestParameters(parameters: parameters, encoding: parameterEncoding)
        case let .editFoodEventsQuickRecords(_, _, model):
            let parameters: [String : Any] = [
                "name": model.name,
                "mealTypeId": (model.mealTypeId ?? .zero) + 1,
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


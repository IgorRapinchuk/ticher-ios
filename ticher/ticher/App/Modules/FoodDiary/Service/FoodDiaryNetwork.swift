
import Foundation
import Moya

final class FoodDiaryNetwork: BaseNetwork {
    init() {
        super.init(keyWindowGetter: ApplicationKeyWindowGetter())
    }
    
    private let authPlugin = AccessTokenPlugin { _ in TokenKeychainStorage.accessToken ?? "" }
    private lazy var provider = MoyaProvider<FoodDiaryAPIService>(plugins: [authPlugin])
        
    func getNutritionalIndicators(date: String, completion: @escaping (Result<NutritionalIndicatorsDTO, Error>) -> Void) {
        provider.request(.getNutritionalIndicators(date: date)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func getMealTypes(completion: @escaping (Result<[MealTypeDTO], Error>) -> Void) {
        provider.request(.mealTypes) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func obtainFoodEventsQuickRecords(model: CreateQuickFoodEventRecord, completion: @escaping (Result<FoodEventDTO, Error>) -> Void) {
        provider.request(.foodEventsQuickRecords(model: model)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func obtainEditFoodEventsQuickRecords(eventId: Int, id: Int, model: CreateQuickFoodEventRecord, completion: @escaping (Result<FoodEventDTO, Error>) -> Void) {
        provider.request(.editFoodEventsQuickRecords(eventId: eventId, id: id, model: model)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func editFoodEvents(id: Int, mealTypeId: Int, amount: Int, completion: @escaping (Result<Void, Error>) -> Void) {
        provider.request(.editFoodEvents(id: id, mealTypeId: mealTypeId, amount: amount)) { [weak self] result in
            self?.processEmptyResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func deleteFoodEvents(id: Int, completion: @escaping (Result<Void, Error>) -> Void) {
        provider.request(.deleteFoodEvents(id: id)) { [weak self] result in
            self?.processEmptyResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func getFoodEvents(date: String, completion: @escaping (Result<[FoodEventDTO], Error>) -> Void) {
        provider.request(.getFoodEvents(date: date)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func obtainAddFoodEvents(date: String, mealTypeId: Int, portionId: Int, amount: Int, completion: @escaping (Result<FoodEventDTO, Error>) -> Void) {
        provider.request(.addFoodEvents(date: date, mealTypeId: mealTypeId, portionId: portionId, amount: amount)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
}

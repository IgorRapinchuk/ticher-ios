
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
    
    func getFoodEvents(date: String, completion: @escaping (Result<[FoodEventDTO], Error>) -> Void) {
        provider.request(.getFoodEvents(date: date)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func getProductsProfile(id: Int, completion: @escaping (Result<ProductDTO, Error>) -> Void) {
        provider.request(.getProductsProfile(id: id)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func deleteProduct(id: Int, completion: @escaping (Result<Void, Error>) -> Void) {
        provider.request(.deleteProduct(id: id)) { [weak self] result in
            self?.processEmptyResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
}

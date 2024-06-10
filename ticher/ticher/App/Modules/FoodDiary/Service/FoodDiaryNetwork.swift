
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
}


import Foundation
import Moya

final class MeasurmentsNetwork: BaseNetwork {
    init() {
        super.init(keyWindowGetter: ApplicationKeyWindowGetter())
    }
    
    private let authPlugin = AccessTokenPlugin { _ in TokenKeychainStorage.accessToken ?? "" }
    private lazy var provider = MoyaProvider<MeasurmentsAPIService>(plugins: [authPlugin])
        
    func getMeasurments(date: String, completion: @escaping (Result<FullMeasurmentDTO, Error>) -> Void) {
        provider.request(.getMeasurments(date: date)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func measurmentEvents(model: CreateMeasurmentEventDTO, completion: @escaping (Result<MeasurmentEventDTO, Error>) -> Void) {
        provider.request(.measurmentEvent(model: model)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func updateMeasurmentEvents(id: String, model: CreateMeasurmentEventDTO, completion: @escaping (Result<MeasurmentEventDTO, Error>) -> Void) {
        provider.request(.updateMeasurmentEvent(id: id, model: model)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func measurmentAdditionalTasks(date: String, model: MeasurmentAdditionalTaskDTO, completion: @escaping (Result<MeasurmentAdditionalTaskDTO, Error>) -> Void) {
        provider.request(.measurmentAdditionalTask(date: date, model: model)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
}

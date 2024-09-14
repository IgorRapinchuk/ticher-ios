
import Foundation
import Moya

final class StatisticNetwork: BaseNetwork {
    init() {
        super.init(keyWindowGetter: ApplicationKeyWindowGetter())
    }
    
    private let authPlugin = AccessTokenPlugin { _ in TokenKeychainStorage.accessToken ?? "" }
    private lazy var provider = MoyaProvider<StatisticAPIService>(plugins: [authPlugin])
    
    func getStatisticsClients(userId: String, date: String, completion: @escaping (Result<[DayStatisticsDTO], Error>) -> Void) {
        provider.request(.getStatisticsClient(userId: userId, date: date)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func getMeasurmentStatisticClientsAdditionTask(userId: String, completion: @escaping (Result<[AdditionalMeasurmentTaskStatisticsDTO], Error>) -> Void) {
        provider.request(.getMeasurmentStatisticClientsAdditionTask(userId: userId)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func getMeasurmentStatisticClientsAdditionTaskMedia(userId: String, completion: @escaping (Result<[AdditionalMeasurmentTaskStatisticsDTO], Error>) -> Void) {
        provider.request(.getMeasurmentStatisticClientsAdditionTaskMedia(userId: userId)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func getStatisticsClientsActivity(userId: String, completion: @escaping (Result<[ActivityStatisticsDTO], Error>) -> Void) {
        provider.request(.getStatisticsClientsActivity(userId: userId)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func getStatisticsClientsStepsExecution(userId: String, completion: @escaping (Result<[StepsExecutionStatisticsDTO], Error>) -> Void) {
        provider.request(.getStatisticsClientsStepsExecution(userId: userId)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func getStatisticsClientsSteps(userId: String, completion: @escaping (Result<[StepsStatisticsDTO], Error>) -> Void) {
        provider.request(.getStatisticsClientsSteps(userId: userId)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func getStatisticsClientsWeight(userId: String, completion: @escaping (Result<[WeightStatisticsDTO], Error>) -> Void) {
        provider.request(.getStatisticsClientsWeight(userId: userId)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
}

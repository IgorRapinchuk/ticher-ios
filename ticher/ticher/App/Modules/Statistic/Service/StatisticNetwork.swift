
import Foundation
import Moya

final class StatisticNetwork: BaseNetwork {
    init() {
        super.init(keyWindowGetter: ApplicationKeyWindowGetter())
    }
    
    private let authPlugin = AccessTokenPlugin { _ in TokenKeychainStorage.accessToken ?? "" }
    private lazy var provider = MoyaProvider<StatisticAPIService>(plugins: [authPlugin])
    
    func getStatisticsClients(userId: String, date: String, completion: @escaping (Result<DayStatisticsDTO, Error>) -> Void) {
        provider.request(.getStatisticsClient(userId: userId, date: date)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func getFoodDiaryStatisticsClientsEvents(userId: String, interval: Int, completion: @escaping (Result<[FoodEventDTO], Error>) -> Void) {
        provider.request(.getFoodDiaryStatisticsClientsEvents(userId: userId, interval: interval)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func getMeasurmentStatisticClientsAdditionTask(userId: String, completion: @escaping (Result<[AdditionalMeasurmentTaskStatisticsDTO], Error>) -> Void) {
        provider.request(.getMeasurmentStatisticClientsAdditionTask(userId: userId)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func getMeasurmentStatisticClientsAdditionTaskMedia(userId: String, sortDate: String, completion: @escaping (Result<[AdditionalMeasurmentTaskMediaStatisticsDTO], Error>) -> Void) {
        provider.request(.getMeasurmentStatisticClientsAdditionTaskMedia(userId: userId, sortDate: sortDate)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func getStatisticsClientsActivity(userId: String, interval: Int, completion: @escaping (Result<[ActivityStatisticsDTO], Error>) -> Void) {
        provider.request(.getStatisticsClientsActivity(userId: userId, interval: interval)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func getStatisticsClientsStepsExecution(userId: String, interval: Int, completion: @escaping (Result<[ExecutionStatisticsDTO], Error>) -> Void) {
        provider.request(.getStatisticsClientsStepsExecution(userId: userId, interval: interval)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func getStatisticsClientsCaloriesExecution(userId: String, interval: Int, completion: @escaping (Result<[ExecutionStatisticsDTO], Error>) -> Void) {
        provider.request(.getStatisticsClientsCaloriesExecution(userId: userId, interval: interval)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func getStatisticsClientsPfcExecution(userId: String, interval: Int, completion: @escaping (Result<[PfcExecutionStatisticsDTO], Error>) -> Void) {
        provider.request(.getStatisticsClientsPfcExecution(userId: userId, interval: interval)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func getStatisticsClientsCalories(userId: String, interval: Int, completion: @escaping (Result<[CaloriesStatisticsDTO], Error>) -> Void) {
        provider.request(.getStatisticsClientsCalories(userId: userId, interval: interval)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func getStatisticsClientsSteps(userId: String, interval: Int, completion: @escaping (Result<[StepsStatisticsDTO], Error>) -> Void) {
        provider.request(.getStatisticsClientsSteps(userId: userId, interval: interval)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func getStatisticsClientsWeight(userId: String, interval: Int, completion: @escaping (Result<[WeightStatisticsDTO], Error>) -> Void) {
        provider.request(.getStatisticsClientsWeight(userId: userId, interval: interval)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
}

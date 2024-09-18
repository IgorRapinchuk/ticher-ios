

import Moya

enum StatisticAPIService {
    case getStatisticsClient(userId: String, date: String)
    case getMeasurmentStatisticClientsAdditionTask(userId: String)
    case getMeasurmentStatisticClientsAdditionTaskMedia(userId: String, sortDate: String)
    case getStatisticsClientsActivity(userId: String, interval: Int)
    case getStatisticsClientsStepsExecution(userId: String, interval: Int)
    case getStatisticsClientsCaloriesExecution(userId: String, interval: Int)
    case getStatisticsClientsPfcExecution(userId: String, interval: Int)
    case getStatisticsClientsCalories(userId: String, interval: Int)
    case getStatisticsClientsSteps(userId: String, interval: Int)
    case getStatisticsClientsWeight(userId: String, interval: Int)
    case getFoodDiaryStatisticsClientsEvents(userId: String, interval: Int)
}

extension StatisticAPIService: BaseAPIService, AccessTokenAuthorizable {
    var path: String {
        switch self {
        case let .getStatisticsClient(userId, date):
            return "statistics/clients/\(userId)/\(date)"
        case let .getMeasurmentStatisticClientsAdditionTask(userId):
            return "measurments/statistics/clients/\(userId)/additional-tasks"
        case let .getMeasurmentStatisticClientsAdditionTaskMedia(userId, sortDate):
            return "measurments/statistics/clients/\(userId)/additional-tasks/media"
        case let .getStatisticsClientsActivity(userId, interval):
            return "measurments/statistics/clients/\(userId)/activity"
        case let .getStatisticsClientsStepsExecution(userId, interval):
            return "measurments/statistics/clients/\(userId)/steps/execution"
        case let .getStatisticsClientsCaloriesExecution(userId, interval):
            return "foodDiary/statistics/clients/\(userId)/calories/execution"
        case let .getStatisticsClientsPfcExecution(userId, interval):
            return "foodDiary/statistics/clients/\(userId)/pfc/execution"
        case let .getStatisticsClientsCalories(userId, interval):
            return "foodDiary/statistics/clients/\(userId)/calories"
        case let .getStatisticsClientsSteps(userId, interval):
            return "measurments/statistics/clients/\(userId)/steps"
        case let .getStatisticsClientsWeight(userId, interval):
            return "measurments/statistics/clients/\(userId)/weight"
        case let .getFoodDiaryStatisticsClientsEvents(userId, interval):
            return "foodDiary/statistics/clients/\(userId)/events"
        }
    }
    
    var authorizationType: AuthorizationType? {
        return .bearer
    }
    
    var method: Moya.Method {
        return .get
    }
        
    var task: Task {
        let deviceName = "\(UIDevice.current.name) \(UIDevice.current.model)"
        switch self {
        case .getStatisticsClient,
                .getMeasurmentStatisticClientsAdditionTask:
            return .requestPlain
        case let .getStatisticsClientsActivity(_, interval),
            let .getStatisticsClientsStepsExecution(_, interval),
            let .getStatisticsClientsCaloriesExecution(_, interval),
            let .getStatisticsClientsPfcExecution(_, interval),
            let .getStatisticsClientsCalories(_, interval),
            let .getStatisticsClientsSteps(_, interval),
            let .getStatisticsClientsWeight(_, interval),
            let .getFoodDiaryStatisticsClientsEvents(_, interval):
            let parameters: [String : Any] = [
                "interval": interval
            ]
            return .requestParameters(parameters: parameters, encoding: URLEncoding.queryString)
        case let .getMeasurmentStatisticClientsAdditionTaskMedia(userId, sortDate):
            let parameters: [String : Any] = [
                "sortDate": sortDate
            ]
            return .requestParameters(parameters: parameters, encoding: URLEncoding.queryString)
        }
    }
    
    var validationType: ValidationType { return .successCodes }
}


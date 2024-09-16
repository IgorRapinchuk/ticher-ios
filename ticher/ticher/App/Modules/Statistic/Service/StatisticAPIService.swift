

import Moya

enum StatisticAPIService {
    case getStatisticsClient(userId: String, date: String)
    case getMeasurmentStatisticClientsAdditionTask(userId: String)
    case getMeasurmentStatisticClientsAdditionTaskMedia(userId: String)
    case getStatisticsClientsActivity(userId: String, interval: Int)
    case getStatisticsClientsStepsExecution(userId: String, interval: Int)
    case getStatisticsClientsCaloriesExecution(userId: String, interval: Int)
    case getStatisticsClientsPfcExecution(userId: String, interval: Int)
    case getStatisticsClientsCalories(userId: String, interval: Int)
    case getStatisticsClientsSteps(userId: String, interval: Int)
    case getStatisticsClientsWeight(userId: String, interval: Int)
    case getFoodDiaryStatisticsClientsEvents(userId: String)
}

extension StatisticAPIService: BaseAPIService, AccessTokenAuthorizable {
    var path: String {
        switch self {
        case let .getStatisticsClient(userId, date):
            return "statistics/clients/\(userId)/\(date)"
        case let .getMeasurmentStatisticClientsAdditionTask(userId):
            return "measurments/statistics/clients/\(userId)/additional-task"
        case let .getMeasurmentStatisticClientsAdditionTaskMedia(userId):
            return "measurments/statistics/clients/\(userId)/additional-task/media"
        case let .getStatisticsClientsActivity(userId, interval):
            return "measurments/statistics/clients/\(userId)/activity/\(interval)"
        case let .getStatisticsClientsStepsExecution(userId, interval):
            return "measurments/statistics/clients/\(userId)/steps/execution/\(interval)"
        case let .getStatisticsClientsCaloriesExecution(userId, interval):
            return "foorDiary/statistics/clients/\(userId)/calories/execution/\(interval)"
        case let .getStatisticsClientsPfcExecution(userId, interval):
            return "foorDiary/statistics/clients/\(userId)/pfc/execution/\(interval)"
        case let .getStatisticsClientsCalories(userId, interval):
            return "measurments/statistics/clients/\(userId)/calories/\(interval)"
        case let .getStatisticsClientsSteps(userId, interval):
            return "measurments/statistics/clients/\(userId)/steps/\(interval)"
        case let .getStatisticsClientsWeight(userId, interval):
            return "measurments/statistics/clients/\(userId)/weight/\(interval)"
        case let .getFoodDiaryStatisticsClientsEvents(userId):
            return "foorDiary/statistics/clients/\(userId)/events"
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
            .getMeasurmentStatisticClientsAdditionTask,
            .getMeasurmentStatisticClientsAdditionTaskMedia,
            .getStatisticsClientsActivity,
            .getStatisticsClientsStepsExecution,
            .getStatisticsClientsCaloriesExecution,
            .getStatisticsClientsPfcExecution,
            .getStatisticsClientsCalories,
            .getStatisticsClientsSteps,
            .getStatisticsClientsWeight,
            .getFoodDiaryStatisticsClientsEvents:
            return .requestPlain
        }
    }
    
    var validationType: ValidationType { return .successCodes }
}


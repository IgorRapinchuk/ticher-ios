

import Moya

enum StatisticAPIService {
    case getStatisticsClient(userId: String, date: String)
    case getMeasurmentStatisticClientsAdditionTask(userId: String)
    case getMeasurmentStatisticClientsAdditionTaskMedia(userId: String)
    case getStatisticsClientsActivity(userId: String)
    case getStatisticsClientsStepsExecution(userId: String)
    case getStatisticsClientsSteps(userId: String)
    case getStatisticsClientsWeight(userId: String)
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
        case let .getStatisticsClientsActivity(userId):
            return "measurments/statistics/clients/\(userId)/activity"
        case let .getStatisticsClientsStepsExecution(userId):
            return "measurments/statistics/clients/\(userId)/steps/execution"
        case let .getStatisticsClientsSteps(userId):
            return "measurments/statistics/clients/\(userId)/steps"
        case let .getStatisticsClientsWeight(userId):
            return "measurments/statistics/clients/\(userId)/weight"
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
            .getStatisticsClientsSteps,
            .getStatisticsClientsWeight:
            return .requestPlain
        }
    }
    
    var validationType: ValidationType { return .successCodes }
}


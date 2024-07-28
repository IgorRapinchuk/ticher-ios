

import Moya

enum MeasurmentsAPIService {
    case getMeasurments(date: String)
    case measurmentEvent(model: CreateMeasurmentEventDTO)
    case updateMeasurmentEvent(id: String, model: CreateMeasurmentEventDTO)
    case measurmentAdditionalTask(date: String, model: MeasurmentAdditionalTaskDTO)
}

extension MeasurmentsAPIService: BaseAPIService, AccessTokenAuthorizable {
    var path: String {
        switch self {
        case let .getMeasurments(date):
            return "measurments/\(date)"
        case .measurmentEvent:
            return "measurment-events"
        case let .updateMeasurmentEvent(id, _):
            return "measurment-events/\(id)"
        case let .measurmentAdditionalTask(date, _):
            return "measurment-additional-tasks/\(date)"
        }
    }
    
    var authorizationType: AuthorizationType? {
        switch self {
        case .getMeasurments, .measurmentEvent, .updateMeasurmentEvent, .measurmentAdditionalTask:
            return .bearer
        }
    }
    
    var method: Moya.Method {
        switch self {
        case .getMeasurments:
            return .get
        case .measurmentEvent:
            return .post
        case .updateMeasurmentEvent, .measurmentAdditionalTask:
            return .put
        }
    }
        
    var task: Task {
        let deviceName = "\(UIDevice.current.name) \(UIDevice.current.model)"
        switch self {
        case .getMeasurments:
            return .requestPlain
//        case .deleteFoodEvents:
//            return .requestParameters(parameters: [:], encoding: parameterEncoding)
        case .updateMeasurmentEvent(_, let model):
            let trainingSession: [String : Any] = [
                "id": model.trainingSession.id,
                "type": model.trainingSession.type,
                "duration": model.trainingSession.duration,
                "intensity": model.trainingSession.intensity
            ]
            
            let parameters: [String : Any] = [
                "steps": model.steps,
                "weight": model.weight,
                "trainingSessions":trainingSession
            ]

            return .requestParameters(parameters: parameters, encoding: parameterEncoding)
        case .measurmentEvent(model: let model):
            let trainingSession: [String : Any] = [
                "type": model.trainingSession.type,
                "duration": model.trainingSession.duration,
                "intensity": model.trainingSession.intensity
            ]
            
            let parameters: [String : Any] = [
                "date": model.date,
                "steps": model.steps,
                "weight": model.weight,
                "trainingSessions":trainingSession
            ]
            
            return .requestParameters(parameters: parameters, encoding: parameterEncoding)
        case let .measurmentAdditionalTask(date, model):
            let parameters: [String : Any] = [
                "neck": model.neck,
                "hips": model.hips,
                "waist": model.waist,
                "neckMedia": model.neckMedia.uri,
                "hipsMedia": model.hipsMedia.uri,
                "waistMedia": model.waistMedia.uri,
            ]
            
            return .requestParameters(parameters: parameters, encoding: parameterEncoding)
        }
    }
    
    var validationType: ValidationType { return .successCodes }
}


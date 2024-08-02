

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
        case .updateMeasurmentEvent(_, let model):
            var trainingSession: [[String : Any]] = [[String : Any]]()
            model.trainingSession.forEach { training in
                var params = [
                    "id": training.id,
                    "type": training.type,
                    "duration": training.duration,
                ]
                if let intensity = training.intensity {
                    params["intensity"] = intensity
                }
                trainingSession.append(params)
            }
            
            var parameters: [String : Any] = [
                "trainingSessions":trainingSession
            ]
            
            if let steps = model.steps {
                parameters["steps"] = steps
            }
            
            if let weight = model.weight {
                parameters["weight"] = weight
            }

            return .requestParameters(parameters: parameters, encoding: parameterEncoding)
        case .measurmentEvent(model: let model):
            var trainingSession: [[String : Any]] = [[String : Any]]()
            model.trainingSession.forEach { training in
                var params = [
                    "type": training.type,
                    "duration": training.duration,
                ]
                if let intensity = training.intensity {
                    params["intensity"] = intensity
                }
                trainingSession.append(params)
            }
            
            var parameters: [String : Any] = [
                "date": model.date,
                "trainingSessions":trainingSession
            ]
            
            if let steps = model.steps {
                parameters["steps"] = steps
            }
            
            if let weight = model.weight {
                parameters["weight"] = weight
            }
            
            return .requestParameters(parameters: parameters, encoding: parameterEncoding)
        case let .measurmentAdditionalTask(_, model):
            var formData = [Moya.MultipartFormData]()
            
            if let neck = model.neck {
                formData.append(Moya.MultipartFormData(
                    provider: .data(neck.description.data(using: .utf8) ?? Data()),
                    name: "neck",
                    mimeType: "text/plain"
                ))
            }
            
            if let hips = model.hips {
                formData.append(Moya.MultipartFormData(
                    provider: .data(hips.description.data(using: .utf8) ?? Data()),
                    name: "hips",
                    mimeType: "text/plain"
                ))
            }
            
            if let waist = model.waist {
                formData.append(Moya.MultipartFormData(
                    provider: .data(waist.description.data(using: .utf8) ?? Data()),
                    name: "waist",
                    mimeType: "text/plain"
                ))
            }
            
            if let neckData = model.neckData {
                formData.append(Moya.MultipartFormData(
                    provider: .data(neckData),
                    name: "neckMedia",
                    fileName: model.neckMedia?.url,
                    mimeType: "image/jpeg"
                ))
            }
            
            if let hipsData = model.hipsData {
                formData.append(Moya.MultipartFormData(
                    provider: .data(hipsData),
                    name: "hipsMedia",
                    fileName: model.hipsMedia?.url,
                    mimeType: "image/jpeg"
                ))
            }
            
            if let waistData = model.waistData {
                formData.append(Moya.MultipartFormData(
                    provider: .data(waistData),
                    name: "waistMedia",
                    fileName: model.waistMedia?.url,
                    mimeType: "image/jpeg   "
                ))
            }
                
            return .uploadMultipart(formData)
        }
    }
    
    var validationType: ValidationType { return .successCodes }
}


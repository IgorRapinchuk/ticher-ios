//
//  BaseAPIService.swift
//  FKN
//
//  Created by likosoft on 28.04.2022.
//

import Moya

protocol BaseAPIService: TargetType {
}

extension BaseAPIService {
    var baseURL: URL {
        if IsProd.isProd {
            return URL(string: "https://ticher.com/api/")!
        } else {
            return URL(string: "https://stage.ticher.com/api/")!
        }
    }

    var headers: [String : String]? {
        ["Content-type" : "application/json; charset=UTF-8", "Timezone" : TimeZone.current.identifier, "Client-Platform" : "ios", "Accept" : "application/json"]
    }
    
    var sampleData: Data { Data() }
    
    var parameterEncoding: ParameterEncoding {
         JSONEncoding.default
    }
}

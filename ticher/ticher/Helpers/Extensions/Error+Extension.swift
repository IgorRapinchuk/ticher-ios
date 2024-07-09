//
//  Error+Extension.swift
//  FKN
//
//  Created by Евгений Король on 22.10.2022.
//

import Foundation
import Moya
import Alamofire

extension Error {
    var userFriendlyMessage: String {
        let networkErrors = [NSURLErrorNetworkConnectionLost, NSURLErrorNotConnectedToInternet, NSURLErrorDataNotAllowed, NSURLErrorTimedOut,]
        var underlyingCode: Int?
        if let moyaError = self as? MoyaError {
            switch moyaError {
            case .underlying(let error, _):
                // Try to get the correct status code from the most specific to the most general approach.
                // This enables to log the correct (most low level) status code to Crashlytics without switching over
                // each single case of Alamofire.AFError.
                // Read about NSURLError codes on https://stackoverflow.com/a/47328885/971329
                if let underlyingError = (error as? Alamofire.AFError)?.underlyingError {
                    underlyingCode = (underlyingError as NSError).code
                } else if let alamofireError = error as? Alamofire.AFError {
                    underlyingCode = (alamofireError as NSError).code
                } else {
                    underlyingCode = (error as NSError).code
                }
            default: break
            }
        }
        
        
        if
            networkErrors.contains(underlyingCode ?? (self as NSError).code) {
            return "Пожалуйста, проверьте подключение к Интернету"
        } else {
            return (self as? MainError)?.message?.text ?? localizedDescription
        }
    }
}

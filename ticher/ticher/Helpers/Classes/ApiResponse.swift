//
//  ApiResponse.swift
//  Prinston
//
//  Created by LikoSoft on 26.05.2021.
//

import Foundation

struct ApiDataResponse<DataType: Codable>: Codable {
    let data: DataType
}

struct ApiDataAndStatusResponse<DataType: Decodable>: Decodable {
    let data: DataType?
    let status: String?
}

struct OptionalApiResponse<DataType: Decodable>: Decodable {
    let data: DataType?
}

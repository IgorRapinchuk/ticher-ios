//
//  Blocks.swift
//  Prinston
//
//  Created by LikoSoft on 03.05.2021.
//

import Foundation

typealias VoidBlock = () -> ()
typealias BoolBlock = (Bool) -> Void
typealias IntBlock = (Int) -> Void
typealias StringBlock = (String) -> Void
typealias DoubleBlock = (Double) -> Void
typealias URLBlock = (URL) -> Void
typealias ErrorCompletionBlock = (@escaping OptionalErrorBlock) -> ()
typealias ErrorBlock = (NSError) -> ()
typealias OptionalErrorBlock = (NSError?) -> ()
typealias CompletionBlock = (_ completion: VoidBlock?) -> ()
typealias ResponseBool = (ResponseResult<Bool>) -> Void

enum ResponseResult <T> {
    case success(T)
    case failed(Error)
}

enum PurchaseResult {
    case success(String)
    case canceled
    case error(Error)
    case inProgress
}

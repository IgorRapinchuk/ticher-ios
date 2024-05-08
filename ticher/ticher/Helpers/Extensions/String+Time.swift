//
//  String+Time.swift
//  FKN
//
//  Created by Eugeni Lazakovich on 3.12.23.
//

import Foundation

extension String {
    /// Передавать строку строго в виде 00:00:00 или 00:00
    func timeIntervalFromUserFriendly() -> TimeInterval {
        let timesArray = self.components(separatedBy: ":")
        
        if timesArray.count == 3 {
            let hours = (Double(timesArray[0]) ?? .zero) * 3600
            let minutes = (Double(timesArray[1]) ?? .zero) * 60
            let seconds = Double(timesArray[2]) ?? .zero
            return hours + minutes + seconds
        } else {
            let minutes = (Double(timesArray[0]) ?? .zero) * 60
            let seconds = Double(timesArray[1]) ?? .zero
            return minutes + seconds
        }
    }
}

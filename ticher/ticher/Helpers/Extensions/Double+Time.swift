//
//  Int+Time.swift
//  FKN
//
//  Created by Евгений Король on 23.10.2022.
//

import Foundation

extension Double {
    func minutesAndSecondsUserFriendly() -> String {
        let currentSeconds = Int(self)
        let hours = currentSeconds / 3600
        let minutes = (currentSeconds % 3600) / 60
        let seconds = (currentSeconds % 3600) % 60
        if hours >= 1 {
            return "\(getHoursFrom(seconds: hours)):\(getMinutesFrom(seconds: minutes)):\(getStringFrom(seconds: seconds))"
        } else {
            return "\(getMinutesFrom(seconds: minutes)):\(getStringFrom(seconds: seconds))"
        }
    }

    private func getStringFrom(seconds: Int) -> String {
        return seconds < 10 ? "0\(seconds)" : "\(seconds)"
    }
    
    private func getMinutesFrom(seconds: Int) -> String {
        return seconds < 10 ? "0\(seconds)" : "\(seconds)"
    }
    
    private func getHoursFrom(seconds: Int) -> String {
        return seconds < 10 ? "0\(seconds)" : "\(seconds)"
    }
}

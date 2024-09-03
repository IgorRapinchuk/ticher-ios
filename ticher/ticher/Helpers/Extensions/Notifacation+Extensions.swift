//
//  Notifacation+Extensions.swift
//  FKN
//
//  Created by Евгений Король on 21.12.2022.
//

import Foundation

extension Notification.Name {
    static let logout = Notification.Name("NotificationLogout")
    static let privacy = NSAttributedString.ActionName(rawValue: "Privacy")
    static let courses = NSAttributedString.ActionName(rawValue: "Courses")
}

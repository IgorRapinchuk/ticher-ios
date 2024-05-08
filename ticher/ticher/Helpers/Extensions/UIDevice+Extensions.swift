//
//  UIDevice+Extensions.swift
//  FKN
//
//  Created by Евгений Король on 17.10.2022.
//

import UIKit
import AVFoundation
import AudioToolbox

extension UIDevice {
    static func vibrate() {
        AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
    }
}

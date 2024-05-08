//
//  UISegmentControl+Extensions.swift
//  FKN
//
//  Created by Евгений Король on 21.12.2022.
//

import UIKit

extension UISegmentedControl {
    func fixWhiteBackground(){
        if #available(iOS 13.0, *) {
            //just to be sure it is full loaded
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                for i in 0...(self.numberOfSegments - 1)  {
                    let backgroundSegmentView = self.subviews[i]
                    //it is not enogh changing the background color. It has some kind of shadow layer
                    backgroundSegmentView.isHidden = true
                }
            }
        }
    }
}

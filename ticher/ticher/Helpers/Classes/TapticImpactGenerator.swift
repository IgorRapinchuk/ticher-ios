//
//  TapticImpactGenerator.swift
//  FKN
//
//  Created by Евгений Король on 26.09.2023.
//

import UIKit

public final class TapticImpactGenerator {
    private var feedbackGenerator: AnyObject?

    public static func createHeavyImpactGenerator() -> TapticImpactGenerator {
        let generator = TapticImpactGenerator()
        let feedbackGenerator = UIImpactFeedbackGenerator(style: .medium)
        feedbackGenerator.prepare()
        generator.feedbackGenerator = feedbackGenerator
        return generator
    }
    
    public static func createLightImpactGenerator() -> TapticImpactGenerator {
        let generator = TapticImpactGenerator()
        let feedbackGenerator = UIImpactFeedbackGenerator(style: .light)
        feedbackGenerator.prepare()
        generator.feedbackGenerator = feedbackGenerator
        return generator
    }

    // MARK: - Taptic feedback

    public func generateFeedback() {
        if let generator = feedbackGenerator as? UIImpactFeedbackGenerator {
            generator.impactOccurred()
        }
    }
}


import Foundation
import UIKit

struct Measure {
    var weight: Int? = nil
    var step: Int? = nil
    var calories: Int? = nil
    var trainigId: Int? = nil
    var training: String? = nil
    var trainingSection: [Training] = []
    
    init(weight: Int? = nil, step: Int? = nil, calories: Int? = nil, trainigId: Int? = nil, training: String? = nil, trainingSection: [Training] = []) {
        self.weight = weight
        self.step = step
        self.calories = calories
        self.trainigId = trainigId
        self.training = training
        self.trainingSection = trainingSection
    }
}

struct Training {
    var typeTraining: String? = nil
    var timeTraining: Int? = nil
    var uniform: String? = nil
    
    init(typeTraining: String? = nil, timeTraining: Int? = nil, uniform: String? = nil) {
        self.typeTraining = typeTraining
        self.timeTraining = timeTraining
        self.uniform = uniform
    }
}

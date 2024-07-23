
import Foundation
import UIKit

struct Measure {
    var weight: Int? = nil
    var step: Int? = nil
    var calories: Int? = nil
    var trainigId: Int? = nil
    var training: String? = nil
    var trainingSection: [Training] = []
    var neck: Int? = nil
    var waist: Int? = nil
    var hips: Int? = nil
    var photo: MeasurePhoto = MeasurePhoto()
    
    init(weight: Int? = nil, step: Int? = nil, calories: Int? = nil, trainigId: Int? = nil, training: String? = nil, trainingSection: [Training] = [], neck: Int? = nil, waist: Int? = nil, hips: Int? = nil, photo: MeasurePhoto = MeasurePhoto()) {
        self.weight = weight
        self.step = step
        self.calories = calories
        self.trainigId = trainigId
        self.training = training
        self.trainingSection = trainingSection
        self.neck = neck
        self.waist = waist
        self.hips = hips
        self.photo = photo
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

struct MeasurePhoto {
    var frontPhoto: String? = nil
    var sidePhoto: String? = nil
    var backPhoto: String? = nil
    
    init(frontPhoto: String? = nil, sidePhoto: String? = nil, backPhoto: String? = nil) {
        self.frontPhoto = frontPhoto
        self.sidePhoto = sidePhoto
        self.backPhoto = backPhoto
    }
}

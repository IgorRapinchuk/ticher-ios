
import Foundation
import UIKit

struct MeasurmentAdditionalTaskDTO: Codable {
    var id: Int = .zero
    var date: String = ""
    var neck: Int? = nil
    var waist: Int? = nil
    var hips: Int? = nil
    var neckData: Data? = nil
    var waistData: Data? = nil
    var hipsData: Data? = nil
    var neckMedia: MeasurmentMediaDTO? = nil
    var waistMedia: MeasurmentMediaDTO? = nil
    var hipsMedia: MeasurmentMediaDTO? = nil
    
    init(
        id: Int = .zero,
        date: String = "",
        neck: Int? = nil,
        waist: Int? = nil,
        hips: Int? = nil,
        neckMedia: MeasurmentMediaDTO? = nil,
        waistMedia: MeasurmentMediaDTO? = nil,
        hipsMedia: MeasurmentMediaDTO? = nil
    ) {
        self.id = id
        self.date = date
        self.neck = neck
        self.waist = waist
        self.hips = hips
        self.neckMedia = neckMedia
        self.waistMedia = waistMedia
        self.hipsMedia = hipsMedia
    }
    
    func isFull() -> Bool {
        UserStorage.isMale
        ? neck != nil &&
        waist != nil &&
        neckMedia != nil &&
        waistMedia != nil &&
        hipsMedia != nil
        : neck != nil &&
        waist != nil &&
        hips != nil &&
        neckMedia != nil &&
        waistMedia != nil &&
        hipsMedia != nil
    }
    
    func isEmpty() -> Bool {
        UserStorage.isMale
        ? neck == nil &&
        waist == nil &&
        neckData == nil &&
        waistData == nil &&
        hipsData == nil
        : neck == nil &&
        waist == nil &&
        hips == nil &&
        neckData == nil &&
        waistData == nil &&
        hipsData == nil
    }
}

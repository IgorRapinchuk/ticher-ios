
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
    var neckMedia: MeasurmentMediaDTO = MeasurmentMediaDTO()
    var waistMedia: MeasurmentMediaDTO = MeasurmentMediaDTO()
    var hipsMedia: MeasurmentMediaDTO = MeasurmentMediaDTO()
    
    init(
        id: Int = .zero,
        date: String = "",
        neck: Int? = nil,
        waist: Int? = nil,
        hips: Int? = nil,
        neckMedia: MeasurmentMediaDTO = MeasurmentMediaDTO(),
        waistMedia: MeasurmentMediaDTO = MeasurmentMediaDTO(),
        hipsMedia: MeasurmentMediaDTO = MeasurmentMediaDTO()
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
        neck != nil &&
        waist != nil &&
        hips != nil &&
        neckMedia != nil &&
        waistMedia != nil &&
        hipsMedia != nil
    }
}


import Foundation

enum BodyMassType: String, Equatable {
    case criticalUnderweight = "criticalUnderweight"
    case underweight = "underweight"
    case norm = "norm"
    case overweight = "overweight"
    case firstDegreeObesity = "firstDegreeObesity"
    case secondDegreeObesity = "secondDegreeObesity"
    case thirdDegreeObesity = "thirdDegreeObesity"
    
    func getTitle() -> String {
        switch self {
        case .criticalUnderweight:
            return "Выраженный дефицит массы тела"
        case .underweight:
            return "Недостаточная (дефицит) массы тела"
        case .norm:
            return "Норма"
        case .overweight:
            return "Избыточная масса тела (предожирение)"
        case .firstDegreeObesity:
            return "Ожирение первой степени"
        case .secondDegreeObesity:
            return "Ожирение второй степени"
        case .thirdDegreeObesity:
            return "Ожирение третьей степень (морбидное)"
        }
    }
}

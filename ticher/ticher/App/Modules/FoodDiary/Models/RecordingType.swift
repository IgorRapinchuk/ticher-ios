
import Foundation

enum RecordingType: Equatable {
    case quickAddProduct
    case quickEditProduct
    case personEditProduct
    case doneEditProduct
    case personAddProduct
    case doneAddProduct

//    static func ==(lhs: RecordingType, rhs: RecordingType) -> Bool {
//        switch (lhs, rhs) {
//        case (let .customProduct(lhsField), let .customProduct(rhsField)):
//            return lhsField == rhsField
//        default:
//            return false
//        }
//    }
}

enum RecordingFields {
    case eating
    case nameProduct
    case typeProduct
    case nameMaker
    case country
    case barcode
    case nutritionalValue
    case calories
    case proteins
    case fats
    case carbohydrates
    case publicProduct
}

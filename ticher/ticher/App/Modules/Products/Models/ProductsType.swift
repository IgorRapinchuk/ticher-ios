
import Foundation

enum ProductsType: Int {
    case all
    case myProducts
    case favourites
    
    func getString() -> String {
        switch self {
        case .all:
            return "all"
        case .myProducts:
            return "private"
        case .favourites:
            return "favorite"
        }
    }
}

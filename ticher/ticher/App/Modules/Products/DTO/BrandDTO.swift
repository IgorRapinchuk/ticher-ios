

import Foundation
import UIKit

struct BrandDTO: Codable {
    let totalCount: Int
    let offset: Int
    let limit: Int
    let items: [ProductBrandDTO]
}

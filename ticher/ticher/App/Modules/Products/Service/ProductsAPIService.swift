

import Moya

enum ProductsAPIService {
    case getProductsProfile(id: Int)
    case deleteProduct(id: Int)
    case products(offset: Int, limit: Int, search: String, type: String)
    case createProducts(model: CreateProduct)
    case addFavourites(id: Int)
    case deleteFavourites(id: Int)
}

extension ProductsAPIService: BaseAPIService, AccessTokenAuthorizable {
    var path: String {
        switch self {
        case let .getProductsProfile(id), let .deleteProduct(id):
            return "products/\(id)"
        case .products, .createProducts:
            return "products"
        case .addFavourites(let id), .deleteFavourites(let id):
            return "products/favorites/\(id)"
        }
    }
    
    var authorizationType: AuthorizationType? {
        switch self {
        case .getProductsProfile, .deleteProduct, .products, .createProducts, .addFavourites, .deleteFavourites:
            return .bearer
        }
    }
    
    var method: Moya.Method {
        switch self {
        case .createProducts:
            return .post
        case .products, .getProductsProfile:
            return .get
        case .deleteProduct, .deleteFavourites:
            return .delete
        case .addFavourites:
            return .put
        }
    }
        
    var task: Task {
        let deviceName = "\(UIDevice.current.name) \(UIDevice.current.model)"
        switch self {
        case .getProductsProfile, .deleteProduct:
            return .requestPlain
        case .addFavourites, .deleteFavourites:
            return .requestParameters(parameters: [:], encoding: parameterEncoding)
        case let .products(offset, limit, search, type):
            let parameters: [String : Any] = [
                "offset": offset,
                "limit": limit,
                "search": search,
                "type": type
            ]
            return .requestParameters(parameters: parameters, encoding: URLEncoding.queryString)
        case let .createProducts(model):
            var parameters: [String : Any] = [
                "name": model.name,
                "type": model.type,
                "unit": model.unit,
                "calories": model.calories,
                "proteins": model.proteins,
                "fats": model.fats,
                "carbohydrates": model.carbohydrates,
                "isPublic": model.isPublic
            ]
            if let brand = model.brand {
                let parametersBrand: [String : Any] = [
                    "id": brand.id,
                    "name": brand.name,
                ]
                parameters["brand"] = parametersBrand
            }
            
            if let countryId = model.countryId {
                parameters["countryId"] = countryId
            }
            
            if let barcode = model.barcode {
                parameters["barcode"] = barcode
            }
            
            return .requestParameters(parameters: parameters, encoding: parameterEncoding)
        }
    }
    
    var validationType: ValidationType { return .successCodes }
}


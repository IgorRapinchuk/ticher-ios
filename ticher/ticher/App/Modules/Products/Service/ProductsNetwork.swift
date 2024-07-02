
import Foundation
import Moya

final class ProductsNetwork: BaseNetwork {
    init() {
        super.init(keyWindowGetter: ApplicationKeyWindowGetter())
    }
    
    private let authPlugin = AccessTokenPlugin { _ in TokenKeychainStorage.accessToken ?? "" }
    private lazy var provider = MoyaProvider<ProductsAPIService>(plugins: [authPlugin])
        
    func createProducts(model: CreateProduct, completion: @escaping (Result<ProductDTO, Error>) -> Void) {
        provider.request(.createProducts(model: model)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func getProducts(offset: Int, limit: Int, search: String, type: String, completion: @escaping (Result<ProductLimitDTO, Error>) -> Void) {
        provider.request(.products(offset: offset, limit: limit, search: search, type: type)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func getProductsProfile(id: Int, completion: @escaping (Result<ProductDTO, Error>) -> Void) {
        provider.request(.getProductsProfile(id: id)) { [weak self] result in
            self?.processResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func deleteFavourites(id: Int, completion: @escaping (Result<Void, Error>) -> Void) {
        provider.request(.deleteFavourites(id: id)) { [weak self] result in
            self?.processEmptyResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func addFavourites(id: Int, completion: @escaping (Result<Void, Error>) -> Void) {
        provider.request(.addFavourites(id: id)) { [weak self] result in
            self?.processEmptyResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
    
    func deleteProduct(id: Int, completion: @escaping (Result<Void, Error>) -> Void) {
        provider.request(.deleteProduct(id: id)) { [weak self] result in
            self?.processEmptyResponse(isValidNeeded: false, result: result, completion: completion)
        }
    }
}

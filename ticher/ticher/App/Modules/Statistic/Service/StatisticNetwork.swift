
import Foundation
import Moya

final class StatisticNetwork: BaseNetwork {
    init() {
        super.init(keyWindowGetter: ApplicationKeyWindowGetter())
    }
    
    private let authPlugin = AccessTokenPlugin { _ in TokenKeychainStorage.accessToken ?? "" }
    private lazy var provider = MoyaProvider<StatisticAPIService>(plugins: [authPlugin])
}

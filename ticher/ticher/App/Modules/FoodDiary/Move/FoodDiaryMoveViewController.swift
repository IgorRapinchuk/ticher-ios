
import UIKit
import Moya
import AuthenticationServices
import FloatingPanel


private extension Appearance {
    var navigationBarConfiguration: UIViewController.NavigationBarConfiguration {
        .init(
            tintColor: .black,
            barTintColor: .white,
            textColor: .black,
            isTranslucent: true,
            backgroundImage: nil,
            shadowImage: nil
        )
    }
}

protocol FoodDiaryMoveViewDelegate: AnyObject {
    func moveFood(toFoodSection: FoodSections?)
}

final class FoodDiaryMoveViewController: UIViewController {
    // MARK: - Types
    
    // MARK: - Subview Properties
    
    private let contentView = FoodDiaryMoveView()
    
    // MARK: - Init
    
    init() {
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
    
    // MARK: - Private Properties
    
    private let foodDiaryNetwork = FoodDiaryNetwork()
    weak var delegate: FoodDiaryMoveViewDelegate?
    
    override func loadView() {
        super.loadView()
        view = contentView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
    }
    
    // MARK: - Private func
    
}

// MARK: - FoodDiaryMoveViewEventsRespondable

extension FoodDiaryMoveViewController: FoodDiaryMoveViewEventsRespondable {
    func doneTapped(id: Int?) {
        delegate?.moveFood(toFoodSection: FoodSections(rawValue: id ?? .zero))
    }
}



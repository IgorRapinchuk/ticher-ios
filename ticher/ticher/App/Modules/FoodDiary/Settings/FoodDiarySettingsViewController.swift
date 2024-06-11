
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

protocol FoodDiarySettingsViewDelegate: AnyObject {
    func tapEdit()
    func tapMove()
    func tapDelete()
}

final class FoodDiarySettingsViewController: UIViewController {
    // MARK: - Types
    
    // MARK: - Subview Properties
    
    private let contentView = FoodDiarySettingsView()
    
    // MARK: - Init
    
    init() {
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
    
    // MARK: - Private Properties
    
    private let foodDiaryNetwork = FoodDiaryNetwork()
    weak var delegate: FoodDiarySettingsViewDelegate?
    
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

// MARK: - FoodDiarySettingsViewEventsRespondable

extension FoodDiarySettingsViewController: FoodDiarySettingsViewEventsRespondable {
    func tapView(id: Int) {
        dismiss(animated: true)
        switch FoodSettings(rawValue: id) {
        case .edit:
            delegate?.tapEdit()
        case .move:
            delegate?.tapMove()
        case .delete:
            delegate?.tapDelete()
        case .none:
            break
        }
    }
}



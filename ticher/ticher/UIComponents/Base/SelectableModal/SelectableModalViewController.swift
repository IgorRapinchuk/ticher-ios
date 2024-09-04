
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

protocol SelectableModalViewViewDelegate: AnyObject {
    func didTapView(type: SelectableModalViewController.SelectableModalType, id: Int)
}

final class SelectableModalViewController: UIViewController {
    // MARK: - Types
    
    enum SelectableModalType {
        case move
        case settingsQuickRecords
        case settingsFoodEvent
        case settingsMyProduct
        case searchProduct
        case complainMaterials
        case variantsComplain
    }
    
    // MARK: - Subview Properties
    
    private let contentView = SelectableModalView()
    
    // MARK: - Init
    
    init() {
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
    
    // MARK: - Private Properties
    
    private let foodDiaryNetwork = FoodDiaryNetwork()
    weak var delegate: SelectableModalViewViewDelegate?
    var type: SelectableModalType?
    var viewModel: SelectableModalView.ViewModel?
    
    override func loadView() {
        super.loadView()
        view = contentView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        guard let viewModel = viewModel else { return }
        contentView.configure(with: viewModel)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
    }
    
    // MARK: - Private func
    
}

// MARK: - SelectableModalViewEventsRespondable

extension SelectableModalViewController: SelectableModalViewEventsRespondable {
    func doneTapped(id: Int?) {
        dismiss(animated: true)
        guard let type = type else { return }
        delegate?.didTapView(type: type, id: id ?? .zero)
    }
}



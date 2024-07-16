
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

protocol TrainingTypeModalViewDelegate: AnyObject {
    func didTapView(type: TrainingTypeModalViewController.SelectableModalType, id: Int)
}

final class TrainingTypeModalViewController: UIViewController {
    // MARK: - Types
    
    enum SelectableModalType {
        case isTrainingToday
        case trainigType
        case sportUniform
    }
    
    // MARK: - Subview Properties
    
    private let contentView = TrainingTypeModalView()
    
    // MARK: - Init
    
    init() {
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
    
    // MARK: - Private Properties
    
    weak var delegate: TrainingTypeModalViewDelegate?
    var type: SelectableModalType?
    var viewModel: TrainingTypeModalView.ViewModel?
    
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

extension TrainingTypeModalViewController: TrainingTypeModalViewEventsRespondable {
    func doneTapped(id: Int?) {
        dismiss(animated: true)
        guard let type = type else { return }
        delegate?.didTapView(type: type, id: id ?? .zero)
    }
}



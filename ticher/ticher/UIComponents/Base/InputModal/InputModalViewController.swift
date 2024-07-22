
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

protocol InputModalViewDelegate: AnyObject {
    func doneButtonTapped(to value: Int?, id: Int)
    func heightUpdate(to: CGFloat)
}


final class InputModalViewController: UIViewController {
    // MARK: - Types
    
    // MARK: - Subview Properties
    
    private let contentView = InputModalView()
    private let id: Int
    
    // MARK: - Init
    
    init(id: Int = .zero, title: String, inputViewModel: InputView.ViewModel, buttonTitle: String) {
        self.id = id
        self.titleLabel = title
        self.inputViewModel = inputViewModel
        self.buttonTitle = buttonTitle
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
    
    // MARK: - Private Properties
    
    private let foodDiaryNetwork = FoodDiaryNetwork()
    weak var delegate: InputModalViewDelegate?
    private let titleLabel: String
    private let inputViewModel: InputView.ViewModel
    private let buttonTitle: String
    
    override func loadView() {
        super.loadView()
        view = contentView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        contentView.configure(with: InputModalView.ViewModel(
            title: titleLabel,
            inputViewModal: inputViewModel,
            buttonTitle: buttonTitle
        ))
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
    }
    
    // MARK: - Private func
    
}

extension InputModalViewController: InputModalViewEventsRespondable {
    func heightUpdate(to value: CGFloat) {
        delegate?.heightUpdate(to: value)
    }
    
    func select(text: String) {
        view.endEditing(true)
        dismiss(animated: true)
        delegate?.doneButtonTapped(to: Int(text), id: id)
    }
}



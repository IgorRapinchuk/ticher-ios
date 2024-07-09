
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

protocol FoodDiaryEditViewDelegate: AnyObject {
    func doneButtonTapped(to value: Int?)
    func heightUpdate(to: CGFloat)
}


final class FoodDiaryEditViewController: UIViewController {
    // MARK: - Types
    
    // MARK: - Subview Properties
    
    private let contentView = FoodDiaryEditView()
    
    // MARK: - Init
    
    init(title: String, inputViewModel: InputView.ViewModel) {
        self.titleLabel = title
        self.inputViewModel = inputViewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
    
    // MARK: - Private Properties
    
    private let foodDiaryNetwork = FoodDiaryNetwork()
    weak var delegate: FoodDiaryEditViewDelegate?
    private let titleLabel: String
    private let inputViewModel: InputView.ViewModel
    
    override func loadView() {
        super.loadView()
        view = contentView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        contentView.configure(with: FoodDiaryEditView.ViewModel(
            title: titleLabel,
            weightViewModel: inputViewModel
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

extension FoodDiaryEditViewController: FoodDiaryEditViewEventsRespondable {
    func heightUpdate(to value: CGFloat) {
        delegate?.heightUpdate(to: value)
    }
    
    func selectWeight(text: String) {
        view.endEditing(true)
        dismiss(animated: true)
        delegate?.doneButtonTapped(to: Int(text))
    }
}



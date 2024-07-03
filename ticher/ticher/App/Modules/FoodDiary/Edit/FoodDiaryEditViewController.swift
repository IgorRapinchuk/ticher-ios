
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
    func editWeight(to weight: Int?)
}


final class FoodDiaryEditViewController: UIViewController {
    // MARK: - Types
    
    // MARK: - Subview Properties
    
    private let contentView = FoodDiaryEditView()
    
    // MARK: - Init
    
    init() {
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
    
    // MARK: - Private Properties
    
    private let foodDiaryNetwork = FoodDiaryNetwork()
    weak var delegate: FoodDiaryEditViewDelegate?
    
    override func loadView() {
        super.loadView()
        view = contentView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        contentView.configure(with: FoodDiaryEditView.ViewModel(weightViewModel: InputView.ViewModel(
            id: .zero,
            keyboardType: .numberPad,
            title: "Вес, гр",
            placeholder: ". . .",
            delegate: nil
        )))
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
    func selectWeight(text: String) {
        view.endEditing(true)
        dismiss(animated: true)
        delegate?.editWeight(to: Int(text))
    }
}



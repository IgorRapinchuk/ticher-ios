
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
    
    var imageEdgeInsets: UIEdgeInsets { UIEdgeInsets(top: .zero, left: .zero, bottom: .zero, right: 12) }
}

protocol ProductsViewDelegate: AnyObject {
}

final class ProductsViewController: UIViewController {
    // MARK: - Types
    
    // MARK: - Subview Properties
    
    private lazy var stackView = UIStackView().then {
        $0.axis = .vertical
    }
    
    private lazy var navigationView = ProductsNavigationView()
      
    private lazy var contentButton = UIView().then {
        $0.isHidden = true
        $0.backgroundColor = .white
    }
    
    private lazy var button = BaseButton<VioletButtonStyle>().then {
        $0.addTarget(self, action: #selector(onButtonTapped), for: .touchUpInside)
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.regular, size: 16)
    }
    
    private lazy var searchVC = ProductsSearchViewController().then {
        $0.delegate = self
    }

    // MARK: - Private Properties
    
    private var type: ProductsType = .all
    private var navigationTitle: String
    
    // MARK: - Init
    
    init(title: String) {
        self.navigationTitle = title
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
    
    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }
    
    // MARK: - Private Properties
    
//    private let productsNetwork = ProductsNetwork()
    weak var delegate: ProductsViewDelegate?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        addSubviews()
        makeConstraints()
        navigationView.configure(with: ProductsNavigationView.ViewModel(title: navigationTitle))
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
    }
    
    // MARK: - Private func
    
    private func addSubviews() {
        addChild(searchVC)
        searchVC.didMove(toParent: self)
        
        view.add {
            stackView.add {
                navigationView
                searchVC.view ?? UIView()
                contentButton.add(insets: UIEdgeInsets(top: .zero, left: grid.space16, bottom: grid.space48, right: grid.space16)) {
                    button
                }
            }
        }
    }
    
    private func makeConstraints() {
        stackView.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.bottom.equalToSuperview()
            make.leading.trailing.equalToSuperview()
        }
    }
   
    private func configureButton() {
        switch type {
        case .all:
            contentButton.isHidden = true
        case .myProducts:
            contentButton.isHidden = false
            button.setImage(UIImage(named: "plusWhite"), for: .normal)
            button.imageEdgeInsets = appearance.imageEdgeInsets
            button.setTitle("Cоздать свой продукт", for: .normal)
        case .favourites:
            contentButton.isHidden = true
        }
    }
    
    @objc private func onButtonTapped() {
    }
    
}

// MARK: - ProductsNavigationViewEventsRespondable

extension ProductsViewController: ProductsNavigationViewEventsRespondable {
    func onBackButtonTapped() {
        navigationController?.popViewController(animated: true)
    }
    
    func onCloseButtonTapped() {
        navigationController?.dismiss(animated: true)
    }
    
    func segmentControlTapped(type: ProductsType) {
        self.type = type
        searchVC.selectSegmnt(type: type)
        configureButton()
    }
}

// MARK: - RecordingViewDelegate

extension ProductsViewController: RecordingViewDelegate {
    func showSuccessSave(type: RecordingType) {
        
    }
}

// MARK: - ProductsSearchViewControllerDelegate

extension ProductsViewController: ProductsSearchViewControllerDelegate {
    func openRecordingScreen() {
        let provider = MyProductRecordingProvider(type: .personProduct)
        let viewController = RecordingViewController(
            recordingProtocol: QickRecordingProvider(type: .addProduct),
            title: "Редактировать продукт"
        )
        viewController.delegate = self
        provider.providerDelegate = viewController
        show(viewController, sender: nil)
    }
}



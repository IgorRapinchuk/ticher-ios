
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
    func updateFavourites()
    func updateFoodEvents()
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
        $0.addTarget(self, action: #selector(onBaseButtonTapped), for: .touchUpInside)
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.regular, size: 16)
    }
    
    private lazy var searchVC = ProductsSearchViewController(currentDate: currentDate, foodSection: foodSection).then {
        $0.delegate = self
    }

    // MARK: - Private Properties
    
    private var productNetwork = ProductsNetwork()
    private var productId: Int?
    private var currentDate: Date
    private var type: ProductsType = .all
    private var foodSection: FoodSections
    weak var delegate: ProductsViewDelegate?
    
    // MARK: - Init
    
    init(foodSection: FoodSections, currentDate: Date) {
        self.foodSection = foodSection
        self.currentDate = currentDate
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
    
    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }
    
    // MARK: - Private Properties
        
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        addSubviews()
        makeConstraints()
        navigationView.configure(with: ProductsNavigationView.ViewModel(title: foodSection.getName()))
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
    
    private func deleteProduct() {
        productNetwork.deleteProduct(
            id: productId ?? .zero
        ) { [weak self] result in
            guard let self = self else { return }
            self.hideSpinner()
            switch result {
            case .success(_):
                self.searchVC.obtainProducts(isOffsetReload: true)
            case .failure(let error):
                self.alert(error: error)
            }
        }
    }
    
    @objc private func onBaseButtonTapped() {
        let provider = AddProductRecordingProvider(type: .personAddProduct)
        let viewController = RecordingViewController(
            recordingProtocol: provider,
            title: "Создать продукт"
        )
        viewController.delegate = self
        provider.providerDelegate = viewController
        let navigation = MainNavigationController(rootViewController: viewController)
        self.navigationController?.present(navigation, animated: true)
    }
    
}

// MARK: - ProductsNavigationViewEventsRespondable

extension ProductsViewController: ProductsNavigationViewEventsRespondable {
    func segmentControlTapped(type: ProductsType) {
        self.type = type
        searchVC.selectSegmnt(type: type)
        configureButton()
    }
}

// MARK: - CustomNavigationViewEventsRespondable

extension ProductsViewController: CustomNavigationViewEventsRespondable {
    func onBackButtonTapped() {
        navigationController?.popViewController(animated: true)
    }
    
    func onCloseButtonTapped() {
        view.endEditing(true)
        navigationController?.dismiss(animated: true)
    }
}

// MARK: - RecordingViewDelegate

extension ProductsViewController: RecordingViewDelegate {
    func showSuccessSave(type: RecordingType) {
        switch type {
        case .personEditProduct, .doneEditProduct:
            self.searchVC.products.removeAll()
            self.searchVC.obtainProducts(isOffsetReload: true)
            self.updateFoodEvents()
        default:
            let viewController = MainAlertViewController().then {
                $0.delegate = self
            }
            viewController.type = .successAddProduct
            viewController.configure(with: .init(
                image: UIImage(named: "success"),
                title: "Продукт успешно создан!",
                description: nil,
                buttonsTitle: ["Ок"]
            ))
            
            viewController.modalPresentationStyle = .overFullScreen
            present(viewController, animated: false)
        }
    }
}

// MARK: - ProductsSearchViewControllerDelegate

extension ProductsViewController: ProductsSearchViewControllerDelegate {
    func openDeleteScreen(productId: Int) {
        self.productId = productId
        let viewController = MainAlertViewController().then {
            $0.delegate = self
            $0.type = .deleteProduct
            $0.configure(with: .init(
                image: nil,
                title: "Удалить",
                description: "Вы действительно хотите удалить выбранный продукт?",
                buttonsTitle: ["Отменить", "Удалить"]
            ))
        }
        
        viewController.modalPresentationStyle = .overFullScreen
        present(viewController, animated: false, completion: nil)
    }
    
    func openRecordingScreen(productId: Int) {
        self.productId = productId
        guard let updateProduct = searchVC.getUpdateProduct() else { return }
        let provider = EditProductRecordingProvider(type: updateProduct.type == "home" ? .personEditProduct : .doneEditProduct, model: updateProduct)
        let viewController = RecordingViewController(
            recordingProtocol: provider,
            title: "Редактировать продукт",
            productId: productId
        )
        viewController.delegate = self
        provider.providerDelegate = viewController
        show(viewController, sender: nil)
    }
    
    func updateFavourites() {
        delegate?.updateFavourites()
    }
    
    func updateFoodEvents() {
        delegate?.updateFoodEvents()
    }
}

// MARK: - MainAlertViewControllerDelegate

extension ProductsViewController: MainAlertViewControllerDelegate {
    func onButtonTapped(type: MainAlertViewController.AlertType, id: Int) {
        switch type {
        case .deleteProduct:
            switch id {
            case .zero:
                self.dismiss(animated: false)
            case 1:
                self.dismiss(animated: false) {
                    self.searchVC.products.removeAll()
                    self.deleteProduct()
                }
            default:
                break
            }
        case .successAddProduct, .successEditProduct:
            self.dismiss(animated: false) {
                self.searchVC.products.removeAll()
                self.searchVC.obtainProducts(isOffsetReload: true)
            }
        default:
            break
        }
    }
}



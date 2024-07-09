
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

protocol ProductDetailsViewDelegate: AnyObject {
    func updateFavourites()
    func updateFoodEvents()
}


final class ProductDetailsViewController: UIViewController {
    // MARK: - Types
    
    // MARK: - Subview Properties
    
    private let contentView = ProductDetailsView()
    
    // MARK: - Private Properties
    
    private var quantity: String = "100"
    private var currentDate: Date
    private var eating: FoodSections = .breakfast
    private var product: ProductDTO
    private var portionId: Int
    
    // MARK: - Init
    
    init(title: String, product: ProductDTO, currentDate: Date, portionId: Int) {
        self.navigationTitle = title
        self.product = product
        self.portionId = portionId
        self.currentDate = currentDate
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
    
    // MARK: - Private Properties
    
    private let foodDiaryNetwork = FoodDiaryNetwork()
    private let productsNetwork = ProductsNetwork()
    weak var delegate: ProductDetailsViewDelegate?
    private let navigationTitle: String
    
    override func loadView() {
        super.loadView()
        view = contentView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        contentView.configure(with: ProductDetailsView.ViewModel(
            title: navigationTitle,
            caloriesViewModel: ProductNutritionalValueDetailsView.ViewModel(
                id: NutritionalValueType.calories.rawValue,
                image: UIImage(named: "caloriesBg"),
                title: "\(product.calories)",
                caloriesTitle: NutritionalValueType.calories.getName()
            ),
            proteinsViewModel: ProductNutritionalValueDetailsView.ViewModel(
                id: NutritionalValueType.proteins.rawValue,
                image: UIImage(named: "proteinsBg"),
                title: "\(product.proteins)",
                caloriesTitle: NutritionalValueType.proteins.getName()
            ),
            fatsViewModel: ProductNutritionalValueDetailsView.ViewModel(
                id: NutritionalValueType.fats.rawValue,
                image: UIImage(named: "fatsBg"),
                title: "\(product.fats)",
                caloriesTitle: NutritionalValueType.fats.getName()
            ),
            carbohydratesViewModel: ProductNutritionalValueDetailsView.ViewModel(
                id: NutritionalValueType.carbohydrates.rawValue,
                image: UIImage(named: "carbohydratesBg"),
                title: "\(product.carbohydrates)",
                caloriesTitle: NutritionalValueType.carbohydrates.getName()
            )
        ))
        contentView.configureFavouriteButton(isAdded: product.isFavorited)
        contentView.configureText(
            InputView.ViewModel(
                id: .zero,
                keyboardType: .numberPad,
                title: "Количество, \(product.getUnitValue())",
                text: quantity,
                placeholder: ". . .",
                validationText: "Введите количество",
                delegate: self
            )
        )
        
        contentView.configureText(
            InputView.ViewModel(
                id: 1,
                keyboardType: .default,
                title: "Прием пищи*",
                text: eating.getName(),
                placeholder: ". . .",
                validationText: "Выберите прием пищи",
                rightViewType: .image(image: UIImage(named: "arrowRight")?.withTintColor(.lightGray)),
                delegate: self,
                isEditingEnabled: false
            )
        )
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
    }
    
    // MARK: - Private func
    
    private func presentFoodModalView() {
        let viewController = SelectableModalViewController()
        viewController.delegate = self
        viewController.type = .move
        viewController.viewModel = SelectableModalView.ViewModel(
            title: nil,
            selectableViewModel: [
                SelectableModalView.SelectableType(
                    title: "Завтрак",
                    image: UIImage(named: "breakfast") ?? UIImage()
                ),
                SelectableModalView.SelectableType(
                    title: "Обед",
                    image: UIImage(named: "lunch") ?? UIImage()
                ),
                SelectableModalView.SelectableType(
                    title: "Полдник",
                    image: UIImage(named: "afternoon") ?? UIImage()
                ),
                SelectableModalView.SelectableType(
                    title: "Ужин",
                    image: UIImage(named: "dinner") ?? UIImage()
                )
            ],
            titleButton: "Готово",
            isNeedCheckbox: true
        )
        let floatingPanel = MainFloatingPanel<IntrinsicStyle>(
            surfaceAppearance: SurfaceAppearance().then {
                $0.backgroundColor = .white
            }
        )
        floatingPanel.set(contentViewController: viewController)
        present(floatingPanel, animated: true, completion: nil)
    }
    
    func isAddButtonEnabled() -> Bool {
        !quantity.isEmpty && eating != nil
    }
}

// MARK: - SelectableModalViewViewDelegate

extension ProductDetailsViewController: SelectableModalViewViewDelegate {
    func didTapView(type: SelectableModalViewController.SelectableModalType, id: Int) {
        eating = FoodSections(rawValue: id) ?? .breakfast
        contentView.configureText(eating.getName(), id: 1)
        contentView.configureAddButton(isEnabled: isAddButtonEnabled())
    }
}

// MARK: - ProductDetailsViewEventsRespondable

extension ProductDetailsViewController: ProductDetailsViewEventsRespondable {
    func eatingViewTapped() {
        presentFoodModalView()
    }
    
    func saveQuantity(_ text: String) {
        quantity = text
        contentView.configureAddButton(isEnabled: isAddButtonEnabled())
        contentView.setupValidation(isValid: quantity != "", id: .zero)
    }
    
    func addButtonTapped() {
        foodDiaryNetwork.obtainAddFoodEvents(
            date: MainDateFormatter.string(from: currentDate, with: .formatyyyyMMdd),
            mealTypeId: eating.rawValue,
            portionId: portionId,
            amount: Int(quantity) ?? .zero
        ) { [weak self] result in
            switch result {
            case let .success(_):
                self?.presentingViewController?.dismiss(animated: true)
                self?.delegate?.updateFoodEvents()
            case .failure(let error):
                self?.alert(error: error)
            }
        }
    }
    
    func addFavouriteTapped() {
        if product.isFavorited {
            productsNetwork.deleteFavourites(
                id: product.id
            ) { [weak self] result in
                switch result {
                case let .success(_):
                    self?.presentingViewController?.dismiss(animated: true)
                    self?.delegate?.updateFavourites()
                case .failure(let error):
                    self?.alert(error: error)
                }
            }
        } else {
            productsNetwork.addFavourites(
                id: product.id
            ) { [weak self] result in
                switch result {
                case let .success(_):
                    self?.presentingViewController?.dismiss(animated: true)
                    self?.delegate?.updateFavourites()
                case .failure(let error):
                    self?.alert(error: error)
                }
            }
        }
    }
}

// MARK: - CustomNavigationViewEventsRespondable

extension ProductDetailsViewController: CustomNavigationViewEventsRespondable {
    func onBackButtonTapped() {
        navigationController?.popViewController(animated: true)
    }
    
    func onCloseButtonTapped() {
        dismiss(animated: true)
    }
}

// MARK: - InputViewDelegate

extension ProductDetailsViewController: InputViewDelegate {
    func onEditingChanged(with text: String, id: Int) {
        quantity = text
        contentView.configureAddButton(isEnabled: isAddButtonEnabled())
        contentView.setupValidation(isValid: quantity != "", id: .zero)
    }
    
    func textFieldDidEndEditing(id: Int) {
        contentView.setupValidation(isValid: quantity != "", id: .zero)
    }
}



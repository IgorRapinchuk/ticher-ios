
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
}


final class ProductDetailsViewController: UIViewController {
    // MARK: - Types
    
    // MARK: - Subview Properties
    
    private let contentView = ProductDetailsView()
    
    // MARK: - Private Properties
    
    private var quantity = String()
    private var eating: FoodSections?
    
    // MARK: - Init
    
    init(title: String) {
        self.navigationTitle = title
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
    
    // MARK: - Private Properties
    
//    private let foodDiaryNetwork = FoodDiaryNetwork()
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
                title: "145",
                caloriesTitle: NutritionalValueType.calories.getName()
            ),
            proteinsViewModel: ProductNutritionalValueDetailsView.ViewModel(
                id: NutritionalValueType.proteins.rawValue,
                image: UIImage(named: "proteinsBg"),
                title: "30",
                caloriesTitle: NutritionalValueType.proteins.getName()
            ),
            fatsViewModel: ProductNutritionalValueDetailsView.ViewModel(
                id: NutritionalValueType.fats.rawValue,
                image: UIImage(named: "fatsBg"),
                title: "40",
                caloriesTitle: NutritionalValueType.fats.getName()
            ),
            carbohydratesViewModel: ProductNutritionalValueDetailsView.ViewModel(
                id: NutritionalValueType.carbohydrates.rawValue,
                image: UIImage(named: "carbohydratesBg"),
                title: "50",
                caloriesTitle: NutritionalValueType.carbohydrates.getName()
            )
        ))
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
        eating = FoodSections(rawValue: id)
        contentView.configureText(eating?.getName() ?? "", id: 1)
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
        //TODO
    }
    
    func addFavouriteTapped() {
        //TODO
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



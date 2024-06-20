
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
    
}

extension ProductDetailsViewController: ProductDetailsViewEventsRespondable {
    func onBackButtonTapped() {
        
    }
    
    func onCloseButtonTapped() {
        
    }
}



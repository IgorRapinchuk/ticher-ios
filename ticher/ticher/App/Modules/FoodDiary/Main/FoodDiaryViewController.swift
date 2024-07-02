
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

final class FoodDiaryViewController: UIViewController {
    // MARK: - Types
    
    // MARK: - Subview Properties
    
    private let contentView = FoodDiaryView()
    
    // MARK: - Init
    
    init() {
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
    
    // MARK: - Private Properties
    
    private let foodDiaryNetwork = FoodDiaryNetwork()
    private var currentDate = Date()
    private var nutritionalIndicators: NutritionalIndicatorsDTO?
    private var foodEvents: [FoodEventDTO]?
    private var seletedFoodSection: FoodSections?
    private var mealType: [MealTypeDTO]?
    private var selectedFoodId: Int?
    
    override func loadView() {
        super.loadView()
        view = contentView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        //TODO: - Добавить сохранение в UD на проверку открытия после первого входа
        showFoodDiaryInfo()
        let dispatchGroup = DispatchGroup()
        obtainNutritionalIndicators(group: dispatchGroup)
        obtainMealType(group: dispatchGroup)
        obtainFoodEvents(group: dispatchGroup)
        dispatchGroup.notify(queue: .main) {
            self.configureProgress()
            self.configureFood()
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        configureNavigation()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
    }
    
    // MARK: - Private func
    
    private func configureNavigation() {
        navigationController?.setNavigationBarHidden(false, animated: true)
        navigationController?.topViewController?.navigationItem.title = MainDateFormatter.userFriendlyString(from: currentDate, includeTime: false)
        
        let attrs = [
            NSAttributedString.Key.font: UIFont(font: FontFamily.Geologica.medium, size: 16)!
        ]
        
        UINavigationBar.appearance().titleTextAttributes = attrs
        
        navigationController?.topViewController?.navigationItem.leftBarButtonItem =  UIBarButtonItem(
            image: UIImage(named: "arrowLeft")?.withTintColor(.bgGray),
            style: .plain,
            target: self,
            action: #selector(tapBackButton)
        )
        
        navigationController?.topViewController?.navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(named: "calendar"),
            style: .plain,
            target: self,
            action: #selector(tapCalendarButton)
        )
        setNavigationBarTint(with: appearance.navigationBarConfiguration, coordinatedTransition: false)
    }
    
    private func configureProgress() {
        var summCalories: Int = .zero
        var summProteins: Int = .zero
        var summFats: Int = .zero
        var summCarbohydrates: Int = .zero
        
        foodEvents?.forEach {
            summCalories += calculateNutritional(amount: $0.amount, portion: 1, nutritionalValue: 120)
            summProteins += calculateNutritional(amount: $0.amount, portion: 1, nutritionalValue: 120)
            summFats += calculateNutritional(amount: $0.amount, portion: 1, nutritionalValue: 120)
            summCarbohydrates += calculateNutritional(amount: $0.amount, portion: 1, nutritionalValue: 120)
        }
            
        contentView.configureCalories(with: CircularProgressHeaderView.ViewModel(
            progressColor: .violet,
            trackColor: .bgGray,
            icon: UIImage(named: "calories") ?? UIImage(),
            title: "\(summCalories)",
            subtitle: "калорий из \(nutritionalIndicators?.calories ?? .zero)",
            progress: Float(summCalories / (nutritionalIndicators?.calories ?? .zero))
        ))
        
        contentView.configureProteins(with: CircularProgressSubheaderView.ViewModel(
            progressColor: .violet,
            trackColor: .bgGray,
            icon: UIImage(named: "proteins") ?? UIImage(),
            title: "Белки",
            subtitle: NSAttributedString(string: "\(summProteins)/\(nutritionalIndicators?.proteins ?? .zero) г")
                .addDifferentColor(stringToColor: "/\(nutritionalIndicators?.proteins ?? .zero) г", color: .lightGray),
            progress: Float(summProteins / (nutritionalIndicators?.proteins ?? .zero))
        ))
        
        contentView.configureFats(with: CircularProgressSubheaderView.ViewModel(
            progressColor: .violet,
            trackColor: .bgGray,
            icon: UIImage(named: "fats") ?? UIImage(),
            title: "Жиры",
            subtitle: NSAttributedString(string: "\(summFats)/\(nutritionalIndicators?.fats ?? .zero) г")
                .addDifferentColor(stringToColor: "/\(nutritionalIndicators?.fats ?? .zero) г", color: .lightGray),
            progress: Float(summFats / (nutritionalIndicators?.fats ?? .zero))
        ))
        
        contentView.configureCarbohydrates(with: CircularProgressSubheaderView.ViewModel(
            progressColor: .violet,
            trackColor: .bgGray,
            icon: UIImage(named: "carbohydrates") ?? UIImage(),
            title: "Углеводы",
            subtitle: NSAttributedString(string: "\(summCarbohydrates)/\(nutritionalIndicators?.carbohydrates ?? .zero) г")
                .addDifferentColor(stringToColor: "/\(nutritionalIndicators?.carbohydrates ?? .zero) г", color: .lightGray),
            progress: Float(summCarbohydrates / (nutritionalIndicators?.carbohydrates ?? .zero))
        ))
    }
    
    private func calculateNutritional(amount: Int, portion: Int, nutritionalValue: Int) -> Int {
        return amount * portion * nutritionalValue / 100
    }
    
    private func configureFood() {
        guard let foodEvents = foodEvents else { return }
        let resultArray = Dictionary(grouping: foodEvents, by: { $0.mealType.name})
        let sortedMealType = mealType?.sorted { $0.order < $1.order }
        let foodTypeViewModels = sortedMealType?.compactMap {
            var summCalories = Int()
            let eatedFoodViewModels = resultArray[$0.name]?.compactMap { model in
                var calories = calculateNutritional(amount: model.amount, portion: 1, nutritionalValue: 120)
                summCalories += calories
                return EatedFoodView.ViewModel(
                    foodSectionID: FoodSections.breakfast.rawValue,
                    id: .zero,
                    title: "Творог фермерский 0%, Савушкин продукт",
                    caloriesTitle: "\(model.amount)г · \(calories) ккал"
                )
            }
            
            return FoodTypeView.ViewModel(
                id: $0.id,
                image: UIImage(named: FoodSections(rawValue: $0.id)?.getImage() ?? String()),
                imageString: nil,
                title: $0.name,
                caloriesTitle: eatedFoodViewModels == nil ? "Съедено 0 ккал" : "\(summCalories) ккал",
                addButtonColor: nil,
                foodViewModels: eatedFoodViewModels ?? []
            )
        }
        contentView.configureFood(with: FoodEatingView.ViewModel(
            title: String(),
            foodViewModels: foodTypeViewModels ?? []
        ))
    }
    
    private func showFoodDiaryInfoView() {
        let viewController = OnboardingSelectableViewController()
        let floatingPanel = MainFloatingPanel<IntrinsicStyle>(
            surfaceAppearance: SurfaceAppearance().then {
                $0.backgroundColor = .bgGray
            }
        )
        floatingPanel.set(contentViewController: viewController)
        present(floatingPanel, animated: true, completion: nil)
    }
    
    private func showFoodDiaryInfo() {
        let viewController = FoodDiaryInfoViewController()
        
        let floatingPanel = MainFloatingPanel<IntrinsicStyle>(
            surfaceAppearance: SurfaceAppearance().then {
                $0.backgroundColor = .white
            }
        )
        floatingPanel.set(contentViewController: viewController)
        present(floatingPanel, animated: true, completion: nil)
    }
    
    @objc private func tapCalendarButton() {
        let viewController = CalendarAlertViewController().then {
            $0.delegate = self
            $0.configure(with: .init(
                preselectedDate: currentDate,
                actionTitle: "Выбрать",
                id: .zero,
                setOnlyMaximumDate: Date()
            ))
        }
        let floatingPanel = MainFloatingPanel<IntrinsicStyle>(
            surfaceAppearance: SurfaceAppearance().then {
                $0.backgroundColor = .white }
        )
        floatingPanel.set(contentViewController: viewController)
        present(floatingPanel, animated: true, completion: nil)
    }
    
    @objc private func tapBackButton() {
        currentDate = currentDate.dateByAddingDays(-1)
        obtainNutritionalIndicators()
        navigationController?.topViewController?.navigationItem.title = 
        MainDateFormatter.userFriendlyString(from: currentDate, includeTime: false)
    }
}

// MARK: - Network

private extension FoodDiaryViewController {
    private func obtainNutritionalIndicators(group: DispatchGroup? = nil) {
        group?.enter()
        contentView.setLoadingState()
        foodDiaryNetwork.getNutritionalIndicators(
            date: MainDateFormatter.string(from: currentDate, with: .formatyyyyMMdd)
        ) { [weak self] result in
            group?.leave()
            switch result {
            case let .success(nutritionalIndicators):
                self?.nutritionalIndicators =  nutritionalIndicators
            case .failure(let error):
                self?.alert(error: error)
            }
        }
    }
    
    private func obtainFoodEvents(group: DispatchGroup? = nil) {
        group?.enter()
        contentView.setLoadingState()
        foodDiaryNetwork.getFoodEvents(
            date: MainDateFormatter.string(from: currentDate, with: .formatyyyyMMdd)
        ) { [weak self] result in
            group?.leave()
            switch result {
            case let .success(foodEvents):
                self?.foodEvents =  foodEvents
            case .failure(let error):
                self?.alert(error: error)
            }
        }
    }
    
    private func obtainMealType(group: DispatchGroup? = nil) {
        group?.enter()
        contentView.setLoadingState()
        foodDiaryNetwork.getMealTypes() { [weak self] result in
            group?.leave()
            switch result {
            case let .success(mealType):
                self?.mealType =  mealType
            case .failure(let error):
                self?.alert(error: error)
            }
        }
    }
    
    private func deleteProduct() {
        contentView.setLoadingState()
        guard let selectedFoodId = selectedFoodId else { return }
        foodDiaryNetwork.deleteProduct(
            id: selectedFoodId
        ) { [weak self] result in
            switch result {
            case .success():
                self?.obtainNutritionalIndicators()
            case .failure(let error):
                self?.alert(error: error)
            }
        }
    }
}

// MARK: - CalendarAlertViewControllerDelegate

extension FoodDiaryViewController: CalendarAlertViewControllerDelegate {
    func onButtonTapped(selectedDate: Date, id: Int) {
        currentDate = selectedDate
        obtainNutritionalIndicators()
        navigationController?.topViewController?.navigationItem.title =
        MainDateFormatter.userFriendlyString(from: currentDate, includeTime: false)
        dismiss(animated: true)
    }
    
    func rangeSelected(firstDate: Date, lastDate: Date, id: Int) {}
}

// MARK: - EatedFoodViewEventsRespondable

extension FoodDiaryViewController: EatedFoodViewEventsRespondable {
    func menuTapped(foodSectionID: Int, id: Int) {
        let viewController = SelectableModalViewController()
        viewController.delegate = self
        viewController.type = .settings
        viewController.viewModel = SelectableModalView.ViewModel(
            title: nil,
            selectableViewModel: [
                SelectableModalView.SelectableType(
                    title: "Изменить порцию",
                    image: UIImage(named: "editFoodDairy") ?? UIImage()
                ),
                SelectableModalView.SelectableType(
                    title: "Перенести в...",
                    image: UIImage(named: "moveFoodDairy") ?? UIImage()
                ),
                SelectableModalView.SelectableType(
                    title: "Удалить",
                    image: UIImage(named: "deleteFoodDairy") ?? UIImage()
                )
            ],
            titleButton: nil, 
            isNeedCheckbox: false
        )
        self.seletedFoodSection = FoodSections(rawValue: foodSectionID)
        self.selectedFoodId = id
        let floatingPanel = MainFloatingPanel<IntrinsicStyle>(
            surfaceAppearance: SurfaceAppearance().then {
                $0.backgroundColor = .white
            }
        )
        floatingPanel.set(contentViewController: viewController)
        present(floatingPanel, animated: true, completion: nil)
    }
}

// MARK: - SelectableModalViewViewDelegate

extension FoodDiaryViewController: SelectableModalViewViewDelegate {
    func didTapView(type: SelectableModalViewController.SelectableModalType, id: Int) {
        switch type {
        case .move:
            switch FoodSections(rawValue: id) {
            case .breakfast:
                break
            case .lunch:
                break
            case .afteernoon:
                break
            case .dinner:
                break
            case .none:
                break
            }
        case .settings:
            switch FoodSettings(rawValue: id) {
            case .edit:
                // TODO: - Добавить проверку продукта (наш продукт или общий)
                let viewController = FoodDiaryEditViewController()
                viewController.delegate = self
                let floatingPanel = MainFloatingPanel<IntrinsicStyle>(
                    surfaceAppearance: SurfaceAppearance().then {
                        $0.backgroundColor = .white
                    }
                )
                floatingPanel.contentInsetAdjustmentBehavior = .never
                floatingPanel.set(contentViewController: viewController)
                present(floatingPanel, animated: true, completion: nil)
            case .move:
                let viewController = SelectableModalViewController()
                viewController.delegate = self
                viewController.type = .move
                viewController.viewModel = SelectableModalView.ViewModel(
                    title: "Перенести в...",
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
            case .delete:
                let viewController = MainAlertViewController().then {
                    $0.delegate = self
                    $0.type = .deleteFood
                    $0.configure(with: .init(
                        image: nil,
                        title: "Удалить",
                        description: "Вы уверены что хотите удалить данный продукт из приема пищи?",
                        buttonsTitle: ["Отменить", "Удалить"]
                    ))
                }
                
                viewController.modalPresentationStyle = .overFullScreen
                present(viewController, animated: false, completion: nil)
            case .none:
                break
            }
        case .searchProduct:
            switch FoodSearch(rawValue: id) {
            case .allBase:
                let viewController = ProductsViewController(title: FoodSections(rawValue: selectedFoodId ?? .zero)?.getName() ?? "")
                let navigation = MainNavigationController(rootViewController: viewController)
                self.navigationController?.present(navigation, animated: true)
            case .quickRecording:
                guard let seletedFoodSection = seletedFoodSection else { return }
                let provider = QickRecordingProvider(type: .quickAddProduct)
                let viewController = RecordingViewController(
                    recordingProtocol: provider,
                    title: seletedFoodSection.getName()
                )
                viewController.delegate = self
                provider.providerDelegate = viewController
                let navigation = MainNavigationController(rootViewController: viewController)
                self.navigationController?.present(navigation, animated: true)
            case .none:
                break
            }
        }
    }
}

// MARK: - FoodDiaryEditViewDelegate

extension FoodDiaryViewController: FoodDiaryEditViewDelegate {
    func editWeight(to weight: Int?) {
        
    }
}

// MARK: - MainAlertViewControllerDelegate

extension FoodDiaryViewController: MainAlertViewControllerDelegate {
    func onButtonTapped(type: MainAlertViewController.AlertType, id: Int) {
        switch type {
        case .deleteFood:
            switch id {
            case .zero:
                self.dismiss(animated: false)
            case 1:
                self.dismiss(animated: false)
                self.deleteProduct()
            default:
                break
            }
        case .successAddProduct, .successEditProduct:
            self.dismiss(animated: false)
        }
    }
}

// MARK: - FoodTypeViewEventsRespondable

extension FoodDiaryViewController: FoodTypeViewEventsRespondable {
    func addFoodTapped(id: Int) {
        let viewController = SelectableModalViewController()
        viewController.delegate = self
        viewController.type = .searchProduct
        viewController.viewModel = SelectableModalView.ViewModel(
            title: nil,
            selectableViewModel: [
                SelectableModalView.SelectableType(
                    title: "База продуктов",
                    image: UIImage(named: "search") ?? UIImage()
                ),
                SelectableModalView.SelectableType(
                    title: "Быстрая запись",
                    image: UIImage(named: "note") ?? UIImage()
                )
            ],
            titleButton: nil,
            isNeedCheckbox: false
        )
        self.seletedFoodSection = FoodSections(rawValue: id)
        let floatingPanel = MainFloatingPanel<IntrinsicStyle>(
            surfaceAppearance: SurfaceAppearance().then {
                $0.backgroundColor = .white
            }
        )
        floatingPanel.set(contentViewController: viewController)
        present(floatingPanel, animated: true, completion: nil)
    }
}

// MARK: - RecordingViewDelegate

extension FoodDiaryViewController: RecordingViewDelegate {
    func showSuccessSave(type: RecordingType) {
        let viewController = MainAlertViewController().then {
            $0.delegate = self
        }
        
        switch type {
        case .quickAddProduct:
            viewController.type = .successAddProduct
            viewController.configure(with: .init(
                image: UIImage(named: "success"),
                title: "Продукт добавлен в прием пищи",
                description: nil,
                buttonsTitle: ["Ок"]
            ))
        case .quickEditProduct:
            viewController.type = .successEditProduct
            viewController.configure(with: .init(
                image: UIImage(named: "success"),
                title: "Изменения сохранены",
                description: nil,
                buttonsTitle: ["Ок"]
            ))
        default: break
        }
        
        viewController.modalPresentationStyle = .overFullScreen
        present(viewController, animated: false)
    }
}



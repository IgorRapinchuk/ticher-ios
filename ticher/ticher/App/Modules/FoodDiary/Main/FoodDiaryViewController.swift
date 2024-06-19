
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
    private var seletedFoodSection: FoodSections?
    private var selectedFoodId: Int?
    
    override func loadView() {
        super.loadView()
        view = contentView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        //TODO: - Добавить сохранение в UD на проверку открытия после первого входа
        showFoodDiaryInfo()
        obtainNutritionalIndicators()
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
        contentView.configureCalories(with: CircularProgressHeaderView.ViewModel(
            progressColor: .violet,
            trackColor: .bgGray,
            icon: UIImage(named: "calories") ?? UIImage(),
            title: "0",
            subtitle: "калорий из \(nutritionalIndicators?.calories ?? .zero)",
            progress: 0.3
        ))
        
        contentView.configureProteins(with: CircularProgressSubheaderView.ViewModel(
            progressColor: .violet,
            trackColor: .bgGray,
            icon: UIImage(named: "proteins") ?? UIImage(),
            title: "Белки",
            subtitle: NSAttributedString(string: "100/\(nutritionalIndicators?.proteins ?? .zero) г")
                .addDifferentColor(stringToColor: "/\(nutritionalIndicators?.proteins ?? .zero) г", color: .lightGray),
            progress: 0.3
        ))
        
        contentView.configureFats(with: CircularProgressSubheaderView.ViewModel(
            progressColor: .violet,
            trackColor: .bgGray,
            icon: UIImage(named: "fats") ?? UIImage(),
            title: "Жиры",
            subtitle: NSAttributedString(string: "100/\(nutritionalIndicators?.fats ?? .zero) г")
                .addDifferentColor(stringToColor: "/\(nutritionalIndicators?.fats ?? .zero) г", color: .lightGray),
            progress: 0.7
        ))
        
        contentView.configureCarbohydrates(with: CircularProgressSubheaderView.ViewModel(
            progressColor: .violet,
            trackColor: .bgGray,
            icon: UIImage(named: "carbohydrates") ?? UIImage(),
            title: "Углеводы",
            subtitle: NSAttributedString(string: "100/\(nutritionalIndicators?.carbohydrates ?? .zero) г")
                .addDifferentColor(stringToColor: "/\(nutritionalIndicators?.carbohydrates ?? .zero) г", color: .lightGray),
            progress: 0.2
        ))
    }
    
    private func configureFood() {
        contentView.configureFood(with: FoodEatingView.ViewModel(
            title: "sadad",
            foodViewModels: [
                FoodTypeView.ViewModel(
                    id: FoodSections.breakfast.rawValue,
                    image: UIImage(named: "breakfast"),
                    imageString: nil,
                    title: "Завтрак",
                    caloriesTitle: "Съедено 0 ккал",
                    addButtonColor: nil,
                    foodViewModels: [
                        EatedFoodView.ViewModel(
                            foodSectionID: FoodSections.breakfast.rawValue,
                            id: .zero,
                            title: "Творог фермерский 0%, Савушкин продукт",
                            caloriesTitle: "200г · 245 ккал"
                        ),
                        EatedFoodView.ViewModel(
                            foodSectionID: FoodSections.breakfast.rawValue,
                            id: 1,
                            title: "Десерт Панна-котта йогуртовая с клубничным вареньем",
                            caloriesTitle: "100r · 315 ккал"
                        )
                    ]
                ),
                FoodTypeView.ViewModel(
                    id: FoodSections.lunch.rawValue,
                    image: UIImage(named: "lunch"),
                    imageString: nil,
                    title: "Обед",
                    caloriesTitle: "Съедено 0 ккал",
                    addButtonColor: nil,
                   foodViewModels: []
                ),
                FoodTypeView.ViewModel(
                    id: FoodSections.afteernoon.rawValue,
                    image: UIImage(named: "afternoon"),
                    imageString: nil,
                    title: "Полдник",
                    caloriesTitle: "Съедено 0 ккал",
                    addButtonColor: nil,
                    foodViewModels: [
                        EatedFoodView.ViewModel(
                            foodSectionID: FoodSections.afteernoon.rawValue,
                            id: .zero,
                            title: "Творог фермерский 0%, Савушкин продукт",
                            caloriesTitle: "200г · 245 ккал"
                        )
                    ]
                ),
                FoodTypeView.ViewModel(
                    id: FoodSections.dinner.rawValue,
                    image: UIImage(named: "dinner"),
                    imageString: nil,
                    title: "Ужин",
                    caloriesTitle: "Съедено 0 ккал",
                    addButtonColor: nil,
                    foodViewModels: []
                )
            ]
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
        navigationController?.present(floatingPanel, animated: true, completion: nil)
    }
    
    private func showFoodDiaryInfo() {
        let viewController = FoodDiaryInfoViewController()
        
        let floatingPanel = MainFloatingPanel<IntrinsicStyle>(
            surfaceAppearance: SurfaceAppearance().then {
                $0.backgroundColor = .white
            }
        )
        floatingPanel.set(contentViewController: viewController)
        navigationController?.present(floatingPanel, animated: true, completion: nil)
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
        navigationController?.present(floatingPanel, animated: true, completion: nil)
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
    private func obtainNutritionalIndicators() {
        contentView.setLoadingState()
        foodDiaryNetwork.getNutritionalIndicators(
            date: MainDateFormatter.string(from: currentDate, with: .formatyyyyMMdd)
        ) { [weak self] result in
            switch result {
            case let .success(nutritionalIndicators):
                self?.nutritionalIndicators =  nutritionalIndicators
                self?.configureProgress()
                self?.configureFood()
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
        navigationController?.present(floatingPanel, animated: true, completion: nil)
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
                navigationController?.present(floatingPanel, animated: true, completion: nil)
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
                navigationController?.present(floatingPanel, animated: true, completion: nil)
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
                navigationController?.present(viewController, animated: false, completion: nil)
            case .none:
                break
            }
        case .searchProduct:
            switch FoodSearch(rawValue: id) {
            case .allBase:
                let productsViewController = ProductsViewController(title: FoodSections(rawValue: selectedFoodId ?? .zero)?.getName() ?? "")
                productsViewController.modalPresentationStyle = .overFullScreen
                navigationController?.present(productsViewController, animated: true, completion: nil)
            case .quickRecording:
                guard let seletedFoodSection = seletedFoodSection else { return }
                let qickRecordingProvider = QickRecordingProvider(type: .addProduct)
                let viewController = RecordingViewController(
                    recordingProtocol: QickRecordingProvider(type: .addProduct),
                    title: seletedFoodSection.getName()
                )
                viewController.delegate = self
                qickRecordingProvider.providerDelegate = viewController
                viewController.modalPresentationStyle = .overFullScreen
                navigationController?.present(viewController, animated: true, completion: nil)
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
        navigationController?.present(floatingPanel, animated: true, completion: nil)
    }
}

// MARK: - RecordingViewDelegate

extension FoodDiaryViewController: RecordingViewDelegate {
    func showSuccessSave(type: RecordingType) {
        let viewController = MainAlertViewController().then {
            $0.delegate = self
        }
        
        switch type {
        case .addProduct:
            viewController.type = .successAddProduct
            viewController.configure(with: .init(
                image: UIImage(named: "success"),
                title: "Продукт добавлен в прием пищи",
                description: nil,
                buttonsTitle: ["Ок"]
            ))
        case .editProduct:
            viewController.type = .successEditProduct
            viewController.configure(with: .init(
                image: UIImage(named: "success"),
                title: "Изменения сохранены",
                description: nil,
                buttonsTitle: ["Ок"]
            ))
        }
        
        viewController.modalPresentationStyle = .overFullScreen
        navigationController?.present(viewController, animated: false)
    }
}



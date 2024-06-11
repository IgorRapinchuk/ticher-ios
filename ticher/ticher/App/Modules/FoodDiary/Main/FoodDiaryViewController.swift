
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
        dismiss(animated: true)
    }
    
    func rangeSelected(firstDate: Date, lastDate: Date, id: Int) {}
}

// MARK: - EatedFoodViewEventsRespondable

extension FoodDiaryViewController: EatedFoodViewEventsRespondable {
    func menuTapped(foodSectionID: Int, id: Int) {
        let viewController = FoodDiarySettingsViewController()
        viewController.delegate = self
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

// MARK: - FoodDiarySettingsViewDelegate

extension FoodDiaryViewController: FoodDiarySettingsViewDelegate {
    func tapEdit() {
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
    }
    
    func tapMove() {
        let viewController = FoodDiaryMoveViewController()
        viewController.delegate = self
        let floatingPanel = MainFloatingPanel<IntrinsicStyle>(
            surfaceAppearance: SurfaceAppearance().then {
                $0.backgroundColor = .white
            }
        )
        floatingPanel.set(contentViewController: viewController)
        navigationController?.present(floatingPanel, animated: true, completion: nil)
    }
    
    func tapDelete() {
//        let viewController = MainAlertViewController().then {
//            $0.delegate = self
//            $0.configure(with: .init(
//                title: "Удалить",
//                description: "Вы уверены что хотите удалить данный продукт из приема пищи?",
//                leftActionTitle: "Отменить",
//                rightActionTitle: "Удалить"
//            ))
//        }
//
//        navigationController?.present(viewController, animated: true, completion: nil)
        
        let alert = UIAlertController(title: "Удалить", message: "Вы уверены что хотите удалить данный продукт из приема пищи?", preferredStyle: UIAlertController.Style.alert)

        alert.addAction(UIAlertAction(title: "Удалить", style: UIAlertAction.Style.default) { _ in
            self.dismiss(animated: false)
            self.deleteProduct()
        })
        
        alert.addAction(UIAlertAction(title: "Отменить", style: UIAlertAction.Style.cancel, handler: nil))

        // show the alert
        self.present(alert, animated: true, completion: nil)
    }
}

// MARK: - FoodDiaryMoveViewDelegate

extension FoodDiaryViewController: FoodDiaryMoveViewDelegate {
    func moveFood(toFoodSection: FoodSections?) {
        
    }
}

// MARK: - FoodDiaryEditViewDelegate

extension FoodDiaryViewController: FoodDiaryEditViewDelegate {
    func editWeight(to weight: Int?) {
        
    }
}

// MARK: - MainAlertViewControllerDelegate

extension FoodDiaryViewController: MainAlertViewControllerDelegate {
    func onLeftButtonTapped() {
        
    }
    
    func onRightButtonTapped() {
        
    }
    
    
}



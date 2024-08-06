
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
    
    private let dispatchGroup = DispatchGroup()
    private let foodDiaryNetwork = FoodDiaryNetwork()
    private var keyboardFloating: KeyboardFloatingPanelController?
    private var nutritionalIndicators: NutritionalIndicatorsDTO?
    private var foodEvents: [FoodEventDTO]?
    private var seletedFoodSection: FoodSections?
    private var mealType: [MealTypeDTO]?
    private var locationProductId: Int?
    private var currentAmount: Int?
    
    private var isQuickRecord: Bool = false
    
    override func loadView() {
        super.loadView()
        view = contentView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        ScreenInfoStorage.currentDate = Date()
        if !ScreenInfoStorage.isInfoFoodDiaryWatched {
            showFoodDiaryInfo()
            ScreenInfoStorage.isInfoFoodDiaryWatched = true
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        configureNavigation()
        obtainData()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
    }
    
    // MARK: - Private func
    
    private func obtainData() {
        obtainNutritionalIndicators(group: dispatchGroup)
        obtainMealType(group: dispatchGroup)
        obtainFoodEvents(group: dispatchGroup)
        dispatchGroup.notify(queue: .main) {
            self.configureProgress()
            self.configureFood()
        }
    }
    
    private func configureNavigation() {
        navigationController?.setNavigationBarHidden(false, animated: true)
        navigationController?.topViewController?.navigationItem.title = MainDateFormatter.userFriendlyString(
            from: ScreenInfoStorage.currentDate ?? Date(),
            includeTime: false
        )
        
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
    
    private func setQuickRecordValue(foodSectionID: Int, locationId: Int) {
        guard let foodEvents = foodEvents else { return }
        let resultArray = Dictionary(grouping: foodEvents, by: { $0.mealType.id})
        isQuickRecord = resultArray[foodSectionID]?[locationId].quickRecord != nil
    }
    
    private func getProductId(locationId: Int) -> Int? {
        guard
            let foodEvents = foodEvents,
            let seletedFoodSection = seletedFoodSection
        else { return .zero }
        let resultArray = Dictionary(grouping: foodEvents, by: { $0.mealType.id })
        if isQuickRecord {
            return resultArray[seletedFoodSection.rawValue]?[locationId].quickRecord?.id
        } else {
            return resultArray[seletedFoodSection.rawValue]?[locationId].portion?.id
        }
    }
    
    private func getCreateQuickFoodEventRecord(newMealTypeID: Int?) -> CreateQuickFoodEventRecord {
        let product = foodEvents?.first { $0.quickRecord?.id == getProductId(locationId: locationProductId ?? .zero) }

        return CreateQuickFoodEventRecord(
            name: product?.quickRecord?.name ?? "",
            date: MainDateFormatter.string(
                from: ScreenInfoStorage.currentDate ?? Date(),
                with: .formatyyyyMMdd
            ),
            mealTypeId: newMealTypeID ?? seletedFoodSection?.rawValue ?? .zero,
            calories: product?.quickRecord?.calories,
            proteins: product?.quickRecord?.proteins,
            fats: product?.quickRecord?.fats,
            carbohydrates: product?.quickRecord?.carbohydrates
        )
    }
    
    private func configureProgress() {
        var summCalories: Float = .zero
        var summProteins: Float = .zero
        var summFats: Float = .zero
        var summCarbohydrates: Float = .zero
        
        foodEvents?.forEach {
            if let portion = $0.portion {
                guard let product = portion.product else { return }
                summCalories += calculateNutritional(amount: $0.amount, portion: 1, nutritionalValue: Float(product.calories))
                summProteins += calculateNutritional(amount: $0.amount, portion: 1, nutritionalValue:product.proteins)
                summFats += calculateNutritional(amount: $0.amount, portion: 1, nutritionalValue: product.fats)
                summCarbohydrates += calculateNutritional(amount: $0.amount, portion: 1, nutritionalValue: product.carbohydrates)
            } else {
                summCalories += Float($0.quickRecord?.calories ?? .zero)
                summProteins += Float($0.quickRecord?.proteins ?? .zero)
                summFats += Float($0.quickRecord?.fats ?? .zero)
                summCarbohydrates += Float($0.quickRecord?.carbohydrates ?? .zero)
            }
        }
            
        contentView.configureCalories(with: CircularProgressHeaderView.ViewModel(
            progressColor: .violet,
            trackColor: .bgGray,
            icon: UIImage(named: "calories") ?? UIImage(),
            title: "\(Int(summCalories))",
            subtitle: "калорий из \(nutritionalIndicators?.calories ?? .zero)",
            progress: summCalories / Float(nutritionalIndicators?.calories ?? .zero)
        ))
        
        contentView.configureProteins(with: CircularProgressSubheaderView.ViewModel(
            progressColor: .violet,
            trackColor: .bgGray,
            icon: UIImage(named: "proteins") ?? UIImage(),
            title: "Белки",
            subtitle: NSAttributedString(string: "\(summProteins.clean ?? "")/\(nutritionalIndicators?.proteins ?? .zero) г")
                .addDifferentColor(stringToColor: "/\(nutritionalIndicators?.proteins ?? .zero) г", color: .lightGray),
            progress: summProteins / Float(nutritionalIndicators?.proteins ?? .zero)
        ))
        
        contentView.configureFats(with: CircularProgressSubheaderView.ViewModel(
            progressColor: .violet,
            trackColor: .bgGray,
            icon: UIImage(named: "fats") ?? UIImage(),
            title: "Жиры",
            subtitle: NSAttributedString(string: "\(summFats.clean ?? "")/\(nutritionalIndicators?.fats ?? .zero) г")
                .addDifferentColor(stringToColor: "/\(nutritionalIndicators?.fats ?? .zero) г", color: .lightGray),
            progress: summFats / Float(nutritionalIndicators?.fats ?? .zero)
        ))
        
        contentView.configureCarbohydrates(with: CircularProgressSubheaderView.ViewModel(
            progressColor: .violet,
            trackColor: .bgGray,
            icon: UIImage(named: "carbohydrates") ?? UIImage(),
            title: "Углеводы",
            subtitle: NSAttributedString(string: "\(summCarbohydrates.clean ?? "")/\(nutritionalIndicators?.carbohydrates ?? .zero) г")
                .addDifferentColor(stringToColor: "/\(nutritionalIndicators?.carbohydrates ?? .zero) г", color: .lightGray),
            progress: summCarbohydrates / Float(nutritionalIndicators?.carbohydrates ?? .zero)
        ))
    }
    
    private func calculateNutritional(amount: Int, portion: Int, nutritionalValue: Float) -> Float {
        let currentValue = Float(amount) * Float(portion) * nutritionalValue / Float(100)
        let roundedValue = round(currentValue * 100)/100
        return roundedValue
    }
    
    private func configureFood() {
        guard let foodEvents = foodEvents else { return }
        let resultArray = Dictionary(grouping: foodEvents, by: { $0.mealType.name})
        let sortedMealType = mealType?.sorted { $0.order < $1.order }
        let foodTypeViewModels = sortedMealType?.compactMap {
            var summCalories = Int()
            var id = $0.id
            
            let eatedFoodViewModels = resultArray[$0.name]?.enumerated().compactMap { (index, model) in
                var calories = Int()
                
                if let protion = model.portion {
                    calories = Int(calculateNutritional(amount: model.amount, portion: 1, nutritionalValue: Float(model.portion?.product?.calories ?? .zero)))
                } else {
                    calories = model.quickRecord?.calories ?? .zero
                }
                
                summCalories += calories
                return EatedFoodView.ViewModel(
                    foodSectionID: id,
                    id: index,
                    title: model.portion?.product?.name ?? model.quickRecord?.name ?? "",
                    caloriesTitle: model.quickRecord == nil
                    ? "\(model.amount) \(model.portion?.unitType.name ?? "гр") · \(calories) ккал"
                    : "\(calories) ккал"
                )
            }
            
            return FoodTypeView.ViewModel(
                id: id,
                image: UIImage(named: FoodSections(rawValue: id)?.getImage() ?? String()),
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
    
    private func showFoodDiaryInfo() {
        let viewController = FoodDiaryInfoViewController(
            model: FoodDiaryInfoView.ViewModel(
                title: "Пищевой дневник",
                description: "В этом разделе вам необходимо ежедневно вносить информацию о количестве употребленной пищи за день. Это поможет отследить потребляемые калории и сформировать рекомендации.",
                image: UIImage(named: "foodDiaryInfo") ?? UIImage()
            )
        )
        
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
                preselectedDate: ScreenInfoStorage.currentDate ?? Date(),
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
        ScreenInfoStorage.currentDate = ScreenInfoStorage.currentDate?.dateByAddingDays(-1)
        obtainData()
        navigationController?.topViewController?.navigationItem.title =
        MainDateFormatter.userFriendlyString(from: ScreenInfoStorage.currentDate ?? Date(), includeTime: false)
    }
}

// MARK: - Network

private extension FoodDiaryViewController {
    private func obtainNutritionalIndicators(group: DispatchGroup? = nil) {
        group?.enter()
        contentView.setLoadingState()
        foodDiaryNetwork.getNutritionalIndicators(
            date: MainDateFormatter.string(from: ScreenInfoStorage.currentDate ?? Date(), with: .formatyyyyMMdd)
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
            date: MainDateFormatter.string(from: ScreenInfoStorage.currentDate ?? Date(), with: .formatyyyyMMdd)
        ) { [weak self] result in
            group?.leave()
            switch result {
            case let .success(foodEvents):
                self?.foodEvents = foodEvents
                // Сделано для того чтоб айдишник фуд ивентов начинался с нуля
                foodEvents.enumerated().forEach { (index, model) in
                    let id = model.mealType.id - 1
                    self?.foodEvents?[index].mealType.id = id
                }
                guard group == nil else { return }
                self?.configureProgress()
                self?.configureFood()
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
                // Сделано для того чтоб айдишник фуд ивентов начинался с нуля
                mealType.enumerated().forEach { (index, model) in
                    let id = model.id - 1
                    self?.mealType?[index].id = id
                }
            case .failure(let error):
                self?.alert(error: error)
            }
        }
    }
}

// MARK: - CalendarAlertViewControllerDelegate

extension FoodDiaryViewController: CalendarAlertViewControllerDelegate {
    func onButtonTapped(selectedDate: Date, id: Int) {
        ScreenInfoStorage.currentDate = selectedDate
        obtainData()
        navigationController?.topViewController?.navigationItem.title =
        MainDateFormatter.userFriendlyString(from: ScreenInfoStorage.currentDate ?? Date(), includeTime: false)
        dismiss(animated: true)
    }
    
    func rangeSelected(firstDate: Date, lastDate: Date, id: Int) {}
}

// MARK: - EatedFoodViewEventsRespondable

extension FoodDiaryViewController: EatedFoodViewEventsRespondable {
    func menuTapped(foodSectionID: Int, id: Int) {
        setQuickRecordValue(foodSectionID: foodSectionID, locationId: id)
        let viewController = SelectableModalViewController()
        viewController.delegate = self
        viewController.type =  isQuickRecord ? .settingsQuickRecords : .settingsFoodEvent
        viewController.viewModel = SelectableModalView.ViewModel(
            title: nil,
            selectableViewModel: [
                SelectableModalView.SelectableType(
                    title: isQuickRecord ? "Редактирвоать" : "Изменить порцию",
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
        self.locationProductId = id
        self.currentAmount = foodEvents?.first { $0.portion?.id == getProductId(locationId: locationProductId ?? .zero) }?.amount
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
            if isQuickRecord {
                let product = foodEvents?.first { $0.quickRecord?.id == getProductId(locationId: locationProductId ?? .zero) }
                contentView.setLoadingState()
                foodDiaryNetwork.obtainEditFoodEventsQuickRecords(
                    eventId: product?.id ?? .zero,
                    id: getProductId(locationId: locationProductId ?? .zero) ?? .zero,
                    model: getCreateQuickFoodEventRecord(newMealTypeID: id)
                ) { [weak self] result in
                    guard let self = self else { return }
                    self.hideSpinner()
                    switch result {
                    case let .success(foodEvents):
                        self.obtainFoodEvents()
                    case .failure(let error):
                        self.alert(error: error)
                    }
                }
            } else {
                let product = foodEvents?.first { $0.portion?.id == getProductId(locationId: locationProductId ?? .zero) }
                foodDiaryNetwork.editFoodEvents(id: product?.id ?? .zero, mealTypeId: id, amount: currentAmount ?? .zero) { [weak self] result in
                    switch result {
                    case .success():
                        self?.obtainFoodEvents()
                    case .failure(let error):
                        self?.alert(error: error)
                    }
                }
            }
        case .settingsFoodEvent, .settingsQuickRecords:
            switch FoodSettings(rawValue: id) {
            case .edit:
                if isQuickRecord {
                    let product = foodEvents?.first { $0.quickRecord?.id == getProductId(locationId: locationProductId ?? .zero) }
                    guard let seletedFoodSection = seletedFoodSection else { return }
                    let provider = QickRecordingProvider(
                        type: .quickEditProduct,
                        model: getCreateQuickFoodEventRecord(newMealTypeID: nil)
                    )
                    let viewController = RecordingViewController(
                        recordingProtocol: provider,
                        title: "Редактирование",
                        foodEventsId: product?.id ?? .zero,
                        productId: getProductId(locationId: locationProductId ?? .zero) ?? .zero
                    )
                    viewController.delegate = self
                    provider.providerDelegate = viewController
                    let navigation = MainNavigationController(rootViewController: viewController)
                    self.navigationController?.present(navigation, animated: true)
                } else {
                    keyboardFloating = KeyboardFloatingPanelController()
                    let viewController = InputModalViewController(
                        title: "Изменить порцию",
                        inputViewModel: InputView.ViewModel(
                            id: .zero,
                            keyboardType: .numberPad,
                            title: "Вес, гр",
                            placeholder: ". . ."
                          ),
                        buttonTitle: "Сохранить"
                    )
                    viewController.delegate = self

                    keyboardFloating?.set(contentViewController: viewController)
                    present(keyboardFloating ?? UIViewController(), animated: true, completion: nil)
                }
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
                    $0.type = .deleteProduct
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
                let viewController = ProductsViewController(foodSection: seletedFoodSection ?? .breakfast)
                viewController.delegate = self
                let navigation = MainNavigationController(rootViewController: viewController)
                self.navigationController?.present(navigation, animated: true)
            case .quickRecording:
                guard let seletedFoodSection = seletedFoodSection else { return }
                let provider = QickRecordingProvider(
                    type: .quickAddProduct,
                    model: CreateQuickFoodEventRecord(
                        date: MainDateFormatter.string(from: Date(), with: .formatyyyyMMdd),
                        mealTypeId: mealType?[seletedFoodSection.rawValue].id
                    )
                )
                let viewController = RecordingViewController(
                    recordingProtocol: provider,
                    title: seletedFoodSection.getName(),
                    foodEventsId: seletedFoodSection.rawValue
                )
                viewController.delegate = self
                provider.providerDelegate = viewController
                let navigation = MainNavigationController(rootViewController: viewController)
                self.navigationController?.present(navigation, animated: true)
            case .none:
                break
            }
        default:
            break
        }
    }
}

// MARK: - ProductsViewDelegate

extension FoodDiaryViewController: ProductsViewDelegate {
    func updateFavourites() {}
    
    func updateFoodEvents() {
        obtainFoodEvents()
    }
}

// MARK: - FoodDiaryEditViewDelegate

extension FoodDiaryViewController: InputModalViewDelegate {
    func doneButtonTapped(to value: Int?, id: Int) {
        currentAmount = value
        let product = foodEvents?.first { $0.portion?.id == getProductId(locationId: locationProductId ?? .zero) }
        foodDiaryNetwork.editFoodEvents(id: product?.id ?? .zero, mealTypeId: seletedFoodSection?.rawValue ?? .zero, amount: currentAmount ?? .zero) { [weak self] result in
            switch result {
            case .success():
                self?.obtainFoodEvents()
            case .failure(let error):
                self?.alert(error: error)
            }
        }
    }
    
    func heightUpdate(to value: CGFloat) {
        keyboardFloating?.updateHeight(height: value)
    }
}

// MARK: - MainAlertViewControllerDelegate

extension FoodDiaryViewController: MainAlertViewControllerDelegate {
    func onButtonTapped(type: MainAlertViewController.AlertType, id: Int) {
        switch type {
        case .deleteProduct:
            switch id {
            case .zero:
                self.dismiss(animated: false)
            case 1:
                self.dismiss(animated: false)
                let product = isQuickRecord
                ? foodEvents?.first { $0.quickRecord?.id == getProductId(locationId: locationProductId ?? .zero) }
                : foodEvents?.first { $0.portion?.id == getProductId(locationId: locationProductId ?? .zero) }
                contentView.setLoadingState()
                foodDiaryNetwork.deleteFoodEvents(id: product?.id ?? .zero) { [weak self] result in
                    switch result {
                    case .success():
                        self?.obtainFoodEvents()
                    case .failure(let error):
                        self?.alert(error: error)
                    }
                }
            default:
                break
            }
        case .successAddProduct:
            self.dismiss(animated: false) {
                self.obtainFoodEvents()
            }
        case .successEditProduct:
            self.dismiss(animated: false) {
                self.obtainFoodEvents()
            }
        default:
            break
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
            obtainFoodEvents()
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
        navigationController?.present(viewController, animated: false)
    }
}



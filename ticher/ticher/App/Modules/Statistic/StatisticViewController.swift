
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

final class StatisticViewController: UIViewController {
    // MARK: - Types
    
    enum SectionType: Int {
        case general
        case nutrition
        case activity
        case measurements
    }
    
    // MARK: - Subview Properties
    
    private lazy var backingView = BackingView(
        contentView: StatisticView(),
        errorView: nil,
        emptyView: nil,
        loadingView: UIView()
    )
    
    // MARK: - Init
    
    init() {
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
    
    // MARK: - Private Properties
    
    private let dispatchGroup = DispatchGroup()

    private let statisticNetwork = StatisticNetwork()
    private var section: SectionType = .general
    
    private var dayStatistics: DayStatisticsDTO?
    private var stepsStatistics: [StepsStatisticsDTO]?
    private var weightStatistics: [WeightStatisticsDTO]?
    private var executionStatisticsSteps: [ExecutionStatisticsDTO]?
    private var executionStatisticsCalories: [ExecutionStatisticsDTO]?
    private var caloriesStatistics: [CaloriesStatisticsDTO]?
    private var executionStatisticsPfc: [PfcExecutionStatisticsDTO]?
    private var activityStatistics: [ActivityStatisticsDTO]?
    private var additionalTaskStatistics: [AdditionalMeasurmentTaskStatisticsDTO]?
    private var foodEvents: [FoodEventDTO]?
    
    override func loadView() {
        super.loadView()
        view = backingView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .minGray
        backingView.startLoading()
        obtainData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        configureNavigation()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
    }
    
    // MARK: - Private func
    
    private func obtainData() {
        switch section {
        case .general:
            configureGeneral()
        case .nutrition:
            configureNutritional()
        case .activity:
            getStatisticsActivity()
        case .measurements:
            configureMeasurment()
        }
    }
    
    private func configureGeneral() {
        getStatisticsClients()
        getStatisticsSteps()
        getStatisticsWeight()
        getStatisticsStepsExecution()
        getStatisticsWeightExecution()
        dispatchGroup.notify(queue: .main) {
            self.backingView.showContent()
            self.backingView.contentView.setContentOffset(
                section: self.section,
                sectionViewModel: self.getSections()
            )
            self.configureStatistic()
        }
    }
    
    private func configureNutritional() {
        getStatisticsCalories()
        getStatisticsPfcExecution()
        getFoodDiaryStatisticsEvents()
        dispatchGroup.notify(queue: .main) {
            self.backingView.contentView.setContentOffset(
                section: self.section,
                sectionViewModel: self.getSections()
            )
            self.configureStatistic()
        }
    }
    
    private func configureMeasurment() {
        getStatisticAdditionTask()
        dispatchGroup.notify(queue: .main) {
            self.backingView.contentView.setContentOffset(
                section: self.section,
                sectionViewModel: self.getSections()
            )
            self.configureStatistic()
        }
    }
    
    private func getStatisticsClients() {
        dispatchGroup.enter()
        showSpinner()
        statisticNetwork.getStatisticsClients(
            userId: TokenKeychainStorage.userID ?? "",
            date: MainDateFormatter.string(from: ScreenInfoStorage.currentDate ?? Date(), with: .formatyyyyMMdd)
        ) { [weak self] result in
            self?.dispatchGroup.leave()
            self?.hideSpinner()
            switch result {
            case let .success(dayStatistics):
                self?.dayStatistics = dayStatistics
            case .failure(let error):
                self?.alert(error: error)
            }
        }
    }
    
    private func getStatisticsSteps() {
        dispatchGroup.enter()
        showSpinner()
        statisticNetwork.getStatisticsClientsSteps(
            userId: TokenKeychainStorage.userID ?? "",
            interval: 7
        ) { [weak self] result in
            self?.dispatchGroup.leave()
            self?.hideSpinner()
            switch result {
            case let .success(stepsStatistics):
                self?.stepsStatistics = stepsStatistics
            case .failure(let error):
                self?.alert(error: error)
            }
        }
    }
    
    private func getStatisticsWeight() {
        dispatchGroup.enter()
        showSpinner()
        statisticNetwork.getStatisticsClientsWeight(
            userId: TokenKeychainStorage.userID ?? "",
            interval: 7
        ) { [weak self] result in
            self?.dispatchGroup.leave()
            self?.hideSpinner()
            switch result {
            case let .success(weightStatistics):
                self?.weightStatistics = weightStatistics
            case .failure(let error):
                self?.alert(error: error)
            }
        }
    }
    
    private func getStatisticsStepsExecution() {
        dispatchGroup.enter()
        showSpinner()
        statisticNetwork.getStatisticsClientsStepsExecution(
            userId: TokenKeychainStorage.userID ?? "",
            interval: 7
        ) { [weak self] result in
            self?.dispatchGroup.leave()
            self?.hideSpinner()
            switch result {
            case let .success(executionStatisticsSteps):
                self?.executionStatisticsSteps = executionStatisticsSteps
            case .failure(let error):
                self?.alert(error: error)
            }
        }
    }
    
    private func getStatisticsWeightExecution() {
        dispatchGroup.enter()
        showSpinner()
        statisticNetwork.getStatisticsClientsCaloriesExecution(
            userId: TokenKeychainStorage.userID ?? "",
            interval: 7
        ) { [weak self] result in
            self?.dispatchGroup.leave()
            self?.hideSpinner()
            switch result {
            case let .success(executionStatisticsCalories):
                self?.executionStatisticsCalories = executionStatisticsCalories
            case .failure(let error):
                self?.alert(error: error)
            }
        }
    }
    
    private func getStatisticsCalories() {
        dispatchGroup.enter()
        showSpinner()
        statisticNetwork.getStatisticsClientsCalories(
            userId: TokenKeychainStorage.userID ?? "",
            interval: 7
        ) { [weak self] result in
            self?.dispatchGroup.leave()
            self?.hideSpinner()
            switch result {
            case let .success(caloriesStatistics):
                self?.caloriesStatistics = caloriesStatistics
            case .failure(let error):
                self?.alert(error: error)
            }
        }
    }
    
    private func getStatisticsPfcExecution() {
        dispatchGroup.enter()
        showSpinner()
        statisticNetwork.getStatisticsClientsPfcExecution(
            userId: TokenKeychainStorage.userID ?? "",
            interval: 7
        ) { [weak self] result in
            self?.dispatchGroup.leave()
            self?.hideSpinner()
            switch result {
            case let .success(executionStatisticsPfc):
                self?.executionStatisticsPfc = executionStatisticsPfc
            case .failure(let error):
                self?.alert(error: error)
            }
        }
    }
    
    private func getFoodDiaryStatisticsEvents() {
        dispatchGroup.enter()
        showSpinner()
        statisticNetwork.getFoodDiaryStatisticsClientsEvents(
            userId: TokenKeychainStorage.userID ?? "",
            interval: 7
        ) { [weak self] result in
            self?.dispatchGroup.leave()
            self?.hideSpinner()
            switch result {
            case let .success(foodEvent):
                self?.foodEvents = foodEvent
            case .failure(let error):
                self?.alert(error: error)
            }
        }
    }
    
    private func getStatisticsActivity() {
        showSpinner()
        statisticNetwork.getStatisticsClientsActivity(
            userId: TokenKeychainStorage.userID ?? "",
            interval: 7
        ) { [weak self] result in
            guard let self = self else { return }
            self.hideSpinner()
            switch result {
            case let .success(activityStatistics):
                self.activityStatistics = activityStatistics
                self.backingView.contentView.setContentOffset(
                    section: self.section,
                    sectionViewModel: self.getSections()
                )
                self.configureStatistic()
            case .failure(let error):
                self.alert(error: error)
            }
        }
    }
    
    private func getStatisticAdditionTask() {
        dispatchGroup.enter()
        showSpinner()
        statisticNetwork.getMeasurmentStatisticClientsAdditionTask(
            userId: TokenKeychainStorage.userID ?? ""
        ) { [weak self] result in
            self?.dispatchGroup.leave()
            self?.hideSpinner()
            switch result {
            case let .success(additionalTaskStatistics):
                self?.additionalTaskStatistics = additionalTaskStatistics
            case .failure(let error):
                self?.alert(error: error)
            }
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
        
        navigationController?.topViewController?.navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(named: "calendar"),
            style: .plain,
            target: self,
            action: #selector(tapCalendarButton)
        )
        setNavigationBarTint(with: appearance.navigationBarConfiguration, coordinatedTransition: false)
    }
    
    private func getSections() -> StatisticSectionView.ViewModel {
        var rows = [CollectionRowRepresentable]()
        
        rows.append(CollectionRow<StatisticSectionCollectionViewCell>(
            viewModel: StatisticSectionCollectionViewCell.ViewModel(
                image: UIImage(named: "biceps") ?? UIImage(),
                title: "Общее",
                isSelect: section == .general,
                id: .zero
            )
        ))
        rows.append(CollectionRow<StatisticSectionCollectionViewCell>(
            viewModel: StatisticSectionCollectionViewCell.ViewModel(
                image: UIImage(named: "greenApple") ?? UIImage(),
                title: "Питание",
                isSelect: section == .nutrition,
                id: 1
            )
        ))
        rows.append(CollectionRow<StatisticSectionCollectionViewCell>(
            viewModel: StatisticSectionCollectionViewCell.ViewModel(
                image: UIImage(named: "soccerBall") ?? UIImage(),
                title: "Активность",
                isSelect: section == .activity,
                id: 2
            )
        ))
        rows.append(CollectionRow<StatisticSectionCollectionViewCell>(
            viewModel: StatisticSectionCollectionViewCell.ViewModel(
                image: UIImage(named: "reminderRibbon") ?? UIImage(),
                title: "Замеры",
                isSelect: section == .measurements,
                id: 3
            )
        ))
        
        return StatisticSectionView.ViewModel(
            sections: [CollectionSection(rows: rows)],
            selectType: section
        )
    }
    
//    private func calculateNutritional(amount: Int, portion: Int, nutritionalValue: Float) -> Float {
//        let currentValue = Float(amount) * Float(portion) * nutritionalValue / Float(100)
//        let roundedValue = round(currentValue * 100)/100
//        return roundedValue
//    }
//    
//    private func configureProgress() {
//        var summCalories: Float = .zero
//        var summProteins: Float = .zero
//        var summFats: Float = .zero
//        var summCarbohydrates: Float = .zero
//        
//        foodEvents?.forEach {
//            if let portion = $0.portion {
//                guard let product = portion.product else { return }
//                summCalories += calculateNutritional(amount: $0.amount, portion: 1, nutritionalValue: Float(product.calories))
//                summProteins += calculateNutritional(amount: $0.amount, portion: 1, nutritionalValue:product.proteins)
//                summFats += calculateNutritional(amount: $0.amount, portion: 1, nutritionalValue: product.fats)
//                summCarbohydrates += calculateNutritional(amount: $0.amount, portion: 1, nutritionalValue: product.carbohydrates)
//            } else {
//                summCalories += Float($0.quickRecord?.calories ?? .zero)
//                summProteins += Float($0.quickRecord?.proteins ?? .zero)
//                summFats += Float($0.quickRecord?.fats ?? .zero)
//                summCarbohydrates += Float($0.quickRecord?.carbohydrates ?? .zero)
//            }
//        }
//            
//        contentView.configureCalories(with: CircularProgressHeaderView.ViewModel(
//            progressColor: .violet,
//            trackColor: .bgGray,
//            icon: UIImage(named: "calories") ?? UIImage(),
//            title: "\(Int(summCalories))",
//            subtitle: "калорий из \(nutritionalIndicators?.calories ?? .zero)",
//            progress: summCalories / Float(nutritionalIndicators?.calories ?? .zero)
//        ))
//        
//        contentView.configureProteins(with: CircularProgressSubheaderView.ViewModel(
//            progressColor: .violet,
//            trackColor: .bgGray,
//            icon: UIImage(named: "proteins") ?? UIImage(),
//            title: "Белки",
//            subtitle: NSAttributedString(string: "\(summProteins.clean ?? "")/\(nutritionalIndicators?.proteins ?? .zero) г")
//                .addDifferentColor(stringToColor: "/\(nutritionalIndicators?.proteins ?? .zero) г", color: .lightGray),
//            progress: summProteins / Float(nutritionalIndicators?.proteins ?? .zero)
//        ))
//        
//        contentView.configureFats(with: CircularProgressSubheaderView.ViewModel(
//            progressColor: .violet,
//            trackColor: .bgGray,
//            icon: UIImage(named: "fats") ?? UIImage(),
//            title: "Жиры",
//            subtitle: NSAttributedString(string: "\(summFats.clean ?? "")/\(nutritionalIndicators?.fats ?? .zero) г")
//                .addDifferentColor(stringToColor: "/\(nutritionalIndicators?.fats ?? .zero) г", color: .lightGray),
//            progress: summFats / Float(nutritionalIndicators?.fats ?? .zero)
//        ))
//        
//        contentView.configureCarbohydrates(with: CircularProgressSubheaderView.ViewModel(
//            progressColor: .violet,
//            trackColor: .bgGray,
//            icon: UIImage(named: "carbohydrates") ?? UIImage(),
//            title: "Углеводы",
//            subtitle: NSAttributedString(string: "\(summCarbohydrates.clean ?? "")/\(nutritionalIndicators?.carbohydrates ?? .zero) г")
//                .addDifferentColor(stringToColor: "/\(nutritionalIndicators?.carbohydrates ?? .zero) г", color: .lightGray),
//            progress: summCarbohydrates / Float(nutritionalIndicators?.carbohydrates ?? .zero)
//        ))
//    }
    
    private func configureStatistic() {
        
//        let currentDayStatistic = dayStatistics?.first {
//            var date = MainDateFormatter.date(from: $0.date, with: .formatyyyyMMddTHHmmssSSSZ)
//            return MainDateFormatter.string(from: date ?? Date(), with: .formatyyyyMMdd)
//            == MainDateFormatter.string(from: ScreenInfoStorage.currentDate ?? Date(), with: .formatyyyyMMdd)
//        }
                
        
        let attr: [NSAttributedString.Key: Any] = [
            .font: UIFont(font: FontFamily.Geologica.regular, size: 12),
        ]
        
        backingView.contentView.configure(with: StatisticView.ViewModel(
            generalViewModel: StatisticGeneralView.ViewModel(
                statisticGeneralResultViewModel: StatisticGeneralResultView.ViewModel(
                    percent: dayStatistics?.dayResult.value ?? .zero
                ),
                weightViewModel: StatisticGeneralValueView.ViewModel(
                    imageIndicatorView: UIImage(named: "weightStatistic") ?? UIImage(),
                    titleIndicator: "Вес",
                    value: "\(dayStatistics?.weight.value.clean ?? "") кг",
                    result: NSAttributedString(string: "\(dayStatistics?.weight.initialValue.clean ?? "") кг от начальн. веса", attributes: attr)
                ),
                activityViewModel: StatisticGeneralValueView.ViewModel(
                    imageIndicatorView: UIImage(named: "activityStatistic") ?? UIImage(),
                    titleIndicator: "Активность",
                    value: "\(dayStatistics?.activity.duration.clean ?? "") мин",
                    result: NSAttributedString(string: "Отличная активность!", attributes: attr)
                ),
                stepViewModel: StatisticGeneralValueView.ViewModel(
                    imageIndicatorView: UIImage(named: "stepStatistic") ?? UIImage(),
                    titleIndicator: "Шаги",
                    value: "\(dayStatistics?.steps.value.clean ?? "") шагов",
                    result: NSAttributedString(string: "\(dayStatistics?.steps.percentage ?? .zero)% цель выполнена")
                        .addDifferentColor(
                            stringToColor: "\(dayStatistics?.steps.percentage ?? .zero)%",
                            color: .red,
                            font: UIFont(font: FontFamily.Geologica.regular, size: 12)
                        )                ),
                caloriesViewModel: StatisticGeneralValueView.ViewModel(
                    imageIndicatorView: UIImage(named: "greenApple") ?? UIImage(),
                    titleIndicator: "Каллории",
                    value: "\(dayStatistics?.calories.value.clean ?? "") ккал",
                    result: NSAttributedString(string: "\(dayStatistics?.calories.percentage ?? .zero)% цель выполнена")
                        .addDifferentColor(
                            stringToColor: "\(dayStatistics?.calories.percentage ?? .zero)%",
                            color: .red,
                            font: UIFont(font: FontFamily.Geologica.regular, size: 12) 
                        )  
                ),
                indexWeightViewModel: StatisticGeneralIndexWeightView.ViewModel(
                    value: dayStatistics?.bodyMassIndex.index ?? .zero,
                    progressValueModel: ["15", "20", "25", "30", "35", "40"],
                    resultValueLabel: BodyMassType(rawValue: dayStatistics?.bodyMassIndex.label ?? "")?.getTitle() ?? ""
                ),
                execitionChart: StatisticGeneralLineChartsView.ViewModel(
                    title: "Статистика выполнения",
                    legendTypes: [.caloriesMix, .stepsMix],
                    chart: LineChartView(data: configureStatisticExecitionGeneralChart())
                ),
                stepsChart: StatisticGeneralLineChartsView.ViewModel(
                    title: "Количество шагов",
                    legendTypes: [.steps],
                    chart: LineChartView(data: configureStatisticStepstChart())
                ),
                weightChart: StatisticGeneralLineChartsView.ViewModel(
                    title: "Статистика веса",
                    legendTypes: [.weight],
                    chart: LineChartView(data: configureStatisticWeightChart())
                )
            ),
            nutritionViewModel: StatisticNutritionView.ViewModel(
                caloriesChartViewModel: StatisticGeneralLineChartsView.ViewModel(
                    title: "Количество калорий",
                    legendTypes: [.caloriesMix],
                    chart: LineChartView(data: configureStatisticCaloriesChart())
                ),
                nutritionalValueChartViewModel: StatisticGeneralLineChartsView.ViewModel(
                    title: "Норма БЖУ",
                    legendTypes: [.proteins, .fats, .carbohydrates],
                    chart: LineChartView(data: configureStatisticNutritionalChart())
                ),
                nutritionLabel: "Пищевой дневник",
                nutritionDateViewModel: [
                    StatisticNutritionDateView.ViewModel(
                        id: .zero,
                        title: "Cегодня, 7 апреля 2024",
                        caloriesViewModel: StatisticNutritionPfcView.ViewModel(
                            image: UIImage(named: "calories") ?? UIImage(),
                            title: "Калории",
                            description: NSAttributedString(string: "2800/3000 ккал")
                                .addDifferentColor(
                                    stringToColor: "/3000 ккал",
                                    color: .lightGray,
                                    font: UIFont(font: FontFamily.Geologica.regular, size: 13)
                                ),
                            progressValue: 2800 * 100 / 3000 / 100,
                            progressColor: .violet
                        ),
                        proteinsViewModel:  StatisticNutritionPfcView.ViewModel(
                            image: UIImage(named: "proteins") ?? UIImage(),
                            title: "Белки",
                            description: NSAttributedString(string: "120/240 г")
                                .addDifferentColor(
                                    stringToColor: "/240 г",
                                    color: .lightGray,
                                    font: UIFont(font: FontFamily.Geologica.regular, size: 13)
                                ),
                            progressValue: 120 * 100 / 240 / 100,
                            progressColor: .customGreen
                        ),
                        carbohydratesViewModel:  StatisticNutritionPfcView.ViewModel(
                            image: UIImage(named: "carbohydrates") ?? UIImage(),
                            title: "Углеводы",
                            description: NSAttributedString(string: "120/240 г")
                                .addDifferentColor(
                                    stringToColor: "/240 г",
                                    color: .lightGray,
                                    font: UIFont(font: FontFamily.Geologica.regular, size: 13)
                                ),
                            progressValue: 120 * 100 / 240 / 100,
                            progressColor: .customGreen
                        ),
                        fatsViewModel:  StatisticNutritionPfcView.ViewModel(
                            image: UIImage(named: "fats") ?? UIImage(),
                            title: "Жиры",
                            description: NSAttributedString(string: "120/240 г")
                                .addDifferentColor(
                                    stringToColor: "/240 г",
                                    color: .lightGray,
                                    font: UIFont(font: FontFamily.Geologica.regular, size: 13)
                                ),
                            progressValue: 120 * 100 / 240 / 100,
                            progressColor: .customGreen
                        ),
                        nutritionEatedViewModel: [
                            StatisticNutritionTypeView.ViewModel(
                                id: .zero,
                                image: UIImage(named: "breakfast") ?? UIImage(),
                                title: "Завтрак",
                                caloriesTitle: "870 ккал",
                                foodViewModels: [
                                    StatisticNutritionEatedView.ViewModel(
                                        id: .zero,
                                        title: "Десерт Панна-котта йогуртовая с клубничным вареньем",
                                        caloriesTitle: "200г · 87 ккал · Б120г · Ж80 · У60г"
                                    ),
                                    StatisticNutritionEatedView.ViewModel(
                                        id: .zero,
                                        title: "Десерт Панна-котта йогуртовая с клубничным вареньем",
                                        caloriesTitle: "200г · 87 ккал · Б120г · Ж80 · У60г"
                                    )
                                ]
                            ),
                            StatisticNutritionTypeView.ViewModel(
                                id: .zero,
                                image: UIImage(named: "lunch") ?? UIImage(),
                                title: "Обед",
                                caloriesTitle: "870 ккал",
                                foodViewModels: [
                                    StatisticNutritionEatedView.ViewModel(
                                        id: .zero,
                                        title: "Десерт Панна-котта йогуртовая с клубничным вареньем",
                                        caloriesTitle: "200г · 87 ккал · Б120г · Ж80 · У60г"
                                    ),
                                    StatisticNutritionEatedView.ViewModel(
                                        id: .zero,
                                        title: "Десерт Панна-котта йогуртовая с клубничным вареньем",
                                        caloriesTitle: "200г · 87 ккал · Б120г · Ж80 · У60г"
                                    )
                                ]
                            )
                        ],
                        isOpen: true
                    )
                ]
            ),
            activityViewModel: StatisticActivityView.ViewModel(
                chartModel: StatisticGeneralBarChartsView.ViewModel(
                    title: "Активность",
                    legendTypes: [.light, .medium, .hard, .cardio],
                    chart: BarChartView(data: configureStatisticActivity())
                )
            ),
            measurementViewModel: StatisticMeasurementView.ViewModel(
                chartModel: StatisticGeneralLineChartsView.ViewModel(
                    title: "Параметры",
                    legendTypes: [.waist, .neck],
                    chart: LineChartView(data: configureStatisticMeasurement())
                ),
                photoViewModel: [
                    StatisticMeasurementPhotoView.ViewModel(
                        title: "10 cентября 2024",
                        frontPhoto: nil,
                        sidePhoto: nil,
                        backPhoto: nil
                    ),
                    StatisticMeasurementPhotoView.ViewModel(
                        title: "17 cентября 2024",
                        frontPhoto: nil,
                        sidePhoto: nil,
                        backPhoto: nil
                    ),
                    StatisticMeasurementPhotoView.ViewModel(
                        title: "24 cентября 2024",
                        frontPhoto: nil,
                        sidePhoto: nil,
                        backPhoto: nil
                    )
                ],
                statisticMeasurementEmptyViewModel: nil,
                isEmptyPhotoView: false
            )
        ))
    }
    
    private func configureStatisticNutritionalChart() -> [LineChartData] {
        var chart = [LineChartData]()
        executionStatisticsPfc?.forEach {
            let currentDate = MainDateFormatter.date(from: $0.date, with: .formatyyyyMMddTHHmmssSSSZ)
            chart.append(
                LineChartData(
                    date: currentDate ?? Date(),
                    value: Double($0.proteinsExecution),
                    type: .proteins,
                    stride: 20,
                    appendingLabel: "%"
                )
            )
            chart.append(
                LineChartData(
                    date: currentDate ?? Date(),
                    value: Double($0.fatsExecution),
                    type: .fats,
                    stride: 20,
                    appendingLabel: "%"
                )
            )
            chart.append(
                LineChartData(
                    date: currentDate ?? Date(),
                    value: Double($0.carbohydratesExecution),
                    type: .carbohydrates,
                    stride: 20,
                    appendingLabel: "%"
                )
            )
        }
        
        return chart
    }
    
    private func configureStatisticMeasurement() -> [LineChartData] {
        var chart = [LineChartData]()
        additionalTaskStatistics?.forEach {
            let currentDate = MainDateFormatter.date(from: $0.date, with: .formatyyyyMMddTHHmmssSSSZ)
            chart.append(
                LineChartData(
                    date: currentDate ?? Date(),
                    value: Double($0.neck),
                    type: .neck,
                    stride: 30, 
                    appendingLabel: ""
                )
            )
            chart.append(
                LineChartData(
                    date: currentDate ?? Date(),
                    value: Double($0.waist),
                    type: .waist,
                    stride: 30,
                    appendingLabel: ""
                )
            )
            if !UserStorage.isMale {
                chart.append(
                    LineChartData(
                        date: currentDate ?? Date(),
                        value: Double($0.hips),
                        type: .hips,
                        stride: 30, 
                        appendingLabel: ""
                    )
                )
            }
        }
        
        return chart
    }
    
    private func configureStatisticActivity() -> [BarChartData] {
        var chart = [BarChartData]()
        activityStatistics?.forEach {
            let currentDate = MainDateFormatter.date(from: $0.date, with: .formatyyyyMMddTHHmmssSSSZ)
            chart.append(
                BarChartData(
                    date: currentDate ?? Date(),
                    value: [
                        BarChartData.ValueData(type: .light, value: Double($0.easy)),
                        BarChartData.ValueData(type: .medium, value: Double($0.medium)),
                        BarChartData.ValueData(type: .hard, value: Double($0.hard)),
                        BarChartData.ValueData(type: .cardio, value: Double($0.cardio))
                    ],
                    stride: 40
                )
            )
        }
        
        return chart
    }
    
    private func configureStatisticExecitionGeneralChart() -> [LineChartData] {
        var firstChart = executionStatisticsSteps?.reversed().map {
            let currentDate = MainDateFormatter.date(from: $0.date, with: .formatyyyyMMddTHHmmssSSSZ)
            return LineChartData(date: currentDate ?? Date(), value: Double($0.execution), type: .stepsMix, stride: 20, appendingLabel: "%")
        } ?? [LineChartData]()
        
        let secondChart = executionStatisticsCalories?.reversed().map {
            let currentDate = MainDateFormatter.date(from: $0.date, with: .formatyyyyMMddTHHmmssSSSZ)
            return LineChartData(date: currentDate ?? Date(), value: Double($0.execution), type: .caloriesMix, stride: 20, appendingLabel: "%")
        } ?? [LineChartData]()
        
        firstChart.append(contentsOf: secondChart)
        
        return firstChart
    }
    
    private func configureStatisticCaloriesChart() -> [LineChartData] {
        var firstChart = caloriesStatistics?.map {
            let currentDate = MainDateFormatter.date(from: $0.date, with: .formatyyyyMMddTHHmmssSSSZ)
            return LineChartData(date: currentDate ?? Date(), value: Double($0.calories), type: .caloriesMix, stride: 1500, appendingLabel: "")
        } ?? [LineChartData]()
        
        return firstChart
    }
    
    private func configureStatisticStepstChart() -> [LineChartData] {
        var firstChart = stepsStatistics?.map {
            let currentDate = MainDateFormatter.date(from: $0.date, with: .formatyyyyMMddTHHmmssSSSZ)
            return LineChartData(date: currentDate ?? Date(), value: Double($0.steps), type: .steps, stride: 5000, appendingLabel: "")
        } ?? [LineChartData]()
           
        return firstChart
    }
    
    private func configureStatisticWeightChart() -> [LineChartData] {
        var firstChart = weightStatistics?.map {
            let currentDate = MainDateFormatter.date(from: $0.date, with: .formatyyyyMMddTHHmmssSSSZ)
            return LineChartData(date: currentDate ?? Date(), value: Double($0.weight), type: .weight, stride: 25, appendingLabel: "кг")
        } ?? [LineChartData]()
        
        
        return firstChart
    }
    
    @objc private func tapCalendarButton() {
        let viewController = CalendarAlertViewController().then {
            $0.delegate = self
            $0.configure(with: .init(
                preselectedDate: ScreenInfoStorage.currentDate ?? Date(),
                actionTitle: "Выбрать",
                id: .zero,
                dates: (dateFrom: ScreenInfoStorage.currentDate?.dateByAddingDays(1).lastWeekSunday() ?? Date(), dateTo: Date()),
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

private extension StatisticViewController {

}

// MARK: - CalendarAlertViewControllerDelegate

extension StatisticViewController: CalendarAlertViewControllerDelegate {
    func onButtonTapped(selectedDate: Date, id: Int) {
        ScreenInfoStorage.currentDate = selectedDate
        obtainData()
        navigationController?.topViewController?.navigationItem.title =
        MainDateFormatter.userFriendlyString(from: ScreenInfoStorage.currentDate ?? Date(), includeTime: false)
        dismiss(animated: true)
    }
    
    func rangeSelected(firstDate: Date, lastDate: Date, id: Int) {}
}

// MARK: - CollectionViewEventsRespondable

extension StatisticViewController: CollectionViewEventsRespondable {
    func didSelect(_ cell: AnyCollectionRow, id: Int) {
        section = SectionType(rawValue: id) ?? .general
        obtainData()
    }
}

// MARK: - StatisticNutritionDateViewEventsRespondable

extension StatisticViewController: StatisticNutritionDateViewEventsRespondable {
    func tapContentView(id: Int) {
        guard var event = foodEvents?[safe: id] else { return }
        event.isOpen?.toggle()
        obtainData()
    }
}



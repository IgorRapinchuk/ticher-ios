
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
    
    private let contentView = StatisticView()
    
    // MARK: - Init
    
    init() {
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
    
    // MARK: - Private Properties
    
    private let dispatchGroup = DispatchGroup()

    private let statisticNetwork = StatisticNetwork()
    private var section: SectionType = .general
    
    private var dayStatistics: [DayStatisticsDTO]?
    private var stepsStatistics: [StepsStatisticsDTO]?
    private var weightStatistics: [WeightStatisticsDTO]?
    private var executionStatisticsSteps: [ExecutionStatisticsDTO]?
    private var executionStatisticsCalories: [ExecutionStatisticsDTO]?
    private var caloriesStatistics: [CaloriesStatisticsDTO]?
    private var executionStatisticsPfc: [PfcExecutionStatisticsDTO]?
    private var activityStatistics: [ActivityStatisticsDTO]?
    private var additionalTaskStatistics: [AdditionalMeasurmentTaskStatisticsDTO]?
    private var foodEvent: [FoodEventDTO]?
    
    override func loadView() {
        super.loadView()
        view = contentView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .minGray
        contentView.backgroundColor = .minGray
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
            self.configureStatistic()
        }
    }
    
    private func configureNutritional() {
        getStatisticsCalories()
        getStatisticsPfcExecution()
        getFoodDiaryStatisticsEvents()
        dispatchGroup.notify(queue: .main) {
            self.configureStatistic()
        }
    }
    
    private func configureMeasurment() {
        getStatisticAdditionTask()
        dispatchGroup.notify(queue: .main) {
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
            userId: TokenKeychainStorage.userID ?? ""
        ) { [weak self] result in
            self?.dispatchGroup.leave()
            self?.hideSpinner()
            switch result {
            case let .success(foodEvent):
                self?.foodEvent = foodEvent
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
            self?.hideSpinner()
            switch result {
            case let .success(activityStatistics):
                self?.activityStatistics = activityStatistics
                self?.configureStatistic()
            case .failure(let error):
                self?.alert(error: error)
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
    
    private func configureStatistic() {

        let weightResultValue: String = "37%"
        
        contentView.configure(with: StatisticView.ViewModel(
            sectionViewModel: getSections(),
            generalViewModel: StatisticGeneralView.ViewModel(
                statisticGeneralResultViewModel: StatisticGeneralResultView.ViewModel(
                    percent: 52
                ),
                weightViewModel: StatisticGeneralValueView.ViewModel(
                    imageIndicatorView: UIImage(named: "weightStatistic") ?? UIImage(),
                    titleIndicator: "Вес",
                    value: "103 кг",
                    result: NSAttributedString(string: "\(weightResultValue) цель выполнена")
                        .addDifferentColor(
                            stringToColor: weightResultValue,
                            color: .red,
                            font: UIFont(font: FontFamily.Geologica.regular, size: 12)
                        )
                ),
                activityViewModel: StatisticGeneralValueView.ViewModel(
                    imageIndicatorView: UIImage(named: "activityStatistic") ?? UIImage(),
                    titleIndicator: "Активность",
                    value: "180 мин",
                    result: NSAttributedString(string: "\(weightResultValue) цель выполнена")
                        .addDifferentColor(
                            stringToColor: weightResultValue,
                            color: .red,
                            font: UIFont(font: FontFamily.Geologica.regular, size: 12)
                        )                ),
                stepViewModel: StatisticGeneralValueView.ViewModel(
                    imageIndicatorView: UIImage(named: "stepStatistic") ?? UIImage(),
                    titleIndicator: "Шаги",
                    value: "10000 шагов",
                    result: NSAttributedString(string: "\(weightResultValue) цель выполнена")
                        .addDifferentColor(
                            stringToColor: weightResultValue,
                            color: .red,
                            font: UIFont(font: FontFamily.Geologica.regular, size: 12)
                        )                ),
                caloriesViewModel: StatisticGeneralValueView.ViewModel(
                    imageIndicatorView: UIImage(named: "greenApple") ?? UIImage(),
                    titleIndicator: "Каллории",
                    value: "27000",
                    result: NSAttributedString(string: "\(weightResultValue) цель выполнена")
                        .addDifferentColor(
                            stringToColor: weightResultValue,
                            color: .red,
                            font: UIFont(font: FontFamily.Geologica.regular, size: 12) 
                        )                ),
                indexWeightViewModel: StatisticGeneralIndexWeightView.ViewModel(value: 22, progressValueModel: ["15", "20", "25", "30", "35"]),
                execitionChart: StatisticGeneralLineChartsView.ViewModel(
                    title: "Статистика выполнения",
                    legendTypes: [.caloriesMix, .stepsMix],
                    chart: LineChartView(data: configureStatisticExecitionChart())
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
            ),
            section: section
        ))
    }
    
    private func configureStatisticNutritionalChart() -> [LineChartData] {
        [
            LineChartData(date: Date(), value: 25, type: .proteins, stride: 20, appendingLabel: "%"),
            LineChartData(date: Date().dateByAddingDays(1), value: 54, type: .proteins, stride: 20, appendingLabel: "%"),
            LineChartData(date: Date().dateByAddingDays(2), value: 87, type: .proteins, stride: 20, appendingLabel: "%"),
            LineChartData(date: Date().dateByAddingDays(3), value: 41, type: .proteins, stride: 20, appendingLabel: "%"),
            LineChartData(date: Date().dateByAddingDays(4), value: 33, type: .proteins, stride: 20, appendingLabel: "%"),
            LineChartData(date: Date().dateByAddingDays(5), value: 22, type: .proteins, stride: 20, appendingLabel: "%"),
            LineChartData(date: Date(), value: 88, type: .fats, stride: 20, appendingLabel: "%"),
            LineChartData(date: Date().dateByAddingDays(1), value: 10, type: .fats, stride: 20, appendingLabel: "%"),
            LineChartData(date: Date().dateByAddingDays(2), value: 42, type: .fats, stride: 20, appendingLabel: "%"),
            LineChartData(date: Date().dateByAddingDays(3), value: 72, type: .fats, stride: 20, appendingLabel: "%"),
            LineChartData(date: Date().dateByAddingDays(4), value: 52, type: .fats, stride: 20, appendingLabel: "%"),
            LineChartData(date: Date().dateByAddingDays(5), value: 34, type: .fats, stride: 20, appendingLabel: "%"),
            LineChartData(date: Date(), value: 12, type: .carbohydrates, stride: 20, appendingLabel: "%"),
            LineChartData(date: Date().dateByAddingDays(1), value: 52, type: .carbohydrates, stride: 20, appendingLabel: "%"),
            LineChartData(date: Date().dateByAddingDays(2), value: 70, type: .carbohydrates, stride: 20, appendingLabel: "%"),
            LineChartData(date: Date().dateByAddingDays(3), value: 30, type: .carbohydrates, stride: 20, appendingLabel: "%"),
            LineChartData(date: Date().dateByAddingDays(4), value: 42, type: .carbohydrates, stride: 20, appendingLabel: "%"),
            LineChartData(date: Date().dateByAddingDays(5), value: 62, type: .carbohydrates, stride: 20, appendingLabel: "%")
        ]
    }
    
    private func configureStatisticMeasurement() -> [LineChartData] {
        [
            LineChartData(date: Date(), value: 25, type: .neck, stride: 30, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(1), value: 54, type: .neck, stride: 30, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(2), value: 87, type: .neck, stride: 30, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(3), value: 41, type: .neck, stride: 30, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(4), value: 33, type: .neck, stride: 30, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(5), value: 22, type: .neck, stride: 30, appendingLabel: ""),
            LineChartData(date: Date(), value: 88, type: .waist, stride: 30, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(1), value: 10, type: .waist, stride: 30, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(2), value: 42, type: .waist, stride: 30, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(3), value: 72, type: .waist, stride: 30, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(4), value: 52, type: .waist, stride: 30, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(5), value: 34, type: .waist, stride: 30, appendingLabel: "")
        ]
    }
    
    private func configureStatisticActivity() -> [BarChartData] {
        [
            BarChartData(
                date: Date(),
                value: [
                    BarChartData.ValueData(type: .light, value: 52),
                    BarChartData.ValueData(type: .medium, value: 40),
                    BarChartData.ValueData(type: .hard, value: 20),
                    BarChartData.ValueData(type: .cardio, value: 10)
                ],
                stride: 40
            ),
            BarChartData(
                date: Date().dateByAddingDays(1),
                value: [
                    BarChartData.ValueData(type: .light, value: 80),
                    BarChartData.ValueData(type: .medium, value: 20),
                    BarChartData.ValueData(type: .hard, value: 32),
                    BarChartData.ValueData(type: .cardio, value: 70)
                ],
                stride: 40
            ),
            BarChartData(
                date: Date().dateByAddingDays(2),
                value: [
                    BarChartData.ValueData(type: .light, value: 10),
                    BarChartData.ValueData(type: .medium, value: 20),
                    BarChartData.ValueData(type: .hard, value: 55),
                    BarChartData.ValueData(type: .cardio, value: 15)
                ],
                stride: 40
            ),
            BarChartData(
                date: Date().dateByAddingDays(3),
                value: [
                    BarChartData.ValueData(type: .light, value: 45),
                    BarChartData.ValueData(type: .medium, value: 71),
                    BarChartData.ValueData(type: .hard, value: 63),
                    BarChartData.ValueData(type: .cardio, value: 88)
                ],
                stride: 40
            ),
            BarChartData(
                date: Date().dateByAddingDays(4),
                value: [
                    BarChartData.ValueData(type: .light, value: 45),
                    BarChartData.ValueData(type: .medium, value: 71),
                    BarChartData.ValueData(type: .hard, value: 63),
                    BarChartData.ValueData(type: .cardio, value: 88)
                ],
                stride: 40
            ),
            BarChartData(
                date: Date().dateByAddingDays(5),
                value: [
                    BarChartData.ValueData(type: .light, value: 45),
                    BarChartData.ValueData(type: .medium, value: 71),
                    BarChartData.ValueData(type: .hard, value: 63),
                    BarChartData.ValueData(type: .cardio, value: 88)
                ],
                stride: 40
            ),
            BarChartData(
                date: Date().dateByAddingDays(6),
                value: [
                    BarChartData.ValueData(type: .light, value: 45),
                    BarChartData.ValueData(type: .medium, value: 71),
                    BarChartData.ValueData(type: .hard, value: 63),
                    BarChartData.ValueData(type: .cardio, value: 88)
                ],
                stride: 40
            ),
            BarChartData(
                date: Date().dateByAddingDays(7),
                value: [
                    BarChartData.ValueData(type: .light, value: 45),
                    BarChartData.ValueData(type: .medium, value: 71),
                    BarChartData.ValueData(type: .hard, value: 63),
                    BarChartData.ValueData(type: .cardio, value: 88)
                ],
                stride: 40
            ),
            BarChartData(
                date: Date().dateByAddingDays(8),
                value: [
                    BarChartData.ValueData(type: .light, value: 45),
                    BarChartData.ValueData(type: .medium, value: 71),
                    BarChartData.ValueData(type: .hard, value: 63),
                    BarChartData.ValueData(type: .cardio, value: 88)
                ],
                stride: 40
            ),
            BarChartData(
                date: Date().dateByAddingDays(9),
                value: [
                    BarChartData.ValueData(type: .light, value: 45),
                    BarChartData.ValueData(type: .medium, value: 71),
                    BarChartData.ValueData(type: .hard, value: 63),
                    BarChartData.ValueData(type: .cardio, value: 88)
                ],
                stride: 40
            ),
            BarChartData(
                date: Date().dateByAddingDays(10),
                value: [
                    BarChartData.ValueData(type: .light, value: 45),
                    BarChartData.ValueData(type: .medium, value: 71),
                    BarChartData.ValueData(type: .hard, value: 63),
                    BarChartData.ValueData(type: .cardio, value: 88)
                ],
                stride: 40
            )
        ]
    }
    
    private func configureStatisticExecitionChart() -> [LineChartData]{
        [
            LineChartData(date: Date(), value: 25, type: .stepsMix, stride: 20, appendingLabel: "%"),
            LineChartData(date: Date().dateByAddingDays(1), value: 54, type: .stepsMix, stride: 20, appendingLabel: "%"),
            LineChartData(date: Date().dateByAddingDays(2), value: 87, type: .stepsMix, stride: 20, appendingLabel: "%"),
            LineChartData(date: Date().dateByAddingDays(3), value: 41, type: .stepsMix, stride: 20, appendingLabel: "%"),
            LineChartData(date: Date().dateByAddingDays(4), value: 33, type: .stepsMix, stride: 20, appendingLabel: "%"),
            LineChartData(date: Date().dateByAddingDays(5), value: 22, type: .stepsMix, stride: 20, appendingLabel: "%"),
            LineChartData(date: Date(), value: 88, type: .caloriesMix, stride: 20, appendingLabel: "%"),
            LineChartData(date: Date().dateByAddingDays(1), value: 10, type: .caloriesMix, stride: 20, appendingLabel: "%"),
            LineChartData(date: Date().dateByAddingDays(2), value: 42, type: .caloriesMix, stride: 20, appendingLabel: "%"),
            LineChartData(date: Date().dateByAddingDays(3), value: 72, type: .caloriesMix, stride: 20, appendingLabel: "%"),
            LineChartData(date: Date().dateByAddingDays(4), value: 52, type: .caloriesMix, stride: 20, appendingLabel: "%"),
            LineChartData(date: Date().dateByAddingDays(5), value: 34, type: .caloriesMix, stride: 20, appendingLabel: "%")
        ]
    }
    
    private func configureStatisticCaloriesChart() -> [LineChartData]{
        [
            LineChartData(date: Date(), value: 4000, type: .caloriesMix, stride: 1500, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(1), value: 5200, type: .caloriesMix, stride: 1500, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(2), value: 7400, type: .caloriesMix, stride: 1500, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(3), value: 2000, type: .caloriesMix, stride: 1500, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(4), value: 1000, type: .caloriesMix, stride: 1500, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(5), value: 4200, type: .caloriesMix, stride: 1500, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(6), value: 4200, type: .caloriesMix, stride: 1500, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(7), value: 4200, type: .caloriesMix, stride: 1500, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(8), value: 4200, type: .caloriesMix, stride: 1500, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(9), value: 4200, type: .caloriesMix, stride: 1500, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(10), value: 4200, type: .caloriesMix, stride: 1500, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(11), value: 4200, type: .caloriesMix, stride: 1500, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(12), value: 4200, type: .caloriesMix, stride: 1500, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(13), value: 4200, type: .caloriesMix, stride: 1500, appendingLabel: ""),

        ]
    }
    
    private func configureStatisticStepstChart() -> [LineChartData]{
        [
            LineChartData(date: Date(), value: 4000, type: .steps, stride: 5000, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(1), value: 5200, type: .steps, stride: 5000, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(2), value: 7400, type: .steps, stride: 5000, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(3), value: 2000, type: .steps, stride: 5000, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(4), value: 1000, type: .steps, stride: 5000, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(5), value: 4200, type: .steps, stride: 5000, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(6), value: 4200, type: .steps, stride: 5000, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(7), value: 4200, type: .steps, stride: 5000, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(8), value: 4200, type: .steps, stride: 5000, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(9), value: 4200, type: .steps, stride: 5000, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(10), value: 4200, type: .steps, stride: 5000, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(11), value: 4200, type: .steps, stride: 5000, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(12), value: 4200, type: .steps, stride: 5000, appendingLabel: ""),
            LineChartData(date: Date().dateByAddingDays(13), value: 4200, type: .steps, stride: 5000, appendingLabel: ""),

        ]
    }
    
    private func configureStatisticWeightChart() -> [LineChartData]{
        [
            LineChartData(date: Date(), value: 101, type: .weight, stride: 25, appendingLabel: "кг"),
            LineChartData(date: Date().dateByAddingDays(1), value: 95, type: .weight, stride: 25, appendingLabel: "кг"),
            LineChartData(date: Date().dateByAddingDays(2), value: 97, type: .weight, stride: 25, appendingLabel: "кг"),
            LineChartData(date: Date().dateByAddingDays(3), value: 94, type: .weight, stride: 25, appendingLabel: "кг"),
            LineChartData(date: Date().dateByAddingDays(4), value: 92, type: .weight, stride: 25, appendingLabel: "кг"),
            LineChartData(date: Date().dateByAddingDays(5), value: 93, type: .weight, stride: 25, appendingLabel: "кг")
        ]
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
        contentView.setContentOffset(
            page: id, 
            sectionViewModel: getSections()
        )
        obtainData()
    }
}

// MARK: - StatisticNutritionDateViewEventsRespondable

extension StatisticViewController: StatisticNutritionDateViewEventsRespondable {
    func tapContentView(id: Int) {
        guard var event = foodEvent?[safe: id] else { return }
        event.isOpen?.toggle()
        obtainData()
    }
}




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
    
    override func loadView() {
        super.loadView()
        view = contentView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .minGray
        contentView.backgroundColor = .minGray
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
        configureStatistic()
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
    
    private func configureStatistic() {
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
              
        let weightResultValue: String = "37%"
        
        contentView.configure(with: StatisticView.ViewModel(
            sectionViewModel: StatisticSectionView.ViewModel(
                sections: [CollectionSection(rows: rows)],
                selectType: section
            ), 
            generalViewModel: StatisticGeneralView.ViewModel(
                statisticGeneralResultViewModel: StatisticGeneralResultView.ViewModel(
                    percent: 14
                ),
                weightViewModel: StatisticGeneralNutritionalView.ViewModel(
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
                activityViewModel: StatisticGeneralNutritionalView.ViewModel(
                    imageIndicatorView: UIImage(named: "activityStatistic") ?? UIImage(),
                    titleIndicator: "Активность",
                    value: "180 мин",
                    result: NSAttributedString(string: "\(weightResultValue) цель выполнена")
                        .addDifferentColor(
                            stringToColor: weightResultValue,
                            color: .red,
                            font: UIFont(font: FontFamily.Geologica.regular, size: 12)
                        )                ),
                stepViewModel: StatisticGeneralNutritionalView.ViewModel(
                    imageIndicatorView: UIImage(named: "stepStatistic") ?? UIImage(),
                    titleIndicator: "Шаги",
                    value: "10000 шагов",
                    result: NSAttributedString(string: "\(weightResultValue) цель выполнена")
                        .addDifferentColor(
                            stringToColor: weightResultValue,
                            color: .red,
                            font: UIFont(font: FontFamily.Geologica.regular, size: 12)
                        )                ),
                caloriesViewModel: StatisticGeneralNutritionalView.ViewModel(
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
                execitionChart: StatisticGeneralChartsView.ViewModel(
                    title: "Статистика выполнения",
                    firstLegendColor: UIColor("3A5AFE"),
                    firstLegendText: "Калории",
                    secondLegendColor: UIColor("7FE47E"),
                    secondLegendText: "Шаги",
                    chart: LineChartView(data: configureStatisticExecitionChart())
                ),
                stepsChart: StatisticGeneralChartsView.ViewModel(
                    title: "Количество шагов",
                    firstLegendColor: .violet,
                    firstLegendText: "Шаги",
                    secondLegendColor: nil,
                    secondLegendText: nil,
                    chart: LineChartView(data: configureStatisticStepstChart())
                ),
                weightChart: StatisticGeneralChartsView.ViewModel(
                    title: "Статистика веса",
                    firstLegendColor: UIColor("3A5AFE"),
                    firstLegendText: "Вес",
                    secondLegendColor: nil,
                    secondLegendText: nil,
                    chart: LineChartView(data: configureStatisticWeightChart())
                )
            )
        ))
    }
    
    private func configureStatisticExecitionChart() -> [LineChartData]{
        [
            LineChartData(date: Date(), value: 25, type: .stepsMix, stride: 20, isPercent: true),
            LineChartData(date: Date().dateByAddingDays(1), value: 54, type: .stepsMix, stride: 20, isPercent: true),
            LineChartData(date: Date().dateByAddingDays(2), value: 87, type: .stepsMix, stride: 20, isPercent: true),
            LineChartData(date: Date().dateByAddingDays(3), value: 41, type: .stepsMix, stride: 20, isPercent: true),
            LineChartData(date: Date().dateByAddingDays(4), value: 33, type: .stepsMix, stride: 20, isPercent: true),
            LineChartData(date: Date().dateByAddingDays(5), value: 22, type: .stepsMix, stride: 20, isPercent: true),
            LineChartData(date: Date(), value: 88, type: .caloriesMix, stride: 20, isPercent: true),
            LineChartData(date: Date().dateByAddingDays(1), value: 10, type: .caloriesMix, stride: 20, isPercent: true),
            LineChartData(date: Date().dateByAddingDays(2), value: 42, type: .caloriesMix, stride: 20, isPercent: true),
            LineChartData(date: Date().dateByAddingDays(3), value: 72, type: .caloriesMix, stride: 20, isPercent: true),
            LineChartData(date: Date().dateByAddingDays(4), value: 52, type: .caloriesMix, stride: 20, isPercent: true),
            LineChartData(date: Date().dateByAddingDays(5), value: 34, type: .caloriesMix, stride: 20, isPercent: true)
        ]
    }
    
    private func configureStatisticStepstChart() -> [LineChartData]{
        [
            LineChartData(date: Date(), value: 4000, type: .steps, stride: 5000, isPercent: false),
            LineChartData(date: Date().dateByAddingDays(1), value: 5200, type: .steps, stride: 5000, isPercent: false),
            LineChartData(date: Date().dateByAddingDays(2), value: 7400, type: .steps, stride: 5000, isPercent: false),
            LineChartData(date: Date().dateByAddingDays(3), value: 2000, type: .steps, stride: 5000, isPercent: false),
            LineChartData(date: Date().dateByAddingDays(4), value: 1000, type: .steps, stride: 5000, isPercent: false),
            LineChartData(date: Date().dateByAddingDays(5), value: 4200, type: .steps, stride: 5000, isPercent: false)
        ]
    }
    
    private func configureStatisticWeightChart() -> [LineChartData]{
        [
            LineChartData(date: Date(), value: 100, type: .steps, stride: 25, isPercent: false),
            LineChartData(date: Date().dateByAddingDays(1), value: 95, type: .steps, stride: 25, isPercent: false),
            LineChartData(date: Date().dateByAddingDays(2), value: 97, type: .steps, stride: 25, isPercent: false),
            LineChartData(date: Date().dateByAddingDays(3), value: 94, type: .steps, stride: 25, isPercent: false),
            LineChartData(date: Date().dateByAddingDays(4), value: 92, type: .steps, stride: 25, isPercent: false),
            LineChartData(date: Date().dateByAddingDays(5), value: 93, type: .steps, stride: 25, isPercent: false)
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
        configureStatistic()
        contentView.setContentOffset(page: id)
    }
}



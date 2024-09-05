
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

final class MeasureViewController: UIViewController {
    // MARK: - Types
    
    // MARK: - Subview Properties
    
    private let contentView = MeasureView()
    
    // MARK: - Init
    
    init() {
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
    
    // MARK: - Private Properties
    
    private let dispatchGroup = DispatchGroup()
    private lazy var imagePickerController = UIImagePickerController().then {
        $0.delegate = self
        $0.sourceType = .photoLibrary
        $0.allowsEditing = true
    }
    private var selectedMeasurePhoto: MeasurePhotoType?
    private let measurmentsNetwork = MeasurmentsNetwork()
    private var keyboardFloating: KeyboardFloatingPanelController?
    private var measure: FullMeasurmentDTO?
    private var createMeasure = CreateMeasurmentEventDTO()
    private var additionalTask = MeasurmentAdditionalTaskDTO()
    
    private var selectedTrainingId: Int?
    
    private var isTrainingButtonEnabled: Bool {
        createMeasure.trainingSession[safe: selectedTrainingId ?? .zero]?.type == "cardio"
        ? createMeasure.trainingSession.last?.type != "" &&
        createMeasure.trainingSession.last?.duration != .zero
        : createMeasure.trainingSession.last?.type != "" &&
        createMeasure.trainingSession.last?.duration != .zero &&
        createMeasure.trainingSession.last?.intensity != nil
    }
    
    private var isSavedData: Bool = false
    private var selectedIndexTabBar: Int?
    
    override func loadView() {
        super.loadView()
        view = contentView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .minGray
        contentView.backgroundColor = .minGray
        if !ScreenInfoStorage.isInfoMeasureWatched && !UserStorage.isPremiumVersion {
            showMeasureInfo()
            ScreenInfoStorage.isInfoMeasureWatched = true
        } else if !ScreenInfoStorage.isInfoPremiumMeasureWatched && UserStorage.isPremiumVersion {
            showPremiumMeasureInfo()
            ScreenInfoStorage.isInfoPremiumMeasureWatched = true
        } else if !additionalTask.isFull() && UserStorage.isPremiumVersion {
            showAdditionalTaskInfo()
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        configureNavigation()
        tabBarController?.delegate = self
        isSavedData = false
        obtainData()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
    }
    
    // MARK: - Private func
    
    private func obtainData() {
        obtainMeasurments()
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
        
        navigationController?.topViewController?.navigationItem.rightBarButtonItems = [
            UIBarButtonItem(
                image: UIImage(named: "chat"),
                style: .plain,
                target: self,
                action: #selector(tapChatButton)
            ),
            UIBarButtonItem(
                image: UIImage(named: "calendar"),
                style: .plain,
                target: self,
                action: #selector(tapCalendarButton)
            )
        ]
        setNavigationBarTint(with: appearance.navigationBarConfiguration, coordinatedTransition: false)
    }
    
    private func configureProgress() {
        let model = measure?.measurments.enumerated().map { (index, model) in
            var date = MainDateFormatter.date(from: model.date, with: .formatyyyyMMddTHHmmssSSSZ)
            var progressColor = UIColor()
            var dayColor = UIColor()
            
            let isSelectedDate = MainDateFormatter.string(from: date ?? Date(), with: .formatE) == MainDateFormatter.string(
                from: ScreenInfoStorage.currentDate ?? Date(),
                with: .formatE
            )
            
            let isToday = MainDateFormatter.string(from: Date(), with: .formatE) == MainDateFormatter.string(
                from: date ?? Date(),
                with: .formatE
            )
            
            progressColor = isToday ? .violet : .customGreen
            dayColor = isSelectedDate ? .black : .lightGray
            
            return MeasureProgressView.ViewModel(
                id: index,
                measureProgress: MeasureProgress(
                day: MainDateFormatter.string(from: date ?? Date(), with: .formatE),
                dayColor: dayColor,
                progress: model.percentage,
                progressColor: progressColor,
                trackColor: .bgGray
            ))
        }
        
        guard let model = model else { return }
        contentView.configureProgress(
            measureProgress: model
        )
    }
    
    private func configureMeasure() {
        var rows = [TableRowRepresentable]()
        
        let currentDateString = MainDateFormatter.string(from: ScreenInfoStorage.currentDate ?? Date(), with: .formatyyyyMMdd)
        let todayDateString = MainDateFormatter.string(from: Date(), with: .formatyyyyMMdd)
        
        let containsWeight = UserStorage.sentWeight[TokenKeychainStorage.userID ?? ""] as? [String] ?? [String]()
        
        let isWeightEditingEnabled = currentDateString == todayDateString &&
        UserStorage.isPremiumVersion &&
        !containsWeight.contains(MainDateFormatter.string(from: ScreenInfoStorage.currentDate ?? Date(), with: .formatyyyyMMdd))
        let isStepEditingEnabled = ((measure?.measurments.map {
            let date = MainDateFormatter.date(from: $0.date, with: .formatyyyyMMddTHHmmssSSSZ)
            return MainDateFormatter.string(from: date ?? Date(), with: .formatyyyyMMdd)
        })?.contains(currentDateString) ?? false) && UserStorage.isPremiumVersion
        
        let weightText = createMeasure.weight == nil ? nil : "\(createMeasure.weight ?? .zero)"
        let stepsText = createMeasure.steps == nil ? nil : "\(createMeasure.steps ?? .zero)"
        
        let currentMeasure = measure?.measurments.first {
            let date = MainDateFormatter.date(from: $0.date, with: .formatyyyyMMddTHHmmssSSSZ)
            return MainDateFormatter.string(from: date ?? Date(), with: .formatyyyyMMdd) == MainDateFormatter.string(
                from: ScreenInfoStorage.currentDate ?? Date(),
                with: .formatyyyyMMdd
            )
        }
        
        rows.append(TableRow<MeasureCell>(viewModel: .init(
            isShowBanner: !UserStorage.isPremiumVersion,
            title: "Измерения",
            description: "Предоставьте свои текущие показатели для анализа. На основе этих данных ваш куратор разработает персонализированные рекомендации.",
            weight: InputView.ViewModel(
                id: MeasureField.weight.rawValue,
                keyboardType: .default,
                title: "Утренний вес, кг",
                text: isWeightEditingEnabled || !UserStorage.isPremiumVersion ? weightText : nil,
                placeholder: (isWeightEditingEnabled || !UserStorage.isPremiumVersion ? ". . ." : weightText) ?? "",
                isEditingEnabled: false
            ),
            step: InputView.ViewModel(
                id: MeasureField.step.rawValue,
                keyboardType: .default,
                title: "Сколько шагов прошли? (цель \(currentMeasure?.indicators.steps ?? .zero))",
                text: isStepEditingEnabled || !UserStorage.isPremiumVersion ? stepsText : nil,
                placeholder: (isStepEditingEnabled || !UserStorage.isPremiumVersion ? ". . ." : stepsText) ?? "",
                isEditingEnabled: false
            ),
            calories: InputView.ViewModel(
                id: MeasureField.step.rawValue,
                keyboardType: .default,
                title: "Сколько калорий съели? (цель \(currentMeasure?.indicators.calories ?? .zero))",
                placeholder: (currentMeasure?.calories == nil ? ". . ." : "\(currentMeasure?.calories ?? .zero)") ?? "",
                hintText: "Автоматический подсчет из пищевого дневника",
                isEditingEnabled: false
            ),
            training: InputView.ViewModel(
                id: MeasureField.step.rawValue,
                keyboardType: .default,
                title: "Была ли сегодня тренировка",
                text: !createMeasure.trainingSession.isEmpty ? "Да, сегодня была тренировка" : "Нет, сегодня я батонил(а)",
                placeholder: ". . .",
                rightViewType: .image(image: UIImage(named: "arrowRight")?.withTintColor(.lightGray)),
                isEditingEnabled: false
            )
        )))
        
        createMeasure.trainingSession.enumerated().forEach { (index, model) in
            
            let typeName = model.type == "cardio"
            ? "Кардио"
            : "Гипертрофированная"
            
            var intensityName = String()
            switch model.intensity {
            case 0:
                intensityName = "Осталась сухой"
            case 1:
                intensityName = "Еле намокла"
            case 2:
                intensityName = "Промокла от пота"
            default:
                break
            }
            
            rows.append(TableRow<TrainingCell>(viewModel: TrainingCell.ViewModel(
                id: index,
                isButtonHidden: createMeasure.trainingSession.count - 1 != index,
                isButtonEnabled: isTrainingButtonEnabled,
                title: "Тренировка \(index + 1)",
                type: InputView.ViewModel(
                    id: MeasureField.typeTraining.rawValue,
                    keyboardType: .default,
                    title: "Какой тип тренировки был?",
                    text: model.type == "" ? nil : typeName,
                    placeholder: ". . .",
                    rightViewType: .image(image: UIImage(named: "arrowRight")?.withTintColor(.lightGray)),
                    isEditingEnabled: false
                ),
                time: InputView.ViewModel(
                    id: MeasureField.timeTraining.rawValue,
                    keyboardType: .default,
                    title: "Продолжительность, мин",
                    text: model.duration == .zero ? nil : "\(model.duration)",
                    placeholder: ". . .",
                    isEditingEnabled: false
                ),
                uniform: model.type == "cardio" || model.type == ""
                ? nil
                : InputView.ViewModel(
                    id: MeasureField.step.rawValue,
                    keyboardType: .default,
                    title: "Спортивная форма",
                    text: model.intensity == nil ? nil : intensityName,
                    placeholder: ". . .",
                    rightViewType: .image(image: UIImage(named: "arrowRight")?.withTintColor(.lightGray)),
                    isEditingEnabled: false
                )
            )))
        }
        
        if UserStorage.isPremiumVersion && 
            !additionalTask.isFull()
        {
            rows.append(TableRow<MeasureAdditionalTaskCell>(viewModel: MeasureAdditionalTaskCell.ViewModel(
                infoColor: .customGreen.withAlphaComponent(0.2),
                title: "Дополнительное задание",
                neck: measure?.additionalTask?.neck == nil
                ? InputView.ViewModel(
                    id: MeasureField.neck.rawValue,
                    keyboardType: .default,
                    title: "Объем шеи, см",
                    text: additionalTask.neck == nil ? nil : "\(additionalTask.neck ?? .zero)",
                    placeholder: ". . .",
                    hintText: "Измеряется самое узкое место ближе к челюсти",
                    isEditingEnabled: false
                )
                : nil,
                waist: measure?.additionalTask?.waist == nil
                ? InputView.ViewModel(
                    id: MeasureField.waist.rawValue,
                    keyboardType: .default,
                    title: "Объем талии, см",
                    text: additionalTask.waist == nil ? nil : "\(additionalTask.waist ?? .zero)",
                    placeholder: ". . .",
                    hintText: "Измеряется вокруг талии в точке с наименьшим объемом",
                    isEditingEnabled: false
                )
                : nil,
                hips: !UserStorage.isMale && measure?.additionalTask?.hips == nil
                ? InputView.ViewModel(
                    id: MeasureField.hips.rawValue,
                    keyboardType: .default,
                    title: "Объем бедер, см",
                    text: additionalTask.hips == nil ? nil : "\(additionalTask.hips ?? .zero)",
                    placeholder: ". . .",
                    isEditingEnabled: false
                )
                : nil,
                frontPhoto: measure?.additionalTask?.neckMedia == nil
                ? InputView.ViewModel(
                    id: MeasureField.frontPhoto.rawValue,
                    keyboardType: .default,
                    title: "Фотография спереди",
                    text: additionalTask.neckMedia == nil ? nil : URL(string: additionalTask.neckMedia?.url ?? "")?
                        .lastPathComponent,
                    placeholder: "",
                    rightViewType: .image(image: UIImage(named: additionalTask.neckMedia == nil ? "plusBlack" : "close")?.withTintColor(.black)),
                    onSelect: {
                        self.tapFrontPhoto()
                    },
                    onSelectRightView: {
                        guard self.additionalTask.neckMedia != nil else {
                            self.tapFrontPhoto()
                            return
                        }
                        self.additionalTask.neckMedia = nil
                        self.additionalTask.neckData = nil
                        self.configureMeasure()
                    },
                    isEditingEnabled: true
                )
                : nil,
                sidePhoto: measure?.additionalTask?.waistMedia == nil
                ? InputView.ViewModel(
                    id: MeasureField.sidePhoto.rawValue,
                    keyboardType: .default,
                    title: "Фотография cбоку",
                    text: additionalTask.waistMedia == nil ? nil : URL(string: additionalTask.waistMedia?.url ?? "")?
                        .lastPathComponent,
                    placeholder: "",
                    rightViewType: .image(image: UIImage(named: additionalTask.waistMedia == nil ? "plusBlack" : "close")?.withTintColor(.black)),
                    onSelect: {
                        self.tapSidePhoto()
                    },
                    onSelectRightView: {
                        guard self.additionalTask.waistMedia != nil else {
                            self.tapSidePhoto()
                            return
                        }
                        self.additionalTask.waistMedia = nil
                        self.additionalTask.waistData = nil
                        self.configureMeasure()
                    },
                    isEditingEnabled: true
                )
                : nil,
                backPhoto: measure?.additionalTask?.hipsMedia == nil
                ? InputView.ViewModel(
                    id: MeasureField.backPhoto.rawValue,
                    keyboardType: .default,
                    title: "Фотография сзади",
                    text: additionalTask.hipsMedia == nil ? nil : URL(string: additionalTask.hipsMedia?.url ?? "")?
                        .lastPathComponent,
                    placeholder: "",
                    rightViewType: .image(image: UIImage(named: additionalTask.hipsMedia == nil ? "plusBlack" : "close")?.withTintColor(.black)),
                    onSelect: {
                        self.tapBackPhoto()
                    },
                    onSelectRightView: {
                        guard self.additionalTask.hipsMedia != nil else {
                            self.tapBackPhoto()
                            return
                        }
                        self.additionalTask.hipsMedia = nil
                        self.additionalTask.hipsData = nil
                        self.configureMeasure()
                    },
                    isEditingEnabled: true
                )
                : nil
            )))
        }
        
        rows.append(TableRow<MeasureSaveCell>(viewModel: .init(isButtonEnabled: true)))
        
        contentView.configure(with: MeasureView.ViewModel(tableSections: [TableSection(rows: rows)]))
    }
    
    private func showMeasureInfo() {
        let viewController = FoodDiaryInfoViewController(
            model: FoodDiaryInfoView.ViewModel(
                title: "Измерения",
                description: "В этом разделе вам необходимо ежедневно вносить информацию своих показателей. Ваш прогресс вы можете отследить в разделе «‎Статистика».",
                image: UIImage(named: "measureInfo") ?? UIImage()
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
    
    private func showPremiumMeasureInfo() {
        let viewController = FoodDiaryInfoViewController(
            model: FoodDiaryInfoView.ViewModel(
                title: "Измерения",
                description: "В этом разделе вам необходимо ежедневно вносить информацию своих показателей. На основе ваших данных куратор составляет персональные рекомендации на неделю.",
                image: UIImage(named: "measureInfo") ?? UIImage()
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
    
    private func showAdditionalTaskInfo() {
        let viewController = FoodDiaryInfoViewController(
            model: FoodDiaryInfoView.ViewModel(
                title: "Измерения",
                description: "Вам необходимо предоставить свои дополнительные данные. На основании фотографий и сведений куратор сможет более достоверно составить личные рекомендации.",
                image: UIImage(named: "measurePremium") ?? UIImage()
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
    
    private func showKeyboardInputView(id: Int, inputViewModel: InputView.ViewModel) {
        let floatingController = KeyboardFloatingPanelController()
        keyboardFloating = floatingController
        let viewController = InputModalViewController(
            id: id,
            title: "",
            inputViewModel: inputViewModel,
            buttonTitle: "Готово"
        )
        
        viewController.delegate = self
        
        floatingController.set(contentViewController: viewController)
        present(floatingController, animated: true, completion: nil)
    }
    
    private func convertSaveModel() {
        let currentMeasure = measure?.measurments.first {
            let date = MainDateFormatter.date(from: $0.date, with: .formatyyyyMMddTHHmmssSSSZ)
            return MainDateFormatter.string(
                from: date ?? Date(), with: .formatyyyyMMdd
            ) == MainDateFormatter.string(from: ScreenInfoStorage.currentDate ?? Date(), with: .formatyyyyMMdd)
        }
        createMeasure.date = currentMeasure?.date ?? ""
        createMeasure.weight = currentMeasure?.weight
        createMeasure.steps = currentMeasure?.steps
        createMeasure.trainingSession = currentMeasure?.trainingSessions ?? []
        additionalTask.id = measure?.additionalTask?.id ?? .zero
        additionalTask.date = measure?.additionalTask?.date ?? ""
        additionalTask.neck = measure?.additionalTask?.neck
        additionalTask.waist = measure?.additionalTask?.waist
        additionalTask.hips = measure?.additionalTask?.hips
        additionalTask.neckMedia = measure?.additionalTask?.neckMedia
        additionalTask.waistMedia = measure?.additionalTask?.waistMedia
        additionalTask.hipsMedia = measure?.additionalTask?.hipsMedia
    }
    
    private func showNotSendData() {
        guard !isSavedData else { return }
        let viewController = MainAlertViewController().then {
            $0.delegate = self
            $0.type = .notSaveMeasure
            $0.configure(with: .init(
                image: nil,
                title: "Покинуть страницу?",
                description: "У вас есть несохраненные данные. Вы действительно хотите покинуть страницу?",
                buttonsTitle: ["Отменить", "Покинуть"]
            ))
        }
        
        viewController.modalPresentationStyle = .overFullScreen
        present(viewController, animated: false, completion: nil)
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
    
    @objc private func tapChatButton() {
        let viewController = AllChatsViewController()
        navigationController?.pushViewController(viewController, animated: true)
    }
    
    @objc private func tapBackButton() {
        ScreenInfoStorage.currentDate = ScreenInfoStorage.currentDate?.dateByAddingDays(-1)
        obtainData()
        navigationController?.topViewController?.navigationItem.title =
        MainDateFormatter.userFriendlyString(from: ScreenInfoStorage.currentDate ?? Date(), includeTime: false)
    }
}

// MARK: - Network

private extension MeasureViewController {
    private func obtainMeasurments() {
        showSpinner()
        measurmentsNetwork.getMeasurments(
            date: MainDateFormatter.string(from: ScreenInfoStorage.currentDate ?? Date(), with: .formatyyyyMMdd)
        ) { [weak self] result in
            self?.hideSpinner()
            switch result {
            case let .success(measurments):
                self?.measure = measurments
                self?.convertSaveModel()
                self?.configureProgress()
                self?.configureMeasure()
            case .failure(let error):
                self?.alert(error: error)
            }
        }
    }
    
    private func measurmentEvent() {
        dispatchGroup.enter()
        showSpinner()
        measurmentsNetwork.measurmentEvents(
            model: createMeasure
        ) { [weak self] result in
            self?.dispatchGroup.leave()
            self?.hideSpinner()
            switch result {
            case let .success(_):
                if self?.createMeasure.weight != nil {
                    UserStorage.sentWeight[TokenKeychainStorage.userID ?? ""] = [String]()
                    UserStorage.sentWeight[TokenKeychainStorage.userID ?? ""]?
                        .append(MainDateFormatter.string(from: ScreenInfoStorage.currentDate ?? Date(), with: .formatyyyyMMdd))
                }
                self?.isSavedData = true
            case .failure(let error):
                self?.alert(error: error)
            }
        }
    }
    
    private func updateMeasurmentEvent(id: String) {
        dispatchGroup.enter()
        showSpinner()
        measurmentsNetwork.updateMeasurmentEvents(
            id: id,
            model: createMeasure
        ) { [weak self] result in
            self?.dispatchGroup.leave()
            self?.hideSpinner()
            switch result {
            case let .success(_):
                if self?.createMeasure.weight != nil {
                    UserStorage.sentWeight[TokenKeychainStorage.userID ?? ""] = [String]()
                    UserStorage.sentWeight[TokenKeychainStorage.userID ?? ""]?
                        .append(MainDateFormatter.string(from: ScreenInfoStorage.currentDate ?? Date(), with: .formatyyyyMMdd))
                }
                self?.isSavedData = true
            case .failure(let error):
                self?.alert(error: error)
            }
        }
    }
    
    private func measurmentAdditionalTasks() {
        dispatchGroup.enter()
        showSpinner()
        measurmentsNetwork.measurmentAdditionalTasks(
            date: MainDateFormatter.string(from: ScreenInfoStorage.currentDate?.dateByAddingDays(1).lastWeekSunday() ?? Date(), with: .formatyyyyMMdd),
            model: additionalTask
        ) { [weak self] result in
            self?.dispatchGroup.leave()
            self?.hideSpinner()
            switch result {
            case let .success(_):
                break
            case .failure(let error):
                self?.alert(error: error)
            }
        }
    }
}

// MARK: - CalendarAlertViewControllerDelegate

extension MeasureViewController: CalendarAlertViewControllerDelegate {
    func onButtonTapped(selectedDate: Date, id: Int) {
        ScreenInfoStorage.currentDate = selectedDate
        obtainData()
        navigationController?.topViewController?.navigationItem.title =
        MainDateFormatter.userFriendlyString(from: ScreenInfoStorage.currentDate ?? Date(), includeTime: false)
        dismiss(animated: true)
    }
    
    func rangeSelected(firstDate: Date, lastDate: Date, id: Int) {}
}

// MARK: - InputModalViewDelegate

extension MeasureViewController: InputModalViewDelegate {
    func doneButtonTapped(to value: Int?, id: Int) {
        switch MeasureField(rawValue: id) {
        case .weight:
            createMeasure.weight = value
        case .step:
            createMeasure.steps = value
        case .timeTraining:
            createMeasure.trainingSession[selectedTrainingId ?? .zero].duration = value ?? .zero
        case .neck:
            additionalTask.neck = value
        case .waist:
            additionalTask.waist = value
        case .hips:
            additionalTask.hips = value
        default:
            break
        }
        configureMeasure()
    }
    
    func heightUpdate(to value: CGFloat) {
        keyboardFloating?.updateHeight(height: value)
    }
}

// MARK: - MeasureCellEventsRespondable

extension MeasureViewController: MeasureCellEventsRespondable {
    func tapBanner() {
        // TODO
    }
    
    func tapWeight() {
        let containsWeight = UserStorage.sentWeight[TokenKeychainStorage.userID ?? ""] as? [String] ?? [String]()
        
        guard
            !containsWeight.contains(MainDateFormatter.string(from: ScreenInfoStorage.currentDate ?? Date(), with: .formatyyyyMMdd)) ||
            !UserStorage.isPremiumVersion
        else { return }
        let currentDateString = MainDateFormatter.string(from: ScreenInfoStorage.currentDate ?? Date(), with: .formatyyyyMMdd)
        let todayDateString = MainDateFormatter.string(from: Date(), with: .formatyyyyMMdd)
        
        let isWeightEditingEnabled = currentDateString == todayDateString && UserStorage.isPremiumVersion
        guard isWeightEditingEnabled || !UserStorage.isPremiumVersion else { return }
        showKeyboardInputView(
            id: MeasureField.weight.rawValue,
            inputViewModel: InputView.ViewModel(
                id: MeasureField.weight.rawValue,
                keyboardType: .numberPad,
                title: "Утренний вес, кг",
                text: createMeasure.weight == nil ? nil : "\(createMeasure.weight ?? .zero)",
                placeholder: ". . ."
            )
        )
    }
    
    func tapStep() {
        let currentDateString = MainDateFormatter.string(from: ScreenInfoStorage.currentDate ?? Date(), with: .formatyyyyMMdd)
        let todayDateString = MainDateFormatter.string(from: Date(), with: .formatyyyyMMdd)
        
        let currentMeasure = measure?.measurments.first {
            let date = MainDateFormatter.date(from: $0.date, with: .formatyyyyMMddTHHmmssSSSZ)
            return MainDateFormatter.string(from: date ?? Date(), with: .formatyyyyMMdd) == MainDateFormatter.string(
                from: ScreenInfoStorage.currentDate ?? Date(),
                with: .formatyyyyMMdd
            )
        }
        
        let isStepEditingEnabled = ((measure?.measurments.map {
            let date = MainDateFormatter.date(from: $0.date, with: .formatyyyyMMddTHHmmssSSSZ)
            return MainDateFormatter.string(from: date ?? Date(), with: .formatyyyyMMdd)
        })?.contains(currentDateString) ?? false) && UserStorage.isPremiumVersion
        guard isStepEditingEnabled || !UserStorage.isPremiumVersion else { return }
        showKeyboardInputView(
            id: MeasureField.step.rawValue,
            inputViewModel: InputView.ViewModel(
                id: MeasureField.step.rawValue,
                keyboardType: .numberPad,
                title: "Сколько шагов прошли? (цель \(currentMeasure?.indicators.steps ?? .zero))",
                text: createMeasure.steps == nil ? nil : "\(createMeasure.steps ?? .zero)",
                placeholder: ". . ."
            )
        )
    }
    
    func tapTraining() {
        let viewController = TrainingTypeModalViewController()
        viewController.delegate = self
        viewController.type = .isTrainingToday
        viewController.viewModel = TrainingTypeModalView.ViewModel(
            title: "Была ли сегодня тренировка?",
            selectableViewModel: [
                TrainingTypeModalView.SelectableType(
                    title: "Да, сегодня была тренировка",
                    image: UIImage(named: "strong") ?? UIImage()
                ),
                TrainingTypeModalView.SelectableType(
                    title: "Нет, сегодня я батонил(а)",
                    image: UIImage(named: "baton") ?? UIImage()
                )
            ]
        )
        let floatingPanel = MainFloatingPanel<IntrinsicStyle>(
            surfaceAppearance: SurfaceAppearance().then {
                $0.backgroundColor = .white
            }
        )
        floatingPanel.set(contentViewController: viewController)
        present(floatingPanel, animated: true, completion: nil)
    }
}

// MARK: - TrainingTypeModalViewDelegate

extension MeasureViewController: TrainingTypeModalViewDelegate {
    func didTapView(type: TrainingTypeModalViewController.SelectableModalType, id: Int) {
        switch type {
        case .isTrainingToday:
            selectedTrainingId = nil
            if id == .zero {
                createMeasure.trainingSession.append(TrainingSessionDTO())
            } else {
                createMeasure.trainingSession.removeAll()
            }
        case .trainigType:
            createMeasure.trainingSession[selectedTrainingId ?? .zero].type = id == .zero
            ? "cardio"
            : "hypertrophied"
        case .sportUniform:
            createMeasure.trainingSession[selectedTrainingId ?? .zero].intensity = id
        default:
            break
        }
        configureMeasure()
    }
}

// MARK: - MainAlertViewControllerDelegate

extension MeasureViewController: MainAlertViewControllerDelegate {
    func onButtonTapped(type: MainAlertViewController.AlertType, id: Int) {
        switch type {
        case .successSaveMeasure:
            self.dismiss(animated: false) {
                self.obtainMeasurments()
            }
        case .notSaveMeasure:
            switch id {
            case .zero:
                self.dismiss(animated: false)
            case 1:
                self.dismiss(animated: false) {
                    self.tabBarController?.delegate = nil
                    self.tabBarController?.selectedIndex = self.selectedIndexTabBar ?? .zero
                }
            default:
                break
            }
        default:
            break
        }
    }
}

// MARK: - MeasureProgressViewEventsRespondable

extension MeasureViewController: MeasureProgressViewEventsRespondable {
    func tapContentView(id: Int) {
        let dateString = measure?.measurments[safe: id]?.date ?? ""
        let date = MainDateFormatter.date(from: dateString, with: .formatyyyyMMddTHHmmssSSSZ) ?? Date()
        guard MainDateFormatter.string(from: date,with: .formatyyyyMMdd)
                <= MainDateFormatter.string(from: Date(), with: .formatyyyyMMdd)
        else { return }
        ScreenInfoStorage.currentDate = MainDateFormatter.date(from: dateString, with: .formatyyyyMMddTHHmmssSSSZ) ?? Date()
        navigationController?.topViewController?.navigationItem.title =
        MainDateFormatter.userFriendlyString(from: ScreenInfoStorage.currentDate ?? Date(), includeTime: false)
        obtainMeasurments()
    }
}

// MARK: - MeasureAdditionalTaskCellEventsRespondable

extension MeasureViewController: MeasureSaveCellEventsRespondable {
    func onSaveButtonTapped() {
        let currentMeasure = measure?.measurments.first {
            let date = MainDateFormatter.date(from: $0.date, with: .formatyyyyMMddTHHmmssSSSZ)
            return MainDateFormatter.string(from: date ?? Date(), with: .formatyyyyMMdd) == MainDateFormatter.string(
                from: ScreenInfoStorage.currentDate ?? Date(),
                with: .formatyyyyMMdd
            )
        }
        
        if let id = currentMeasure?.id {
            updateMeasurmentEvent(id: "\(id)")
        } else {
            measurmentEvent()
        }
        
        if !additionalTask.isFull() 
            && UserStorage.isPremiumVersion &&
            !additionalTask.isEmpty() {
            measurmentAdditionalTasks()
        }
        
        dispatchGroup.notify(queue: .main) {
            let viewController = MainAlertViewController().then {
                $0.delegate = self
            }
            viewController.type = .successSaveMeasure
            viewController.configure(with: .init(
                image: UIImage(named: "success"),
                title: "Данные сохранены",
                description: nil,
                buttonsTitle: ["Ок"]
            ))
            
            viewController.modalPresentationStyle = .overFullScreen
            self.present(viewController, animated: false)
        }
    }
    
    func onClearButtonTapped() {
        createMeasure.steps = nil
        createMeasure.trainingSession = []
        selectedTrainingId = nil
        configureMeasure()
    }
}

// MARK: - TrainingCellEventsRespondable

extension MeasureViewController: TrainingCellEventsRespondable {
    func tapType(id: Int) {
        selectedTrainingId = id
        let viewController = TrainingTypeModalViewController()
        viewController.delegate = self
        viewController.type = .trainigType
        viewController.viewModel = TrainingTypeModalView.ViewModel(
            title: "Тип тренировки",
            selectableViewModel: [
                TrainingTypeModalView.SelectableType(
                    title: "Кардио",
                    image: UIImage(named: "cardio") ?? UIImage()
                ),
                TrainingTypeModalView.SelectableType(
                    title: "Гипертрофированная",
                    image: UIImage(named: "hypertren") ?? UIImage()
                )
            ]
        )
        let floatingPanel = MainFloatingPanel<IntrinsicStyle>(
            surfaceAppearance: SurfaceAppearance().then {
                $0.backgroundColor = .white
            }
        )
        floatingPanel.set(contentViewController: viewController)
        present(floatingPanel, animated: true, completion: nil)
    }
    
    func tapTime(id: Int) {
        selectedTrainingId = id
        showKeyboardInputView(
            id: MeasureField.timeTraining.rawValue,
            inputViewModel: InputView.ViewModel(
                id: MeasureField.weight.rawValue,
                keyboardType: .numberPad,
                title: "Продолжительность, мин",
                text: createMeasure.trainingSession[safe: selectedTrainingId ?? .zero]?.duration == .zero
                ? nil
                : "\(createMeasure.trainingSession[safe: selectedTrainingId ?? .zero]?.duration)",
                placeholder: ". . ."
            )
        )
    }
    
    func tapUniform(id: Int) {
        selectedTrainingId = id
        let viewController = TrainingTypeModalViewController()
        viewController.delegate = self
        viewController.type = .sportUniform
        viewController.viewModel = TrainingTypeModalView.ViewModel(
            title: "Спортивная форма",
            selectableViewModel: [
                TrainingTypeModalView.SelectableType(
                    title: "Осталась сухой",
                    image: UIImage(named: "dry") ?? UIImage()
                ),
                TrainingTypeModalView.SelectableType(
                    title: "Еле намокла",
                    image: UIImage(named: "semiwet") ?? UIImage()
                ),
                TrainingTypeModalView.SelectableType(
                    title: "Промокла от пота",
                    image: UIImage(named: "wet") ?? UIImage()
                )
            ]
        )
        let floatingPanel = MainFloatingPanel<IntrinsicStyle>(
            surfaceAppearance: SurfaceAppearance().then {
                $0.backgroundColor = .white
            }
        )
        floatingPanel.set(contentViewController: viewController)
        present(floatingPanel, animated: true, completion: nil)
    }
    
    func tapAddTraining() {
        createMeasure.trainingSession.append(TrainingSessionDTO())
        configureMeasure()
    }
}

// MARK: - MeasureAdditionalTaskCellEventsRespondable

extension MeasureViewController: MeasureAdditionalTaskCellEventsRespondable {
    func tapNeck() {
        showKeyboardInputView(
            id: MeasureField.neck.rawValue,
            inputViewModel: InputView.ViewModel(
                id: MeasureField.neck.rawValue,
                keyboardType: .numberPad,
                title: "Объем шеи, см",
                text: additionalTask.neck == nil ? nil : "\(additionalTask.neck ?? .zero)",
                placeholder: ". . ."
            )
        )
    }
    
    func tapWaist() {
        showKeyboardInputView(
            id: MeasureField.waist.rawValue,
            inputViewModel: InputView.ViewModel(
                id: MeasureField.waist.rawValue,
                keyboardType: .numberPad,
                title: "Объем талии, см",
                text: additionalTask.waist == nil ? nil : "\(additionalTask.waist ?? .zero)",
                placeholder: ". . ."
            )
        )
    }
    
    func tapHips() {
        showKeyboardInputView(
            id: MeasureField.hips.rawValue,
            inputViewModel: InputView.ViewModel(
                id: MeasureField.hips.rawValue,
                keyboardType: .numberPad,
                title: "Объем бедер, см",
                text: additionalTask.hips == nil ? nil : "\(additionalTask.hips ?? .zero)",
                placeholder: ". . ."
            )
        )
    }
    
    func tapFrontPhoto() {
        selectedMeasurePhoto = .frontPhoto
        present(imagePickerController, animated: true)
    }
    
    func tapSidePhoto() {
        selectedMeasurePhoto = .sidePhoto
        present(imagePickerController, animated: true)
    }
    
    func tapBackPhoto() {
        selectedMeasurePhoto = .backPhoto
        present(imagePickerController, animated: true)
    }
}

// MARK: - UITabBarControllerDelegate

extension MeasureViewController: UITabBarControllerDelegate {
    func tabBarController(_ tabBarController: UITabBarController, shouldSelect viewController: UIViewController) -> Bool {
        selectedIndexTabBar = tabBarController.viewControllers?.firstIndex(of: viewController)
        guard !((viewController as? MainNavigationController)?.topViewController is MeasureViewController) else { return true }
        if isSavedData {
            tabBarController.delegate = nil
            return true
        } else {
            showNotSendData()
            return false
        }
    }
    
    func tabBarController(_ tabBarController: UITabBarController, didSelect viewController: UIViewController) {
        
    }
}

// MARK: - UIImagePickerControllerDelegate

extension MeasureViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        
        if let pickedImage = info[UIImagePickerController.InfoKey.editedImage] as? UIImage
            ?? info[UIImagePickerController.InfoKey.originalImage] as? UIImage,
            let imageURL = info[UIImagePickerController.InfoKey.imageURL] as? URL {
            switch selectedMeasurePhoto {
            case .frontPhoto:
                additionalTask.neckData = pickedImage.jpegData(compressionQuality: 0.8)
                additionalTask.neckMedia = MeasurmentMediaDTO()
                additionalTask.neckMedia?.url = imageURL.lastPathComponent
            case .sidePhoto:
                additionalTask.waistData = pickedImage.jpegData(compressionQuality: 0.8)
                additionalTask.waistMedia = MeasurmentMediaDTO()
                additionalTask.waistMedia?.url = imageURL.lastPathComponent
            case .backPhoto:
                additionalTask.hipsData = pickedImage.jpegData(compressionQuality: 0.8)
                additionalTask.hipsMedia = MeasurmentMediaDTO()
                additionalTask.hipsMedia?.url = imageURL.lastPathComponent
            default:
                break
            }
        }
        configureMeasure()
        dismiss(animated: true)
    }
}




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
    private var currentDate = Date()
    private var measure: FullMeasurmentDTO?
    private var createMeasure = CreateMeasurmentEventDTO()
    private var additionalTask = MeasurmentAdditionalTaskDTO()
    
    private var selectedTrainingId: Int?
    
    private var isSaveButtonEnabled: Bool {
        true
    }
    
    private var isTrainingButtonEnabled: Bool {
        createMeasure.trainingSession[selectedTrainingId ?? .zero].type == "cardio"
        ? createMeasure.trainingSession.last?.type != nil &&
        createMeasure.trainingSession.last?.duration != nil
        : createMeasure.trainingSession.last?.type != nil &&
        createMeasure.trainingSession.last?.duration != nil &&
        createMeasure.trainingSession.last?.intensity != nil
    }
    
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
            // TODO: - Так же добавить проверку заполнил ли клиент доп инфо и премиум ли
        } else if currentDate.dayNumberOfWeek() == 7 {
            showAdditionalTaskInfo()
        }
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
        obtainMeasurments()
    }
    
    private func configureNavigation() {
        navigationController?.setNavigationBarHidden(false, animated: true)
        navigationController?.topViewController?.navigationItem.title = MainDateFormatter.userFriendlyString(from: currentDate, includeTime: false)
        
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
    
    private func configureProgress() {
        let model = measure?.measurments.map {
            var date = MainDateFormatter.date(from: $0.date, with: .formatyyyyMMdd)
            var progressColor = UIColor()
            var dayColor = UIColor()
            if $0.date == MainDateFormatter.string(from: Date(), with: .formatE) {
                progressColor = .violet
                dayColor = .black
            } else if $0.id == nil {
                progressColor = .lightGray
                dayColor = .lightGray
            } else {
                progressColor = .customGreen
                dayColor = .black
            }
            
            return MeasureProgressView.ViewModel(measureProgress: MeasureProgress(
                day: MainDateFormatter.string(from: date ?? Date(), with: .formatE),
                dayColor: dayColor,
                progress: Float($0.calories ?? .zero) / Float($0.indicators.calories),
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
        
        let isWeightEditingEnabled = currentDate == Date() && UserStorage.isPremiumVersion
        let date = MainDateFormatter.string(from: currentDate, with: .formatyyyyMMdd)
        let isStepEditingEnabled = ((measure?.measurments.map { $0.date })?.contains(date) ?? false) && UserStorage.isPremiumVersion
        
        let weightText = createMeasure.weight == nil ? nil : "\(createMeasure.weight ?? .zero)"
        let stepsText = createMeasure.steps == nil ? nil : "\(createMeasure.steps ?? .zero)"
        
        let currentMeasure = measure?.measurments.first { $0.date == MainDateFormatter.string(from: currentDate, with: .formatyyyyMMdd) }
        
        rows.append(TableRow<MeasureCell>(viewModel: .init(
            isShowBanner: !UserStorage.isPremiumVersion,
            title: "Измерения",
            description: "Предоставьте свои текущие показатели для анализа. На основе этих данных ваш куратор разработает персонализированные рекомендации.",
            weight: InputView.ViewModel(
                id: MeasureField.weight.rawValue,
                keyboardType: .default,
                title: "Утренний вес, кг",
                text: isWeightEditingEnabled ? weightText : nil,
                placeholder: (isWeightEditingEnabled ? ". . ." : weightText) ?? "",
                isEditingEnabled: isWeightEditingEnabled
            ),
            step: InputView.ViewModel(
                id: MeasureField.step.rawValue,
                keyboardType: .default,
                title: "Сколько шагов прошли? (цель \(currentMeasure?.indicators.steps ?? .zero))",
                text: isStepEditingEnabled ? stepsText : nil,
                placeholder: (isStepEditingEnabled ? ". . ." : stepsText) ?? "",
                isEditingEnabled: isStepEditingEnabled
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
            rows.append(TableRow<TrainingCell>(viewModel: TrainingCell.ViewModel(
                id: index,
                isButtonHidden: createMeasure.trainingSession.count - 1 != index,
                isButtonEnabled: isTrainingButtonEnabled,
                title: "Тренировка \(index + 1)",
                type: InputView.ViewModel(
                    id: MeasureField.typeTraining.rawValue,
                    keyboardType: .default,
                    title: "Какой тип тренировки был?",
                    text: model.type == "" ? nil : model.typeName,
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
                uniform: model.type == "cardio"
                ? nil
                : InputView.ViewModel(
                    id: MeasureField.step.rawValue,
                    keyboardType: .default,
                    title: "Спортивная форма",
                    text: model.intensity == .zero ? nil : model.intensityName,
                    placeholder: ". . .",
                    rightViewType: .image(image: UIImage(named: "arrowRight")?.withTintColor(.lightGray)),
                    isEditingEnabled: false
                )
            )))
        }
        
        //        // TODO: - Добавить проверку на день недели и отправку фото и премиум ли
        //
        //        rows.append(TableRow<MeasureAdditionalTaskCell>(viewModel: MeasureAdditionalTaskCell.ViewModel(
        //            infoColor: .customGreen.withAlphaComponent(0.2),
        //            title: "Дополнительное задание",
        //            neck: InputView.ViewModel(
        //                id: MeasureField.neck.rawValue,
        //                keyboardType: .default,
        //                title: "Объем шеи, см",
        //                text: measure.neck == nil ? nil : "\(measure.neck ?? .zero)",
        //                placeholder: ". . .",
        //                hintText: "Измеряется самое узкое место ближе к челюсти",
        //                isEditingEnabled: false
        //            ),
        //            waist: InputView.ViewModel(
        //                id: MeasureField.waist.rawValue,
        //                keyboardType: .default,
        //                title: "Объем талии, см",
        //                text: measure.waist == nil ? nil : "\(measure.waist ?? .zero)",
        //                placeholder: ". . .",
        //                hintText: "Измеряется вокруг талии в точке с наименьшим объемом",
        //                isEditingEnabled: false
        //            ),
        //            hips: !UserStorage.isMale
        //            ? InputView.ViewModel(
        //                id: MeasureField.hips.rawValue,
        //                keyboardType: .default,
        //                title: "Объем бедер, см",
        //                text: measure.hips == nil ? nil : "\(measure.hips ?? .zero)",
        //                placeholder: ". . .",
        //                isEditingEnabled: false
        //            )
        //            : nil,
        //            frontPhoto: InputView.ViewModel(
        //                id: MeasureField.frontPhoto.rawValue,
        //                keyboardType: .default,
        //                title: "Фотография спереди",
        //                text: measure.photo.frontPhoto == nil ? nil : measure.photo.frontPhoto,
        //                placeholder: "",
        //                rightViewType: .image(image: UIImage(named: measure.photo.frontPhoto == nil ? "plusBlack" : "close")?.withTintColor(.black)),
        //                isEditingEnabled: false
        //            ),
        //            sidePhoto: InputView.ViewModel(
        //                id: MeasureField.sidePhoto.rawValue,
        //                keyboardType: .default,
        //                title: "Фотография cбоку",
        //                text: measure.photo.sidePhoto == nil ? nil : measure.photo.sidePhoto,
        //                placeholder: "",
        //                rightViewType: .image(image: UIImage(named: measure.photo.sidePhoto == nil ? "plusBlack" : "close")?.withTintColor(.black)),
        //                isEditingEnabled: false
        //            ),
        //            backPhoto: InputView.ViewModel(
        //                id: MeasureField.backPhoto.rawValue,
        //                keyboardType: .default,
        //                title: "Фотография сзади",
        //                text: measure.photo.backPhoto == nil ? nil : measure.photo.backPhoto,
        //                placeholder: "",
        //                rightViewType: .image(image: UIImage(named: measure.photo.backPhoto == nil ? "plusBlack" : "close")?.withTintColor(.black)),
        //                isEditingEnabled: false
        //            )
        //        )))
        
        rows.append(TableRow<MeasureSaveCell>(viewModel: .init(isButtonEnabled: isSaveButtonEnabled)))
        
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
        obtainData()
        navigationController?.topViewController?.navigationItem.title =
        MainDateFormatter.userFriendlyString(from: currentDate, includeTime: false)
    }
}

// MARK: - Network

private extension MeasureViewController {
    private func obtainMeasurments() {
        showSpinner()
        measurmentsNetwork.getMeasurments(
            date: MainDateFormatter.userFriendlyString(from: currentDate, includeTime: false)
        ) { [weak self] result in
            switch result {
            case let .success(measurments):
                self?.measure = measurments
                let currentMeasure = measurments.measurments.first { $0.date == MainDateFormatter.string(from: self?.currentDate ?? Date(), with: .formatyyyyMMdd) }
                self?.createMeasure.date = currentMeasure?.date ?? ""
                self?.createMeasure.weight = currentMeasure?.weight
                self?.createMeasure.steps = currentMeasure?.steps
                self?.createMeasure.trainingSession = currentMeasure?.trainingSession ?? []
                self?.additionalTask.id = measurments.additionalTask?.id ?? .zero
                self?.additionalTask.date = measurments.additionalTask?.date ?? ""
                self?.additionalTask.neck = measurments.additionalTask?.neck
                self?.additionalTask.waist = measurments.additionalTask?.waist
                self?.additionalTask.hips = measurments.additionalTask?.hips
                self?.additionalTask.neckMedia = measurments.additionalTask?.neckMedia
                self?.additionalTask.waistMedia = measurments.additionalTask?.waistMedia
                self?.additionalTask.hipsMedia = measurments.additionalTask?.hipsMedia
                self?.configureProgress()
                self?.configureMeasure()
                //                let viewController = MainAlertViewController().then {
                //                    $0.delegate = self
                //                }
                //                viewController.type = .successAddProduct
                //                viewController.configure(with: .init(
                //                    image: UIImage(named: "success"),
                //                    title: "Данные сохранены",
                //                    description: nil,
                //                    buttonsTitle: ["Ок"]
                //                ))
                //
                //                viewController.modalPresentationStyle = .overFullScreen
                //                self?.present(viewController, animated: false)
            case .failure(let error):
                self?.alert(error: error)
            }
        }
    }
}

// MARK: - CalendarAlertViewControllerDelegate

extension MeasureViewController: CalendarAlertViewControllerDelegate {
    func onButtonTapped(selectedDate: Date, id: Int) {
        currentDate = selectedDate
        obtainData()
        navigationController?.topViewController?.navigationItem.title =
        MainDateFormatter.userFriendlyString(from: currentDate, includeTime: false)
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

// MARK: - MainAlertViewControllerDelegate

extension MeasureViewController: MainAlertViewControllerDelegate {
    func onButtonTapped(type: MainAlertViewController.AlertType, id: Int) {
        
    }
}

// MARK: - MeasureCellEventsRespondable

extension MeasureViewController: MeasureCellEventsRespondable {
    func tapBanner() {
        // TODO
    }
    
    func tapWeight() {
        showKeyboardInputView(
            id: MeasureField.weight.rawValue,
            inputViewModel: InputView.ViewModel(
                id: MeasureField.weight.rawValue,
                keyboardType: .numberPad,
                title: "Утренний вес, кг",
                placeholder: ". . ."
            )
        )
    }
    
    func tapStep() {
        showKeyboardInputView(
            id: MeasureField.step.rawValue,
            inputViewModel: InputView.ViewModel(
                id: MeasureField.step.rawValue,
                keyboardType: .numberPad,
                title: "Сколько шагов прошли? (цель 10.000)",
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
            createMeasure.trainingSession = id == .zero ? [TrainingSessionDTO()] : []
        case .trainigType:
            createMeasure.trainingSession[selectedTrainingId ?? .zero].typeName = id == .zero
            ? "cardio"
            : "Гипертрофированная"
            createMeasure.trainingSession[selectedTrainingId ?? .zero].typeName = id == .zero
            ? "Кардио"
            : "Гипертрофированная"
        case .sportUniform:
            createMeasure.trainingSession[selectedTrainingId ?? .zero].intensity = id
            switch id {
            case .zero:
                createMeasure.trainingSession[selectedTrainingId ?? .zero].intensityName = "Осталась сухой"
            case 1:
                createMeasure.trainingSession[selectedTrainingId ?? .zero].intensityName = "Еле намокла"
            case 2:
                createMeasure.trainingSession[selectedTrainingId ?? .zero].intensityName = "Промокла от пота"
            default:
                break
            }
        default:
            break
        }
        configureMeasure()
    }
}

// MARK: - MeasureAdditionalTaskCellEventsRespondable

extension MeasureViewController: MeasureSaveCellEventsRespondable {
    func onSaveButtonTapped() {
        // TODO
    }
    
    func onClearButtonTapped() {
        createMeasure.weight = nil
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

// MARK: - UIImagePickerControllerDelegate

extension MeasureViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        
//        if let imageURL = info[UIImagePickerController.InfoKey.imageURL] as? URL {
//            switch selectedMeasurePhoto {
//            case .frontPhoto:
//                measure.photo.frontPhoto = imageURL.lastPathComponent
//            case .sidePhoto:
//                measure.photo.sidePhoto = imageURL.lastPathComponent
//            case .backPhoto:
//                measure.photo.backPhoto = imageURL.lastPathComponent
//            default:
//                break
//            }
//        }
//        configureMeasure()
//        dismiss(animated: true)
    }
}



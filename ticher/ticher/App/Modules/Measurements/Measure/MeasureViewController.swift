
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
    //    private let foodDiaryNetwork = FoodDiaryNetwork()
    private var keyboardFloating: KeyboardFloatingPanelController?
    private var currentDate = Date()
    private var measure = Measure()
    private var gender: MeasureGender = .male
    
    private var selectedTrainingId: Int?
    
    private var isSaveButtonEnabled: Bool {
        measure.weight != nil && measure.step != nil && measure.training != nil
    }
    
    private var isTrainingButtonEnabled: Bool {
        measure.trainingSection[selectedTrainingId ?? .zero].typeTraining == "Кардио"
        ? measure.trainingSection.last?.typeTraining != nil &&
        measure.trainingSection.last?.timeTraining != nil
        : measure.trainingSection.last?.typeTraining != nil &&
        measure.trainingSection.last?.timeTraining != nil &&
        measure.trainingSection.last?.uniform != nil
    }
    
    override func loadView() {
        super.loadView()
        view = contentView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .minGray
        contentView.backgroundColor = .minGray
        if !ScreenInfoStorage.isInfoMeasureWatched && !PremiumVersionStorage.isPremiumVersion {
            showMeasureInfo()
            ScreenInfoStorage.isInfoMeasureWatched = true
        } else if !ScreenInfoStorage.isInfoPremiumMeasureWatched && PremiumVersionStorage.isPremiumVersion {
            showPremiumMeasureInfo()
            ScreenInfoStorage.isInfoPremiumMeasureWatched = true
            // TODO: - Так же добавить проверку заполнил ли клиент доп инфо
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
        configure()
        //        obtainCalories(group: dispatchGroup)
        //        dispatchGroup.notify(queue: .main) {
        //
        //        }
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
    
    private func configure() {
        contentView.configure(with: MeasureView.ViewModel(
            measureProgress: [
                MeasureProgressView.ViewModel(measureProgress: MeasureProgress(
                    day: "Пн",
                    dayColor: .black,
                    progress: 0.3,
                    progressColor: .customGreen,
                    trackColor: .bgGray
                )),
                MeasureProgressView.ViewModel(measureProgress: MeasureProgress(
                    day: "Вт",
                    dayColor: .black,
                    progress: 0.55,
                    progressColor: .customGreen,
                    trackColor: .bgGray
                )),
                MeasureProgressView.ViewModel(measureProgress: MeasureProgress(
                    day: "Ср",
                    dayColor: .black,
                    progress: 0.9,
                    progressColor: .customGreen,
                    trackColor: .bgGray
                )),
                MeasureProgressView.ViewModel(measureProgress: MeasureProgress(
                    day: "Чт",
                    dayColor: .black,
                    progress: 0.8,
                    progressColor: .customGreen,
                    trackColor: .bgGray
                )),
                MeasureProgressView.ViewModel(measureProgress: MeasureProgress(
                    day: "Пт",
                    dayColor: .black,
                    progress: 0.1,
                    progressColor: .customGreen,
                    trackColor: .bgGray
                )),
                MeasureProgressView.ViewModel(measureProgress: MeasureProgress(
                    day: "Сб",
                    dayColor: .black,
                    progress: 0.4,
                    progressColor: .violet,
                    trackColor: .bgGray
                )),
                MeasureProgressView.ViewModel(measureProgress: MeasureProgress(
                    day: "Вс",
                    dayColor: .lightGray,
                    progress: .zero,
                    progressColor: .violet,
                    trackColor: .bgGray
                ))
            ],
            tableSections: configureMeasure()
        ))
    }
    
    private func configureMeasure() -> [TableSection] {
        var rows = [TableRowRepresentable]()
        
        rows.append(TableRow<MeasureCell>(viewModel: .init(
            // TODO
//            isShowBanner: !PremiumVersionStorage.isPremiumVersion,
            isShowBanner: true,
            title: "Измерения",
            description: "Предоставьте свои текущие показатели для анализа. На основе этих данных ваш куратор разработает персонализированные рекомендации.",
            weight: InputView.ViewModel(
                id: MeasureField.weight.rawValue,
                keyboardType: .default,
                title: "Утренний вес, кг",
                text: measure.weight == nil ? nil : "\(measure.weight ?? .zero)",
                placeholder: ". . .",
                isEditingEnabled: false
            ),
            step: InputView.ViewModel(
                id: MeasureField.step.rawValue,
                keyboardType: .default,
                title: "Сколько шагов прошли? (цель 10.000)",
                text: measure.step == nil ? nil : "\(measure.step ?? .zero)",
                placeholder: ". . .",
                isEditingEnabled: false
            ),
            calories: InputView.ViewModel(
                id: MeasureField.step.rawValue,
                keyboardType: .default,
                title: "Сколько шагов прошли? (цель 10.000)",
                placeholder: measure.calories == nil ? ". . ." : "\(measure.calories ?? .zero)",
                hintText: "Автоматический подсчет из пищевого дневника",
                isEditingEnabled: false
            ),
            training: InputView.ViewModel(
                id: MeasureField.step.rawValue,
                keyboardType: .default,
                title: "Была ли сегодня тренировка",
                text: measure.training == nil ? nil : measure.training,
                placeholder: ". . .",
                rightViewType: .image(image: UIImage(named: "arrowRight")?.withTintColor(.lightGray)),
                isEditingEnabled: false
            )
        )))
        
        if measure.trainigId == .zero {
            measure.trainingSection.enumerated().forEach { (index, model) in
                rows.append(TableRow<TrainingCell>(viewModel: TrainingCell.ViewModel(
                    id: index,
                    isButtonHidden: measure.trainingSection.count - 1 != index,
                    isButtonEnabled: isTrainingButtonEnabled,
                    title: "Тренировка \(index + 1)",
                    type: InputView.ViewModel(
                        id: MeasureField.typeTraining.rawValue,
                        keyboardType: .default,
                        title: "Какой тип тренировки был?",
                        text: measure.trainingSection[index].typeTraining == nil ? nil : measure.trainingSection[index].typeTraining,
                        placeholder: ". . .",
                        rightViewType: .image(image: UIImage(named: "arrowRight")?.withTintColor(.lightGray)),
                        isEditingEnabled: false
                    ),
                    time: InputView.ViewModel(
                        id: MeasureField.timeTraining.rawValue,
                        keyboardType: .default,
                        title: "Продолжительность, мин",
                        text: measure.trainingSection[index].timeTraining == nil ? nil : "\(measure.trainingSection[index].timeTraining ?? .zero)",
                        placeholder: ". . .",
                        isEditingEnabled: false
                    ),
                    uniform: measure.trainingSection[index].typeTraining == "Кардио"
                    ? nil
                    : InputView.ViewModel(
                        id: MeasureField.step.rawValue,
                        keyboardType: .default,
                        title: "Спортивная форма",
                        text: measure.trainingSection[index].uniform == nil ? nil : measure.trainingSection[index].uniform,
                        placeholder: ". . .",
                        rightViewType: .image(image: UIImage(named: "arrowRight")?.withTintColor(.lightGray)),
                        isEditingEnabled: false
                    )
                )))
            }
        }
        
        // TODO: - Добавить проверку на день недели и отправку фото
        
        rows.append(TableRow<MeasureAdditionalTaskCell>(viewModel: MeasureAdditionalTaskCell.ViewModel(
            isShowHips: gender == .female,
            infoText: "Внимание: Загрузите три фотографии формата .jpg или .png весом не более 5 MБ каждая. Фотографии должны быть выполнены в полный рост в белье или облегающей одежде при хорошем освещении. Ваши данные надежно защищены и хранятся только у нас политика конфиденциальности.",
            infoColor: .customGreen.withAlphaComponent(0.2),
            title: "Дополнительное задание",
            neck: InputView.ViewModel(
                id: MeasureField.neck.rawValue,
                keyboardType: .default,
                title: "Объем шеи, см",
                text: measure.neck == nil ? nil : "\(measure.neck ?? .zero)",
                placeholder: ". . .",
                hintText: "Измеряется самое узкое место ближе к челюсти",
                isEditingEnabled: false
            ),
            waist: InputView.ViewModel(
                id: MeasureField.waist.rawValue,
                keyboardType: .default,
                title: "Объем талии, см",
                text: measure.waist == nil ? nil : "\(measure.waist ?? .zero)",
                placeholder: ". . .",
                hintText: "Измеряется вокруг талии в точке с наименьшим объемом",
                isEditingEnabled: false
            ),
            hips: InputView.ViewModel(
                id: MeasureField.hips.rawValue,
                keyboardType: .default,
                title: "Объем бедер, см",
                text: measure.hips == nil ? nil : "\(measure.hips ?? .zero)",
                placeholder: ". . .",
                isEditingEnabled: false
            ),
            frontPhoto: InputView.ViewModel(
                id: MeasureField.frontPhoto.rawValue,
                keyboardType: .default,
                title: "Фотография спереди",
                text: measure.photo.frontPhoto == nil ? nil : measure.photo.frontPhoto,
                placeholder: "",
                rightViewType: .image(image: UIImage(named: measure.photo.frontPhoto == nil ? "plusBlack" : "close")?.withTintColor(.black)),
                isEditingEnabled: false
            ),
            sidePhoto: InputView.ViewModel(
                id: MeasureField.sidePhoto.rawValue,
                keyboardType: .default,
                title: "Фотография cбоку",
                text: measure.photo.sidePhoto == nil ? nil : measure.photo.sidePhoto,
                placeholder: "",
                rightViewType: .image(image: UIImage(named: measure.photo.sidePhoto == nil ? "plusBlack" : "close")?.withTintColor(.black)),
                isEditingEnabled: false
            ),
            backPhoto: InputView.ViewModel(
                id: MeasureField.backPhoto.rawValue,
                keyboardType: .default,
                title: "Фотография сзади",
                text: measure.photo.backPhoto == nil ? nil : measure.photo.backPhoto,
                placeholder: "",
                rightViewType: .image(image: UIImage(named: measure.photo.backPhoto == nil ? "plusBlack" : "close")?.withTintColor(.black)),
                isEditingEnabled: false
            )
        )))
        
        rows.append(TableRow<MeasureSaveCell>(viewModel: .init(isButtonEnabled: isSaveButtonEnabled)))
    
        return [TableSection(rows: rows)]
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
    private func obtainCalories(group: DispatchGroup? = nil) {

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
            measure.weight = value
        case .step:
            measure.step = value
        case .timeTraining:
            measure.trainingSection[selectedTrainingId ?? .zero].timeTraining = value
        case .neck:
            measure.neck = value
        case .waist:
            measure.waist = value
        case .hips:
            measure.hips = value
        default:
            break
        }
        configure()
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
        let floatingController = KeyboardFloatingPanelController()
        keyboardFloating = floatingController
        let viewController = InputModalViewController(
            id: MeasureField.weight.rawValue,
            title: "",
            inputViewModel: InputView.ViewModel(
                id: MeasureField.weight.rawValue,
                keyboardType: .numberPad,
                title: "Утренний вес, кг",
                placeholder: ". . ."
            ),
            buttonTitle: "Готово"
        )
        
        viewController.delegate = self

        floatingController.set(contentViewController: viewController)
        present(floatingController, animated: true, completion: nil)
    }
    
    func tapStep() {
        let floatingController = KeyboardFloatingPanelController()
        keyboardFloating = floatingController
        let viewController = InputModalViewController(
            id: MeasureField.step.rawValue,
            title: "",
            inputViewModel: InputView.ViewModel(
                id: MeasureField.step.rawValue,
                keyboardType: .numberPad,
                title: "Сколько шагов прошли? (цель 10.000)",
                placeholder: ". . ."
            ),
            buttonTitle: "Готово"
        )
        
        viewController.delegate = self

        floatingController.set(contentViewController: viewController)
        present(floatingController, animated: true, completion: nil)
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
            measure.trainigId = id
            measure.training = id == .zero ? "Да, сегодня была тренировка" : "Нет, сегодня я батонил(а)"
            if id == .zero {
                measure.trainingSection.append(Training())
            } else {
                measure.trainingSection.removeAll()
            }
        case .trainigType:
            measure.trainingSection[selectedTrainingId ?? .zero].typeTraining = id == .zero
            ? "Кардио"
            : "Гипертрофированная"
        case .sportUniform:
            switch id {
            case .zero:
                measure.trainingSection[selectedTrainingId ?? .zero].uniform = "Осталась сухой"
            case 1:
                measure.trainingSection[selectedTrainingId ?? .zero].uniform = "Еле намокла"
            case 2:
                measure.trainingSection[selectedTrainingId ?? .zero].uniform = "Промокла от пота"
            default:
                break
            }
        default:
            break
        }
        configure()
    }
}

// MARK: - MeasureAdditionalTaskCellEventsRespondable

extension MeasureViewController: MeasureSaveCellEventsRespondable {
    func onSaveButtonTapped() {
        // TODO
    }
    
    func onClearButtonTapped() {
        measure.weight = nil
        measure.step = nil
        measure.training = nil
        measure.trainigId = nil
        measure.trainingSection = []
        configure()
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
        let floatingController = KeyboardFloatingPanelController()
        keyboardFloating = floatingController
        let viewController = InputModalViewController(
            id: MeasureField.timeTraining.rawValue,
            title: "",
            inputViewModel: InputView.ViewModel(
                id: MeasureField.weight.rawValue,
                keyboardType: .numberPad,
                title: "Продолжительность, мин",
                placeholder: ". . ."
            ),
            buttonTitle: "Готово"
        )
        
        viewController.delegate = self

        floatingController.set(contentViewController: viewController)
        present(floatingController, animated: true, completion: nil)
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
        measure.trainingSection.append(Training())
        configure()
    }
}

// MARK: - MeasureAdditionalTaskCellEventsRespondable

extension MeasureViewController: MeasureAdditionalTaskCellEventsRespondable {
    func tapNeck() {
        let floatingController = KeyboardFloatingPanelController()
        keyboardFloating = floatingController
        let viewController = InputModalViewController(
            id: MeasureField.neck.rawValue,
            title: "",
            inputViewModel: InputView.ViewModel(
                id: MeasureField.neck.rawValue,
                keyboardType: .numberPad,
                title: "Объем шеи, см",
                placeholder: ". . ."
            ),
            buttonTitle: "Готово"
        )
        
        viewController.delegate = self

        floatingController.set(contentViewController: viewController)
        present(floatingController, animated: true, completion: nil)
    }
    
    func tapWaist() {
        let floatingController = KeyboardFloatingPanelController()
        keyboardFloating = floatingController
        let viewController = InputModalViewController(
            id: MeasureField.waist.rawValue,
            title: "",
            inputViewModel: InputView.ViewModel(
                id: MeasureField.waist.rawValue,
                keyboardType: .numberPad,
                title: "Объем талии, см",
                placeholder: ". . ."
            ),
            buttonTitle: "Готово"
        )
        
        viewController.delegate = self

        floatingController.set(contentViewController: viewController)
        present(floatingController, animated: true, completion: nil)
    }
    
    func tapHips() {
        let floatingController = KeyboardFloatingPanelController()
        keyboardFloating = floatingController
        let viewController = InputModalViewController(
            id: MeasureField.hips.rawValue,
            title: "",
            inputViewModel: InputView.ViewModel(
                id: MeasureField.hips.rawValue,
                keyboardType: .numberPad,
                title: "Объем бедер, см",
                placeholder: ". . ."
            ),
            buttonTitle: "Готово"
        )
        
        viewController.delegate = self

        floatingController.set(contentViewController: viewController)
        present(floatingController, animated: true, completion: nil)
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
        
        if let imageURL = info[UIImagePickerController.InfoKey.imageURL] as? URL {
            switch selectedMeasurePhoto {
            case .frontPhoto:
                measure.photo.frontPhoto = imageURL.lastPathComponent
            case .sidePhoto:
                measure.photo.sidePhoto = imageURL.lastPathComponent
            case .backPhoto:
                measure.photo.backPhoto = imageURL.lastPathComponent
            default:
                break
            }
        }
        configure()
        dismiss(animated: true)
    }
}



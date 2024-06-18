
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

protocol RecordingViewDelegate: AnyObject {
}


final class RecordingViewController: UIViewController {
    // MARK: - Types
    
    // MARK: - Subview Properties
    
    private let contentView = RecordingView()
    
    // MARK: - Init
    
    init(recordingProtocol: RecordingProtocol, title: String) {
        self.recording = recordingProtocol
        self.navigationTitle = title
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
    
    // MARK: - Private Properties
    
    private let foodDiaryNetwork = FoodDiaryNetwork()
    weak var delegate: RecordingViewDelegate?
    private var recording: RecordingProtocol
    private var navigationTitle: String
    
    override func loadView() {
        super.loadView()
        view = contentView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        contentView.configureSaveButton(isEnabled: false)
        contentView.configure(with: RecordingView.ViewModel(title: navigationTitle, tableSections: recording.getTableSections(delegate: self)))
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: true)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
    }
    
    // MARK: - Private func
    
    func presentFoodModalView(index: Int) {
        guard (recording.getType() == .addProduct ||
               recording.getType() == .editProduct) &&
                index == .zero
        else { return }
        let viewController = SelectableModalViewController()
        viewController.delegate = self
        viewController.type = .move
        viewController.viewModel = SelectableModalView.ViewModel(
            title: nil,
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
    }

}

extension RecordingViewController: RecordingViewEventsRespondable {
    func onClearButtonTapped() {
        recording.clearData()
        contentView.configure(with: RecordingView.ViewModel(title: navigationTitle, tableSections: recording.getTableSections(delegate: self)))
    }
    
    func onBackButtonTapped() {
        navigationController?.popViewController(animated: true)
    }
    
    func onSaveButtonTapped() {
        let viewController = MainAlertViewController().then {
            $0.delegate = self
        }
        
        switch recording.getType() {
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
        navigationController?.present(viewController, animated: false, completion: nil)
    }
    
    func onCloseButtonTapped() {
        dismiss(animated: true)
    }
}

// MARK: - InputViewDelegate

extension RecordingViewController: InputViewDelegate {
    func onEditingChanged(with text: String, id: Int) {
        recording.saveData(id: id, text: text)
        contentView.configureSaveButton(isEnabled: recording.isSaveButtonEnabled(id: id))
    }
    
    func textFieldDidEndEditing(id: Int) {
        contentView.setupValidation(isValid: recording.isValidField(id: id) ?? false, id: id)
    }

}

// MARK: - RecordingProviderDelegate

extension RecordingViewController: RecordingProviderDelegate {
    
}

//// MARK: - TableViewEventsRespondable
//
//extension RecordingViewController: TableViewEventsRespondable {
//    func didSelect(_ row: AnyTableRow, index: Int) {
//        presentFoodModalView(index: index)
//    }
//}

// MARK: - SelectableModalViewViewDelegate

extension RecordingViewController: SelectableModalViewViewDelegate {
    func didTapView(type: SelectableModalViewController.SelectableModalType, id: Int) {
        guard (recording.getType() == .addProduct ||
               recording.getType() == .editProduct)
        else { return }
        navigationTitle = FoodSections(rawValue: id)?.getName() ?? ""
        recording.saveData(id: .zero, text: navigationTitle)
        contentView.configureTitle(text: navigationTitle)
        contentView.updateText(text: navigationTitle, id: .zero)
    }
}

// MARK: - MainAlertViewControllerDelegate

extension RecordingViewController: MainAlertViewControllerDelegate {
    func onButtonTapped(type: MainAlertViewController.AlertType, id: Int) {
        
    }
}



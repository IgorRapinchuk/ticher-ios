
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
    func showSuccessSave(type: RecordingType)
}


final class RecordingViewController: UIViewController {
    // MARK: - Types
    
    // MARK: - Subview Properties
    
    private let contentView = RecordingView()
    weak var delegate: RecordingViewDelegate?
    
    // MARK: - Init
    
    init(recordingProtocol: RecordingProtocol, title: String, foodEventsId: Int = .zero, productId: Int = .zero) {
        self.recording = recordingProtocol
        self.navigationTitle = title
        self.foodEventsId = foodEventsId
        self.productId = productId
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
    
    // MARK: - Private Properties
    
    private let foodDiaryNetwork = FoodDiaryNetwork()
    private let productNetwork = ProductsNetwork()
    private var throttler = CallDebouncer(delay: 0.5)
    private var recording: RecordingProtocol
    private var navigationTitle: String
    private let foodEventsId: Int
    private let productId: Int
    
    override func loadView() {
        super.loadView()
        view = contentView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        contentView.configureSaveButton(isEnabled: recording.isSaveButtonEnabled())
        contentView.configure(
            with: RecordingView.ViewModel(
                title: navigationTitle,
                tableSections: [recording.getTableSections(delegate: self, id: nil)],
                isBackButtonHidden: recording.type != .doneEditProduct && recording.type != .personEditProduct
            )
        )
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: true)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
    }
    
    // MARK: - Private func
    
    private func presentFoodModalView() {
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
    
    private func showAlert() {
        let viewController = MainAlertViewController().then {
            $0.delegate = self
        }
        
        switch recording.type {
        case .quickAddProduct:
            viewController.type = .successAddProduct
            viewController.configure(with: .init(
                image: UIImage(named: "success"),
                title: "Продукт добавлен в прием пищи",
                description: nil,
                buttonsTitle: ["Ок"]
            ))
        default: break
        }
        
        viewController.modalPresentationStyle = .overFullScreen
        present(viewController, animated: false)
    }
    
    private func obtainBrand(id: Int, text: String) {
        showSpinner()
        productNetwork.getBrands(
            offset: .zero,
            limit: 150,
            search: text
        ) { [weak self] result in
            guard let self = self else { return }
            self.hideSpinner()
            switch result {
            case let .success(brands):
                if let brand = brands.items.first {
                    self.recording.saveBrand(brand: CreateBrand(id: brand.id, name: brand.name))
                } else {
                    self.recording.saveBrand(brand: CreateBrand(id: nil, name: text))
                }
                self.contentView.updateRows(
                    with: RecordingView.ViewModel(
                        title: navigationTitle,
                        tableSections: [recording.getTableSections(delegate: self, id: nil)],
                        isBackButtonHidden: recording.type != .doneEditProduct && recording.type != .personEditProduct
                    ),
                    indexPath: IndexPath(row: id, section: .zero)
                )
                self.contentView.configureSaveButton(isEnabled: self.recording.isSaveButtonEnabled())
            case .failure(let error):
                self.alert(error: error)
            }
        }
    }
    
    private func obtainCountry(id: Int, text: String) {
        showSpinner()
        productNetwork.getCountries(
            search: text
        ) { [weak self] result in
            guard let self = self else { return }
            self.hideSpinner()
            switch result {
            case let .success(countries):
                if let country = countries.first {
                    self.recording.saveDataWithId(
                        fieldId: recording.fields().firstIndex { $0 == .country } ?? .zero, selectId: country.id, text: country.name
                    )
                } else {
                    self.recording.saveDataWithId(
                        fieldId: recording.fields().firstIndex { $0 == .country } ?? .zero, selectId: .zero, text: text
                    )
                }
                self.contentView.updateRows(
                    with: RecordingView.ViewModel(
                        title: navigationTitle,
                        tableSections: [recording.getTableSections(delegate: self, id: nil)],
                        isBackButtonHidden: recording.type != .doneEditProduct && recording.type != .personEditProduct
                    ),
                    indexPath: IndexPath(row: id, section: .zero)
                )
                self.contentView.configureSaveButton(isEnabled: self.recording.isSaveButtonEnabled())
            case .failure(let error):
                self.alert(error: error)
            }
        }
    }

}

// MARK: - MainAlertViewControllerDelegate

extension RecordingViewController: MainAlertViewControllerDelegate {
    func onButtonTapped(type: MainAlertViewController.AlertType, id: Int) {
        switch type {
        case .successAddProduct:
            self.presentingViewController?.dismiss(animated: true)
            self.delegate?.showSuccessSave(type: self.recording.type)
        default:
            break
        }
    }
}

extension RecordingViewController: RecordingViewEventsRespondable {
    func onClearButtonTapped() {
        recording.clearData()
        contentView.configureSaveButton(isEnabled: recording.isSaveButtonEnabled())
        contentView.configure(
            with: RecordingView.ViewModel(
                title: navigationTitle,
                tableSections: [recording.getTableSections(delegate: self, id: nil)],
                isBackButtonHidden: recording.type != .doneEditProduct && recording.type != .personEditProduct
            )
        )
    }
    
    func onSaveButtonTapped() {
        showSpinner()
        switch recording.type {
        case .quickAddProduct:
            foodDiaryNetwork.obtainFoodEventsQuickRecords(model: recording.getQuickRecordData()) { [weak self] result in
                guard let self = self else { return }
                self.hideSpinner()
                switch result {
                case let .success(foodEvents):
                    self.showAlert()
                case .failure(let error):
                    self.alert(error: error)
                }
            }
        case .quickEditProduct:
            foodDiaryNetwork.obtainEditFoodEventsQuickRecords(eventId: foodEventsId, id: productId, model: recording.getQuickRecordData()) { [weak self] result in
                guard let self = self else { return }
                self.hideSpinner()
                switch result {
                case let .success(foodEvents):
                    self.dismiss(animated: true) {
                        self.delegate?.showSuccessSave(type: .quickEditProduct)
                    }
                case .failure(let error):
                    self.alert(error: error)
                }
            }
        case .personEditProduct, .doneEditProduct:
            productNetwork.editProducts(
                id: productId,
                model: recording.getCreateProduct()
            ) { [weak self] result in
                guard let self = self else { return }
                self.hideSpinner()
                switch result {
                case .success(_):
                    self.delegate?.showSuccessSave(type: .personEditProduct)
                    self.navigationController?.popViewController(animated: true)
                case .failure(let error):
                    self.alert(error: error)
                }
            }
        case .personAddProduct, .doneAddProduct:
            productNetwork.createProducts(
                model: recording.getCreateProduct()
            ) { [weak self] result in
                guard let self = self else { return }
                self.hideSpinner()
                switch result {
                case .success(_):
                    self.dismiss(animated: true) {
                        self.delegate?.showSuccessSave(type: .personAddProduct)
                    }
                case .failure(let error):
                    self.alert(error: error)
                }
            }
        }
    }
}

// MARK: - CustomNavigationViewEventsRespondable

extension RecordingViewController: CustomNavigationViewEventsRespondable {
    func onBackButtonTapped() {
        navigationController?.popViewController(animated: true)
    }
    
    func onCloseButtonTapped() {
        navigationController?.dismiss(animated: true)
    }
}

// MARK: - InputViewDelegate

extension RecordingViewController: InputViewDelegate {
    func onEditingChanged(with text: String, id: Int) {
        if (self.recording.type == .doneAddProduct || self.recording.type == .doneEditProduct) &&
            text.count >= 4 &&
            (recording.getCreateProduct().countryName?.count ?? .zero) < text.count &&
            self.recording.fields()[safe: id] == .country {
            throttler.throttle { [weak self] in
                DispatchQueue.main.async {
                    self?.obtainCountry(id: id, text: text)
                }
            }
        } else if 
            (self.recording.type == .doneAddProduct || self.recording.type == .doneEditProduct) &&
            text.count >= 4 &&
            (recording.getCreateProduct().brand?.name.count ?? .zero) < text.count &&
            self.recording.fields()[safe: id] == .nameMaker
        {
            throttler.throttle { [weak self] in
                DispatchQueue.main.async {
                    self?.obtainBrand(id: id, text: text)
                }
            }
        } else {
            switch recording.fields()[safe: id] {
            case .country:
                recording.saveDataWithId(fieldId: recording.fields().firstIndex { $0 == .country } ?? .zero, selectId: id, text: text)
            case .nameMaker:
                recording.saveBrand(brand: CreateBrand(id: id, name: text))
            default:
                recording.saveData(id: id, text: text)
            }
            contentView.configureSaveButton(isEnabled: recording.isSaveButtonEnabled())
        }
    }
    
    func textFieldDidEndEditing(id: Int) {
        contentView.updateRows(
            with: RecordingView.ViewModel(
                title: navigationTitle,
                tableSections: [recording.getTableSections(delegate: self, id: nil)],
                isBackButtonHidden: recording.type != .doneEditProduct && recording.type != .personEditProduct
            ),
            indexPath: IndexPath(row: id, section: .zero)
        )
    }

}

// MARK: - ScannerViewControllerDelegate

extension RecordingViewController: ScannerViewControllerDelegate {
    func onNumberFound(_ code: String) {
        let id = recording.fields().firstIndex { $0 == .barcode }
        recording.saveData(id: id ?? .zero, text: code)
        contentView.configureSaveButton(isEnabled: recording.isSaveButtonEnabled())
        contentView.updateRows(
            with: RecordingView.ViewModel(
                title: navigationTitle,
                tableSections: [recording.getTableSections(delegate: self, id: nil)],
                isBackButtonHidden: recording.type != .doneEditProduct && recording.type != .personEditProduct
            ),
            indexPath: IndexPath(row: id ?? .zero, section: .zero)
        )
    }
}

// MARK: - RecordingProviderDelegate

extension RecordingViewController: RecordingProviderDelegate {
    func didTapBarcode() {
        let vc = ScannerViewController()
        vc.delegate = self
//        vc.modalPresentationStyle = .overFullScreen
        present(vc, animated: true)
    }
    
    func didTapBrandAndCountryView(type: BrandAndCountrySearchViewController.ScreenType) {
        let viewController = BrandAndCountrySearchViewController()
        viewController.type = type
        viewController.delegate = self
        let floatingPanel = MainFloatingPanel<SuperviewIntrinsicStyle>(
            surfaceAppearance: SurfaceAppearance().then {
                $0.backgroundColor = .bgGray
            }
        )
        floatingPanel.set(contentViewController: viewController)
        present(floatingPanel, animated: true, completion: nil)
    }
}

// MARK: - BrandSearchViewControllerDelegate

extension RecordingViewController: BrandAndCountrySearchViewControllerDelegate {
    func didTapView(type: BrandAndCountrySearchViewController.ScreenType, id: Int, name: String) {
        switch type {
        case .country:
            recording.saveDataWithId(fieldId: recording.fields().firstIndex { $0 == .country } ?? .zero, selectId: id, text: name)
            contentView.updateRows(
                with: RecordingView.ViewModel(
                    title: navigationTitle,
                    tableSections: [recording.getTableSections(delegate: self, id: nil)],
                    isBackButtonHidden: recording.type != .doneEditProduct && recording.type != .personEditProduct
                ),
                indexPath: IndexPath(row: recording.fields().firstIndex { $0 == .country } ?? .zero, section: .zero)
            )
        case .brand:
            recording.saveBrand(brand: CreateBrand(id: id, name: name))
            contentView.updateRows(
                with: RecordingView.ViewModel(
                    title: navigationTitle,
                    tableSections: [recording.getTableSections(delegate: self, id: nil)],
                    isBackButtonHidden: recording.type != .doneEditProduct && recording.type != .personEditProduct
                ),
                indexPath: IndexPath(row: recording.fields().firstIndex { $0 == .nameMaker } ?? .zero, section: .zero)
            )
        }
    }
}

// MARK: - TableViewEventsRespondable

extension RecordingViewController: TableViewEventsRespondable {
    func didSelect(_ row: AnyTableRow, index: Int) {
        guard recording.type == .quickAddProduct && index == .zero
        else {
            view.endEditing(true)
            return
        }
        presentFoodModalView()
    }
}

// MARK: - SelectableModalViewViewDelegate

extension RecordingViewController: SelectableModalViewViewDelegate {
    func didTapView(type: SelectableModalViewController.SelectableModalType, id: Int) {
        switch recording.type {
        case .quickAddProduct:
            navigationTitle = FoodSections(rawValue: id)?.getName() ?? ""
            contentView.configureTitle(text: navigationTitle)
            recording.saveData(id: .zero, text: "\(id)")
            contentView.configureSaveButton(isEnabled: recording.isSaveButtonEnabled())
            contentView.updateRows(
                with: RecordingView.ViewModel(
                    title: navigationTitle,
                    tableSections: [recording.getTableSections(delegate: self, id: nil)],
                    isBackButtonHidden: recording.type != .doneEditProduct && recording.type != .personEditProduct
                ),
                indexPath: IndexPath(row: .zero, section: .zero)
            )
        default:
            break
        }
    }
}

// MARK: - HorizontalSelectableRecordingCellEventsRespondable

extension RecordingViewController: HorizontalSelectableRecordingCellEventsRespondable {
    func tapHorizontalView(field: RecordingFields?, id: Int) {
        view.endEditing(true)
        var index = Int()
        switch field {
        case .nutritionalValue:
            index = recording.fields().firstIndex { $0 == .nutritionalValue } ?? .zero
        default: break
        }
        recording.saveDataWithId(fieldId: index, selectId: id, text: "\(id)")
        contentView.configure(
            with: RecordingView.ViewModel(
                title: navigationTitle,
                tableSections: [recording.getTableSections(delegate: self, id: nil)],
                isBackButtonHidden: recording.type != .doneEditProduct && recording.type != .personEditProduct
            )
        )
    }
}

// MARK: - VerticalSelectableRecordingCellEventsRespondable

extension RecordingViewController: VerticalSelectableRecordingCellEventsRespondable {
    func tapVerticalView(field: RecordingFields?, id: Int) {
        view.endEditing(true)
        var index = Int()
        switch field {
        case .typeProduct:
            index = recording.fields().firstIndex { $0 == .typeProduct } ?? .zero
            recording.type = recording.type == .doneAddProduct ? .personAddProduct : .doneAddProduct
            recording.saveDataWithId(fieldId: index, selectId: id, text: "\(id)")
            if recording.type == .doneAddProduct {
                recording.savePublicValue(isPublic: false)
            }
            contentView.configure(
                with: RecordingView.ViewModel(
                    title: navigationTitle,
                    tableSections: [recording.getTableSections(delegate: self, id: nil)],
                    isBackButtonHidden: recording.type != .doneEditProduct && recording.type != .personEditProduct
                )
            )
        default: break
        }
    }
}

// MARK: - RecordingSwitchCellEventsRespondable

extension RecordingViewController: RecordingSwitchCellEventsRespondable {
    func changeState(isOn: Bool) {
        recording.savePublicValue(isPublic: isOn)
    }
}




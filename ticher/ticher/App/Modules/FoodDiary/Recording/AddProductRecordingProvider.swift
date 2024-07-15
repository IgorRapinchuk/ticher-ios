
import UIKit

final class AddProductRecordingProvider: RecordingProtocol {
    
    weak var providerDelegate: RecordingProviderDelegate?
    
    internal var type: RecordingType
    private var model = CreateProduct()
    
    init(type: RecordingType, model: CreateProduct = CreateProduct()) {
        self.type = type
        self.model = model
    }
    
    func isSaveButtonEnabled() -> Bool {
        switch type {
        case .doneAddProduct:
            !model.name.isEmpty && 
            model.calories != nil &&
            model.brand != nil  &&
            model.countryId != nil &&
            model.proteins != nil &&
            model.fats != nil &&
            model.carbohydrates != nil
        case .personAddProduct:
            !model.name.isEmpty &&
            model.calories != nil &&
            model.proteins != nil &&
            model.fats != nil &&
            model.carbohydrates != nil
        default:
            false
        }
    }
    
    func isValidField(id: Int?) -> Bool? {
        guard let id = id else { return true }
        switch fields()[safe: id] {
        case .nameProduct:
            return !model.name.isEmpty
        case .calories:
            return model.calories != nil
        case .nameMaker:
            return model.brand != nil
        case .country:
            return model.countryId != nil
        case .proteins:
            return model.proteins != nil
        case .fats:
            return model.fats != nil
        case .carbohydrates:
            return model.carbohydrates != nil
        default:
            return nil
        }
    }
    
    func getCreateProduct() -> CreateProduct {
        model
    }
    
    func clearData() {
        model.name = ""
        model.calories = nil
        model.proteins = nil
        model.fats = nil
        model.carbohydrates = nil
        model.barcode = ""
        model.countryId = nil
        model.countryName = ""
        model.brand = nil
    }
    
    func saveData(id: Int, text: String?) {
        switch fields()[safe: id] {
        case .nameProduct:
            model.name = text ?? ""
        case .calories:
            model.calories = Int(text ?? "")
        case .proteins:
            model.proteins = Float(text ?? "")
        case .fats:
            model.fats = Float(text ?? "")
        case .carbohydrates:
            model.carbohydrates = Float(text ?? "")
        case .nutritionalValue:
            model.unit = Int(text ?? "") == .zero ? "g" : "m"
        case .barcode:
            model.barcode = text
        default: break
        }
    }
    
    func saveDataWithId(fieldId: Int, selectId: Int?, text: String?) {
        switch fields()[safe: fieldId] {
        case .typeProduct:
            model.typeId = selectId
            model.type = Int(text ?? "") == .zero ? "home" : "shop"
        case .nutritionalValue:
            model.unitId = selectId
            model.unit = Int(text ?? "") == .zero ? "g" : "ml"
        case .country:
            model.countryId = selectId
            model.countryName = text
        default:
            break
        }
    }
    
    func saveBrand(brand: CreateBrand?) {
        model.brand = brand
    }
   
    func savePublicValue(isPublic: Bool?) {
        model.isPublic = isPublic
    }
    
    func getType() -> RecordingType {
        type
    }
    
    func fields() -> [RecordingFields] {
        switch type {
        case .doneAddProduct:
            return [.nameProduct, .typeProduct, .nameMaker, .country, .barcode, .nutritionalValue, .calories, .proteins, .fats, .carbohydrates, .publicProduct]
        case .personAddProduct:
            return [.nameProduct, .typeProduct, .nutritionalValue, .calories, .proteins, .fats, .carbohydrates]
        default:
            return []
        }
    }
    
    func getTableSections(delegate: InputViewDelegate, id: Int?) -> TableSection {
        var rows = [TableRowRepresentable]()
        fields().forEach {
            switch $0 {
            case .nameProduct:
                rows.append(TableRow<RecordingCell>(viewModel: .init(
                    textViewModel: InputView.ViewModel(
                        id: fields().firstIndex { $0 == .nameProduct } ?? .zero,
                        keyboardType: .default,
                        title: "Название продукта*",
                        text: model.name.isEmpty ? nil : model.name,
                        placeholder: ". . .",
                        validationText: "Введите продукт",
                        delegate: delegate
                    ),
                    isValid: isValidField(id: id) ?? false,
                    tableSection: nil
                )))
            case .calories:
                rows.append(TableRow<RecordingCell>(viewModel: .init(
                    textViewModel: InputView.ViewModel(
                        id: fields().firstIndex { $0 == .calories } ?? .zero,
                        keyboardType: .numberPad,
                        title: "Калорийность, ккал*",
                        text: model.calories == nil ? nil : "\(model.calories ?? .zero)",
                        placeholder: ". . .",
                        validationText: "Введите калорийность продукта",
                        delegate: delegate
                    ),
                    isValid: isValidField(id: id) ?? false,
                    tableSection: nil
                )))
            case .proteins:
                rows.append(TableRow<RecordingCell>(viewModel: .init(
                    textViewModel: InputView.ViewModel(
                        id: fields().firstIndex { $0 == .proteins } ?? .zero,
                        keyboardType: .numberPad,
                        title: "Белки, г*",
                        text: model.proteins == nil ? nil : "\(model.proteins?.clean ?? "")",
                        placeholder: ". . .",
                        delegate: delegate
                    ),
                    isValid: isValidField(id: id) ?? false,
                    tableSection: nil
                )))
            case .fats:
                rows.append(TableRow<RecordingCell>(viewModel: .init(
                    textViewModel: InputView.ViewModel(
                        id: fields().firstIndex { $0 == .fats } ?? .zero,
                        keyboardType: .numberPad,
                        title: "Жиры, г*",
                        text: model.fats == nil ? nil : "\(model.fats?.clean ?? "")",
                        placeholder: ". . .",
                        delegate: delegate
                    ),
                    isValid: isValidField(id: id) ?? false,
                    tableSection: nil
                )))
            case .carbohydrates:
                rows.append(TableRow<RecordingCell>(viewModel: .init(
                    textViewModel: InputView.ViewModel(
                        id: fields().firstIndex { $0 == .carbohydrates } ?? .zero,
                        keyboardType: .numberPad,
                        title: "Углеводы, г*",
                        text: model.carbohydrates == nil ? nil : "\(model.carbohydrates?.clean ?? "")",
                        placeholder: ". . .",
                        delegate: delegate
                    ),
                    isValid: isValidField(id: id) ?? false,
                    tableSection: nil
                )))
            case .nameMaker:
                rows.append(TableRow<RecordingCell>(viewModel: .init(
                    textViewModel: InputView.ViewModel(
                        id: fields().firstIndex { $0 == .nameMaker } ?? .zero,
                        keyboardType: .default,
                        title: "Название производителя*",
                        text: model.brand?.name == nil ? nil : model.brand?.name,
                        placeholder: ". . .",
                        validationText: "Введите производителя",
                        leftViewImage: UIImage(named: "search")?.withTintColor(.lightGray),
                        delegate: delegate
                    ),
                    isValid: isValidField(id: id) ?? false,
                    tableSection: providerDelegate?.getBrands(search: model.brand?.name ?? "")
                )))
            case .country:
                rows.append(TableRow<RecordingCell>(viewModel: .init(
                    textViewModel: InputView.ViewModel(
                        id: fields().firstIndex { $0 == .country } ?? .zero,
                        keyboardType: .default,
                        title: "Cтрана покупки*",
                        text: model.countryName?.isEmpty == true ? nil : model.countryName,
                        placeholder: ". . .",
                        validationText: "Введите страну",
                        rightViewType: .image(image: UIImage(named: "arrowRight")?.withTintColor(.lightGray)),
                        leftViewImage: UIImage(named: "search")?.withTintColor(.lightGray),
                        delegate: delegate,
                        onSelectRightView: {
                            self.providerDelegate?.didTapBrandAndCountryView(type: .country)
                        },
                        isEditingEnabled: false
                    ),
                    isValid: isValidField(id: id) ?? false,
                    tableSection: nil
                )))
            case .barcode:
                rows.append(TableRow<RecordingCell>(viewModel: .init(
                    textViewModel: InputView.ViewModel(
                        id: fields().firstIndex { $0 == .barcode } ?? .zero,
                        keyboardType: .numberPad,
                        title: "Штрих-код",
                        text: model.barcode?.isEmpty == true ? nil : model.barcode,
                        placeholder: ". . .",
                        validationText: "Введите штрих-код",
                        rightViewType: .image(image: UIImage(named: "barcode")),
                        delegate: delegate,
                        onSelectRightView: {
                            self.providerDelegate?.didTapBarcode()
                        }
                    ),
                    isValid: isValidField(id: id) ?? false,
                    tableSection: nil
                )))
            case .nutritionalValue:
                rows.append(TableRow<HorizontalSelectableRecordingCell>(viewModel: .init(
                    field: .nutritionalValue,
                    title: "Расчет пищевой ценности",
                    firstSelectableView: OnboardingSelectableView.ViewModel(id: .zero, title: "100 гр"),
                    secondSelectableView: OnboardingSelectableView.ViewModel(id: 1, title: "100 мл"), 
                    selectedId: model.unitId ?? .zero
                )))
            case .typeProduct:
                rows.append(TableRow<VerticalSelectableRecordingCell>(viewModel: .init(
                    field: .typeProduct,
                    title: "Выберите тип продукции*",
                    selectableViewModels: [
                        OnboardingSelectableView.ViewModel(
                            id: .zero,
                            title: "Собственная (домашняя выпечка, выпечка, выренье и т.п.)"
                        ),
                        OnboardingSelectableView.ViewModel(
                            id: 1,
                            title: "Купленная продукция (магазинная или ресторанная)"
                        )
                    ],
                    selectedId: model.typeId ?? .zero
                )))
            case .publicProduct:
                rows.append(TableRow<RecordingSwitchCell>(viewModel: .init(
                    id: .zero,
                    image: UIImage(named: "public"),
                    title: "Публичный продукт",
                    description: "Публичные продукты видны всем пользователям"
                )))
            default: break
            }
        }
        return TableSection(rows: rows)
    }
}

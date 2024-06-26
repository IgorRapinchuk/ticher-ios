
import UIKit

final class AddProductRecordingProvider: RecordingProtocol {
    
    weak var providerDelegate: RecordingProviderDelegate?
    
    internal var type: RecordingType
    private var nameProduct = String()
    private var typeProduct: Int = .zero
    private var nameMaker = String()
    private var country = String()
    private var barcode = String()
    private var nutritionalValue: Int = .zero
    private var calories = String()
    private var proteins = String()
    private var fats = String()
    private var carbohydrates = String()
    private var isPublic: Int = .zero
    
    init(type: RecordingType) {
        self.type = type
    }
    
    func isSaveButtonEnabled() -> Bool {
        switch type {
        case .doneAddProduct:
            !nameProduct.isEmpty && !calories.isEmpty && !nameMaker.isEmpty && !country.isEmpty && !barcode.isEmpty
        case .personAddProduct:
            !nameProduct.isEmpty && !calories.isEmpty
        default:
            false
        }
    }
    
    func isValidField(id: Int?) -> Bool? {
        guard let id = id else { return true }
        switch fields()[safe: id] {
        case .nameProduct:
            return !nameProduct.isEmpty
        case .calories:
            return !calories.isEmpty
        case .nameMaker:
            return !nameMaker.isEmpty
        case .country:
            return !country.isEmpty
        case .barcode:
            return !barcode.isEmpty
        default:
            return nil
        }
    }
    
    func clearData() {
        nameProduct = ""
        calories = ""
        proteins = ""
        fats = ""
        carbohydrates = ""
    }
    
    func saveData(id: Int, text: String) {
        switch fields()[safe: id] {
        case .nameProduct:
            nameProduct = text
        case .typeProduct:
            typeProduct = Int(text) ?? .zero
        case .calories:
            calories = text
        case .proteins:
            proteins = text
        case .fats:
            fats = text
        case .carbohydrates:
            carbohydrates = text
        case .nameMaker:
            nameMaker = text
        case .country:
            country = text
        case .barcode:
            barcode = text
        case .nutritionalValue:
            nutritionalValue = Int(text) ?? .zero
        case .publicProduct:
            isPublic = Int(text) ?? .zero
        default: break
        }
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
                        text: nameProduct.isEmpty ? nil : nameProduct,
                        placeholder: ". . .",
                        validationText: "Введите продукт",
                        delegate: delegate
                    ),
                    isValid: isValidField(id: id) ?? false
                )))
            case .calories:
                rows.append(TableRow<RecordingCell>(viewModel: .init(
                    textViewModel: InputView.ViewModel(
                        id: fields().firstIndex { $0 == .calories } ?? .zero,
                        keyboardType: .numberPad,
                        title: "Калорийность, ккал*",
                        text: calories.isEmpty ? nil : calories,
                        placeholder: ". . .",
                        validationText: "Введите калорийность продукта",
                        delegate: delegate
                    ),
                    isValid: isValidField(id: id) ?? false
                )))
            case .proteins:
                rows.append(TableRow<RecordingCell>(viewModel: .init(
                    textViewModel: InputView.ViewModel(
                        id: fields().firstIndex { $0 == .proteins } ?? .zero,
                        keyboardType: .numberPad,
                        title: "Белки, г",
                        text: proteins.isEmpty ? nil : proteins,
                        placeholder: ". . .",
                        delegate: delegate
                    ),
                    isValid: isValidField(id: id) ?? false
                )))
            case .fats:
                rows.append(TableRow<RecordingCell>(viewModel: .init(
                    textViewModel: InputView.ViewModel(
                        id: fields().firstIndex { $0 == .fats } ?? .zero,
                        keyboardType: .numberPad,
                        title: "Жиры, г",
                        text: fats.isEmpty ? nil : fats,
                        placeholder: ". . .",
                        delegate: delegate
                    ),
                    isValid: isValidField(id: id) ?? false
                )))
            case .carbohydrates:
                rows.append(TableRow<RecordingCell>(viewModel: .init(
                    textViewModel: InputView.ViewModel(
                        id: fields().firstIndex { $0 == .carbohydrates } ?? .zero,
                        keyboardType: .numberPad,
                        title: "Углеводы, г",
                        text: carbohydrates.isEmpty ? nil : carbohydrates,
                        placeholder: ". . .",
                        delegate: delegate
                    ),
                    isValid: isValidField(id: id) ?? false
                )))
            case .nameMaker:
                rows.append(TableRow<RecordingCell>(viewModel: .init(
                    textViewModel: InputView.ViewModel(
                        id: fields().firstIndex { $0 == .nameMaker } ?? .zero,
                        keyboardType: .default,
                        title: "Название производителя*",
                        text: nameMaker.isEmpty ? nil : nameMaker,
                        placeholder: ". . .",
                        validationText: "Введите производителя",
                        delegate: delegate
                    ),
                    isValid: isValidField(id: id) ?? false
                )))
            case .country:
                rows.append(TableRow<RecordingCell>(viewModel: .init(
                    textViewModel: InputView.ViewModel(
                        id: fields().firstIndex { $0 == .country } ?? .zero,
                        keyboardType: .default,
                        title: "Cтрана покупки*",
                        text: country.isEmpty ? nil : country,
                        placeholder: ". . .",
                        validationText: "Введите страну",
                        leftViewImage: UIImage(named: "search")?.withTintColor(.lightGray),
                        delegate: delegate
                    ),
                    isValid: isValidField(id: id) ?? false
                )))
            case .barcode:
                rows.append(TableRow<RecordingCell>(viewModel: .init(
                    textViewModel: InputView.ViewModel(
                        id: fields().firstIndex { $0 == .barcode } ?? .zero,
                        keyboardType: .numberPad,
                        title: "Штрих-код*",
                        text: barcode.isEmpty ? nil : barcode,
                        placeholder: ". . .",
                        validationText: "Введите штрих-код",
                        delegate: delegate
                    ),
                    isValid: isValidField(id: id) ?? false
                )))
            case .nutritionalValue:
                rows.append(TableRow<HorizontalSelectableRecordingCell>(viewModel: .init(
                    field: .nutritionalValue,
                    title: "Расчет пищевой ценности",
                    firstSelectableView: OnboardingSelectableView.ViewModel(id: .zero, title: "100 гр"),
                    secondSelectableView: OnboardingSelectableView.ViewModel(id: 1, title: "100 мл"), 
                    selectedId: nutritionalValue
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
                            id: .zero,
                            title: "Купленная продукция (магазинная или ресторанная)"
                        )
                    ],
                    selectedId: typeProduct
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

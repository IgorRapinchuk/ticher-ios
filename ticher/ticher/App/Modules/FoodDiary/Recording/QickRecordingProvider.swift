
import UIKit

final class QickRecordingProvider: RecordingProtocol {
    
    weak var providerDelegate: RecordingProviderDelegate?
    
    internal var type: RecordingType
    private var currentDate: Date
    private var eating = String()
    private var nameProduct = String()
    private var calories = String()
    private var proteins = String()
    private var fats = String()
    private var carbohydrates = String()
    
    init(type: RecordingType, currentDate: Date) {
        self.type = type
        self.currentDate = currentDate
    }
    
    func isSaveButtonEnabled() -> Bool {
        type == .quickAddProduct
        ? !eating.isEmpty && !nameProduct.isEmpty && !calories.isEmpty && !proteins.isEmpty && !fats.isEmpty && !carbohydrates.isEmpty
        : !nameProduct.isEmpty && !calories.isEmpty
    }
    
    func isValidField(id: Int?) -> Bool? {
        guard let id = id else { return true }
        switch fields()[safe: id] {
        case .eating:
            return !eating.isEmpty
        case .nameProduct:
            return !nameProduct.isEmpty
        case .calories:
            return !calories.isEmpty
        case .proteins:
            return !proteins.isEmpty
        case .fats:
            return !fats.isEmpty
        case .carbohydrates:
            return !carbohydrates.isEmpty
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
    
    func getQuickRecordData() -> CreateQuickFoodEventRecord {
        CreateQuickFoodEventRecord(
            date: MainDateFormatter.string(from: currentDate, with: .formatyyyyMMdd),
            mealTypeId: (Int(eating) ?? .zero),
            calories: Int(calories) ?? .zero,
            proteins: Int(proteins) ?? .zero,
            fats: Int(fats) ?? .zero,
            carbohydrates: Int(carbohydrates) ?? .zero
        )
    }
    
    func saveData(id: Int, text: String) {
        switch fields()[safe: id] {
        case .eating:
            eating = text
        case .nameProduct:
            nameProduct = text
        case .calories:
            calories = text
        case .proteins:
            proteins = text
        case .fats:
            fats = text
        case .carbohydrates:
            carbohydrates = text
        default:
            break
        }
    }
    
    func getType() -> RecordingType {
        type
    }
    
    func fields() -> [RecordingFields] {
        type == .quickAddProduct
        ? [.eating, .nameProduct, .calories, .proteins, .fats, .carbohydrates]
        : [.nameProduct, .calories, .proteins, .fats, .carbohydrates]
    }
    
    func getTableSections(delegate: InputViewDelegate, id: Int?) -> TableSection {
        var rows = [TableRowRepresentable]()
        fields().forEach {
            switch $0 {
            case .eating:
                rows.append(TableRow<RecordingCell>(viewModel: .init(
                    textViewModel: InputView.ViewModel(
                        id: fields().firstIndex { $0 == .eating } ?? .zero,
                        keyboardType: .default,
                        title: "Прием пищи*",
                        text: eating.isEmpty ? nil : FoodSections(rawValue: Int(eating) ?? .zero)?.getName(),
                        placeholder: ". . .",
                        validationText: "Выберите прием пищи",
                        rightViewType: .image(image: UIImage(named: "arrowRight")?.withTintColor(.lightGray)),
                        delegate: delegate,
                        isEditingEnabled: false
                    ),
                    isValid: isValidField(id: id) ?? true
                )))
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
            default: break
            }
        }
        return TableSection(rows: rows)
    }
}

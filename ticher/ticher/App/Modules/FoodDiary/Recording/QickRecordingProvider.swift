
import UIKit

final class QickRecordingProvider: RecordingProtocol {
    
    weak var providerDelegate: RecordingProviderDelegate?
    
    internal var type: RecordingType
    private var currentDate: Date
    private var model = CreateQuickFoodEventRecord()
    init(type: RecordingType, currentDate: Date, model: CreateQuickFoodEventRecord = CreateQuickFoodEventRecord()) {
        self.type = type
        self.currentDate = currentDate
        self.model = model
        self.model.date = MainDateFormatter.string(from: currentDate, with: .formatyyyyMMdd)
    }
    
    func isSaveButtonEnabled() -> Bool {
        model.mealTypeId != nil &&
        !model.name.isEmpty &&
        model.calories != nil &&
        model.proteins != nil &&
        model.fats != nil &&
        model.carbohydrates != nil
    }
    
    func isValidField(id: Int?) -> Bool? {
        guard let id = id else { return true }
        switch fields()[safe: id] {
        case .eating:
            return model.mealTypeId != nil
        case .nameProduct:
            return !model.name.isEmpty
        case .calories:
            return model.calories != nil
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
    
    func clearData() {
        model.name = ""
        model.calories = nil
        model.proteins = nil
        model.fats = nil
        model.carbohydrates = nil
    }
    
    func getQuickRecordData() -> CreateQuickFoodEventRecord {
        model
    }
    
    func saveData(id: Int, text: String?) {
        switch fields()[safe: id] {
        case .eating:
            model.mealTypeId = Int(text ?? "")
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
                        text: model.mealTypeId == nil ? nil : FoodSections(rawValue: model.mealTypeId ?? .zero)?.getName(),
                        placeholder: ". . .",
                        validationText: "Выберите прием пищи",
                        rightViewType: .image(image: UIImage(named: "arrowRight")?.withTintColor(.lightGray)),
                        delegate: delegate,
                        isEditingEnabled: false
                    ),
                    isValid: isValidField(id: id) ?? true, 
                    tableSection: nil
                )))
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
            default: break
            }
        }
        return TableSection(rows: rows)
    }
}

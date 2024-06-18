
import UIKit

final class QickRecordingProvider: RecordingProtocol {
    
    weak var providerDelegate: RecordingProviderDelegate?

    private var type: RecordingType
    private var eating = String()
    private var nameProduct = String()
    private var calories = String()
    private var proteins = String()
    private var fats = String()
    private var carbohydrates = String()
    
    init(type: RecordingType) {
        self.type = type
    }

    func isSaveButtonEnabled(id: Int) -> Bool {
        !eating.isEmpty && !nameProduct.isEmpty && !calories.isEmpty
    }
    
    func isValidField(id: Int) -> Bool? {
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
        case .none:
            return nil
        }
    }
    
    func clearData() {
        eating = ""
        nameProduct = ""
        calories = ""
        proteins = ""
        fats = ""
        carbohydrates = ""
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
        case .none:
            break
        }
    }
    
    func getType() -> RecordingType {
        type
    }
    
    func fields() -> [RecordingFields] {
        type == .addProduct
        ? [.eating, .nameProduct, .calories, .proteins, .fats, .carbohydrates]
        : [.nameProduct, .calories, .proteins, .fats, .carbohydrates]
    }
    
    func getTableSections(delegate: InputViewDelegate) -> [TableSection] {
        let rows = fields().compactMap {
            switch $0 {
            case .eating:
                TableRow<RecordingCell>(viewModel: .init(textViewModel: InputView.ViewModel(
                    id: fields().firstIndex { $0 == .eating } ?? .zero,
                    keyboardType: .default,
                    title: "Прием пищи*",
                    placeholder: ". . .",
                    validationText: "Выберите прием пищи",
                    rightViewType: .image(image: UIImage(named: "arrowRight")?.withTintColor(.lightGray)),
                    delegate: delegate,
                    onSelectRightView: {
                        
                    },
                    isEditingEnabled: false
                )))
            case .nameProduct:
                TableRow<RecordingCell>(viewModel: .init(textViewModel: InputView.ViewModel(
                    id: fields().firstIndex { $0 == .nameProduct } ?? .zero,
                    keyboardType: .default,
                    title: "Название продукта*",
                    placeholder: ". . .",
                    validationText: "Введите продукт",
                    delegate: delegate
                )))
            case .calories:
                TableRow<RecordingCell>(viewModel: .init(textViewModel: InputView.ViewModel(
                    id: fields().firstIndex { $0 == .calories } ?? .zero,
                    keyboardType: .numberPad,
                    title: "Калорийность, ккал*",
                    placeholder: ". . .",
                    validationText: "Введите калорийность продукта",
                    delegate: delegate
                )))
            case .proteins:
                TableRow<RecordingCell>(viewModel: .init(textViewModel: InputView.ViewModel(
                    id: fields().firstIndex { $0 == .proteins } ?? .zero,
                    keyboardType: .numberPad,
                    title: "Белки, г",
                    placeholder: ". . .",
                    delegate: delegate
                )))
            case .fats:
                TableRow<RecordingCell>(viewModel: .init(textViewModel: InputView.ViewModel(
                    id: fields().firstIndex { $0 == .fats } ?? .zero,
                    keyboardType: .numberPad,
                    title: "Жиры, г",
                    placeholder: ". . .",
                    delegate: delegate
                )))
            case .carbohydrates:
                TableRow<RecordingCell>(viewModel: .init(textViewModel: InputView.ViewModel(
                    id: fields().firstIndex { $0 == .carbohydrates } ?? .zero,
                    keyboardType: .numberPad,
                    title: "Углеводы, г",
                    placeholder: ". . .",
                    delegate: delegate
                )))
            }
        }
        return [TableSection(rows: rows)]
    }
}

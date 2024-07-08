
import UIKit

private extension Grid {
    var space50: CGFloat { 50 }
}

protocol VerticalSelectableRecordingCellEventsRespondable {
    func tapVerticalView(field: RecordingFields?, id: Int)
}

final class VerticalSelectableRecordingCell: UITableViewCell {
    
    private lazy var stackView = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = grid.space12
    }
    
    private lazy var titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 13)
        $0.textAlignment = .left
    }
    
    private lazy var selectableStackView = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = grid.space24
    }
    
    private lazy var firstSelectableView = OnboardingSelectableView()
    
    private lazy var secondSelectableView = OnboardingSelectableView()
    
    private lazy var responder = Weak(firstResponder(of: VerticalSelectableRecordingCellEventsRespondable.self))
    private var field: RecordingFields?
    private var selectedId: Int?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        commonInit()
    }

    required init?(coder: NSCoder) { nil }
    
    private func commonInit() {
        selectionStyle = .none
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        contentView.add(insets: UIEdgeInsets(top: grid.space16, left: .zero, bottom: grid.space2, right: .zero)) {
            stackView.add {
                titleLabel
                selectableStackView.add {
                    firstSelectableView
                    secondSelectableView
                }
            }
        }
    }
    
    private func makeConstraints() {

    }
    
    private func configureStackView(viewModels: [OnboardingSelectableView.ViewModel]) {
        selectableStackView.removeAllArrangedViews()
        viewModels.forEach { model in
            let view = OnboardingSelectableView()
            view.configure(with: model)
            selectableStackView.add { view }
        }
    }
}

// MARK: - Configurable

extension VerticalSelectableRecordingCell: Configurable {
    struct ViewModel {
        let field: RecordingFields
        let title: String
        let selectableViewModels: [OnboardingSelectableView.ViewModel]
        let selectedId: Int
    }
    
    func configure(with viewModel: ViewModel) {
        field = viewModel.field
        selectedId = viewModel.selectedId
        titleLabel.text = viewModel.title
        configureStackView(viewModels: viewModel.selectableViewModels)
        
        let view = selectableStackView.arrangedSubviews[viewModel.selectedId] as? OnboardingSelectableView
        selectableStackView.arrangedSubviews.forEach {
            ($0 as? OnboardingSelectableView)?.setSelected(isSelected: false)
        }
        view?.setSelected(isSelected: true)
    }
}

// MARK: - OnboardingSelectableViewEventsRespondable

extension VerticalSelectableRecordingCell: OnboardingSelectableViewEventsRespondable {
    func tapView(id: Int) {
        selectedId = id
        responder.object?.tapVerticalView(field: field, id: selectedId ?? .zero)
    }
}

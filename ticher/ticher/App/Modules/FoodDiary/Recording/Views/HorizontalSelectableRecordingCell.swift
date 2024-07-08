
import UIKit

private extension Grid {
    var space50: CGFloat { 50 }
}

protocol HorizontalSelectableRecordingCellEventsRespondable {
    func tapHorizontalView(field: RecordingFields?, id: Int)
}

final class HorizontalSelectableRecordingCell: UITableViewCell {
    
    private lazy var stackView = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = grid.space12
    }
    
    private lazy var titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 13)
        $0.textAlignment = .left
    }
    
    private lazy var selectableStackView = UIStackView().then {
        $0.axis = .horizontal
        $0.spacing = grid.space16
        $0.distribution = .fillEqually
    }
    
    private lazy var firstSelectableView = OnboardingSelectableView()
    
    private lazy var secondSelectableView = OnboardingSelectableView()

    private lazy var responder = Weak(firstResponder(of: HorizontalSelectableRecordingCellEventsRespondable.self))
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
}

// MARK: - Configurable

extension HorizontalSelectableRecordingCell: Configurable {
    struct ViewModel {
        let field: RecordingFields
        let title: String
        let firstSelectableView: OnboardingSelectableView.ViewModel
        let secondSelectableView: OnboardingSelectableView.ViewModel
        let selectedId: Int
    }
    
    func configure(with viewModel: ViewModel) {
        field = viewModel.field
        selectedId = viewModel.selectedId
        titleLabel.text = viewModel.title
        firstSelectableView.configure(with: viewModel.firstSelectableView)
        secondSelectableView.configure(with: viewModel.secondSelectableView)
        if viewModel.selectedId == .zero {
            firstSelectableView.setSelected(isSelected: true)
            secondSelectableView.setSelected(isSelected: false)
        } else {
            firstSelectableView.setSelected(isSelected: false)
            secondSelectableView.setSelected(isSelected: true)
        }
    }
}

// MARK: - OnboardingSelectableViewEventsRespondable

extension HorizontalSelectableRecordingCell: OnboardingSelectableViewEventsRespondable {
    func tapView(id: Int) {
        selectedId = id
        responder.object?.tapHorizontalView(field: field, id: selectedId ?? .zero)
    }
}

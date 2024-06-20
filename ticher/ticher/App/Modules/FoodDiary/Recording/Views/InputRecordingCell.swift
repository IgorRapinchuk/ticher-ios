
import UIKit

private extension Grid {
    var space50: CGFloat { 50 }
}

final class InputRecordingCell: UITableViewCell {
    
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
        contentView.add(insets: UIEdgeInsets(top: grid.space8, left: .zero, bottom: grid.space2, right: .zero)) {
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

extension InputRecordingCell: Configurable {
    struct ViewModel {
        let title: String
        let firstSelectableView: OnboardingSelectableView.ViewModel
        let secondSelectableView: OnboardingSelectableView.ViewModel
        let isSelectedId: Int
    }
    
    func configure(with viewModel: ViewModel) {
        titleLabel.text = viewModel.title
        firstSelectableView.configure(with: viewModel.firstSelectableView)
        secondSelectableView.configure(with: viewModel.secondSelectableView)
        if viewModel.isSelectedId == .zero {
            firstSelectableView.setSelected(isSelected: true)
            secondSelectableView.setSelected(isSelected: false)
        } else {
            firstSelectableView.setSelected(isSelected: false)
            secondSelectableView.setSelected(isSelected: true)
        }
    }
}

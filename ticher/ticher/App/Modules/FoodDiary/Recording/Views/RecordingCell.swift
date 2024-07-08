
import UIKit

private extension Grid {
    var space50: CGFloat { 50 }
}

final class RecordingCell: UITableViewCell {
    
    private lazy var textView = InputView()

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
        contentView.add(insets: UIEdgeInsets(top: grid.space12, left: .zero, bottom: .zero, right: .zero)) {
            textView
        }
    }
    
    private func makeConstraints() {

    }
}

// MARK: - Configurable

extension RecordingCell: Configurable {
    struct ViewModel {
        let textViewModel: InputView.ViewModel
        let isValid: Bool
    }
    
    func configure(with viewModel: ViewModel) {
        textView.configure(with: viewModel.textViewModel)
        textView.setupValidation(isValid: viewModel.isValid)
    }
}

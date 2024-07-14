
import UIKit

private extension Grid {
    var space50: CGFloat { 50 }
    var space96: CGFloat { 96 }
}

final class RecordingCell: UITableViewCell {
    
    private lazy var stackView = UIStackView().then {
        $0.backgroundColor = .white
        $0.axis = .vertical
        $0.spacing = grid.space16
    }

    private lazy var textView = InputView()
    
    private lazy var tableView = UITableView().then {
        $0.showsVerticalScrollIndicator = true
        $0.separatorStyle = .none
        $0.backgroundColor = .clear
        $0.keyboardDismissMode = .onDrag
        $0.contentInsetAdjustmentBehavior = .never
        if #available(iOS 15, *) {
            $0.sectionHeaderTopPadding = .zero
        }
    }
    
    private lazy var tableViewDirector = TableViewDirector(tableView: tableView)
    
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
            stackView.add {
                textView
                tableView
            }
        }
    }
    
    private func makeConstraints() {
        tableView.snp.makeConstraints { make in
            make.height.equalTo(grid.space96)
        }
    }
}

// MARK: - Configurable

extension RecordingCell: Configurable {
    struct ViewModel {
        let textViewModel: InputView.ViewModel
        let isValid: Bool
        let tableSection: TableSection?
    }
    
    func configure(with viewModel: ViewModel) {
        textView.configure(with: viewModel.textViewModel)
        textView.setupValidation(isValid: viewModel.isValid)
        tableView.isHidden = viewModel.tableSection == nil || viewModel.tableSection?.rows.isEmpty == true
        if let tableSection = viewModel.tableSection {
            tableViewDirector.update(with: [tableSection])
        }
    }
}

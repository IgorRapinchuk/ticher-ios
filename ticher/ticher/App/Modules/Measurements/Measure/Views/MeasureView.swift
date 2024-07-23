
import UIKit
import SnapKit

private extension Grid {
    var space22: CGFloat { 22 }
    var space40: CGFloat { 40 }
    var space60: CGFloat { 60 }
    var space80: CGFloat { 80 }
    var space260: CGFloat { 260 }
}

// MARK: - Appearance

private extension Appearance {
    var cornerRadius: CGFloat { 24 }
    var imageEdgeInsets: UIEdgeInsets { UIEdgeInsets(top: .zero, left: .zero, bottom: .zero, right: 12) }
}

private extension Constants {
}

protocol MeasureViewEventsRespondable {
}

final class MeasureView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var contentView = UIView().then {
        $0.backgroundColor = .minGray
    }
    
    private lazy var cornerView = UIView().then {
        $0.backgroundColor = .white
        $0.clipsToBounds = true
        $0.layer.cornerRadius = grid.space16
        $0.layer.maskedCorners = [.layerMaxXMaxYCorner, .layerMinXMaxYCorner]
    }
    
    private lazy var progressView = UIStackView().then {
        $0.backgroundColor = .white
        $0.axis = .horizontal
        $0.spacing = grid.space16
        $0.distribution = .fillEqually
    }

    private lazy var tableView = UITableView(frame: .zero, style: .plain).then {
        $0.showsVerticalScrollIndicator = false
        $0.separatorStyle = .none
        $0.backgroundColor = .minGray
        $0.keyboardDismissMode = .onDrag
        $0.contentInset = .init(top: -grid.space20, left: .zero, bottom: grid.space16, right: .zero)
    }
    
    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: MeasureViewEventsRespondable.self))
    private var keyboardHelper: KeyboardHelper?
    private lazy var tableDirector = TableViewDirector(tableView: tableView)
    private var sections: [TableSection]?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
        configureKeyboardHelper()
    }
    
    required init?(coder: NSCoder) { nil }
        
    // MARK: - Private Methods
    
    private func commonInit() {
        backgroundColor = .minGray
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            contentView.add(insets: .zero) {
                cornerView.add(insets: UIEdgeInsets(top: grid.space16, left: grid.space16, bottom: grid.space16, right: grid.space16)) {
                    progressView
                }
            }
            tableView
        }
    }
    
    private func makeConstraints() {
        contentView.snp.makeConstraints { make in
            make.top.equalTo(safeAreaLayoutGuide)
            make.leading.trailing.equalToSuperview()
        }
        
        tableView.snp.makeConstraints { make in
            make.top.equalTo(contentView.snp.bottom)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
        }
    }
    
    private func configureKeyboardHelper() {
        keyboardHelper = KeyboardHelper { [weak self] size, _, _ in
            guard let self  = self else { return }
            self.tableView.contentInset.bottom = size.height > .zero ? size.height - self.grid.space80 : .zero
        }
    }
    
    @objc private func tapContentView() {
        endEditing(true)
    }
    
    private func configureProgressView(models: [MeasureProgressView.ViewModel]) {
        progressView.removeAllArrangedViews()
        models.forEach {
            let view = MeasureProgressView()
            view.configure(with: $0)
            progressView.add { view }
        }
    }
}

// MARK: - Configurable

extension MeasureView: Configurable {
    struct ViewModel {
        let tableSections: [TableSection]
    }
    
    func configure(with viewModel: ViewModel) {
        tableDirector.update(with: viewModel.tableSections, animated: false)
    }
    
    func configureProgress(measureProgress: [MeasureProgressView.ViewModel]) {
        configureProgressView(models: measureProgress)
    }
    
    func updateRows(with viewModel: ViewModel, indexPath: IndexPath) {
        tableDirector.update(with: viewModel.tableSections, indexPath: indexPath)
    }
}




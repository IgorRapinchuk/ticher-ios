
import UIKit

private extension Grid {
    var space22: CGFloat { 22 }
    var space34: CGFloat { 34 }
    var space62: CGFloat { 62 }
    var space46: CGFloat { 46 }
    var space104: CGFloat { 104 }
    var space88: CGFloat { 88 }
    var space96: CGFloat { 96 }
    var space170: CGFloat { 170 }
}

private extension Appearance {
    var versionCornerRadius: CGFloat { 10 }
    var cardCornerRadius: CGFloat { 16 }
}

protocol ChatViewEventsRespondable: AnyObject {
}

final class ChatView: UIView {
    // MARK: - Type
    
    // MARK: - Subviews
    
    private lazy var navigationView = ChatNavigationView()
    
    private lazy var tableView = UITableView().then {
        $0.showsVerticalScrollIndicator = false
        $0.separatorStyle = .none
        $0.backgroundColor = .clear
        $0.keyboardDismissMode = .onDrag
        $0.contentInsetAdjustmentBehavior = .never
        if #available(iOS 15, *) {
            $0.sectionHeaderTopPadding = .zero
        }
    }
    
    private lazy var contentMessageView = UIView().then {
        $0.backgroundColor = .white
    }
    
    private lazy var messageView = MessageInputView()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) { nil }
    
    // MARK: - Private Properties
        
    private lazy var tableViewDirector = TableViewDirector(tableView: tableView)
    private lazy var responder = Weak(firstResponder(of: ChatViewEventsRespondable.self))
    private var keyboardHelper: KeyboardHelper?
    
    // MARK: - Private funcs
    
    private func commonInit() {
        addSubviews()
        makeConstraints()
        configureKeyboardHelper()
    }
    
    private func addSubviews() {
        add {
            navigationView
            tableView
            contentMessageView.add {
                messageView
            }
        }
    }
    
    private func makeConstraints() {
        navigationView.snp.makeConstraints {
            $0.top.equalToSuperview().inset(grid.space24)
            $0.leading.equalToSuperview()
        }
        
        tableView.snp.makeConstraints { make in
            make.top.equalTo(navigationView.snp.bottom)
            make.leading.trailing.equalToSuperview()
        }
        
        contentMessageView.snp.makeConstraints { make in
            make.top.equalTo(tableView.snp.bottom)
            make.bottom.equalTo(safeAreaLayoutGuide)
            make.leading.trailing.equalToSuperview()
        }
        
        messageView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space32)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
            make.bottom.equalToSuperview().inset(grid.space48)
        }
    }
    
    private func configureKeyboardHelper() {
        keyboardHelper = KeyboardHelper { [weak self] size, _, _ in
            guard let self  = self else { return }
            contentMessageView.snp.updateConstraints { make in
                make.bottom.equalTo(self.safeAreaLayoutGuide).inset(size.height)
            }
        }
    }
}

// MARK: - Configurable

extension ChatView: Configurable {
    struct ViewModel {
        let tableSection: [TableSection]
        let navigationViewModel: ChatNavigationView.ViewModel
    }
    
    func configure(with viewModel: ViewModel) {
        tableViewDirector.update(with: viewModel.tableSection, animated: false)
        navigationView.configure(with: viewModel.navigationViewModel)
    }
}

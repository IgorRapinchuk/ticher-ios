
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

protocol ChatNavigationViewEventsRespondable: AnyObject {
    func onBackButtonTapped()
    func onMenuButtonTapped()
}

final class ChatNavigationView: UIView {
    // MARK: - Type
    
    // MARK: - Subviews
    
    private lazy var stackView = UIStackView().then {
        $0.axis = .horizontal
        $0.distribution = .fillProportionally
    }
    
    private lazy var backButton = UIButton().then {
        $0.setImage(UIImage(named: "arrowLeft")?.withTintColor(.lightGray), for: .normal)
        $0.addTarget(self, action: #selector(onBackButtonTapped), for: .touchUpInside)
    }
    
    private lazy var menuButton = UIButton().then {
        $0.setImage(UIImage(named: "menu")?.withTintColor(.lightGray), for: .normal)
        $0.addTarget(self, action: #selector(onMenuButtonTapped), for: .touchUpInside)
    }
    
    private lazy var avatarView = UIImageView().then {
        $0.clipsToBounds = true
        $0.contentMode = .scaleAspectFill
        $0.layer.cornerRadius = 12
    }
    
    private lazy var personStackView = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = grid.space16
    }
    
    private lazy var nameLabel = UILabel().then {
        $0.numberOfLines = .zero
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 14)
    }
    
    private lazy var roleLabel = UILabel().then {
        $0.textColor = .lightGray
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 14)
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .white
        commonInit()
    }
    
    required init?(coder: NSCoder) { nil }
    
    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: ChatNavigationViewEventsRespondable.self))
    private var keyboardHelper: KeyboardHelper?
    
    // MARK: - Private funcs
    
    private func commonInit() {
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            stackView.add {
                backButton
                avatarView
                personStackView.add {
                    nameLabel
                    roleLabel
                }
                menuButton
            }
        }
    }
    
    private func makeConstraints() {
        avatarView.snp.makeConstraints {
            $0.size.equalTo(grid.space46)
        }
        
        backButton.snp.makeConstraints {
            $0.size.equalTo(grid.space24)
        }
        
        menuButton.snp.makeConstraints {
            $0.size.equalTo(grid.space24)
        }
        
        stackView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
    }
    
    @objc private func onBackButtonTapped() {
        responder.object?.onBackButtonTapped()
    }
    
    @objc private func onMenuButtonTapped() {
        responder.object?.onMenuButtonTapped()
    }
}

// MARK: - Configurable

extension ChatNavigationView: Configurable {
    struct ViewModel {
        let image: UIImage
        let name: String
        let role: String
    }
    
    func configure(with viewModel: ViewModel) {
        avatarView.image = viewModel.image
        nameLabel.text = viewModel.name
        roleLabel.text = viewModel.role
    }
}

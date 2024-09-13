
import UIKit
import SnapKit

private extension Grid {
    var space22: CGFloat { 22 }
    var space38: CGFloat { 38 }
    var space40: CGFloat { 40 }
    var space60: CGFloat { 60 }
}

// MARK: - Appearance

private extension Appearance {
    var cornerRadius: CGFloat { 24 }
}

private extension Constants {
}

protocol MaterialsDetailsCommentsViewEventsRespondable {
    func tapLikeView()
    func tapAnswerButton()
    func tapMenuButton()
}

final class MaterialsDetailsCommentsView: UIView {
    // MARK: - Type
    
    enum RoleType {
        case admin
        case curator
    }
    
    // MARK: - Subview Properties
    
    private lazy var avatarView = UIImageView().then {
        $0.layer.cornerRadius = grid.space38 / 2
    }
    
    private lazy var commentStackView = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = grid.space16
    }
    
    private lazy var contentRoleView = UIView()
    
    private lazy var roleView = UIView().then {
        $0.clipsToBounds = true
        $0.layer.cornerRadius = 10
    }
    
    private lazy var roleLabel = UILabel().then {
        $0.numberOfLines = .zero
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 10)
    }
        
    private lazy var nameLabel = UILabel().then {
        $0.numberOfLines = .zero
        $0.textColor = .black
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 15)
    }
    
    private lazy var timeLabel = UILabel().then {
        $0.numberOfLines = .zero
        $0.textColor = .lightGray
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 12)
    }
        
    private lazy var commentLabel = UILabel().then {
        $0.numberOfLines = .zero
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 14)
    }
    
    private lazy var menuView = UIView()
    
    private lazy var likeView = UIView().then {
        $0.layer.cornerRadius = 10
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tapLikeView))
        $0.addGestureRecognizer(tapGesture)
    }
    
    private lazy var likeImageView = UIImageView().then {
        $0.image = UIImage(named: "likeComment")
//        $0.contentMode = .scaleAspectFill
    }
    
    private lazy var likeCountLabel = UILabel().then {
        $0.textColor = .black
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 14)
    }
    
    private lazy var answerButton = UIButton().then {
        $0.addTarget(self, action: #selector(tapAnswerButton), for: .touchUpInside)
        $0.setTitle("Ответить", for: .normal)
        $0.setTitleColor(.lightGray, for: .normal)
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.regular, size: 16)
    }
    
    private lazy var menuButton = UIButton().then {
        $0.addTarget(self, action: #selector(tapMenuButton), for: .touchUpInside)
        $0.setImage(UIImage(named: "menuComment"), for: .normal)
        $0.titleLabel?.textColor = .lightGray
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.regular, size: 16)
    }
    
    private lazy var answerCommentsStackView = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = grid.space16
    }

    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: MaterialsDetailsCommentsViewEventsRespondable.self))
    private var keyboardHelper: KeyboardHelper?
    private var id: Int?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) { nil }
        
    // MARK: - Private Methods
    
    private func commonInit() {
        backgroundColor = .white
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            avatarView
            commentStackView.add {
                contentRoleView.add {
                    roleView.add {
                        roleLabel
                    }
                }
                nameLabel
                timeLabel
                commentLabel
                menuView.add {
                    likeView.add {
                        likeImageView
                        likeCountLabel
                    }
                    answerButton
                    menuButton
                }
                answerCommentsStackView
            }
        }
    }
    
    private func makeConstraints() {
        avatarView.snp.makeConstraints {
            $0.top.equalToSuperview()
            $0.leading.equalToSuperview()
            $0.size.equalTo(grid.space38)
        }
        
        commentStackView.snp.makeConstraints {
            $0.top.bottom.equalToSuperview()
            $0.leading.equalTo(avatarView.snp.trailing).offset(grid.space16)
            $0.trailing.equalToSuperview().inset(grid.space12)
        }
        
        roleView.snp.makeConstraints {
            $0.top.bottom.leading.equalToSuperview()
            $0.height.equalTo(grid.space20)
        }
        
        roleLabel.snp.makeConstraints {
            $0.top.bottom.equalToSuperview()
            $0.leading.trailing.equalToSuperview().inset(grid.space8)
        }
        
        likeView.snp.makeConstraints {
            $0.top.bottom.leading.equalToSuperview()
        }
        
        likeImageView.snp.makeConstraints {
            $0.top.bottom.equalToSuperview().inset(grid.space4)
            $0.leading.equalToSuperview().inset(grid.space8)
            $0.size.equalTo(grid.space14)
        }
        
        likeCountLabel.snp.makeConstraints {
            $0.leading.equalTo(likeImageView.snp.trailing).offset(grid.space8)
            $0.trailing.equalToSuperview().inset(grid.space8)
            $0.centerY.equalToSuperview()
        }
        
        answerButton.snp.makeConstraints {
            $0.top.bottom.equalToSuperview()
            $0.leading.equalTo(likeView.snp.trailing).offset(grid.space16)
        }
        
        menuButton.snp.makeConstraints {
            $0.top.bottom.equalToSuperview()
            $0.leading.equalTo(answerButton.snp.trailing).offset(grid.space16)
        }
        
        commentStackView.setCustomSpacing(grid.space4, after: nameLabel)
        commentStackView.setCustomSpacing(grid.space8, after: contentRoleView)
    }
    
    @objc private func tapLikeView() {
        responder.object?.tapLikeView()
    }
    
    @objc private func tapAnswerButton() {
        responder.object?.tapAnswerButton()
    }
    
    @objc private func tapMenuButton() {
        responder.object?.tapMenuButton()
    }
    
    private func configureAnswerComments(viewModel: [MaterialsDetailsCommentsView.ViewModel]?) {
        answerCommentsStackView.removeAllArrangedViews()
        viewModel?.forEach { model in
            let horizontalStackView = UIStackView().then {
                $0.axis = .horizontal
                $0.spacing = grid.space16
            }
            let dividerView = UIView().then {
                $0.backgroundColor = .lightGray.withAlphaComponent(0.4)
            }
            
            dividerView.snp.makeConstraints { make in
                make.width.equalTo(grid.space2)
            }
            
            let view = MaterialsDetailsCommentsView()
            view.configure(with: model)
            answerCommentsStackView.add {
                horizontalStackView.add { 
                    dividerView
                    view
                }
            }
        }
    }
}

// MARK: - Configurable

extension MaterialsDetailsCommentsView: Configurable {
    struct ViewModel {
        let role: RoleType?
        let avatar: UIImage
        let name: String
        let time: String
        let comment: String
        let isMenuViewHidden: Bool
        let isPressedLike: Bool
        let countLike: Int
        let answerComments: [MaterialsDetailsCommentsView.ViewModel]?
    }
    
    func configure(with viewModel: ViewModel) {
        switch viewModel.role {
        case .admin:
            contentRoleView.isHidden = false
            roleView.backgroundColor = .greenPressed
            roleLabel.text = "Администратор"
        case .curator:
            contentRoleView.isHidden = false
            roleView.backgroundColor = .chat
            roleLabel.text = "Куратор"
        case .none:
            contentRoleView.isHidden = true
        }
        avatarView.image = viewModel.avatar
        nameLabel.text = viewModel.name
        timeLabel.text = viewModel.time
        commentLabel.text = viewModel.comment
        menuView.isHidden = viewModel.isMenuViewHidden
        likeView.backgroundColor = viewModel.isPressedLike ? .violet : .bgGray
        likeCountLabel.textColor = viewModel.isPressedLike ? .white : .black
        likeCountLabel.text = "\(viewModel.countLike)"
        configureAnswerComments(viewModel: viewModel.answerComments)
    }
}





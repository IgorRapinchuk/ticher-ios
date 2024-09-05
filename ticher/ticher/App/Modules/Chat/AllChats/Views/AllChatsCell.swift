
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

final class AllChatsCell: UITableViewCell {
    // MARK: - Type
    
    enum RoleType {
        case admin
        case curator
    }
    
    // MARK: - Subviews
    
    private lazy var avatarView = UIImageView().then {
        $0.clipsToBounds = true
        $0.contentMode = .scaleAspectFill
        $0.layer.cornerRadius = 12
    }
    
    private lazy var stackView = UIStackView().then {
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
    
    private lazy var nameStackView = UIStackView().then {
        $0.axis = .horizontal
        $0.spacing = grid.space8
    }
    
    private lazy var nameLabel = UILabel().then {
        $0.numberOfLines = .zero
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 14)
    }
    
    private lazy var messageLabel = UILabel().then {
        $0.textColor = .lightGray
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 14)
    }
    
    private lazy var dateLabel = UILabel().then {
        $0.textColor = .lightGray
        $0.textAlignment = .right
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 14)
    }
    
    private lazy var countView = UIView().then {
        $0.backgroundColor = .violet
        $0.clipsToBounds = true
        $0.layer.cornerRadius = 11
    }
    
    private lazy var countLabel = UILabel().then {
        $0.textColor = .white
        $0.numberOfLines = .zero
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 10)
    }
    
    private lazy var dividerView = UIView().then {
        $0.backgroundColor = UIColor.bgGray
    }
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        commonInit()
    }

    required init?(coder: NSCoder) { nil }
    
    // MARK: - Private funcs
    
    private func commonInit() {
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        contentView.add {
            avatarView
            stackView.add {
                nameStackView.add {
                    nameLabel
                    contentRoleView.add {
                        roleView.add {
                            roleLabel
                        }
                    }
                }
                messageLabel
            }
            dateLabel
            countView.add {
                countLabel
            }
            dividerView
        }
    }
    
    private func makeConstraints() {
        avatarView.snp.makeConstraints {
            $0.top.bottom.equalToSuperview().inset(grid.space20)
            $0.leading.equalToSuperview().inset(grid.space16)
            $0.size.equalTo(grid.space46)
        }
        
        stackView.snp.makeConstraints {
            $0.top.bottom.equalToSuperview().inset(grid.space20)
            $0.leading.equalTo(avatarView.snp.trailing).offset(grid.space16)
        }
                
        roleView.snp.makeConstraints {
            $0.centerY.equalToSuperview()
            $0.height.equalTo(grid.space20)
        }
        
        roleLabel.snp.makeConstraints {
            $0.top.bottom.equalToSuperview()
            $0.leading.trailing.equalToSuperview().inset(grid.space8)
        }
        
        dateLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space20)
            make.leading.equalTo(stackView.snp.trailing).offset(grid.space16)
            make.trailing.equalToSuperview().inset(grid.space16)
            make.width.greaterThanOrEqualTo(grid.space72)
        }
        
        countView.snp.makeConstraints { make in
            make.top.equalTo(dateLabel.snp.bottom).offset(grid.space8)
            make.trailing.equalToSuperview().inset(grid.space16)
            make.height.equalTo(grid.space22)
            make.width.greaterThanOrEqualTo(grid.space22)
        }
        
        countLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
        dividerView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
            make.height.equalTo(grid.space1)
        }
    }
}

// MARK: - Configurable

extension AllChatsCell: Configurable {
    struct ViewModel {
        let image: UIImage
        let name: String
        let message: String
        let date: String
        let countMessage: String
        let role: RoleType?
    }
    
    func configure(with viewModel: ViewModel) {
        avatarView.image = viewModel.image
        nameLabel.text = viewModel.name
        messageLabel.text = viewModel.message
        dateLabel.text = viewModel.date
        countLabel.text = viewModel.countMessage
        switch viewModel.role {
        case .admin:
            contentRoleView.isHidden = false
            roleView.backgroundColor = .greenPressed
            roleLabel.text = "Администратор"
        case .curator:
            contentRoleView.isHidden = false
            roleView.backgroundColor = .bgGray
            roleLabel.text = "Куратор"
        case .none:
            contentRoleView.isHidden = true
        }
    }
}

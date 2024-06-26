
import UIKit

private extension Grid {
    var space50: CGFloat { 50 }
    var space22: CGFloat { 22 }
}

protocol RecordingSwitchCellEventsRespondable: AnyObject {
    func changeState(isOn: Bool)
}

final class RecordingSwitchCell: UITableViewCell {
    
    // MARK: - Subview Properties
    
    private lazy var containerView = UIView()
    
    private lazy var iconImageView = UIImageView().then {
        $0.layer.cornerRadius = grid.space12
        $0.clipsToBounds = true
    }
        
    private lazy var titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 16)
        $0.numberOfLines = .zero
    }
        
    private lazy var descriptionLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 13)
        $0.textColor = .lightGray
        $0.numberOfLines = .zero
    }
    
    private lazy var switchView = UISwitch().then {
        $0.onTintColor = .greenPressed
        $0.addTarget(self, action: #selector(onSwitchChanged), for: .valueChanged)
    }
    
    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: RecordingSwitchCellEventsRespondable.self))
    private var isChangedToActive = false

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        commonInit()
    }

    required init?(coder: NSCoder) { nil }
    
    private func commonInit() {
        selectionStyle = .none
        containerView.layer.cornerRadius = grid.space16
        containerView.layer.borderColor = UIColor.lightGray.cgColor
        containerView.layer.borderWidth = grid.space05

        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        contentView.add(insets: UIEdgeInsets(top: grid.space24, left: .zero, bottom: .zero, right: .zero)) {
            containerView.add {
                iconImageView
                titleLabel
                descriptionLabel
                switchView
            }
        }
    }
    
    private func makeConstraints() {
        iconImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().inset(grid.space12)
            make.centerY.equalToSuperview()
            make.size.equalTo(grid.space42)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space12)
            make.leading.equalTo(iconImageView.snp.trailing).offset(grid.space12)
        }

        descriptionLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(grid.space4)
            make.bottom.equalToSuperview().inset(grid.space12)
            make.leading.equalTo(iconImageView.snp.trailing).offset(grid.space12)
        }
        
        switchView.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalTo(descriptionLabel.snp.trailing).offset(grid.space12)
            make.trailing.equalToSuperview().inset(grid.space12)
        }
    }
    
    @objc private func onSwitchChanged() {
        isChangedToActive.toggle()
        responder.object?.changeState(isOn: isChangedToActive)
    }
}

// MARK: - Configurable

extension RecordingSwitchCell: Configurable {
    struct ViewModel {
        let id: Int
        let image: UIImage?
        let title: String
        let description: String
    }
    
    func configure(with viewModel: ViewModel) {
        titleLabel.text = viewModel.title
        descriptionLabel.text = viewModel.description
        iconImageView.image = viewModel.image
    }
}


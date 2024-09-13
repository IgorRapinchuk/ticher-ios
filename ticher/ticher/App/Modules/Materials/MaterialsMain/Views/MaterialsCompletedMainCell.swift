
import UIKit

private extension Grid {
    var space34: CGFloat { 34 }
    var space62: CGFloat { 62 }
    var space104: CGFloat { 104 }
    var space88: CGFloat { 88 }
    var space170: CGFloat { 170 }
}

private extension Appearance {
    var versionCornerRadius: CGFloat { 10 }
    var cardCornerRadius: CGFloat { 16 }
}

final class MaterialsCompletedMainCell: UITableViewCell {
    
    // MARK: - Subviews
    
    private lazy var containerView = UIView().then {
        $0.layer.cornerRadius = appearance.cardCornerRadius
        $0.backgroundColor = .bgGray.withAlphaComponent(0.6)
    }
    
    private lazy var image = UIImageView().then {
        $0.clipsToBounds = true
        $0.contentMode = .scaleAspectFill
        $0.layer.cornerRadius = appearance.cardCornerRadius
    }
    
    private lazy var dateView = UIView().then {
        $0.backgroundColor = .chat
        $0.clipsToBounds = true
        $0.layer.cornerRadius = appearance.versionCornerRadius
    }
    
    private lazy var dateLabel = UILabel().then {
        $0.numberOfLines = .zero
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 10)
    }
    
    private lazy var titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 18)
    }
    
    private lazy var descriptionLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 13)
    }
    
    private lazy var periodLabel = UILabel().then {
        $0.textColor = .lightGray
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 13)
    }
    
    private lazy var transitionView = UIView().then {
        $0.clipsToBounds = true
        $0.layer.cornerRadius = grid.space34 / 2
    }
    
    private lazy var transitionImageView = UIImageView().then {
        $0.image = UIImage(named: "arrowTopRight")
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
            containerView.add {
                image
                dateView.add {
                    dateLabel
                }
                titleLabel
                descriptionLabel
                periodLabel
                transitionView.add {
                    transitionImageView
                }
            }
        }
    }
    
    private func makeConstraints() {
        containerView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space4)
            make.bottom.equalToSuperview().inset(grid.space4)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        image.snp.makeConstraints {
            $0.top.equalToSuperview().inset(grid.space16)
            $0.bottom.equalToSuperview().inset(grid.space16)
            $0.leading.equalToSuperview().inset(grid.space16)
            $0.height.equalTo(grid.space104)
            $0.width.equalTo(grid.space88)
        }
        
        dateView.snp.makeConstraints {
            $0.top.equalToSuperview().inset(grid.space16)
            $0.leading.equalTo(image.snp.trailing).offset(grid.space16)
            $0.height.equalTo(grid.space20)
        }
        
        dateLabel.snp.makeConstraints {
            $0.top.bottom.equalToSuperview()
            $0.leading.trailing.equalToSuperview().inset(grid.space8)
        }
        
        titleLabel.snp.makeConstraints {
            $0.top.greaterThanOrEqualToSuperview().inset(grid.space8)
            $0.leading.equalTo(image.snp.trailing).offset(grid.space16)
            $0.trailing.greaterThanOrEqualTo(transitionView.snp.leading).offset(grid.space16)
        }
        
        descriptionLabel.snp.makeConstraints {
            $0.top.equalTo(titleLabel.snp.bottom).offset(grid.space8)
            $0.leading.equalTo(image.snp.trailing).offset(grid.space16)
            $0.trailing.greaterThanOrEqualTo(transitionView.snp.leading).offset(grid.space16)
        }
        
        periodLabel.snp.makeConstraints {
            $0.top.equalTo(descriptionLabel.snp.bottom).offset(grid.space8)
            $0.leading.equalTo(image.snp.trailing).offset(grid.space16)
            $0.trailing.greaterThanOrEqualTo(transitionView.snp.leading).offset(grid.space16)
            $0.bottom.equalToSuperview().inset(grid.space16)
        }
        
        transitionView.snp.makeConstraints {
            $0.bottom.trailing.equalToSuperview().inset(grid.space16)
            $0.size.equalTo(grid.space34)
        }
        
        transitionImageView.snp.makeConstraints {
            $0.center.equalToSuperview()
        }
    }
}

// MARK: - Configurable

extension MaterialsCompletedMainCell: Configurable {
    struct ViewModel {
        let image: UIImage
        let isInactive: Bool
        let dateText: String
        let title: String
        let description: String
        let period: String
    }
    
    func configure(with viewModel: ViewModel) {
        image.image = viewModel.image
        transitionView.backgroundColor = viewModel.isInactive ? .violet.withAlphaComponent(0.12) : .violet
        dateLabel.text = viewModel.dateText
        titleLabel.text = viewModel.title
        descriptionLabel.text = viewModel.description
        periodLabel.text = viewModel.period
    }
}


import UIKit
import SnapKit
import Nuke

private extension Grid {
    var space18: CGFloat { 18 }
    var space23: CGFloat { 23 }
    var space70: CGFloat { 70 }
}

// MARK: - Appearance

private extension Appearance {
    var cornerRadius: CGFloat { 24 }
}
 
final class RegistrationSelectableView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var contentView = UIView().then {
        $0.backgroundColor = .bgGray
        $0.layer.cornerRadius = appearance.cornerRadius
        $0.layer.borderColor = UIColor.violet.cgColor
    }
    
    private lazy var imageView = UIImageView().then {
        $0.clipsToBounds = true
    }
    
    private let titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 18)
        $0.numberOfLines = .zero
    }
    
    private let descriptionLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 13)
        $0.textColor = .darkGray.withAlphaComponent(0.5)
        $0.numberOfLines = .zero
    }
    
    private let checkboxImageView = UIImageView().then {
        $0.image = .init(named: "selectedOff")
    }
    
    var id: Int = .zero
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) { nil } 
    
    // MARK: - Public Methods
    
    func setSelected(isSelected: Bool) {
        if isSelected {
            checkboxImageView.image = .init(named: "selectedOn")
            contentView.layer.borderWidth = grid.space2
        } else {
            checkboxImageView.image = .init(named: "selectedOff")
            contentView.layer.borderWidth = grid.zero
        }
    }
    
    // MARK: - Private Methods
    
    private func commonInit() {
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add(insets: .zero) {
            contentView.add {
                imageView
                titleLabel
                descriptionLabel
                checkboxImageView
            }
        }
    }
    
    private func makeConstraints() {
        imageView.snp.makeConstraints {
            $0.top.equalToSuperview().inset(grid.space20)
            $0.leading.equalToSuperview().inset(grid.space16)
            $0.size.equalTo(grid.space28)
        }
        
        titleLabel.snp.makeConstraints {
            $0.top.equalToSuperview().inset(grid.space20)
            $0.leading.equalTo(imageView.snp.trailing).offset(grid.space14)
            $0.trailing.equalToSuperview().inset(grid.space48)
        }
        
        descriptionLabel.snp.makeConstraints {
            $0.top.equalTo(titleLabel.snp.bottom).offset(grid.space4)
            $0.bottom.equalToSuperview().inset(grid.space20)
            $0.leading.trailing.equalTo(titleLabel)
        }
        
        checkboxImageView.snp.makeConstraints {
            $0.top.equalToSuperview().inset(grid.space20)
            $0.trailing.equalToSuperview().inset(grid.space16)
            $0.size.equalTo(grid.space18)
        }
    }
}

// MARK: - Configurable

extension RegistrationSelectableView: Configurable {
    
    struct ViewModel {
        let id: Int
        var title: String
        var description: String
        var image: UIImage
    }
    
    func configure(with viewModel: ViewModel) {
        id = viewModel.id
        titleLabel.text = viewModel.title
        descriptionLabel.text = viewModel.description
        imageView.image = viewModel.image
    }
}

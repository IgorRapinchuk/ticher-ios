
import UIKit
import SnapKit

private extension Grid {
    var space22: CGFloat { 22 }
    var space40: CGFloat { 40 }
    var space60: CGFloat { 60 }
    var space260: CGFloat { 260 }
}

// MARK: - Appearance

private extension Appearance {
    var cornerRadius: CGFloat { 24 }
}

private extension Constants {
}

protocol ProductNutritionalValueDetailsViewEventsRespondable {
}

final class ProductNutritionalValueDetailsView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var iconImageView = UIImageView().then {
        $0.layer.cornerRadius = grid.space12
        $0.clipsToBounds = true
    }
        
    private lazy var titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 16)
    }
        
    private lazy var caloriesLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 13)
        $0.textColor = .lightGray
    }
    
    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: ProductNutritionalValueDetailsViewEventsRespondable.self))
    private var keyboardHelper: KeyboardHelper?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
        makeConstraints()
    }
    
    required init?(coder: NSCoder) { nil }
        
    // MARK: - Private Methods
    
    private func commonInit() {
        backgroundColor = .bgGray
        layer.cornerRadius = grid.space16
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            iconImageView
            titleLabel
            caloriesLabel
        }
    }
    
    private func makeConstraints() {
        iconImageView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(grid.space6)
            make.leading.equalToSuperview().inset(grid.space6)
            make.size.equalTo(grid.space42)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space6)
            make.leading.equalTo(iconImageView.snp.trailing).offset(grid.space12)
            make.trailing.equalToSuperview().inset(grid.space6)
        }

        caloriesLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(grid.space4)
            make.leading.equalTo(iconImageView.snp.trailing).offset(grid.space12)
            make.trailing.equalToSuperview().inset(grid.space6)
        }
    }    
}

// MARK: - Configurable

extension ProductNutritionalValueDetailsView: Configurable {
    struct ViewModel {
        let id: Int
        let image: UIImage?
        let title: String
        let caloriesTitle: String
    }
    
    func configure(with viewModel: ViewModel) {
        titleLabel.text = viewModel.title
        caloriesLabel.text = viewModel.caloriesTitle
        iconImageView.image = viewModel.image
    }
}




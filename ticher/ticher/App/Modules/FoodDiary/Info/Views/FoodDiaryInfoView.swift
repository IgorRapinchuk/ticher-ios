
import UIKit

// MARK: - Grid

private extension Grid {
    var space18: CGFloat { 18 }
    var space40: CGFloat { 40 }
    var space30: CGFloat { 30 }
}

protocol FoodDiaryInfoViewDelegate: AnyObject {
    func readyTapped()
}

final class FoodDiaryInfoView: UIView {
    weak var delegate: FoodDiaryInfoViewDelegate?

        
    private lazy var imageView = UIImageView().then {
        $0.contentMode = .scaleAspectFill
    }
    
    private lazy var readyButton = BaseButton<VioletButtonStyle>().then {
        $0.addTarget(self, action: #selector(onReadyButtonTapped), for: .touchUpInside)
        $0.setTitle("Понятно", for: .normal)
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.regular, size: 16)
    }
    
    private lazy var titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 20)
        $0.textAlignment = .left
        $0.numberOfLines = .zero
    }
    
    private lazy var descriptionLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 16)
        $0.textAlignment = .left
        $0.numberOfLines = .zero
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) { nil }
    
    private func commonInit() {
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            imageView
            titleLabel
            descriptionLabel
            readyButton
        }
    }
    
    private func makeConstraints() {
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space42)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        descriptionLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(grid.space16)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        imageView.snp.makeConstraints { make in
            make.top.equalTo(descriptionLabel.snp.bottom).offset(grid.space72)
            make.leading.trailing.equalToSuperview().inset(grid.space32)
        }
        
        readyButton.snp.makeConstraints {
            $0.top.equalTo(imageView.snp.bottom).offset(grid.space72)
            $0.bottom.equalToSuperview().inset(grid.space48)
            $0.leading.trailing.equalToSuperview().inset(grid.space16)
        }
    }
    
    @objc private func onReadyButtonTapped() {
        delegate?.readyTapped()
    }
}

// MARK: - Configurable

extension FoodDiaryInfoView: Configurable {
    struct ViewModel {
        let title: String
        let description: String
        let image: UIImage
    }
    
    func configure(with viewModel: ViewModel) {
        titleLabel.text = viewModel.title
        descriptionLabel.text = viewModel.description
        imageView.image = viewModel.image
    }
}

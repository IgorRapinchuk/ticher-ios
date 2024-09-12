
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

protocol StatisticGeneralNutritionalViewEventsRespondable {
}

final class StatisticGeneralNutritionalView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var cornerView = UIView().then {
        $0.layer.cornerRadius = 16
    }
    
    private lazy var stackView = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = grid.space20
    }
    
    private lazy var contentIndicatorView = UIView()
    
    private lazy var cornerIndicatorView = UIView().then {
        $0.backgroundColor = .bgGray
        $0.layer.cornerRadius = 16
    }
    
    private lazy var imageIndicatorView = UIImageView()
       
    private lazy var titleIndicatorLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 12)
    }
    
    private lazy var valueLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 20)
    }
        
    private lazy var resultLabel = UILabel().then {
        $0.numberOfLines = .zero
    }
    
    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: StatisticGeneralNutritionalViewEventsRespondable.self))
    private var keyboardHelper: KeyboardHelper?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
        makeConstraints()
    }
    
    required init?(coder: NSCoder) { nil }
        
    // MARK: - Private Methods
    
    private func commonInit() {
        backgroundColor = .white
        layer.cornerRadius = grid.space16
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            stackView.add {
                contentIndicatorView.add {
                    cornerIndicatorView.add {
                        imageIndicatorView
                        titleIndicatorLabel
                    }
                }
                valueLabel
                resultLabel
            }
        }
    }
    
    private func makeConstraints() {
        cornerIndicatorView.snp.makeConstraints { make in
            make.top.bottom.leading.equalToSuperview()
        }
        
        stackView.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(grid.space16)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        imageIndicatorView.snp.makeConstraints { make in
            make.leading.equalToSuperview().inset(grid.space12)
            make.top.bottom.equalToSuperview().inset(grid.space8)
            make.size.equalTo(grid.space12)
        }

        titleIndicatorLabel.snp.makeConstraints { make in
            make.centerY.equalTo(imageIndicatorView)
            make.leading.equalTo(imageIndicatorView.snp.trailing).offset(grid.space4)
            make.trailing.equalToSuperview().inset(grid.space12)
        }
    }
}

// MARK: - Configurable

extension StatisticGeneralNutritionalView: Configurable {
    struct ViewModel {
        let imageIndicatorView: UIImage
        let titleIndicator: String
        let value: String
        let result: NSAttributedString
    }
    
    func configure(with viewModel: ViewModel) {
        imageIndicatorView.image = viewModel.imageIndicatorView
        titleIndicatorLabel.text = viewModel.titleIndicator
        valueLabel.text = viewModel.value
        resultLabel.attributedText = viewModel.result
    }
}




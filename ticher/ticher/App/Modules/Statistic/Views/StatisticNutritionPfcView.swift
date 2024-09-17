
import UIKit
import SnapKit
import Charts
import SwiftUI

private extension Grid {
    var space22: CGFloat { 22 }
    var space40: CGFloat { 40 }
    var space60: CGFloat { 60 }
    var space80: CGFloat { 80 }
    var space97: CGFloat { 97 }
    var space260: CGFloat { 260 }
}

// MARK: - Appearance

private extension Appearance {
    var cornerRadius: CGFloat { 24 }
    var imageEdgeInsets: UIEdgeInsets { UIEdgeInsets(top: .zero, left: .zero, bottom: .zero, right: 12) }
}

private extension Constants {
}

protocol StatisticNutritionPfcViewEventsRespondable {
}

final class StatisticNutritionPfcView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var imageView = UIImageView()
        
    private lazy var titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 15)
    }
        
    private lazy var contentProgressView = UIView()
    
    private lazy var progressView = UIView().then {
        $0.layer.cornerRadius = grid.space6
        $0.backgroundColor = .white
    }
    
    private lazy var progressLayer = CALayer()
    
    private lazy var descriptionLabel = UILabel()
        
    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: StatisticNutritionPfcViewEventsRespondable.self))
    private var progressValue: CGFloat?
    private var progressColor: UIColor?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
        progressView.layer.addSublayer(progressLayer)
    }
    
    required init?(coder: NSCoder) { nil }
    
    override func layoutSubviews() {
        progressLayer.backgroundColor = progressColor?.cgColor
        progressLayer.cornerRadius = grid.space6
        progressLayer.frame = CGRect(
            x: .zero,
            y: .zero,
            width: (progressValue ?? .zero) * progressView.frame.size.width,
            height: progressView.frame.size.height
        )
    }
        
    // MARK: - Private Methods
    
    
    private func commonInit() {
        backgroundColor = .clear
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            imageView
            titleLabel
            contentProgressView.add(insets: .zero) {
                progressView
            }
            descriptionLabel
        }
    }
    
    private func makeConstraints() {
        imageView.snp.makeConstraints { make in
            make.top.leading.equalToSuperview()
            make.size.equalTo(grid.space16)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.leading.equalTo(imageView.snp.trailing).offset(grid.space8)
            make.trailing.equalToSuperview()
        }
        
        contentProgressView.snp.makeConstraints { make in
            make.top.equalTo(imageView.snp.bottom).offset(grid.space12)
            make.height.equalTo(grid.space8)
            make.leading.trailing.equalToSuperview()
        }
        
        descriptionLabel.snp.makeConstraints { make in
            make.top.equalTo(progressView.snp.bottom).offset(grid.space8)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
        }
    }
}

// MARK: - Configurable

extension StatisticNutritionPfcView: Configurable {
    struct ViewModel {
        let image: UIImage
        let title: String
        let description: NSAttributedString
        let progressValue: CGFloat
        let progressColor: UIColor
    }
    
    func configure(with viewModel: ViewModel) {
        progressValue = viewModel.progressValue
        progressColor = viewModel.progressColor
        titleLabel.text = viewModel.title
        imageView.image = viewModel.image
        descriptionLabel.attributedText = viewModel.description
    }
}




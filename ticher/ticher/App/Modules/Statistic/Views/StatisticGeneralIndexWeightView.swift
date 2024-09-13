
import UIKit
import SnapKit

private extension Grid {
    var space15: CGFloat { 15 }
    var space22: CGFloat { 22 }
    var space30: CGFloat { 30 }
    var space40: CGFloat { 40 }
    var space60: CGFloat { 60 }
    var space80: CGFloat { 80 }
    var space188: CGFloat { 188 }
    var space260: CGFloat { 260 }
}

// MARK: - Appearance

private extension Appearance {
    var cornerRadius: CGFloat { 24 }
    var imageEdgeInsets: UIEdgeInsets { UIEdgeInsets(top: .zero, left: .zero, bottom: .zero, right: 12) }
}

private extension Constants {
}

protocol StatisticGeneralIndexWeightViewEventsRespondable {
}

final class StatisticGeneralIndexWeightView: UIView {
    
    // MARK: - Subview Properties
        
    private lazy var cornerIndicatorView = UIView().then {
        $0.backgroundColor = .bgGray
        $0.layer.cornerRadius = 16
    }
    
    private lazy var imageIndicatorView = UIImageView().then {
        $0.image = UIImage(named: "indexWeight")
    }
       
    private lazy var titleIndicatorLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 12)
        $0.text = "Индекс массы тела"
    }
    
    private lazy var valueLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 20)
    }
    
    private lazy var cornerResultValueLabel = UIView().then {
        $0.layer.cornerRadius = 8
    }
    
    private lazy var resultValueLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 12)
    }
    
    private lazy var contentProgressView = UIView()
    
    private lazy var progressView = UIView().then {
        $0.clipsToBounds = true
        $0.layer.cornerRadius = 6
    }
    
    private lazy var pointView = UIView().then {
        $0.backgroundColor = .white
        $0.layer.cornerRadius = 12
        $0.layer.shadowColor = UIColor.gray.cgColor
        $0.layer.shadowOpacity = 0.3
        $0.layer.shadowOffset = CGSize.zero
        $0.layer.shadowRadius = 6
    }
    
    private lazy var coloredPointView = UIView().then {
        $0.clipsToBounds = true
        $0.layer.cornerRadius = 8
        $0.backgroundColor = UIColor("F2B083")
    }
    
    private lazy var progressValueStackView = UIStackView().then {
        $0.axis = .horizontal
        $0.distribution = .fillEqually
        $0.spacing = 40
    }
    
    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: StatisticGeneralIndexWeightViewEventsRespondable.self))
    private var value: Float = .zero
    private var progressValueModel: [String] = []
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) { nil }
    
    override func layoutSubviews() {
        let inset = ((CGFloat(value) * progressView.bounds.width) / 100) + grid.space16
        pointView.snp.updateConstraints { make in
            make.leading.equalToSuperview().inset(inset)
        }
        setGradientBackground()
    }
        
    // MARK: - Private Methods
    
    private func commonInit() {
        backgroundColor = .white
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            cornerIndicatorView.add {
                imageIndicatorView
                titleIndicatorLabel
            }
            valueLabel
            cornerResultValueLabel.add {
                resultValueLabel
            }
            contentProgressView.add(insets: .zero) {
                progressView
            }
            pointView.add {
                coloredPointView
            }
            progressValueStackView
        }
    }
    
    private func makeConstraints() {
        cornerIndicatorView.snp.makeConstraints { make in
            make.top.leading.equalToSuperview().inset(grid.space16)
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
        
        valueLabel.snp.makeConstraints { make in
            make.top.equalTo(cornerIndicatorView.snp.bottom).offset(grid.space24)
            make.leading.equalToSuperview().inset(grid.space16)
            make.centerY.equalTo(cornerResultValueLabel)
        }
        
        cornerResultValueLabel.snp.makeConstraints { make in
            make.top.equalTo(cornerIndicatorView.snp.bottom).offset(grid.space24)
            make.leading.greaterThanOrEqualTo(valueLabel.snp.trailing)
            make.trailing.equalToSuperview().inset(grid.space16)
        }
        
        resultValueLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(grid.space12)
            make.top.bottom.equalToSuperview().inset(grid.space8)
        }
        
        contentProgressView.snp.makeConstraints { make in
            make.top.equalTo(cornerResultValueLabel.snp.bottom).offset(grid.space24)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
            make.height.equalTo(grid.space12)
        }
        
        pointView.snp.makeConstraints { make in
            make.centerY.equalTo(progressView)
            make.size.equalTo(grid.space24)
            make.leading.equalToSuperview().inset(grid.space16)
        }
        
        coloredPointView.snp.makeConstraints { make in
            make.top.bottom.leading.trailing.equalToSuperview().inset(grid.space4)
        }
        
        progressValueStackView.snp.makeConstraints { make in
            make.top.equalTo(contentProgressView.snp.bottom).offset(grid.space16)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview().inset(grid.space24)
        }
    }
    
    private func setGradientBackground() {
        let color1 = UIColor("B5D5F1").cgColor
        let color2 = UIColor("97DFE4").cgColor
        let color3 = UIColor("AADEB8").cgColor
        let color4 = UIColor("EFB483").cgColor
        let color5 = UIColor("FF8180").cgColor
                    
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [color1, color2, color3, color4, color5]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 0)
        gradientLayer.frame = self.progressView.bounds
        self.progressView.layer.sublayers = nil
        self.progressView.layer.addSublayer(gradientLayer)
    }
    
    private func configureProgressValueStackView(progressValueViewModel: [String]) {
        progressValueStackView.removeAllArrangedViews()
        progressValueViewModel.enumerated().forEach { (index, model) in
            let label = UILabel()
            label.text = model
            label.font = UIFont(font: FontFamily.Geologica.regular, size: 12)
            label.textColor = .lightGray
                label.textAlignment = .center
            progressValueStackView.add { label }
            label.snp.makeConstraints { make in
                make.width.equalTo(40)
            }
        }
    }
}

// MARK: - Configurable

extension StatisticGeneralIndexWeightView: Configurable {
    struct ViewModel {
        let value: Float
        let progressValueModel: [String]
    }
    
    func configure(with viewModel: ViewModel) {
        value = viewModel.value
        
        valueLabel.text = "\(viewModel.value.clean ?? "")"
        resultValueLabel.text = "Нормальный вес"
        resultValueLabel.textColor = UIColor("FF8754")
        cornerResultValueLabel.backgroundColor = UIColor("EACC84").withAlphaComponent(0.3)
        
        configureProgressValueStackView(progressValueViewModel: viewModel.progressValueModel)
    }
}




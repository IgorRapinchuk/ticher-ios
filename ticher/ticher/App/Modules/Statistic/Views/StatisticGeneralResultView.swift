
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

protocol StatisticGeneralResultViewEventsRespondable {
}

final class StatisticGeneralResultView: UIView {
    
    // MARK: - Subview Properties
        
    private lazy var titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 18)
        $0.text = "Результат дня"
    }
    
    private lazy var descriptionLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 13)
        $0.text = "Выполнение рекомендаций"
    }
    
    private lazy var percentLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 40)
    }
    
    private lazy var descrptionPercentLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 13)
        $0.textColor = .lightGray
    }
    
    private lazy var contentProgressStackView = UIView()
    
    private lazy var progressStackView = UIStackView().then {
        $0.distribution = .fillEqually
        $0.axis = .horizontal
        $0.spacing = grid.space4
    }
    
    private lazy var badProgressView = UIView().then {
        $0.clipsToBounds = true
        $0.layer.cornerRadius = grid.space6
        $0.backgroundColor = .bgGray
    }
    
    private lazy var badProgressLayer = CALayer()
    
    private lazy var mediumProgressView = UIView().then {
        $0.clipsToBounds = true
        $0.layer.cornerRadius = grid.space6
        $0.backgroundColor = .bgGray
    }
    
    private lazy var mediumProgressLayer = CALayer()
    
    private lazy var goodProgressView = UIView().then {
        $0.clipsToBounds = true
        $0.layer.cornerRadius = grid.space6
        $0.backgroundColor = .bgGray
    }
    
    private lazy var goodProgressLayer = CALayer()
    
    private lazy var pointView = UIView().then {
        $0.isHidden = true
        $0.backgroundColor = .white
        $0.layer.cornerRadius = 15
        $0.layer.shadowColor = UIColor.gray.cgColor
        $0.layer.shadowOpacity = 0.3
        $0.layer.shadowOffset = CGSize.zero
        $0.layer.shadowRadius = 6
    }
    
    private lazy var coloredPointView = UIView().then {
        $0.clipsToBounds = true
        $0.layer.cornerRadius = 11
    }
    
    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: StatisticGeneralResultViewEventsRespondable.self))
    private var percent: Float = .zero
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
        badProgressView.layer.addSublayer(badProgressLayer)
        mediumProgressView.layer.addSublayer(mediumProgressLayer)
        goodProgressView.layer.addSublayer(goodProgressLayer)
    }
    
    required init?(coder: NSCoder) { nil }
    
    override func layoutSubviews() {
        let inset = (CGFloat(percent) * (progressStackView.bounds.width) / 100)
        
        pointView.snp.updateConstraints { make in
            make.leading.equalToSuperview().inset(inset)
        }
        
        if percent < 100 / 3 {
            badProgressView.backgroundColor = .bgGray
            badProgressLayer.frame = CGRect(
                x: .zero,
                y: .zero,
                width: inset,
                height: badProgressView.frame.size.height
            )
            badProgressLayer.backgroundColor = UIColor("F77F80").cgColor
            coloredPointView.backgroundColor = UIColor("F77F80")
            mediumProgressView.backgroundColor = .bgGray
            goodProgressView.backgroundColor = .bgGray
            descrptionPercentLabel.text = "У вас все получится!"
        } else if percent >= 100 / 3 && percent < 100 * 2 / 3 {
            badProgressView.backgroundColor = UIColor("F77F80")
            mediumProgressView.backgroundColor = .bgGray
            mediumProgressLayer.frame = CGRect(
                x: .zero,
                y: .zero,
                width: inset - badProgressView.bounds.width - grid.space4,
                height: mediumProgressView.frame.size.height
            )
            mediumProgressLayer.backgroundColor = UIColor("FFE073").cgColor
            coloredPointView.backgroundColor = UIColor("FFE073")
            goodProgressView.backgroundColor = .bgGray
            descrptionPercentLabel.text = "Неплохой результат!"
        } else if percent >= 100 * 2 / 3 {
            badProgressView.backgroundColor = UIColor("F77F80")
            mediumProgressView.backgroundColor = UIColor("FFE073")
            goodProgressView.backgroundColor = .bgGray
            goodProgressLayer.frame = CGRect(
                x: .zero,
                y: .zero,
                width: inset - goodProgressView.bounds.width * 2 - grid.space8,
                height: goodProgressView.frame.size.height
            )
            goodProgressLayer.backgroundColor = UIColor("9CE76E").cgColor
            coloredPointView.backgroundColor = UIColor("9CE76E")
            descrptionPercentLabel.text = "Отличный результат"
        }
        guard percent == .zero else { return }
        descrptionPercentLabel.text = "Заполните свои данные"
    }
        
    // MARK: - Private Methods
    
    private func commonInit() {
        backgroundColor = .white
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            titleLabel
            descriptionLabel
            percentLabel
            descrptionPercentLabel
            contentProgressStackView.add {
                progressStackView.add {
                    badProgressView
                    mediumProgressView
                    goodProgressView
                }
            }
            pointView.add {
                coloredPointView
            }
        }
    }
    
    private func makeConstraints() {
        snp.makeConstraints { make in
            make.height.equalTo(grid.space188)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.leading.equalToSuperview().inset(grid.space16)
        }
        
        descriptionLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(grid.space8)
            make.leading.equalToSuperview().inset(grid.space16)
        }
        
        percentLabel.snp.makeConstraints { make in
            make.top.greaterThanOrEqualTo(descriptionLabel.snp.bottom)
            make.leading.equalToSuperview().inset(grid.space16)
            make.bottom.equalTo(descrptionPercentLabel.snp.bottom)
        }
        
        descrptionPercentLabel.snp.makeConstraints { make in
            make.top.greaterThanOrEqualTo(descriptionLabel.snp.bottom)
            make.leading.greaterThanOrEqualTo(percentLabel.snp.trailing)
            make.trailing.equalToSuperview().inset(grid.space16)
        }
        
        contentProgressStackView.snp.makeConstraints { make in
            make.top.equalTo(descrptionPercentLabel.snp.bottom).offset(grid.space8)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview().inset(grid.space16)
            make.height.equalTo(grid.space30)
        }
        
        progressStackView.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(grid.space16)
            make.height.equalTo(grid.space12)
        }
        
        pointView.snp.makeConstraints { make in
            make.centerY.equalTo(contentProgressStackView)
            make.size.equalTo(grid.space30)
            make.leading.equalToSuperview()
        }
        
        coloredPointView.snp.makeConstraints { make in
            make.top.bottom.leading.trailing.equalToSuperview().inset(grid.space4)
        }
    }
}

// MARK: - Configurable

extension StatisticGeneralResultView: Configurable {
    struct ViewModel {
        let percent: Float
    }
    
    func configure(with viewModel: ViewModel) {
        pointView.isHidden = viewModel.percent == .zero
        percent = viewModel.percent
        percentLabel.text = "\(viewModel.percent.clean ?? "")%"
    }
}




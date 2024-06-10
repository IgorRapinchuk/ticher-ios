
import UIKit

private extension Appearance {
    var subtitleNumberOfLines: Int { 3 }
    var successScale: CGFloat { 1.5 }
}

private extension Grid {
    var space50: CGFloat { 50 }
    var space215: CGFloat { 215 }
    var space117: CGFloat { 117 }
    var space18: CGFloat { 18 }
    var space38: CGFloat { 38 }
}

protocol CircularProgressSubheaderEventsRespondable: AnyObject {
}

final class CircularProgressSubheaderView: UIView {
    private lazy var responder = Weak(firstResponder(of: CircularProgressSubheaderEventsRespondable.self))
    
    private let circularView = CircularProgressView(sizeType: .foodMain, isCircleFull: true)
    
    private let iconLoadingImageView = PulsatingGreyView(cornerRadius: 10).then {
        $0.isHidden = true
    }
    private let iconImageView = UIImageView()
    
    private let titleLoadingLabelView = PulsatingGreyView(cornerRadius: 4).then {
        $0.isHidden = true
    }
    
    private let titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 13)
        $0.textAlignment = .center
    }
    
    private let subtitleLoadingLabelView = PulsatingGreyView(cornerRadius: 4).then {
        $0.isHidden = true
    }
    
    private lazy var subtitleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 13)
        $0.textAlignment = .center
    }
        
    private var currentProgress: Float = .zero
    
    private lazy var fadeTransion: CATransition = {
        let transition = CATransition()
        transition.duration = appearance.defaultAnimationDuration
        transition.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        transition.type = .fade
        return transition
    }()
    
    private var viewModel: CircularProgressSubheaderView.ViewModel?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) { nil }
    
    private func commonInit() {
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            circularView.add {
                iconImageView
                iconLoadingImageView
            }
            titleLabel
            titleLoadingLabelView
            subtitleLabel
            subtitleLoadingLabelView
        }
    }
    
    private func makeConstraints() {
        circularView.snp.makeConstraints {
            $0.top.equalToSuperview()
            $0.centerX.equalToSuperview()
            $0.size.equalTo(grid.space72)
        }
        
        iconLoadingImageView.snp.makeConstraints {
            $0.center.equalToSuperview()
            $0.size.equalTo(grid.space20)
        }
        
        iconImageView.snp.makeConstraints {
            $0.center.equalToSuperview()
            $0.size.equalTo(grid.space20)
        }
        
        titleLabel.snp.makeConstraints {
            $0.top.equalTo(circularView.snp.bottom).offset(grid.space12)
            $0.leading.trailing.equalToSuperview()
        }
        
        titleLoadingLabelView.snp.makeConstraints {
            $0.top.equalTo(circularView.snp.bottom).offset(grid.space12)
            $0.leading.trailing.equalToSuperview().inset(grid.space24)
            $0.height.equalTo(grid.space8)
        }
        
        subtitleLabel.snp.makeConstraints {
            $0.top.equalTo(titleLabel.snp.bottom).offset(grid.space8)
            $0.leading.trailing.equalToSuperview()
        }
        
        subtitleLoadingLabelView.snp.makeConstraints {
            $0.top.equalTo(titleLoadingLabelView.snp.bottom).offset(grid.space8)
            $0.leading.trailing.equalToSuperview().inset(grid.space16)
            $0.height.equalTo(grid.space12)
        }
    }
}

// MARK: - Configurable

extension CircularProgressSubheaderView: Configurable {
    
    struct ViewModel {
        let progressColor: UIColor
        let trackColor: UIColor
        let icon: UIImage
        let title: String
        let subtitle: NSAttributedString
        let progress: Float
    }
    
    func configure(with viewModel: ViewModel) {
        circularView.trackColor = viewModel.trackColor
        circularView.progressColor = viewModel.progressColor
        iconImageView.image = viewModel.icon
        titleLabel.text = viewModel.title
        subtitleLabel.attributedText = viewModel.subtitle
        
        circularView.setProgressWithAnimation(duration: 1, value: viewModel.progress, fromValue: currentProgress)
        currentProgress = viewModel.progress
        
        iconImageView.isHidden = false
        titleLabel.isHidden = false
        subtitleLabel.isHidden = false
        stopAnimation(for: [
            iconLoadingImageView,
            titleLoadingLabelView,
            subtitleLoadingLabelView,
        ])
        self.viewModel = viewModel
    }
    
    func setLoadingState() {
        iconImageView.isHidden = true
        titleLabel.isHidden = true
        subtitleLabel.isHidden = true
        circularView.setLoadingState()
        startAnimation(for: [
            iconLoadingImageView,
            titleLoadingLabelView,
            subtitleLoadingLabelView,
        ])
    }
    
    func setLoadingWithProgress(tintColor: UIColor) {
        iconImageView.isHidden = true
        titleLabel.isHidden = true
        subtitleLabel.isHidden = true
        circularView.setLoadingWithProgress(tintColor: tintColor)
        startAnimation(for: [
            iconLoadingImageView,
            titleLoadingLabelView,
            subtitleLoadingLabelView,
        ])
    }
    
    private func startAnimation(for views: [PulsatingGreyView]) {
        layer.add(fadeTransion, forKey: nil)
        views.forEach { view in
            view.isHidden = false
            view.startAnimation()
        }
    }
    
    private func stopAnimation(for views: [PulsatingGreyView]) {
        layer.add(fadeTransion, forKey: nil)
        views.forEach { view in
            view.isHidden = true
            view.stopAnimation()
        }
    }
}

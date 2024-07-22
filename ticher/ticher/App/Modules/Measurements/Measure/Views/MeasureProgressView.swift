
import UIKit
import SnapKit

private extension Grid {
    var space22: CGFloat { 22 }
    var space40: CGFloat { 40 }
    var space60: CGFloat { 60 }
    var space80: CGFloat { 80 }
    var space260: CGFloat { 260 }
}

// MARK: - Appearance

private extension Appearance {
    var cornerRadius: CGFloat { 24 }
    var imageEdgeInsets: UIEdgeInsets { UIEdgeInsets(top: .zero, left: .zero, bottom: .zero, right: 12) }
}

private extension Constants {
}

protocol MeasureProgressViewEventsRespondable {
}

final class MeasureProgressView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var dayLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 13)
        $0.textAlignment = .center
    }
    
    private lazy var progressView = CircularProgressView(sizeType: .measure, isCircleFull: true)
    
    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: MeasureProgressViewEventsRespondable.self))
    
    private var currentProgress: Float = .zero
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
        makeConstraints()
    }
    
    required init?(coder: NSCoder) { nil }
        
    // MARK: - Private Methods
    
    private func commonInit() {
        backgroundColor = .white
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            dayLabel
            progressView
        }
    }
    
    private func makeConstraints() {
        dayLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space24)
            make.leading.trailing.equalToSuperview()
        }
        
        progressView.snp.makeConstraints { make in
            make.top.equalTo(dayLabel.snp.bottom).offset(grid.space8)
            make.bottom.leading.trailing.equalToSuperview()
            make.size.equalTo(grid.space36)
        }
    }
}

// MARK: - Configurable

extension MeasureProgressView: Configurable {
    struct ViewModel {
        let measureProgress: MeasureProgress
    }
    
    func configure(with viewModel: ViewModel) {
        dayLabel.text = viewModel.measureProgress.day
        dayLabel.textColor = viewModel.measureProgress.dayColor
        progressView.trackColor = viewModel.measureProgress.trackColor
        progressView.progressColor = viewModel.measureProgress.progressColor
        
        progressView.setProgressWithAnimation(duration: 1, value: viewModel.measureProgress.progress, fromValue: currentProgress)
        currentProgress = viewModel.measureProgress.progress
    }
    
    func setLoadingState() {
        progressView.setLoadingState()
    }
}




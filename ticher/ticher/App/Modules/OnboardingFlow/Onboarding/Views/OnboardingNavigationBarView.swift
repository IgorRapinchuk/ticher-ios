
import UIKit
import SnapKit

// MARK: - OpenGrid

private extension Grid {
    var space44: CGFloat { 44 }
}

// MARK: - Appearance

private extension Appearance {
    /// Цвет дорожки UIProgressView
    var trackTintColor: UIColor { UIColor(white: 1.0, alpha: 0.5) }
}

// MARK: - Constants

private extension Constants {
    /// Коэффициент, использующийся в вычислениях
    var halfCoefficient: CGFloat { 0.5 }
    /// Первый индекс
    var secondIndex: Int { 1 }
}

protocol OnboardingNavigationBarBarEventsRespondable: AnyObject {
}

/// Вьюшка для навигейшен бара с progressView
final class OnboardingNavigationBarView: UIView {
    // MARK: - Subview Properties

    private lazy var stackView = UIStackView().then {
        $0.axis = .horizontal
    }
    
    private lazy var titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 24)
        $0.textColor = .white
    }
    
    private lazy var progressView = UIProgressView().then {
        $0.progressTintColor = .customGreen
        $0.trackTintColor = .white.withAlphaComponent(0.12)
        $0.layer.masksToBounds = true
        $0.layer.cornerRadius = grid.space6
    }

    private let tabCountLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 15)
        $0.textColor = .white.withAlphaComponent(0.6)
        $0.textAlignment = .right
    }

    // MARK: - Private Properties

    private lazy var responder = Weak(firstResponder(of: OnboardingNavigationBarBarEventsRespondable.self))
    private var tabCount = 0
    private let callThrottler = CallThrottler(seconds: 0.5)


    // MARK: - Init

    override init(frame: CGRect = .zero) {
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder: NSCoder) { nil }

    // MARK: - Private Methods

    private func commonInit() {
        addSubviews()
        makeConstraints()
        roundedProgress()
    }

    private func addSubviews() {
        add {
            stackView.add {
                titleLabel
                tabCountLabel
            }
            progressView
        }
    }

    private func makeConstraints() {
        stackView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
        }
        
        progressView.snp.makeConstraints { make in
            make.top.equalTo(stackView.snp.bottom).offset(grid.space10)
            make.bottom.leading.trailing.equalToSuperview()
            make.height.equalTo(grid.space10)
        }
    }
    
    private func updateProgress(page: Int) {
        guard page != .zero else {
            progressView.setProgress(Float(1) / Float(tabCount), animated: true)
            return
        }
        let pageOverTabCount = Float(page) / Float(tabCount)
        progressView.setProgress(pageOverTabCount, animated: true)
    }

    // MARK: - Private Methods

    private func roundedProgress() {
        let progressLineLayer = progressView.layer.sublayers?[safe: constants.secondIndex]
        progressLineLayer?.cornerRadius = grid.space6

        let progressLineView = progressView.subviews[safe: constants.secondIndex]
        progressLineView?.clipsToBounds = true
    }
    
//    @objc private func didCloseTapped() {
//        callThrottler.throttle { [weak self] in
//            DispatchQueue.main.async {
//                self?.responder.object?.didCloseTapped()
//            }
//        }
//    }
}

// MARK: - Configurable

extension OnboardingNavigationBarView: Configurable {
    struct ViewModel: Hashable, Equatable {
        let title: String
        let tabCountText: String
        let tabCount: Int
        let page: Int
    }

    func configure(with viewModel: ViewModel) {
//        let pageToCheck = viewModel.page - 1 < .zero ? .zero : viewModel.page - 1
        tabCount = viewModel.tabCount
//        roundedProgress()

        titleLabel.text = viewModel.title
        tabCountLabel.text = viewModel.tabCountText
        updateProgress(page: viewModel.page)
    }
}

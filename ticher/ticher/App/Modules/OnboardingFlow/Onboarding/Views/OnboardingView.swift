
import UIKit
import SnapKit

private extension Grid {
    var space22: CGFloat { 22 }
    var space40: CGFloat { 40 }
    var space60: CGFloat { 60 }
}

// MARK: - Appearance

private extension Appearance {
    var cornerRadius: CGFloat { 24 }
}

private extension Constants {
}

protocol OnboardingViewEventsRespondable {
    func onPreviousButtonTap()
    func onContinueButtonTap()
}

final class OnboardingView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var scrollView = UIScrollView().then {
        $0.showsVerticalScrollIndicator = false
        $0.isScrollEnabled = true
        $0.delegate = self
    }
    
    private lazy var containerView = UIView().then {
        $0.backgroundColor = .white
    }
    
    private lazy var headerView = UIImageView().then {
        $0.image = UIImage(named: "onboardingStep1")
        $0.contentMode = .scaleAspectFill
    }
    
    private lazy var progressBar = OnboardingNavigationBarView()
    
    private lazy var contentCornerView = UIView().then {
        $0.backgroundColor = .white
        $0.layer.cornerRadius = appearance.cornerRadius
        $0.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
    }
    
    private lazy var contentScrollView = UIScrollView().then {
        $0.isScrollEnabled = false
        $0.isPagingEnabled = true
        $0.showsHorizontalScrollIndicator = false
        $0.showsVerticalScrollIndicator = false
        $0.delegate = self
    }
    
    private lazy var contentStackView = UIStackView().then {
        $0.axis = .horizontal
        $0.distribution = .fillEqually
    }
    
    private lazy var firstStepView = OnboardingFirstStepView()
    
    private lazy var buttonStackView = UIStackView().then {
        $0.axis = .horizontal
        $0.distribution = .fillEqually
        $0.spacing = 16
    }
    
    private lazy var previousButton = BaseButton<VioletBorderButtonStyle>().then {
        $0.setImage(UIImage(named: "onboardingArrowLeft"), for: .normal)
        $0.addTarget(self, action: #selector(onPreviousButtonTap), for: .touchUpInside)
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
    }

    private lazy var continueButton = BaseButton<VioletButtonStyle>().then {
        $0.setImage(UIImage(named: "onboardingArrowRight"), for: .normal)
        $0.addTarget(self, action: #selector(onContinueButtonTap), for: .touchUpInside)
        $0.isEnabled = false
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
    }

    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: OnboardingViewEventsRespondable.self))
    private var keyboardHelper: KeyboardHelper?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) { nil }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        scrollView.isScrollEnabled = self.scrollView.contentSize.height >= UIScreen.main.bounds.height
    }
        
    // MARK: - Private Methods
    
    private func commonInit() {
        backgroundColor = .white
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tapContentView))
        addGestureRecognizer(tapGesture)
        addSubviews()
        makeConstraints()
        configureKeyboardHelper()
    }
    
    private func addSubviews() {
        add(insets: .zero) {
            scrollView.add {
                containerView.add {
                    headerView.add {
                        progressBar
                    }
                    contentCornerView.add {
                        contentScrollView.add {
                            contentStackView
                        }
                        buttonStackView.add {
                            previousButton
                            continueButton
                        }
                    }
                }
            }
        }
    }
    
    private func makeConstraints() {
        containerView.snp.makeConstraints { make in
            make.top.bottom.leading.trailing.equalToSuperview()
            make.width.equalTo(self)
            make.height.greaterThanOrEqualToSuperview()
        }
        
        headerView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
        }
        
        progressBar.snp.makeConstraints { make in
            make.top.greaterThanOrEqualToSuperview()
            make.bottom.equalToSuperview().inset(grid.space60)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        contentCornerView.snp.makeConstraints { make in
            make.top.equalTo(headerView.snp.bottom).offset(-grid.space22)
            make.bottom.leading.trailing.equalToSuperview()
        }
        
        contentScrollView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space20)
            make.leading.trailing.equalToSuperview()
        }
        
        contentStackView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.height.equalToSuperview()
        }
        
        buttonStackView.snp.makeConstraints { make in
            make.top.equalTo(contentScrollView.snp.bottom).offset(grid.space40)
            make.bottom.equalToSuperview().inset(grid.space40)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
    }
    
    private func configureKeyboardHelper() {
        keyboardHelper = KeyboardHelper { [weak self] size, _, _ in
            guard let self  = self else { return }
            self.scrollView.contentInset.bottom = size.height > .zero ? size.height + self.grid.space32 : .zero
        }
    }
    
    @objc private func onContinueButtonTap() {
        responder.object?.onContinueButtonTap()
    }
    
    @objc private func onPreviousButtonTap() {
        responder.object?.onPreviousButtonTap()
    }
    
    @objc private func tapContentView() {
        endEditing(true)
    }
    
    private func configureContentView(viewModel: [OnboardingSelectableStepView.ViewModel]) {
        contentStackView.removeAllArrangedViews()
        contentStackView.add {
            firstStepView
        }
        firstStepView.snp.makeConstraints { make in
            make.width.equalTo(UIScreen.main.bounds.width)
        }
        viewModel.forEach { model in
            let view = OnboardingSelectableStepView()
            contentStackView.add {
                view
            }
            view.snp.makeConstraints { make in
                make.width.equalTo(UIScreen.main.bounds.width)
            }
            view.configure(with: model)
        }
    }
}

// MARK: - Configurable

extension OnboardingView: Configurable {
    struct ViewModel {
        let selectableViewModel: [OnboardingSelectableStepView.ViewModel]
    }
    
    func configure(with viewModel: ViewModel) {
        configureContentView(viewModel: viewModel.selectableViewModel)
    }
    
    func setGender(_ gender: OnboardingGender) {
        firstStepView.setGender(gender)
    }
    
    func setContinueButtonEnabled(_ isEnabled: Bool) {
        continueButton.isEnabled = isEnabled
    }
    
    func configureProgressBar(headerImage: UIImage, viewModel: OnboardingNavigationBarView.ViewModel) {
        headerView.image = headerImage
        progressBar.configure(with: viewModel)
    }
    
    func setContentOffset(isNext: Bool, page: Int) {
        let point = CGPoint(
            x: bounds.width * CGFloat(page - 1),
            y: .zero
        )
        contentScrollView.setContentOffset(point, animated: true)
        continueButton.isEnabled = !isNext
        previousButton.isEnabled = false
    }
    
    func appendOrRemoveHealthView(isAppend: Bool) {
        if isAppend {
            let view = OnboardingHealthStepView()
            contentStackView.insertArrangedSubview(view, at: 6)
            view.snp.makeConstraints { make in
                make.width.equalTo(UIScreen.main.bounds.width)
            }
        } else {
            guard contentStackView.arrangedSubviews[6] as? OnboardingHealthStepView != nil else { return }
            contentStackView.arrangedSubviews[6].removeFromSuperview()
        }
    }
}

// MARK: - UIScrollViewDelegate

extension OnboardingView: UIScrollViewDelegate {
    func scrollViewDidEndScrollingAnimation(_ scrollView: UIScrollView) {
        previousButton.isEnabled = true
    }
}





import UIKit
import SnapKit

private extension Grid {
    var space22: CGFloat { 22 }
    var space40: CGFloat { 40 }
    var space46: CGFloat { 46 }
}

// MARK: - Appearance

private extension Appearance {
    var cornerRadius: CGFloat { 24 }
}

private extension Constants {
}

protocol OnboardingSelectableStepViewEventsRespondable {
    func selectedPosition(type: OnboardingType?, selectedVariant: Int?)
}

final class OnboardingSelectableStepView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var selectStackView = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = 20
    }
    
    private lazy var titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 20)
        $0.numberOfLines = .zero
    }
    
    private lazy var emptyView = UIView().then {
        $0.backgroundColor = .white
    }

    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: OnboardingSelectableStepViewEventsRespondable.self))
    private var type: OnboardingType?
    private var selectedVariant: Int?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) { nil }
    
    // MARK: - Public Methods
    
    // MARK: - Private Methods
    
    private func commonInit() {
        backgroundColor = .white
        addSubviews()
        makeConstraints()
        endEditing(true)
    }
    
    private func addSubviews() {
        add() {
            titleLabel
            selectStackView
            emptyView
        }
    }
    
    private func makeConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        selectStackView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(grid.space22)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        emptyView.snp.makeConstraints { make in
            make.top.equalTo(selectStackView.snp.bottom)
            make.bottom.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
    }
    
    func setSelected(id: Int) {
        let view = selectStackView.arrangedSubviews[id] as? OnboardingSelectableView
        selectStackView.arrangedSubviews.forEach {
            ($0 as? OnboardingSelectableView)?.setSelected(isSelected: false)
        }
        view?.setSelected(isSelected: true)
    }
}

// MARK: - Configurable

extension OnboardingSelectableStepView: Configurable {
    struct ViewModel {
        let type: OnboardingType
        let title: String
        let selectViewModels: [OnboardingSelectableView.ViewModel]?
    }
    
    func configure(with viewModel: ViewModel) {
        self.type = viewModel.type
        titleLabel.text = viewModel.title
        selectStackView.removeAllArrangedViews()
        viewModel.selectViewModels?.forEach {
            let view = OnboardingSelectableView()
            view.configure(with: OnboardingSelectableView.ViewModel(id: $0.id, title: $0.title))
            selectStackView.addArrangedSubview(view)
        }
    }
}

// MARK: - OnboardingSelectableViewEventsRespondable

extension OnboardingSelectableStepView: OnboardingSelectableViewEventsRespondable {
    func tapView(id: Int) {
        setSelected(id: id)
        responder.object?.selectedPosition(type: type, selectedVariant: id)
    }
}


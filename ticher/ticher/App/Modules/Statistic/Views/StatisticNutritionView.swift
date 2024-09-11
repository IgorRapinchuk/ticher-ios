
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

protocol StatisticNutritionViewEventsRespondable {
}

final class StatisticNutritionView: UIView {
    
    // MARK: - Subview Properties
        
    private lazy var nutritionalLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 18)
        $0.text = "Пищевой дневник"
    }
    
    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: StatisticNutritionViewEventsRespondable.self))
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) { nil }
        
    // MARK: - Private Methods
    
    private func commonInit() {
        backgroundColor = .clear
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            nutritionalLabel
        }
    }
    
    private func makeConstraints() {
        nutritionalLabel.snp.makeConstraints { make in
            make.top.leading.equalTo(safeAreaLayoutGuide)
            make.leading.equalToSuperview().inset(grid.space16)
        }
    }
}

// MARK: - Configurable

extension StatisticNutritionView: Configurable {
    struct ViewModel {
    }
    
    func configure(with viewModel: ViewModel) {
    }
}




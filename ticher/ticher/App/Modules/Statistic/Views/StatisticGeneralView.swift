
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

protocol StatisticGeneralViewEventsRespondable {
}

final class StatisticGeneralView: UIView {
    
    // MARK: - Subview Properties
        
    private lazy var statisticGeneralResultView = StatisticGeneralResultView().then {
        $0.clipsToBounds = true
        $0.layer.cornerRadius = 16
    }
    
    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: StatisticGeneralViewEventsRespondable.self))
    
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
            statisticGeneralResultView
        }
    }
    
    private func makeConstraints() {
        statisticGeneralResultView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space32)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
            make.bottom.equalToSuperview().inset(grid.space2)
        }
    }
}

// MARK: - Configurable

extension StatisticGeneralView: Configurable {
    struct ViewModel {
        let statisticGeneralResultViewModel: StatisticGeneralResultView.ViewModel
    }
    
    func configure(with viewModel: ViewModel) {
        statisticGeneralResultView.configure(with: viewModel.statisticGeneralResultViewModel)
    }
}





import UIKit
import SnapKit

private extension Grid {
    var space22: CGFloat { 22 }
    var space40: CGFloat { 40 }
    var space60: CGFloat { 60 }
    var space260: CGFloat { 260 }
}

// MARK: - Appearance

private extension Appearance {
    var cornerRadius: CGFloat { 24 }
}

private extension Constants {
}

protocol ProductsNavigationViewEventsRespondable {
    func segmentControlTapped(type: ProductsType)
}

final class ProductsNavigationView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var navigationView = CustomNavigationView()
    
    private lazy var segmentControl = MainSegmentControl(items: ["Все", "Мои продукты", "Избранное"]).then {
        $0.addTarget(self, action: #selector(segmentedValueChanged), for: .valueChanged)
        let normalTextAttributes = [
            NSAttributedString.Key.foregroundColor: UIColor.white.withAlphaComponent(0.6),
            NSAttributedString.Key.font: UIFont(font: FontFamily.Geologica.medium, size: 13)
        ]
        $0.setTitleTextAttributes(normalTextAttributes, for:.normal)
        
        let selectedTextAttributes1 = [
            NSAttributedString.Key.foregroundColor: UIColor.black,
            NSAttributedString.Key.font: UIFont(font: FontFamily.Geologica.medium, size: 13)
        ]
        $0.setTitleTextAttributes(selectedTextAttributes1, for:.selected)
    }
    
    // MARK: - Private Properties
        
    private lazy var responder = Weak(firstResponder(of: ProductsNavigationViewEventsRespondable.self))
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
        makeConstraints()
    }
    
    required init?(coder: NSCoder) { nil }
        
    // MARK: - Private Methods
    
    private func commonInit() {
        backgroundColor = .violet
        clipsToBounds = true
        layer.cornerRadius = grid.space16
        layer.maskedCorners = [.layerMaxXMaxYCorner, .layerMinXMaxYCorner]
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            navigationView
            segmentControl
        }
    }
    
    private func makeConstraints() {
        navigationView.snp.makeConstraints { make in
            make.top.equalTo(safeAreaLayoutGuide).inset(grid.space24)
            make.leading.trailing.equalToSuperview()
        }
        
        segmentControl.snp.makeConstraints { make in
            make.top.equalTo(navigationView.snp.bottom).offset(grid.space24)
            make.bottom.equalToSuperview().inset(grid.space8)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
    }
    
    @objc private func segmentedValueChanged() {
        switch ProductsType(rawValue: segmentControl.selectedSegmentIndex) {
        case .all:
            responder.object?.segmentControlTapped(type: .all)
        case .myProducts:
            responder.object?.segmentControlTapped(type: .myProducts)
        case .favourites:
            responder.object?.segmentControlTapped(type: .favourites)
        case .none:
            break
        }
    }
    
}

// MARK: - Configurable

extension ProductsNavigationView: Configurable {
    struct ViewModel {
        var title: String
    }
    
    func configure(with viewModel: ViewModel) {
        navigationView.configure(with: CustomNavigationView.ViewModel(
            title: viewModel.title,
            titleColor: .white,
            backTintColor: .white, 
            isBackButtonHidden: true,
            closeTintColor: .white
        ))
    }
}




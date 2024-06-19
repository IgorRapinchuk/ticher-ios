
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
    func onBackButtonTapped()
    func onCloseButtonTapped()
    func segmentControlTapped(type: ProductsType)
}

final class ProductsNavigationView: UIView {
    
    // MARK: - Subview Properties
    
    private lazy var stackView = UIStackView().then {
        $0.axis = .horizontal
        $0.distribution = .fillProportionally
    }
    
    private var title = UILabel().then {
        $0.textAlignment = .center
        $0.textColor = .white
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 16)
    }
    
    private var backButton = UIButton().then {
        $0.setImage(UIImage(named: "arrowLeft")?.withTintColor(.white), for: .normal)
        $0.addTarget(self, action: #selector(onBackButtonTapped), for: .touchUpInside)
    }
    
    private var closeButton = UIButton().then {
        $0.setImage(UIImage(named: "close")?.withTintColor(.white), for: .normal)
        $0.addTarget(self, action: #selector(onCloseButtonTapped), for: .touchUpInside)
    }
    
    private lazy var segmentControl = MainSegmentControl(items: ["Все", "Мои продукты", "Избранное"]).then {
        $0.addTarget(self, action: #selector(segmentedValueChanged), for: .valueChanged)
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
            stackView.add {
                backButton
                title
                closeButton
            }
            segmentControl
        }
    }
    
    private func makeConstraints() {
        stackView.snp.makeConstraints { make in
            make.top.equalTo(safeAreaLayoutGuide).inset(grid.space24)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        segmentControl.snp.makeConstraints { make in
            make.top.equalTo(stackView.snp.bottom).offset(grid.space24)
            make.bottom.equalToSuperview().inset(grid.space8)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        backButton.snp.makeConstraints { make in
            make.size.equalTo(grid.space24)
        }
        
        closeButton.snp.makeConstraints { make in
            make.size.equalTo(grid.space24)
        }
    }
    
    @objc private func onBackButtonTapped() {
        responder.object?.onBackButtonTapped()
    }
    
    @objc private func onCloseButtonTapped() {
        responder.object?.onCloseButtonTapped()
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
        title.text = viewModel.title
    }
}




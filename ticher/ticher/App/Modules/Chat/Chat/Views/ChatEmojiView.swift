//
//import UIKit
//import SnapKit
//
//private extension Grid {
//    var space22: CGFloat { 22 }
//    var space40: CGFloat { 40 }
//    var space60: CGFloat { 60 }
//}
//
//// MARK: - Appearance
//
//private extension Appearance {
//    var cornerRadius: CGFloat { 24 }
//}
//
//private extension Constants {
//}
//
//protocol MaterialsDetailsInfoViewEventsRespondable {
//}
//
//final class MaterialsDetailsInfoView: UIView {
//    
//    // MARK: - Subview Properties
//    
//    private lazy var contentView = UIView().then {
//        $0.clipsToBounds = true
//        $0.layer.cornerRadius = 16
//        $0.backgroundColor = .greenPressed
//    }
//    
//    private lazy var infoImageView = UIImageView().then {
//        $0.image = UIImage(named: "infoCorner")
//    }
//    
//    private lazy var titleLabel = UILabel().then {
//        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 14)
//    }
//
//    // MARK: - Private Properties
//        
//    private lazy var responder = Weak(firstResponder(of: MaterialsDetailsInfoViewEventsRespondable.self))
//    private var keyboardHelper: KeyboardHelper?
//    private var id: Int?
//    
//    override init(frame: CGRect) {
//        super.init(frame: frame)
//        commonInit()
//    }
//    
//    required init?(coder: NSCoder) { nil }
//        
//    // MARK: - Private Methods
//    
//    private func commonInit() {
//        addSubviews()
//        makeConstraints()
//    }
//    
//    private func addSubviews() {
//        add(insets: .zero) {
//            contentView.add {
//                infoImageView
//                titleLabel
//            }
//        }
//    }
//    
//    private func makeConstraints() {
//        infoImageView.snp.makeConstraints { make in
//            make.leading.equalToSuperview().inset(grid.space32)
//            make.centerY.equalToSuperview()
//            make.size.equalTo(grid.space20)
//        }
//        
//        titleLabel.snp.makeConstraints { make in
//            make.leading.equalTo(infoImageView.snp.trailing).offset(grid.space16)
//            make.trailing.greaterThanOrEqualToSuperview().inset(grid.space16)
//            make.centerY.equalToSuperview()
//        }
//    }
//}
//
//// MARK: - Configurable
//
//extension MaterialsDetailsInfoView: Configurable {
//    struct ViewModel {
//        let title: String
//    }
//    
//    func configure(with viewModel: ViewModel) {
//        titleLabel.text = viewModel.title
//    }
//}
//
//
//
//

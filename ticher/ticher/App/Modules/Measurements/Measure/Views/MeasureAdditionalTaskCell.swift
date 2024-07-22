//
//import UIKit
//
//private extension Grid {
//    var space50: CGFloat { 50 }
//    var space96: CGFloat { 96 }
//}
//
//// MARK: - Appearance
//
//private extension Appearance {
//    var cornerRadius: CGFloat { 24 }
//    var imageEdgeInsets: UIEdgeInsets { UIEdgeInsets(top: .zero, left: .zero, bottom: .zero, right: 12) }
//}
//
//protocol MeasureAdditionalTaskCellEventsRespondable {
//    func onSaveButtonTapped()
//    func onClearButtonTapped()
//}
//
//final class MeasureAdditionalTaskCell: UITableViewCell {
//
//    private lazy var containerView = UIView().then {
//        $0.clipsToBounds = true
//        $0.layer.cornerRadius = grid.space16
//    }
//    
//    private lazy var saveButton = BaseButton<VioletButtonStyle>().then {
//        $0.setImage(UIImage(named: "save"), for: .normal)
//        $0.imageEdgeInsets = appearance.imageEdgeInsets
//        $0.setTitle("Сохранить", for: .normal)
//        $0.addTarget(self, action: #selector(onSaveButtonTapped), for: .touchUpInside)
//        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.regular, size: 16)
//    }
//    
//    private lazy var clearButton = BaseButton<BlackButtonStyle>().then {
//        $0.setImage(UIImage(named: "close16"), for: .normal)
//        $0.imageEdgeInsets = appearance.imageEdgeInsets
//        $0.setTitle("Очистить форму", for: .normal)
//        $0.addTarget(self, action: #selector(onClearButtonTapped), for: .touchUpInside)
//        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.regular, size: 16)
//    }
//    
//    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
//        super.init(style: style, reuseIdentifier: reuseIdentifier)
//        commonInit()
//    }
//
//    required init?(coder: NSCoder) { nil }
//    
//    private lazy var responder = Weak(firstResponder(of: MeasureAdditionalTaskCellEventsRespondable.self))
//    
//    private func commonInit() {
//        selectionStyle = .none
//        addSubviews()
//        makeConstraints()
//    }
//    
//    private func addSubviews() {
//        contentView.add(insets: UIEdgeInsets(top: grid.space16, left: grid.space16, bottom: .zero, right: grid.space16)) {
//            containerView.add {
//                saveButton
//                clearButton
//            }
//        }
//    }
//    
//    private func makeConstraints() {
//        saveButton.snp.makeConstraints { make in
//            make.top.equalToSuperview().inset(grid.space16)
//            make.leading.trailing.equalToSuperview().inset(grid.space16)
//        }
//        
//        clearButton.snp.makeConstraints { make in
//            make.top.equalTo(saveButton.snp.bottom).offset(grid.space16)
//            make.bottom.equalToSuperview().inset(grid.space16)
//            make.leading.trailing.equalToSuperview().inset(grid.space16)
//        }
//    }
//    
//    @objc private func onSaveButtonTapped() {
//        responder.object?.onSaveButtonTapped()
//    }
//
//    @objc private func onClearButtonTapped() {
//        responder.object?.onClearButtonTapped()
//    }
//}
//
//// MARK: - Configurable
//
//extension MeasureAdditionalTaskCell: Configurable {
//    struct ViewModel {
//        let isButtonEnabled: Bool
//    }
//    
//    func configure(with viewModel: ViewModel) {
//        saveButton.isEnabled = viewModel.isButtonEnabled
//    }
//}

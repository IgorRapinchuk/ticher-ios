
import UIKit

private extension Grid {
    var space50: CGFloat { 50 }
    var space96: CGFloat { 96 }
}

protocol MeasureCellEventsRespondable {
    func tapBanner()
    func tapWeight()
    func tapStep()
    func tapTraining()
}

final class MeasureCell: UITableViewCell {
    
    private lazy var containerView = UIView().then {
        $0.backgroundColor = .white
        $0.clipsToBounds = true
        $0.layer.cornerRadius = grid.space16
    }
    
    private lazy var stackView = UIStackView().then {
        $0.backgroundColor = .white
        $0.axis = .vertical
        $0.spacing = grid.space16
    }

    private lazy var bannerView = UIImageView().then {
        $0.image = UIImage(named: "measureBanner")
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tapBanner))
        $0.addGestureRecognizer(tapGesture)
    }
    
    private lazy var titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.semibold, size: 20)
        $0.textAlignment = .left
        $0.numberOfLines = .zero
    }
    
    private lazy var descriptionLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 13)
        $0.textColor = .lightGray
        $0.textAlignment = .left
        $0.numberOfLines = .zero
    }
    
    private lazy var weightInputView = InputView().then {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tapWeight))
        $0.addGestureRecognizer(tapGesture)
    }
    
    private lazy var stepInputView = InputView().then {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tapStep))
        $0.addGestureRecognizer(tapGesture)
    }
    
    private lazy var caloreisInputView = InputView()
    
    private lazy var trainingInputView = InputView().then {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(tapTraining))
        $0.addGestureRecognizer(tapGesture)
    }
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        commonInit()
    }
    
    private lazy var responder = Weak(firstResponder(of: MeasureCellEventsRespondable.self))

    required init?(coder: NSCoder) { nil }
    
    private func commonInit() {
        selectionStyle = .none
        backgroundColor = .minGray
        contentView.backgroundColor = .minGray
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        contentView.add(insets: UIEdgeInsets(top: grid.space16, left: grid.space16, bottom: .zero, right: grid.space16)) {
            containerView.add(insets: UIEdgeInsets(top: grid.space16, left: grid.space16, bottom: grid.space24, right: grid.space16)) {
                stackView.add {
                    bannerView
                    titleLabel
                    descriptionLabel
                    weightInputView
                    stepInputView
                    caloreisInputView
                    trainingInputView
                }
            }
        }
    }
    
    private func makeConstraints() {
    }
    
    @objc private func tapBanner() {
        responder.object?.tapBanner()
    }
    
    @objc private func tapWeight() {
        responder.object?.tapWeight()
    }
    
    @objc private func tapStep() {
        responder.object?.tapStep()
    }
    
    @objc private func tapTraining() {
        responder.object?.tapTraining()
    }
}

// MARK: - Configurable

extension MeasureCell: Configurable {
    struct ViewModel {
        let isShowBanner: Bool
        let title: String
        let description: String
        let weight: InputView.ViewModel
        let step: InputView.ViewModel
        let calories: InputView.ViewModel
        let training: InputView.ViewModel
    }
    
    func configure(with viewModel: ViewModel) {
        bannerView.isHidden = !viewModel.isShowBanner
        titleLabel.text = viewModel.title
        descriptionLabel.text = viewModel.description
        weightInputView.configure(with: viewModel.weight)
        stepInputView.configure(with: viewModel.step)
        caloreisInputView.configure(with: viewModel.calories)
        trainingInputView.configure(with: viewModel.training)
    }
}


import Foundation
import SnapKit
import UIKit

// MARK: - Grid

private extension Grid {
    var space56: CGFloat { 56 }
}

protocol SearchEmptyViewDelegate: AnyObject {
    func onButtonTapped()
}

final class SearchEmptyView: UIView {
    
    weak var delegate: SearchEmptyViewDelegate?
    
    private lazy var stackView = UIStackView().then {
        $0.spacing = grid.space14
        $0.axis = .vertical
    }
    
    private lazy var titleLabel = UILabel().then {
        $0.textColor = .lightGray
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 16)
        $0.numberOfLines = .zero
        $0.textAlignment = .center
    }
    
    private lazy var button = UIButton().then {
        $0.isHidden = true
        $0.setTitleColor(.violet, for: .normal)
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.medium, size: 16)
        $0.addTarget(self, action: #selector(onButtonTapped), for: .touchUpInside)
    }
        
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) { nil }

    private func commonInit() {
        backgroundColor = .white
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            stackView.add {
                titleLabel
                button
            }
        }
    }
    
    private func makeConstraints() {
        stackView.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(grid.space32)
            $0.centerY.equalToSuperview().multipliedBy(0.3)
        }
    }
    
    @objc private func onButtonTapped() {
        delegate?.onButtonTapped()
    }
}


// MARK: - Configurable

extension SearchEmptyView: Configurable {
    struct ViewModel {
        var title: String
        var buttonTitle: String?
    }
    
    func configure(with viewModel: ViewModel) {
        titleLabel.text = viewModel.title
        button.setTitle(viewModel.buttonTitle, for: .normal)
        button.isHidden = viewModel.buttonTitle == nil
    }
}


import UIKit

// MARK: - Grid

private extension Grid {
    var space22: CGFloat { 22 }
    var space34: CGFloat { 34 }
    var space60: CGFloat { 60 }
    var space44: CGFloat { 44 }
}

private extension Appearance {

}

protocol SearchedProductCellEventsRespondable: AnyObject {
    func menuTapped(id: Int)
}

final class SearchedProductCell: UITableViewCell {
    
    private lazy var nameLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 15)
        $0.numberOfLines = .zero
        $0.lineBreakMode = .byWordWrapping
    }
    
    private lazy var caloriesLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 13)
        $0.textColor = .lightGray
        $0.numberOfLines = .zero
    }
        
    private lazy var menuButton = HitButton(insets: UIEdgeInsets(top: -10, left: -10, bottom: -10, right: .zero)).then {
        $0.setImage(UIImage(named: "menu"), for: .normal)
        $0.addTarget(self, action: #selector(menuTapped), for: .touchUpInside)
    }
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        commonInit()
    }

    required init?(coder: NSCoder) { nil }
    
    var id: Int?
    private lazy var responder = Weak(firstResponder(of: SearchedProductCellEventsRespondable.self))
    
    private func commonInit() {
//        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(viewTapped)))
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        contentView.add {
            nameLabel
            caloriesLabel
            menuButton
        }
    }
    
    private func makeConstraints() {
        nameLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space10)
            make.leading.equalToSuperview().inset(grid.space16)
        }
        
        caloriesLabel.snp.makeConstraints { make in
            make.top.equalTo(nameLabel.snp.bottom).offset(grid.space8)
            make.bottom.equalToSuperview().inset(grid.space10)
            make.leading.equalToSuperview().inset(grid.space16)
        }
        
        menuButton.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview().inset(grid.space12)
            make.leading.equalTo(nameLabel.snp.trailing).offset(grid.space16)
            make.size.equalTo(grid.space16)
        }
    }
    
    @objc private func menuTapped() {
        guard
            let id = id
        else { return }
        responder.object?.menuTapped(id: id)
    }
}

// MARK: - Configurable

extension SearchedProductCell: Configurable {
    struct ViewModel {
        let id: Int
        let title: String
        let caloriesTitle: String
        let isMenuButtonHidden: Bool
    }
    
    func configure(with viewModel: ViewModel) {
        id = viewModel.id
        nameLabel.text = viewModel.title
        caloriesLabel.text = viewModel.caloriesTitle
        menuButton.isHidden = viewModel.isMenuButtonHidden
    }

}



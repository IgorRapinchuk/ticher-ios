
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

protocol BrandAndCountrySearchEventsRespondable: AnyObject {
    func tapView(id: Int)
}

final class BrandAndCountrySearchCell: UITableViewCell {
    
    private lazy var nameLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.regular, size: 15)
        $0.numberOfLines = .zero
        $0.lineBreakMode = .byWordWrapping
    }
    
    private lazy var checkboxImageView = UIImageView()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        commonInit()
    }

    required init?(coder: NSCoder) { nil }
    
    var id: Int?
    private lazy var responder = Weak(firstResponder(of: BrandAndCountrySearchEventsRespondable.self))
    
    private func commonInit() {
        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(viewTapped)))
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        contentView.add {
            nameLabel
            checkboxImageView
        }
    }
    
    private func makeConstraints() {
        nameLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space10)
            make.bottom.equalToSuperview().inset(grid.space16)
            make.leading.equalToSuperview().inset(grid.space16)
        }
        
        checkboxImageView.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview().inset(grid.space8)
            make.leading.equalTo(nameLabel.snp.trailing).offset(grid.space16)
        }
    }
    
    @objc private func viewTapped() {
        guard let id = id else { return }
        responder.object?.tapView(id: id)
    }
}

// MARK: - Configurable

extension BrandAndCountrySearchCell: Configurable {
    struct ViewModel {
        let id: Int
        let title: String
        let isSelected: Bool
    }
    
    func configure(with viewModel: ViewModel) {
        id = viewModel.id
        nameLabel.text = viewModel.title
        checkboxImageView.image = viewModel.isSelected ? UIImage(named: "selectedFood") : UIImage()
    }

}



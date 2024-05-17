//
//  CodeTextField.swift
//  FKN
//
//  Created by likosoft on 01.05.2022.
//

import UIKit

private extension Appearance {
    var cornerRadius: CGFloat { 8 }
}

private extension Grid {
    var size: CGSize { CGSize(width: 40, height: 52) }
}

protocol CodeTextFieldDeleteDelegate: AnyObject {
    func didDeleteTapped(sender: UITextField)
}

final class CodeTextField: UITextField {
    weak var deleteDelegate: CodeTextFieldDeleteDelegate?
    
    private lazy var dividerView = UIView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        addSubviews()
        setupDesign()
        makeConstraints()
    }
    
    required init?(coder aDecoder: NSCoder) { nil }
    
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? { return nil }
    
    override func deleteBackward() {
        deleteDelegate?.didDeleteTapped(sender: self)
        super.deleteBackward()
    }
    
    private func addSubviews() {
        add {
            dividerView
        }
    }
    
    private func makeConstraints() {
        snp.makeConstraints {
            $0.size.equalTo(grid.size)
        }
        
        dividerView.snp.makeConstraints { make in
            make.bottom.leading.trailing.equalToSuperview()
            make.height.equalTo(grid.space2)
        }
    }
    
    private func setupDesign() {
        keyboardType = .numberPad
        backgroundColor = .clear
        font = UIFont(font: FontFamily.Geologica.semibold, size: 22)
        textColor = .white
        textAlignment = .center
    }
}

// MARK: - Configurable

extension CodeTextField: Configurable {
    struct ViewModel {
        var dividerBackgroundColor: UIColor
    }
    
    func configure(with viewModel: ViewModel) {
        dividerView.backgroundColor = viewModel.dividerBackgroundColor
    }
}

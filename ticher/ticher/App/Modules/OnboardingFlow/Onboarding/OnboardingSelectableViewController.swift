//
//  OnboardingSelectableViewController.swift
//  FKN
//
//  Created by likosoft on 11.05.22.
//

import Foundation
import UIKit

private extension Grid {
    var space40: CGFloat { 40 }
}

protocol OnboardingSelectableViewControllerDelegate: AnyObject {
    func onSelectButtonTap(id: Int)
}

final class OnboardingSelectableViewController: UIViewController {
    
    private let titleLabel = UILabel().then {
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 18)
        $0.textAlignment = .center
        $0.numberOfLines = .zero
    }
    
    private lazy var checkboxStackView = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = grid.space8
    }
    
    private lazy var selectButton = BaseButton<VioletButtonStyle>().then {
        $0.setTitle("Выбрать", for: .normal)
        $0.addTarget(self, action: #selector(onSelectButtonTap), for: .touchUpInside)
        $0.isEnabled = false
        $0.titleLabel?.font = UIFont(font: FontFamily.Geologica.regular, size: 16)
    }
    
    weak var delegate: OnboardingSelectableViewControllerDelegate?
    private var id: Int?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        commonInit()
    }
    
    private func commonInit() {
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        view.add {
            titleLabel
            checkboxStackView
            selectButton
        }
    }
    
    private func makeConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(grid.space20)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }

        checkboxStackView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(grid.space24)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
        
        selectButton.snp.makeConstraints { make in
            make.top.equalTo(checkboxStackView.snp.bottom).offset(grid.space32)
            make.bottom.equalToSuperview().inset(grid.space40)
            make.leading.trailing.equalToSuperview().inset(grid.space16)
        }
    }
    
    @objc private func onSelectButtonTap() {
        dismiss(animated: true) { [weak self] in
            self?.delegate?.onSelectButtonTap(id: self?.id ?? .zero)
        }
    }
}

// MARK: - Configurable

extension OnboardingSelectableViewController: Configurable {
    struct ViewModel {
        let title: String
        let checkboxViewModels: [OnboardingSelectableView.ViewModel]
    }
    
    func configure(with viewModel: ViewModel) {
        titleLabel.text = viewModel.title
        checkboxStackView.removeAllArrangedViews()
        viewModel.checkboxViewModels.forEach {
            let view = OnboardingSelectableView()
            view.configure(with: OnboardingSelectableView.ViewModel(id: $0.id, title: $0.title))
            checkboxStackView.addArrangedSubview(view)
        }
    }
}

// MARK: - OnboardingSelectableViewEventsRespondable

extension OnboardingSelectableViewController: OnboardingSelectableViewEventsRespondable {
    func tapView(id: Int) {
        self.id = id
        let view = checkboxStackView.arrangedSubviews[id] as? OnboardingSelectableView
        checkboxStackView.arrangedSubviews.forEach {
            ($0 as? OnboardingSelectableView)?.setSelected(isSelected: false)
        }
        view?.setSelected(isSelected: true)
        selectButton.isEnabled = true
    }
}

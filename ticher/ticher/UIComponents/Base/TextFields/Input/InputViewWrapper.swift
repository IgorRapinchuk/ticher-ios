//
//  InputViewWrapper.swift
//  FKN
//
//  Created by Eugeni Lazakovich on 2.03.24.
//

import Foundation
import UIKit

protocol InputViewWrapperEventsRespondable: AnyObject {
    func onEditingChanged(id: Int, customID: String, text: String)
    func onEditingDidEndOnExit()
    func textFieldDidEndEditing(id: Int)
    func textFieldDidBeginEditing(id: Int)
    func onHeightUpdated()
}

extension InputViewWrapperEventsRespondable {
    func textFieldDidEndEditing(id: Int) {}
    func textFieldDidBeginEditing(id: Int) {}
    func onHeightUpdated() {}
    func onEditingDidEndOnExit() {}
}

final class InputViewWrapper: UIView {
    private var customID: String = ""
    
    private(set) lazy var input = InputView()
    private lazy var responder = Weak(firstResponder(of: InputViewWrapperEventsRespondable.self))
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func commonInit() {
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        add {
            input
        }
    }
    
    private func makeConstraints() {
        input.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
}

extension InputViewWrapper: Configurable {
    struct ViewModel {
        let customID: String
        let inputViewModel: InputView.ViewModel
    }
    
    func configure(with viewModel: ViewModel) {
        customID = viewModel.customID
        input.configure(with: InputView.ViewModel(
            id: viewModel.inputViewModel.id,
            keyboardType: viewModel.inputViewModel.keyboardType,
            title: viewModel.inputViewModel.title,
            text: viewModel.inputViewModel.text,
            placeholder: viewModel.inputViewModel.placeholder,
            hintText: viewModel.inputViewModel.hintText,
            validationText: viewModel.inputViewModel.validationText,
            rightViewType: viewModel.inputViewModel.rightViewType,
            isClearButtonNeeded: viewModel.inputViewModel.isClearButtonNeeded,
            leftViewImage: viewModel.inputViewModel.leftViewImage,
            delegate: self,
            isSensitiveInfo: viewModel.inputViewModel.isSensitiveInfo,
            onSelect: viewModel.inputViewModel.onSelect,
            onSelectRightView: viewModel.inputViewModel.onSelectRightView,
            onCheckValidation: viewModel.inputViewModel.onCheckValidation,
            isEditingEnabled: viewModel.inputViewModel.isEditingEnabled,
            isDoneButtonNeeded: viewModel.inputViewModel.isDoneButtonNeeded,
            whiteSpaceCheckingNeeded: viewModel.inputViewModel.whiteSpaceCheckingNeeded,
            customTint: viewModel.inputViewModel.customTint,
            customBorder: viewModel.inputViewModel.customBorder,
            maxCharacters: viewModel.inputViewModel.maxCharacters
        ))
    }
}

extension InputViewWrapper: InputViewDelegate {
    func onEditingChanged(with text: String, id: Int) {
        responder.object?.onEditingChanged(id: id, customID: customID, text: text)
    }
    
    func onEditingDidEndOnExit() {
        responder.object?.onEditingDidEndOnExit()
    }
    
    func textFieldDidEndEditing(id: Int) {
        responder.object?.textFieldDidEndEditing(id: id)
    }
    
    func textFieldDidBeginEditing(id: Int) {
        responder.object?.textFieldDidBeginEditing(id: id)
    }
    
    func onHeightUpdated() {
        responder.object?.onHeightUpdated()
    }
}

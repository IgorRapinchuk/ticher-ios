//
//  LinkActionTextView.swift
//  FKN
//
//  Created by Евгений Король on 03.01.2023.
//

import UIKit

// MARK: - Appearance

private extension Appearance {
    var defaultAlpha: CGFloat { 1.0 }
    var highlightedAlpha: CGFloat { 0.4 }
    var minimumPressDuration: TimeInterval { 0.325 }
}

/// TextView который обрабатывает как обычные link атрибуты и предоставляет нативный интерфейс с превью и Drag'n drop,
/// так и кастомный атрибут internalAction, который позволяет по нажатию на текст выполнять переходы/действия внутри
// приложения
public final class LinkActionTextView: UITextView {
    // MARK: - Types

    public typealias Element = (actionName: NSAttributedString.ActionName, range: NSRange)

    // MARK: - Public Properties

    public var selectionHandler: ((NSAttributedString.ActionName) -> Void)?
    /// Атрибуты, которые применяются к ключу .internalAction
    public var actionTextAttributes: [NSAttributedString.Key: Any] = [:] {
        didSet {
            attributedText = attributedText
        }
    }

    public var baseTextStyle: NSAttributedString?

    override public var attributedText: NSAttributedString! {
        set {
            guard var styledString: NSAttributedString = newValue else {
                super.attributedText = newValue
                return
            }

            if let baseTextStyle = baseTextStyle {
                styledString = baseTextStyle
            }
            styledString = applyActionTextAttributes(for: styledString)
            super.attributedText = styledString
        }
        get { super.attributedText }
    }

    // MARK: - Private Properties

    private var selectedElement: Element?
    private var isSelectionHandlerAvalaible = true

    // MARK: - UITextView

    // Требуется для предотвращения выделения синим фоном в любой ситуации
    override public var selectedTextRange: UITextRange? {
        get { nil }
        set { _ = newValue }
    }

    override public init(frame: CGRect, textContainer: NSTextContainer?) {
        super.init(frame: frame, textContainer: textContainer)
        commonInit()
    }

    @available(*, unavailable) required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override public func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard
            let touch = touches.first,
            onTouch(touch) == false
        else { return }

        super.touchesBegan(touches, with: event)
    }

    override public func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard
            let touch = touches.first,
            onTouch(touch) == false
        else { return }

        super.touchesMoved(touches, with: event)
    }

    override public func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        _ = onTouch(touch)

        super.touchesCancelled(touches, with: event)
    }

    override public func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard
            let touch = touches.first,
            onTouch(touch) == false
        else { return }

        super.touchesEnded(touches, with: event)
    }

    // Отсекаем ненужные жесты, которые используются для выделения текста
    override public func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        if
            let tapGestureRecognizer = gestureRecognizer as? UITapGestureRecognizer,
            tapGestureRecognizer.numberOfTapsRequired == 1 {
            // Обрабатывает нажатия на ссылки
            return super.gestureRecognizerShouldBegin(gestureRecognizer)
        }
        // Разрешает smallDelayRecognizer для ссылок
        // https://stackoverflow.com/questions/46143868/xcode-9-uitextview-links-no-longer-clickable
        if
            let longPressGestureRecognizer = gestureRecognizer as? UILongPressGestureRecognizer,
            // значение используется для различения между 0,12 (smallDelayRecognizer) и 0,5 (textSelectionForce и textLoupe)
            longPressGestureRecognizer.minimumPressDuration < appearance.minimumPressDuration {
            return super.gestureRecognizerShouldBegin(gestureRecognizer)
        }

        // Пробрасываем нажатие для жеста использующегося для превью ссылок
        if String(describing: type(of: gestureRecognizer)) == "_UIRelationshipGestureRecognizer" {
            return super.gestureRecognizerShouldBegin(gestureRecognizer)
        }
        // предотвращение выбора из loupe/magnifier (_UITextSelectionForceGesture), многократного касания и т. д.
        return false
    }

    public func getCurrentElement() -> Element? { selectedElement }

    // MARK: - Private Methods

    private func commonInit() {
        textContainer.lineFragmentPadding = grid.space8
        textContainerInset = .zero
        contentInset = .zero
        backgroundColor = .clear
        isEditable = false
        dataDetectorTypes = [.link]
        isScrollEnabled = false
    }

    private func applyActionTextAttributes(for string: NSAttributedString) -> NSAttributedString {
        let mutableAttributedString = NSMutableAttributedString(attributedString: string)
        string.enumerateAttribute(
            .internalAction,
            in: NSRange(location: .zero, length: string.length),
            options: []
        ) { value, range, _ in
            guard value != nil else { return }
            mutableAttributedString.addAttributes(actionTextAttributes, range: range)
        }
        return NSAttributedString(attributedString: mutableAttributedString)
    }

    // Ловим нажатия на текст и проверяем есть ли там наш кастомный атрибут, если есть,
    // то блокируем вызов супер метода и сами анимируем выделение
    private func onTouch(_ touch: UITouch) -> Bool {
        let location = touch.location(in: self)
        var avoidSuperCall = false

        switch touch.phase {
        case .began, .moved, .regionEntered, .regionMoved:
            if let element = element(at: location) {
                if element.range.location != selectedElement?.range.location || element.range.length != selectedElement?
                    .range.length {
                    updateAttributesWhenSelected(false)
                    selectedElement = element
                    updateAttributesWhenSelected(true)
                }
                avoidSuperCall = true
                isSelectionHandlerAvalaible = true
            } else {
                updateAttributesWhenSelected(false)
                selectedElement = nil
            }
        case .ended, .regionExited:
            guard let element = selectedElement else { return avoidSuperCall }

            DispatchQueue.main.async {
                if self.isSelectionHandlerAvalaible {
                    self.selectionHandler?(element.actionName)
                }
                self.isSelectionHandlerAvalaible = false
                self.updateAttributesWhenSelected(false)
                self.selectedElement = nil
            }
            avoidSuperCall = true
        case .cancelled:
            updateAttributesWhenSelected(false)
            selectedElement = nil
        case .stationary:
            break
        @unknown default:
            break
        }

        return avoidSuperCall
    }

    private func updateAttributesWhenSelected(_ isSelected: Bool) {
        guard let selectedElement = selectedElement else { return }

        let selectedElementAttributes = attributedText
            .attributes(at: selectedElement.range.location, longestEffectiveRange: nil, in: selectedElement.range)
        guard let color = selectedElementAttributes[.foregroundColor] as? UIColor else { return }
        let attributes = NSMutableAttributedString(attributedString: attributedText)

        if isSelected {
            attributes.addAttributes(
                [.foregroundColor: color.withAlphaComponent(appearance.highlightedAlpha)],
                range: selectedElement.range
            )
        } else {
            attributes.addAttributes(
                [.foregroundColor: color.withAlphaComponent(appearance.defaultAlpha)],
                range: selectedElement.range
            )
        }
        attributedText = attributes
        setNeedsDisplay()
    }

    private func element(at point: CGPoint) -> Element? {
        guard textStorage.length > 0 else { return nil }
        let location = CGPoint(x: point.x - textContainerInset.left, y: point.y - textContainerInset.top)

        let charIndex = layoutManager.glyphIndex(for: location, in: textContainer)
        guard charIndex < textStorage.length else { return nil }
        var range = NSRange()
        if let linkAction = attributedText.attribute(
            NSAttributedString.Key.internalAction,
            at: charIndex,
            effectiveRange: &range
        ) as? NSAttributedString.ActionName {
            return (linkAction, range)
        } else {
            return nil
        }
    }
}

extension LinkActionTextView: ViewConfigurable {
    public typealias ViewModel = NSAttributedString

    public func configure(with viewModel: ViewModel) {
        attributedText = viewModel
    }
}

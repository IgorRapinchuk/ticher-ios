//
//  UIView+Shadow.swift
//  Prinston
//
//  Created by LikoSoft on 18.04.2021.
//

import UIKit

struct Constant {}

// MARK: - Constant

private extension Constant {
    /// Сдвиг у принятой в проекте по умолчанию тени
    static let defaultShadowOffset: CGPoint = .init(x: 0, y: 1)
    /// Сдвиг у верхней тени
    static let topShadowOffset: CGPoint = .init(x: 0, y: -1)
    /// Сдвиг у нижней тени
    static let bottomShadowOffset: CGPoint = .init(x: 0, y: 3)
    /// Прозрачность у принятой в проекте по умолчанию тени
    static let defaultShadowOpacity: Float = 0.07
    /// Прозрачность у остальных теней
    static let projectShadowOpacity: Float = 1
    /// Используемая по умолчанию длинна _хвоста_ тени
    static let projectShadowBlur: Float = 6
    static let bottomProjectShadowBlur: Float = 8
    /// Пропорция конвертации из _размытия_ в _радиус_ тени
    static let blurToRadiusRate: Float = 1 / 2
    /// Базовый цвет всех теней в проекте
    static let projectShadowColor = UIColor.black
    static let bottomProjectShadowColor = UIColor.lightGray
}

/// Расширение для работы с тенью
extension UIView {
    /// Объект конфигурации тени у `UIView` элементов
    struct ShadowAppearance {
        /// Цвет тени
        let color: UIColor
        /// Прозрачность тени
        let alpha: Float
        /// Сдвиг тени
        let offset: CGPoint
        /// Длинна _хвоста_ тени
        let blur: Float
        /// Ширина размытия тени
        let spread: Float

        /// Конструктор
        ///
        /// - Parameters:
        ///     - color: Цвет тени
        ///     - alpha: Прозрачность тени
        ///     - offset: Сдвиг тени
        ///     - blur: Длинна _хвоста_ тени
        ///     - spread: Ширина размытия тени
        init(color: UIColor, alpha: Float, offset: CGPoint, blur: Float, spread: Float) {
            self.color = color
            self.alpha = alpha
            self.offset = offset
            self.blur = blur
            self.spread = spread
        }

        /// Конфигурация для тени, принятой в проекте по-умолчанию
        static let `default` = ShadowAppearance(
            color: Constant.projectShadowColor,
            alpha: Constant.defaultShadowOpacity,
            offset: Constant.defaultShadowOffset,
            blur: Constant.projectShadowBlur,
            spread: .zero
        )

        /// Конфигурация для тени сверху объекта
        static let top = ShadowAppearance(
            color: Constant.projectShadowColor,
            alpha: Constant.projectShadowOpacity,
            offset: Constant.topShadowOffset,
            blur: Constant.projectShadowBlur,
            spread: .zero
        )

        /// Конфигурация для тени снизу объекта
        static let bottom = ShadowAppearance(
            color: Constant.bottomProjectShadowColor,
            alpha: Constant.projectShadowOpacity,
            offset: Constant.bottomShadowOffset,
            blur: Constant.bottomProjectShadowBlur,
            spread: .zero
        )

        /// Конфигурация для отсутствия тени
        static let none = ShadowAppearance(
            color: .clear,
            alpha: .zero,
            offset: .zero,
            blur: .zero,
            spread: .zero
        )
    }

    /// Применить тень с заданой формой и конфигурацией к текущему _backing_-слою
    ///
    /// - Parameters:
    ///     - path: Кривая определяющая форму тени
    ///     - appearance: Объект конфигурации тени
    func applyZeplinShadow(with path: UIBezierPath, appearance: UIView.ShadowAppearance) {
        layer.shadowColor = appearance.color.cgColor
        layer.shadowOpacity = appearance.alpha
        layer.shadowOffset = CGSize(width: appearance.offset.x, height: appearance.offset.y)
        layer.shadowRadius = CGFloat(appearance.blur * Constant.blurToRadiusRate)
        layer.masksToBounds = false
        if appearance.spread == .zero {
            layer.shadowPath = path.cgPath
        } else {
            let dx = CGFloat(-appearance.spread)
            let rect = bounds.insetBy(dx: dx, dy: dx)
            let translation = CGAffineTransform(transformFrom: path.bounds, to: rect)
            path.apply(translation)
            layer.shadowPath = UIBezierPath(rect: rect).cgPath
        }
    }

    /// Применить тень с формой по умолчанию к текущему _backing_-слою
    ///
    /// - Parameters:
    ///     - appearance: Объект конфигурации тени
    func applyShadowToLayer(_ appearance: ShadowAppearance) {
        layer.shadowColor = appearance.color.cgColor
        layer.shadowOpacity = appearance.alpha
        layer.shadowOffset = CGSize(width: appearance.offset.x, height: appearance.offset.y)
        layer.shadowRadius = CGFloat(appearance.blur * Constant.blurToRadiusRate)
    }

    /// Получить `CALayer` с закругленными углами и тенью соответствующей закруглению
    ///
    /// - Parameters:
    ///     - aRect: Размер создаваемого слоя
    ///     - fillColor: Цвет заполнения _backing_-слоя
    ///     - rectCornerRadius: Радиус каждого угла
    ///     - corners: Углы которые требуется скруглить
    ///     - appearance: Объект конфигурации тени
    ///
    /// - Returns: _CA_-слой с тенью и закруглениями
    static func makeRoundedShadowLayer(
        for aRect: CGRect,
        with fillColor: UIColor?,
        with rectCornerRadius: CGSize,
        having corners: UIRectCorner,
        and appearance: ShadowAppearance
    ) -> CALayer {
        let shadowLayer = CAShapeLayer()

        shadowLayer.path = UIBezierPath(
            roundedRect: aRect,
            byRoundingCorners: corners,
            cornerRadii: rectCornerRadius
        ).cgPath
        shadowLayer.fillColor = fillColor?.cgColor

        shadowLayer.shadowColor = appearance.color.cgColor
        shadowLayer.shadowOpacity = appearance.alpha
        shadowLayer.shadowOffset = CGSize(width: appearance.offset.x, height: appearance.offset.y)
        shadowLayer.shadowRadius = CGFloat(appearance.blur * Constant.blurToRadiusRate)
        shadowLayer.shadowPath = shadowLayer.path
        shadowLayer.shouldRasterize = true

        return shadowLayer
    }
    
    
    func addShadow(corner: CGFloat = 8, color: UIColor = .black, radius: CGFloat = 15, offset: CGSize = CGSize(width: 0, height: 5), opacity: Float = 0.2) {
        layer.borderWidth = 0
        layer.borderColor = UIColor.clear.cgColor
        layer.masksToBounds = true
        layer.shadowColor = color.cgColor
        layer.shadowOffset = offset
        layer.shadowRadius = corner
        layer.shadowOpacity = opacity
        layer.cornerRadius = corner
        layer.masksToBounds = false
        layer.shadowPath = UIBezierPath(roundedRect: self.bounds, cornerRadius: layer.cornerRadius).cgPath
    }
}

/// Расширение для преобразования фрейма
extension CGAffineTransform {
    /// Инициализирует необходимый трансформ для смещения из одного фрейма в другой
    init(transformFrom source: CGRect, to destination: CGRect) {
        let transform = CGAffineTransform.identity
            .translatedBy(x: destination.midX - source.midX, y: destination.midY - source.midY)
            .scaledBy(x: destination.width / source.width, y: destination.height / source.height)
        self.init(a: transform.a, b: transform.b, c: transform.c, d: transform.d, tx: transform.tx, ty: transform.ty)
    }
}

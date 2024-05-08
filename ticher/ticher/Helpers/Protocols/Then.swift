// Then.swift

import Foundation

/// Протокол для конфигурации объекта после его создания
protocol Then {}

/// Расширение для NSObject, которое позволяет конфигурировать NSObject сразу после его создания
/// Под NSObject попадают все элементы UIKit, а также большенство из Foundation, поддающееся конфигурации
extension Then where Self: NSObject {
    @inlinable func then(_ block: (Self) -> Void) -> Self {
        block(self)
        return self
    }
}

/// Подпись NSObject'а под протокол Then
extension NSObject: Then {}

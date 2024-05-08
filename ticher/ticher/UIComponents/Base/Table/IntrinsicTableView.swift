//
//  IntrinsicTableView.swift
//  FKN
//
//  Created by Евгений Король on 03.08.2023.
//

import UIKit

final class IntrinsicTableView: UITableView {
    override public var contentSize: CGSize {
        didSet {
            invalidateIntrinsicContentSize()
            setNeedsLayout()
        }
    }

    override public var intrinsicContentSize: CGSize { contentSize }
}

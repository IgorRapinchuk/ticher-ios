//
//  BackingView.swift
//  Prinston
//
//  Created by LikoSoft on 11.01.2021.
//

import UIKit

// MARK: - Appearance

private extension Appearance {}

/// Перечисление различных размеров для контента
enum ContentSize {
    /// Размер строится от внутренних констрейнтов показываемой вью
    case selfsize
    /// Размер строится от переданных значений
    /// - Parameters:
    ///  - width: ширина вью
    ///  - height: высота вью
    case custom(width: CGFloat?, height: CGFloat?)
}

/// Контейнер для вьюх соответствующий 4 состояниям экрана, умеет анимированно сменять одно состояние на другое
final class BackingView<ContentView: UIView, ErrorView: UIView, EmptyView: UIView, LoadingView: UIView>: UIView {
    // MARK: - Subviews Properties

    let contentView: ContentView
    let errorView: ErrorView?
    let emptyView: EmptyView?
    let loadingView: LoadingView?

    private lazy var topRoundView: RoundTopCornersView = {
        let view = RoundTopCornersView()
        view.backgroundColor = .white
        return view
    }()

    // MARK: - Private Properties

    private var currentView: UIView?
    private var holderView: UIView {
        wrapInTopRoundView ? topRoundView : self
    }

    private var contentSize = ContentSize.selfsize

    private var workItem: DispatchWorkItem?
    private let wrapInTopRoundView: Bool
    private lazy var fadeTransion: CATransition = {
        let transition = CATransition()
        transition.duration = appearance.defaultAnimationDuration
        transition.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        transition.type = .fade
        return transition
    }()

    // MARK: - UIView

    init(
        contentView: ContentView,
        errorView: ErrorView?,
        emptyView: EmptyView?,
        loadingView: LoadingView?,
        wrapInTopRoundView: Bool = false
    ) {
        self.contentView = contentView
        self.errorView = errorView
        self.emptyView = emptyView
        self.loadingView = loadingView
        self.wrapInTopRoundView = wrapInTopRoundView
        super.init(frame: .zero)
        commonInit()
    }

    override init(frame: CGRect = .zero) {
        contentView = ContentView()
        errorView = nil
        emptyView = nil
        loadingView = nil
        wrapInTopRoundView = false
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        currentView?.layoutSubviews()
    }

    // MARK: - Methods

    func startLoading() {
        guard let loadingView = loadingView else { return }
        showView(loadingView)
    }

    func showContent() {
        guard currentView != contentView else { return }
        showView(contentView)
    }

    func showError() {
        guard let errorView = errorView else { return }
        showView(errorView)
    }

    func showEmpty() {
        guard let emptyView = emptyView else { return }
        showView(emptyView)
    }

    func setSize(_ size: ContentSize) {
        contentSize = size
    }

    // MARK: - Private Methods

    private func commonInit() {
        backgroundColor = .white
        if let loadingView = loadingView {
            holderView.add {
                loadingView
            }
            loadingView.snp.makeConstraints {
                $0.edges.equalToSuperview()
            }
            currentView = loadingView
        } else {
            holderView.add {
                contentView
            }
            contentView.snp.makeConstraints {
                $0.edges.equalToSuperview()
            }
            currentView = contentView
        }

        if wrapInTopRoundView {
            add {
                holderView
            }
            holderView.snp.makeConstraints {
                $0.edges.equalToSuperview()
            }
        }
    }

    private func addSubviews() {}

    private func makeConstraints() {}

    private func showView(_ view: UIView) {
        self.workItem?.cancel()
        let workItem = DispatchWorkItem { [weak self] in
            guard
                let self = self,
                view != self.currentView
            else { return }
            let isAnimateTransitionNeeded = self.currentView != nil
            self.hideCurrent()
            self.holderView.add {
                view
            }

            if isAnimateTransitionNeeded {
                self.layer.add(self.fadeTransion, forKey: nil)
            }
            view.snp.makeConstraints {
                $0.edges.equalToSuperview()
            }
            self.currentView = view
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1, execute: workItem)
        self.workItem = workItem
    }

    private func hideCurrent() {
        currentView?.removeFromSuperview()
        currentView = nil
    }
}

// MARK: - Configurable

///  Расширение для случая, когда ContentView удовлетворяет протоколу Configurable
extension BackingView where ContentView: Configurable {
    func showContent(with viewModel: ContentView.ViewModel) {
        showContent()
        contentView.configure(with: viewModel)
    }
}

///  Расширение для случая, когда ErrorView удовлетворяет протоколу Configurable
extension BackingView where ErrorView: Configurable {
    func showError(with viewModel: ErrorView.ViewModel) {
        showError()
        errorView?.configure(with: viewModel)
    }
}

///  Расширение для случая, когда EmptyView удовлетворяет протоколу Configurable
extension BackingView where EmptyView: Configurable {
    func showEmpty(with viewModel: EmptyView.ViewModel) {
        showEmpty()
        emptyView?.configure(with: viewModel)
    }
}

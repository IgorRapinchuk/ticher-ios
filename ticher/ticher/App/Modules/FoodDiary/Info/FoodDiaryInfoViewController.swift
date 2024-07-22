
import UIKit
import FloatingPanel

final class FoodDiaryInfoViewController: UIViewController {
    private lazy var contentView = FoodDiaryInfoView().then {
        $0.delegate = self
    }
    private lazy var backingView = BackingView(
        contentView: contentView,
        errorView: nil,
        emptyView: nil,
        loadingView: nil
    )
    
    private let model: FoodDiaryInfoView.ViewModel
        
    // MARK: - Public Properties
    
    init(model: FoodDiaryInfoView.ViewModel) {
        self.model = model
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
            
    override func loadView() {
        view = backingView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        backingView.showContent()
        contentView.configure(with: model)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: true)
    }
}

// MARK: - StartViewDelegate

extension FoodDiaryInfoViewController: FoodDiaryInfoViewDelegate {
    func readyTapped() {
        dismiss(animated: true)
    }
}

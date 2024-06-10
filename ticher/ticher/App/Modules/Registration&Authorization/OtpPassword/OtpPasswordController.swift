
import UIKit
import Moya
import AuthenticationServices


private extension Appearance {
    var navigationBarConfiguration: UIViewController.NavigationBarConfiguration {
        .init(
            tintColor: .white,
            barTintColor: .violet,
            textColor: .clear,
            isTranslucent: false,
            backgroundImage: nil,
            shadowImage: nil
        )
    }
}

final class OtpPasswordController: UIViewController {
    // MARK: - Types
    
    // MARK: - Subview Properties
    
    private let contentView = OtpPasswordView()
    
    // MARK: - Init
    
    init(email: String) {
        self.email = email
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { nil }
    
    deinit {
        resendCodeTimer.invalidate()
    }
    
    // MARK: - Private Properties
    
    private let email: String
    private let authorizationNetwork = AuthorizationNetwork()
    
    private var resendCodeCounter = 30
    private var resendCodeTimer = Timer()
    
    override func loadView() {
        super.loadView()
        view = contentView
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        contentView.configure(with: OtpPasswordView.ViewModel(
            email: email,
            backgroundDivider: UIColor.white.withAlphaComponent(0.6),
            isErrorTitleHidden: true
        ))
        startTimer()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        configureNavigation()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
    }
    
    // MARK: - Private func
    
    private func configureNavigation() {
        navigationController?.setNavigationBarHidden(false, animated: true)
        setNavigationBarTint(with: appearance.navigationBarConfiguration, coordinatedTransition: false)
    }
    
    func startTimer() {
        self.resendCodeTimer = Timer.scheduledTimer(
            timeInterval: 1,
            target: self,
            selector: #selector(self.updateTimerLabel),
            userInfo: nil,
            repeats: true
        )
    }
        
    @objc func updateTimerLabel() {
        resendCodeCounter -= 1
        contentView.configureOtpTimer(text: "Отправить через \(resendCodeCounter)", isEnabledButton: false)
        if resendCodeCounter == 0 {
            contentView.configureOtpTimer(text: "Отправить еще раз", isEnabledButton: true)
            resendCodeTimer.invalidate()
        }
    }
}

// MARK: - Network

private extension OtpPasswordController {
    private func checkOtp(code: String) {
//        showSpinner()
        // Неверный отп
//        contentView.configure(with: OtpPasswordView.ViewModel(email: email, backgroundDivider: .red, isErrorTitleHidden: false))
        let viewController = NewPasswordViewController()
        navigationController?.pushViewController(viewController, animated: false)
    }
    
    private func sendOtp() {
        
    }
}

// MARK: - OtpPasswordViewEventsRespondable

extension OtpPasswordController: OtpPasswordViewEventsRespondable {
    func onSendOtpButtonTap() {
        resendCodeCounter = 31
        startTimer()
        sendOtp()
    }
    
    func onContinueButtonTap(code: String) {
        checkOtp(code: code)
    }
}

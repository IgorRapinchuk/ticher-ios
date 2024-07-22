//
//  ScannerViewController.swift
//  FKN
//
//  Created by Евгений Король on 02.01.2024.
//

import AVFoundation
import UIKit
import Lottie

private extension Grid {
    var space40: CGFloat { 40 }
}

protocol ScannerViewControllerDelegate: AnyObject {
    func onNumberFound(_ code: String)
}

final class ScannerViewController: UIViewController {
    weak var delegate: ScannerViewControllerDelegate?
    
    private var captureSession: AVCaptureSession!
    private var previewLayer: AVCaptureVideoPreviewLayer!
    private var floating: KeyboardFloatingPanelController?
    
    private let titleLabel = UILabel().then {
        $0.textColor = .white
        $0.text = "Наведте камеру на штрих-код, чтобы просканировать его"
        $0.font = UIFont(font: FontFamily.Geologica.medium, size: 16)
        $0.numberOfLines = .zero
        $0.textAlignment = .center
    }
    
    private let inputScannerButton = BaseButton<VioletButtonStyle>().then {
        $0.setTitle("Ввести код вручную", for: .normal)
        $0.addTarget(self, action: #selector(onButtonTapped), for: .touchUpInside)
    }

    private lazy var animationView = LottieAnimationView(name: "torchOffOn").then {
        $0.frame = CGRect(x: 0, y: 0, width: 24, height: 24)
        $0.loopMode = .playOnce
        $0.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(onLightTapped)))
    }
    
    private let topLeftImageView = UIImageView(image: UIImage(named: "leftBar") ?? UIImage())
    private let topRightImageView = UIImageView(image: UIImage(named: "rightBar") ?? UIImage())
    private let bottomLeftImageView = UIImageView(image: UIImage(named: "leftBottomBar") ?? UIImage())
    private let bottomRightImageView = UIImageView(image: UIImage(named: "rightBottomBar") ?? UIImage())
    
    private let blurView = UIVisualEffectView(effect: UIBlurEffect(style: .dark))
    private let maskView = UIView().then {
        $0.backgroundColor = .clear
    }
    
    private var isLightOn = false
    private let impactGenerator = TapticImpactGenerator.createLightImpactGenerator()
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if AVCaptureDevice.authorizationStatus(for: .video) == .denied ||
            AVCaptureDevice.authorizationStatus(for: .video) == .notDetermined
        {
            maskView.backgroundColor = .black
        } else {
            maskView.backgroundColor = .clear
            updateBlurViewHole()
        }
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        startSession()
        previewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
        previewLayer.frame = view.bounds
        previewLayer.videoGravity = .resizeAspect
        commonInit()
        DispatchQueue.global().async { [weak self] in
            self?.captureSession.startRunning()
        }
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)

        if (captureSession?.isRunning == true) {
            captureSession.stopRunning()
        }
    }
    
    private func commonInit() {
        addSubviews()
        makeConstraints()
    }
    
    private func addSubviews() {
        blurView.frame = view.frame
        view.layer.addSublayer(previewLayer)
        view.add {
            blurView
            maskView
            titleLabel
            inputScannerButton
        }
        
        maskView.add {
            topLeftImageView
            topRightImageView
            bottomLeftImageView
            bottomRightImageView
        }
    }
    
    private func makeConstraints() {
        maskView.snp.makeConstraints {
            $0.centerY.equalToSuperview().offset(-UIScreen.main.bounds.width / 6)
            $0.centerX.equalToSuperview()
            $0.width.equalTo(UIScreen.main.bounds.width)
            $0.height.equalTo(UIScreen.main.bounds.width * 2 / 3)
        }
        
        topLeftImageView.snp.makeConstraints {
            $0.top.equalToSuperview().inset(grid.space24)
            $0.leading.equalToSuperview().inset(grid.space8)
        }
        
        bottomLeftImageView.snp.makeConstraints {
            $0.bottom.equalToSuperview().inset(grid.space24)
            $0.leading.equalToSuperview().inset(grid.space8)
        }
        
        topRightImageView.snp.makeConstraints {
            $0.top.equalToSuperview().inset(grid.space24)
            $0.trailing.equalToSuperview().inset(grid.space8)
        }
        
        bottomRightImageView.snp.makeConstraints {
            $0.bottom.equalToSuperview().inset(grid.space24)
            $0.trailing.equalToSuperview().inset(grid.space8)
        }
        
        titleLabel.snp.makeConstraints {
            $0.top.equalTo(maskView.snp.bottom).offset(grid.space42 )
            $0.leading.trailing.equalTo(maskView)
        }
        
        inputScannerButton.snp.makeConstraints {
            $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(grid.space16)
            $0.leading.trailing.equalToSuperview().inset(grid.space36)
        }
    }
    
    private func startSession() {
        captureSession = AVCaptureSession()
        if captureSession.canSetSessionPreset(.high) {
            captureSession.sessionPreset = .high
        }
        
        let videoCaptureDevice: AVCaptureDevice?

        if let videoCaptureDeviceDiscovery = AVCaptureDevice.DiscoverySession(deviceTypes: [.builtInTripleCamera], mediaType: .video, position: .back).devices.first {
            videoCaptureDevice = videoCaptureDeviceDiscovery
        } else if let videoCaptureDeviceDiscoveryDual = AVCaptureDevice.DiscoverySession(deviceTypes: [.builtInDualCamera], mediaType: .video, position: .back).devices.first {
            videoCaptureDevice = videoCaptureDeviceDiscoveryDual
        } else {
            videoCaptureDevice = AVCaptureDevice.default(for: .video)
        }
        let videoInput: AVCaptureDeviceInput

        guard let videoCaptureDevice = videoCaptureDevice else { return }
        do {
            videoInput = try AVCaptureDeviceInput(device: videoCaptureDevice)
        } catch {
            return
        }
        
        if AVCaptureDevice.authorizationStatus(for: .video) == .notDetermined {
            AVCaptureDevice.requestAccess(for: .video, completionHandler: { (videoGranted: Bool) -> Void in
                // User clicked ok
                DispatchQueue.main.async {
                    if (videoGranted) {
                        self.maskView.backgroundColor = .clear
                        self.updateBlurViewHole()
                        // User clicked don't allow
                    } else {
                        self.maskView.backgroundColor = .black
                    }
                }
            })
        }

        if (captureSession.canAddInput(videoInput)) {
            captureSession.addInput(videoInput)
        } else {
            failed()
            return
        }

        let metadataOutput = AVCaptureMetadataOutput()

        if (captureSession.canAddOutput(metadataOutput)) {
            captureSession.addOutput(metadataOutput)

            metadataOutput.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)
            metadataOutput.metadataObjectTypes = [.ean8, .ean13, .pdf417]
        } else {
            failed()
            return
        }
    }
    
    private func updateBlurViewHole() {
        let maskView = UIView(frame: blurView.bounds)
        maskView.clipsToBounds = true
        maskView.backgroundColor = UIColor.clear

        let outerbezierPath = UIBezierPath.init(roundedRect: blurView.bounds, cornerRadius: 0)
        let rect = CGRect(
            x: .zero,
            y: view.center.y - UIScreen.main.bounds.width / 2,
            width: UIScreen.main.bounds.width,
            height: UIScreen.main.bounds.width * 2 / 3
        )
        let innerCirclepath = UIBezierPath.init(roundedRect:rect, cornerRadius: .zero)
        outerbezierPath.append(innerCirclepath)
        outerbezierPath.usesEvenOddFillRule = true

        let fillLayer = CAShapeLayer()
        fillLayer.fillRule = .evenOdd
        fillLayer.fillColor = UIColor.black.cgColor
        fillLayer.path = outerbezierPath.cgPath
        maskView.layer.addSublayer(fillLayer)

        blurView.mask = maskView
    }


    private func failed() {
        let ac = UIAlertController(title: "Scanning not supported", message: "Your device does not support scanning a code from an item. Please use a device with a camera.", preferredStyle: .alert)
        ac.addAction(UIAlertAction(title: "OK", style: .default))
        present(ac, animated: true)
        captureSession = nil
    }

    private func found(code: String) {
        dismiss(animated: true)
        delegate?.onNumberFound(code)
    }
    
    private func toggleTorch() {
        let videoCaptureDevice: AVCaptureDevice?

        if let videoCaptureDeviceDiscovery = AVCaptureDevice.DiscoverySession(deviceTypes: [.builtInTripleCamera], mediaType: .video, position: .back).devices.first {
            videoCaptureDevice = videoCaptureDeviceDiscovery
        } else if let videoCaptureDeviceDiscoveryDual = AVCaptureDevice.DiscoverySession(deviceTypes: [.builtInDualCamera], mediaType: .video, position: .back).devices.first {
            videoCaptureDevice = videoCaptureDeviceDiscoveryDual
        } else {
            videoCaptureDevice = AVCaptureDevice.default(for: .video)
        }

        guard
            let videoCaptureDevice = videoCaptureDevice,
            videoCaptureDevice.hasTorch
        else { return }

        isLightOn.toggle()
        do {
            try videoCaptureDevice.lockForConfiguration()
            videoCaptureDevice.torchMode = isLightOn ? .on : .off
            videoCaptureDevice.unlockForConfiguration()
        } catch {
            print("Torch could not be used")
        }
        
        animationView.animation = isLightOn ? LottieAnimation.named("torchOffOn") : LottieAnimation.named("torchOnOff")
        animationView.play()
        impactGenerator.generateFeedback()
    }
    
    @objc private func onLightTapped() {
        toggleTorch()
    }
    
    @objc private func onButtonTapped() {
        let floatingController = KeyboardFloatingPanelController()
        floating = floatingController
        let viewController = InputModalViewController(
            title: "Ввести код вручную",
            inputViewModel: InputView.ViewModel(
                id: .zero,
                keyboardType: .numberPad,
                title: "Штрих-код",
                placeholder: ". . .",
                validationText: "Проверьте правильность штрих-кода",
                delegate: self
            ),
            buttonTitle: "Сохранить"
        )
        
        viewController.delegate = self

        floatingController.set(contentViewController: viewController)
        present(floatingController, animated: true, completion: nil)
    }
}

// MARK: - InputViewDelegate

extension ScannerViewController: InputViewDelegate {
    func onEditingChanged(with text: String, id: Int) {
        delegate?.onNumberFound(text)
    }
}

// MARK: - FoodDiaryEditViewDelegate

extension ScannerViewController: InputModalViewDelegate {
    func doneButtonTapped(to value: Int?, id: Int) {
        found(code: "\(value ?? .zero)")
        captureSession.stopRunning()
    }
    
    func heightUpdate(to value: CGFloat) {
        floating?.updateHeight(height: value)
    }
}

// MARK: - AVCaptureMetadataOutputObjectsDelegate

extension ScannerViewController: AVCaptureMetadataOutputObjectsDelegate {
    
    func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
        captureSession.stopRunning()

        if let metadataObject = metadataObjects.first {
            guard let readableObject = metadataObject as? AVMetadataMachineReadableCodeObject else { return }
            guard let stringValue = readableObject.stringValue else { return }
            UIDevice.vibrate()
            found(code: stringValue)
        }
    }
    
}

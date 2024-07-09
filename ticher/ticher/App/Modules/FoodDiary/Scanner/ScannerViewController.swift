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
    
    private let inputScannerLabel = BaseButton<VioletButtonStyle>().then {
        $0.addTarget(self, action: #selector(onButtonTapped), for: .touchUpInside)
    }

    private lazy var animationView = LottieAnimationView(name: "torchOffOn").then {
        $0.frame = CGRect(x: 0, y: 0, width: 24, height: 24)
        $0.loopMode = .playOnce
        $0.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(onLightTapped)))
    }
    
//    private let topLeftImageView = UIImageView(image: UIImage(named: "leftBar") ?? UIImage())
//    private let topRightImageView = UIImageView(image: UIImage(named: "rightBar") ?? UIImage())
//    private let bottomLeftImageView = UIImageView(image: UIImage(named: "leftBottomBar") ?? UIImage())
//    private let bottomRightImageView = UIImageView(image: UIImage(named: "rightBottomBar") ?? UIImage())
    
    private let blurView = UIVisualEffectView(effect: UIBlurEffect(style: .dark))
    private let maskView = UIView().then {
        $0.backgroundColor = .clear
    }
    
    private var isLightOn = false
    private let impactGenerator = TapticImpactGenerator.createLightImpactGenerator()
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        updateBlurViewHole()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updateBlurViewHole()
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        startSession()
        previewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
        previewLayer.frame = view.bounds
        previewLayer.videoGravity = .resizeAspect
        commonInit()
        let gestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(onInputTapped))
        inputScannerLabel.addGestureRecognizer(gestureRecognizer)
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
            inputScannerLabel
            animationView
        }
    }
    
    private func makeConstraints() {
        maskView.snp.makeConstraints {
            let size = UIScreen.main.bounds.width - 40
            $0.center.equalToSuperview()
            $0.size.equalTo(size)
        }
        
//        topLeftImageView.snp.makeConstraints {
//            $0.top.leading.equalToSuperview()
//        }
//        
//        bottomLeftImageView.snp.makeConstraints {
//            $0.bottom.leading.equalToSuperview()
//        }
//        
//        topRightImageView.snp.makeConstraints {
//            $0.top.trailing.equalToSuperview()
//        }
//        
//        bottomRightImageView.snp.makeConstraints {
//            $0.bottom.trailing.equalToSuperview()
//        }
        
        titleLabel.snp.makeConstraints {
            $0.top.equalTo(maskView.snp.bottom).offset(grid.space48)
            $0.leading.trailing.equalTo(maskView)
        }
        
        animationView.snp.makeConstraints {
            $0.top.trailing.equalToSuperview().inset(grid.space16)
            $0.size.equalTo(grid.space24)
        }
        
        inputScannerLabel.snp.makeConstraints {
            $0.bottom.equalTo(view.safeAreaLayoutGuide).inset(grid.space16)
            $0.leading.trailing.equalToSuperview().inset(grid.space36)
        }
    }
    
    @objc private func onButtonTapped() {
        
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
        let size = UIScreen.main.bounds.width - 40
        let halfSize = size / 2
        let maskView = UIView(frame: blurView.bounds)
        maskView.clipsToBounds = true
        maskView.backgroundColor = UIColor.clear

        let outerbezierPath = UIBezierPath.init(roundedRect: blurView.bounds, cornerRadius: 0)
        let rect = CGRect(x: 20, y: view.center.y - halfSize, width: size, height: size)
        let innerCirclepath = UIBezierPath.init(roundedRect:rect, cornerRadius: 11)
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
    
    @objc private func onInputTapped() {
        let floatingController = KeyboardFloatingPanelController()
        floating = floatingController
        let viewController = FoodDiaryEditViewController(
            title: "Ввести код вручную",
            inputViewModel: InputView.ViewModel(
                id: .zero,
                keyboardType: .numberPad,
                title: "Штрих-код",
                placeholder: ". . .",
                validationText: "Проверьте правильность штрих-кода",
                delegate: self
            )
        )
        
        viewController.delegate = self

        floatingController.set(contentViewController: viewController)
        present(floatingController, animated: true, completion: nil)
    }
}

// MARK: - InputViewDelegate

extension ScannerViewController: InputViewDelegate {
    func onEditingChanged(with text: String, id: Int) {
        
    }
}

// MARK: - FoodDiaryEditViewDelegate

extension ScannerViewController: FoodDiaryEditViewDelegate {
    func doneButtonTapped(to value: Int?) {
        captureSession.stopRunning()
        found(code: "\(value ?? .zero)")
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

//
//  CustomizeController.swift
//  SitUpSis
//
//  Created by Daniyar Kurmanbayev on 2023-09-19.
//

import Foundation
import AVFoundation
import RxCocoa
import RxSwift
import SnapKit
import UIKit
import Vision

final class CustomizeController: UIViewController {
    private let viewModel: CustomizeViewModel

    private let disposeBag = DisposeBag()
    private lazy var contentView = CustomizeView()
    private lazy var settingsController = SLSettingsController(viewModel: viewModel.output.settingViewModel)

    init(viewModel: CustomizeViewModel) {
        self.viewModel = viewModel

        super.init(nibName: .none, bundle: .none)
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func loadView() {
        super.loadView()

        view = contentView
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        configureView()
        bindViewModel()
        viewModel.input.load()
    }

    private func configureView() {
        contentView.set(title: SLTexts.Customize.title.localized())
        add(controller: settingsController, to: contentView.settingsView)
    }

    private func bindViewModel() {
        contentView.challengeButton.rx.tap
            .subscribe(onNext: { [weak self] in
                self?.viewModel.input.openChallenge()
            })
            .disposed(by: disposeBag)

        viewModel.output.challengeStatusText
            .asDriver()
            .drive(onNext: { [weak self] in
                self?.contentView.challengeStatusLabel.text = $0
            })
            .disposed(by: disposeBag)
    }
}

protocol PoseRepCounterService: AnyObject {
    var repsPublisher: BehaviorRelay<Int> { get }
    var qualityPublisher: BehaviorRelay<Double> { get }

    func requestCameraAccess(_ completion: @escaping (Bool) -> Void)
    func makePreviewLayer() -> AVCaptureVideoPreviewLayer
    func start()
    func stop()
}

final class VisionPoseRepCounterService: NSObject, PoseRepCounterService {
    let repsPublisher: BehaviorRelay<Int> = .init(value: 0)
    let qualityPublisher: BehaviorRelay<Double> = .init(value: 0)

    private let session = AVCaptureSession()
    private let outputQueue = DispatchQueue(label: "situpsis.pose.queue")
    private var previewLayer: AVCaptureVideoPreviewLayer?
    private var isConfigured = false
    private var isRunning = false
    private var didReachDownPose = false
    private var reps = 0
    private var lastRepDate: Date?

    func requestCameraAccess(_ completion: @escaping (Bool) -> Void) {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            completion(true)
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video, completionHandler: completion)
        default:
            completion(false)
        }
    }

    func makePreviewLayer() -> AVCaptureVideoPreviewLayer {
        if let previewLayer {
            return previewLayer
        }
        let layer = AVCaptureVideoPreviewLayer(session: session)
        layer.videoGravity = .resizeAspectFill
        previewLayer = layer
        return layer
    }

    func start() {
        outputQueue.async { [weak self] in
            guard let self else { return }
            self.configureIfNeeded()
            guard !self.isRunning else { return }
            self.reps = 0
            self.didReachDownPose = false
            self.lastRepDate = nil
            DispatchQueue.main.async {
                self.repsPublisher.accept(0)
                self.qualityPublisher.accept(0)
            }
            self.session.startRunning()
            self.isRunning = true
        }
    }

    func stop() {
        outputQueue.async { [weak self] in
            guard let self, self.isRunning else { return }
            self.session.stopRunning()
            self.isRunning = false
        }
    }
}

final class MediaPipePoseRepCounterService: PoseRepCounterService {
    private let fallbackService = VisionPoseRepCounterService()

    var repsPublisher: BehaviorRelay<Int> { fallbackService.repsPublisher }
    var qualityPublisher: BehaviorRelay<Double> { fallbackService.qualityPublisher }

    func requestCameraAccess(_ completion: @escaping (Bool) -> Void) {
        fallbackService.requestCameraAccess(completion)
    }

    func makePreviewLayer() -> AVCaptureVideoPreviewLayer {
        fallbackService.makePreviewLayer()
    }

    func start() {
        // Integration point: swap to MediaPipe task pipeline once MediaPipe iOS task package
        // is added to the project, while keeping this same interface for the rest of the app.
        fallbackService.start()
    }

    func stop() {
        fallbackService.stop()
    }
}

extension VisionPoseRepCounterService: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        let request = VNDetectHumanBodyPoseRequest()

        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .right, options: [:])

        do {
            try handler.perform([request])
            guard let observation = request.results?.first else {
                DispatchQueue.main.async {
                    self.qualityPublisher.accept(0)
                }
                return
            }

            let points = try observation.recognizedPoints(.all)
            guard let leftShoulder = points[.leftShoulder],
                  let rightShoulder = points[.rightShoulder],
                  let leftHip = points[.leftHip],
                  let rightHip = points[.rightHip]
            else { return }

            let confidence = min(leftShoulder.confidence, rightShoulder.confidence, leftHip.confidence, rightHip.confidence)
            let quality = Double(confidence)

            DispatchQueue.main.async {
                self.qualityPublisher.accept(quality)
            }

            guard quality >= Constants.Settings.sitUpMinPoseConfidence else { return }

            let shoulder = CGPoint(
                x: CGFloat((leftShoulder.location.x + rightShoulder.location.x) / 2),
                y: CGFloat((leftShoulder.location.y + rightShoulder.location.y) / 2)
            )
            let hip = CGPoint(
                x: CGFloat((leftHip.location.x + rightHip.location.x) / 2),
                y: CGFloat((leftHip.location.y + rightHip.location.y) / 2)
            )

            let torsoDX = shoulder.x - hip.x
            let torsoDY = shoulder.y - hip.y
            let angleFromVertical = abs(atan2(torsoDX, torsoDY) * 180 / .pi)

            // Sit-up rep heuristic:
            // down pose ~= torso near horizontal, up pose ~= torso near vertical.
            if angleFromVertical > 55 {
                didReachDownPose = true
            }

            if didReachDownPose, angleFromVertical < 25 {
                let now = Date()
                if let lastRepDate, now.timeIntervalSince(lastRepDate) < 1.0 {
                    return
                }
                reps += 1
                didReachDownPose = false
                lastRepDate = now
                DispatchQueue.main.async {
                    self.repsPublisher.accept(self.reps)
                }
            }
        } catch {
            return
        }
    }
}

private extension VisionPoseRepCounterService {
    func configureIfNeeded() {
        guard !isConfigured else { return }
        session.beginConfiguration()
        session.sessionPreset = .high

        guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front),
              let input = try? AVCaptureDeviceInput(device: camera),
              session.canAddInput(input)
        else {
            session.commitConfiguration()
            return
        }
        session.addInput(input)

        let output = AVCaptureVideoDataOutput()
        output.alwaysDiscardsLateVideoFrames = true
        output.setSampleBufferDelegate(self, queue: outputQueue)
        if session.canAddOutput(output) {
            session.addOutput(output)
        }

        session.commitConfiguration()
        isConfigured = true
    }
}

protocol SitUpChallengeViewModelInput: AnyObject {
    func load()
    func start()
    func stop()
    func useSafetyFallback()
}

protocol SitUpChallengeViewModelOutput: AnyObject {
    var repsText: BehaviorRelay<String> { get }
    var statusText: BehaviorRelay<String> { get }
    var qualityText: BehaviorRelay<String> { get }
    var didComplete: PublishRelay<Void> { get }
    var errorOccured: PublishRelay<ErrorPresentable> { get }
    var canUseSafetyFallback: BehaviorRelay<Bool> { get }
    var poseRepCounterService: PoseRepCounterService { get }
}

protocol SitUpChallengeViewModel: AnyObject {
    var input: SitUpChallengeViewModelInput { get }
    var output: SitUpChallengeViewModelOutput { get }
}

final class SitUpChallengeViewModelImpl: SitUpChallengeViewModel, SitUpChallengeViewModelInput, SitUpChallengeViewModelOutput {
    var input: SitUpChallengeViewModelInput { self }
    var output: SitUpChallengeViewModelOutput { self }

    let poseRepCounterService: PoseRepCounterService
    private let challengeGateService: ChallengeGateService
    private let disposeBag = DisposeBag()
    private var isCompleted = false

    init(challengeGateService: ChallengeGateService, poseRepCounterService: PoseRepCounterService) {
        self.challengeGateService = challengeGateService
        self.poseRepCounterService = poseRepCounterService
        bind()
    }

    // MARK: Output
    let repsText: BehaviorRelay<String> = .init(value: "0 / 0")
    let statusText: BehaviorRelay<String> = .init(value: "Complete 12 sit-ups to unlock.")
    let qualityText: BehaviorRelay<String> = .init(value: "Tracking quality --")
    let didComplete: PublishRelay<Void> = .init()
    let errorOccured: PublishRelay<ErrorPresentable> = .init()
    let canUseSafetyFallback: BehaviorRelay<Bool> = .init(value: true)

    // MARK: Input
    func load() {
        isCompleted = false
        challengeGateService.input.startChallenge()
        challengeGateService.input.syncState()
        canUseSafetyFallback.accept(challengeGateService.output.canUseSafetyFallback())
        let policy = challengeGateService.output.getPolicy()
        repsText.accept("0 / \(policy.repsRequired)")
        statusText.accept("Complete \(policy.repsRequired) sit-ups to unlock for \(policy.unlockMinutes) minutes.")
    }

    func start() {
        poseRepCounterService.requestCameraAccess { [weak self] granted in
            guard let self else { return }
            DispatchQueue.main.async {
                if granted {
                    self.poseRepCounterService.start()
                } else {
                    self.errorOccured.accept(DomainError.error("Camera access is required for sit-up challenge."))
                }
            }
        }
    }

    func stop() {
        poseRepCounterService.stop()
    }

    func useSafetyFallback() {
        challengeGateService.input.useSafetyFallback()
        canUseSafetyFallback.accept(challengeGateService.output.canUseSafetyFallback())
        if challengeGateService.output.isUnlockedNow() {
            didComplete.accept(())
        }
    }
}

private extension SitUpChallengeViewModelImpl {
    func bind() {
        poseRepCounterService.repsPublisher
            .subscribe(onNext: { [weak self] reps in
                guard let self else { return }
                self.repsText.accept("\(reps) / \(self.currentGoal())")
                self.tryCompleteIfNeeded(reps: reps)
            })
            .disposed(by: disposeBag)

        poseRepCounterService.qualityPublisher
            .subscribe(onNext: { [weak self] quality in
                guard let self else { return }
                let percent = Int((quality * 100).rounded())
                self.qualityText.accept("Tracking quality \(percent)%")
                if quality < Constants.Settings.sitUpMinPoseConfidence {
                    self.statusText.accept("Adjust position for better tracking (\(percent)% confidence).")
                } else {
                    self.statusText.accept("Great form. Keep moving.")
                }
            })
            .disposed(by: disposeBag)

        challengeGateService.output.errorOccured
            .bind(to: errorOccured)
            .disposed(by: disposeBag)
    }

    func tryCompleteIfNeeded(reps: Int) {
        guard !isCompleted else { return }
        let policy = challengeGateService.output.getPolicy()
        guard reps >= policy.repsRequired else { return }
        challengeGateService.input.completeChallenge(source: .sitUpChallenge)
        if challengeGateService.output.isUnlockedNow() {
            isCompleted = true
            statusText.accept("Unlocked. Nice work.")
            didComplete.accept(())
        } else {
            errorOccured.accept(DomainError.error("Could not unlock selected apps. Try again."))
        }
    }

    func currentGoal() -> Int {
        challengeGateService.output.getPolicy().repsRequired
    }
}

final class SitUpChallengeController: UIViewController {
    private enum Layout {
        static let horizontalInset: CGFloat = 20
        static let contentTopInset: CGFloat = 12
        static let contentBottomInset: CGFloat = 12
        static let stackSpacing: CGFloat = 12
        static let cameraCardTopSpacing: CGFloat = 14
        static let cameraCardAspectRatio: CGFloat = 1
        static let qualityBadgeInset: CGFloat = 12
        static let repsCardInnerInset: CGFloat = 16
    }

    private let viewModel: SitUpChallengeViewModel
    private let disposeBag = DisposeBag()

    private lazy var scrollView: UIScrollView = {
        let view = UIScrollView()
        view.alwaysBounceVertical = true
        view.showsVerticalScrollIndicator = false
        return view
    }()

    private lazy var contentContainer = UIView()

    private lazy var contentStackView: UIStackView = {
        let view = UIStackView()
        view.axis = .vertical
        view.alignment = .fill
        view.distribution = .fill
        view.spacing = Layout.stackSpacing
        return view
    }()

    private lazy var headerLabel: UILabel = {
        let label = UILabel()
        label.font = SLFonts.primary.getFont(ofSize: 30, weight: .bold)
        label.textColor = SLColors.label1.getColor()
        label.text = "SitUp Sis Challenge"
        label.numberOfLines = 0
        label.setContentCompressionResistancePriority(.required, for: .vertical)
        return label
    }()

    private lazy var subheaderLabel: UILabel = {
        let label = UILabel()
        label.font = SLFonts.primary.getFont(ofSize: 15, weight: .medium)
        label.textColor = SLColors.label2.getColor()
        label.text = "Hold your phone steady and keep your full upper body in frame."
        label.numberOfLines = 0
        label.setContentCompressionResistancePriority(.required, for: .vertical)
        return label
    }()

    private lazy var cameraCard: UIView = {
        let view = UIView()
        view.backgroundColor = SLColors.backgroundElevated.getColor()
        view.layer.cornerRadius = 20
        view.layer.cornerCurve = .continuous
        view.layer.borderWidth = 1
        view.layer.borderColor = SLColors.gray3.getColor()?.cgColor
        view.layer.masksToBounds = true
        return view
    }()

    private lazy var previewContainer: UIView = {
        let view = UIView()
        view.backgroundColor = SLColors.backgroundContrast.getColor()
        return view
    }()

    private lazy var qualityBadgeLabel: UILabel = {
        let label = UILabel()
        label.font = SLFonts.primary.getFont(ofSize: 12, weight: .semibold)
        label.textColor = SLColors.white.getColor()
        label.backgroundColor = UIColor.black.withAlphaComponent(0.45)
        label.layer.cornerRadius = 12
        label.layer.cornerCurve = .continuous
        label.layer.masksToBounds = true
        label.textAlignment = .center
        label.text = "Tracking quality --"
        label.numberOfLines = 1
        return label
    }()

    private lazy var repsCard: UIView = {
        let view = UIView()
        view.backgroundColor = SLColors.backgroundElevated.getColor()
        view.layer.cornerRadius = 16
        view.layer.cornerCurve = .continuous
        view.layer.borderWidth = 1
        view.layer.borderColor = SLColors.gray3.getColor()?.cgColor
        return view
    }()

    private lazy var repsCaptionLabel: UILabel = {
        let label = UILabel()
        label.font = SLFonts.primary.getFont(ofSize: 12, weight: .semibold)
        label.textColor = SLColors.label2.getColor()
        label.text = "REPS"
        return label
    }()

    private lazy var repsLabel: UILabel = {
        let label = UILabel()
        label.font = .monospacedDigitSystemFont(ofSize: 36, weight: .bold)
        label.textColor = SLColors.accent1.getColor()
        label.textAlignment = .center
        label.text = "0 / 0"
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.7
        return label
    }()

    private lazy var statusLabel: UILabel = {
        let label = UILabel()
        label.font = SLFonts.primary.getFont(ofSize: 15, weight: .medium)
        label.textColor = SLColors.label1.getColor()
        label.numberOfLines = 0
        label.textAlignment = .left
        return label
    }()

    private lazy var errorLabel: UILabel = {
        let label = UILabel()
        label.font = SLFonts.primary.getFont(ofSize: 13, weight: .medium)
        label.textColor = SLColors.red.getColor()
        label.numberOfLines = 0
        label.textAlignment = .left
        label.isHidden = true
        return label
    }()

    private lazy var fallbackButton: SLButton = {
        let button = SLButton(style: .gray, size: .medium)
        button.setTitle("I can’t do sit-ups now", for: .normal)
        return button
    }()

    init(viewModel: SitUpChallengeViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        configureUI()
        bindViewModel()
        viewModel.input.load()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        viewModel.input.start()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        viewModel.input.stop()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        viewModel.output.poseRepCounterService.makePreviewLayer().frame = previewContainer.bounds
    }
}

private extension SitUpChallengeController {
    func configureUI() {
        title = "Challenge"
        view.backgroundColor = SLColors.background1.getColor()

        view.addSubview(scrollView)
        scrollView.addSubview(contentContainer)
        contentContainer.addSubview(contentStackView)

        [headerLabel, subheaderLabel, cameraCard, repsCard, statusLabel, errorLabel, fallbackButton]
            .forEach(contentStackView.addArrangedSubview(_:))
        [previewContainer, qualityBadgeLabel].forEach(cameraCard.addSubview(_:))
        [repsCaptionLabel, repsLabel].forEach(repsCard.addSubview(_:))

        scrollView.snp.makeConstraints {
            $0.edges.equalTo(view.safeAreaLayoutGuide)
        }

        contentContainer.snp.makeConstraints {
            $0.edges.equalTo(scrollView.contentLayoutGuide)
            $0.width.equalTo(scrollView.frameLayoutGuide)
        }

        contentStackView.snp.makeConstraints {
            $0.top.equalToSuperview().offset(Layout.contentTopInset)
            $0.horizontalEdges.equalToSuperview().inset(Layout.horizontalInset)
            $0.bottom.equalToSuperview().inset(Layout.contentBottomInset)
        }

        contentStackView.setCustomSpacing(8, after: headerLabel)
        contentStackView.setCustomSpacing(Layout.cameraCardTopSpacing, after: subheaderLabel)
        contentStackView.setCustomSpacing(14, after: cameraCard)
        contentStackView.setCustomSpacing(14, after: repsCard)

        cameraCard.snp.makeConstraints {
            $0.height.equalTo(cameraCard.snp.width).multipliedBy(Layout.cameraCardAspectRatio)
        }

        previewContainer.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }

        qualityBadgeLabel.snp.makeConstraints {
            $0.top.leading.equalToSuperview().inset(Layout.qualityBadgeInset)
            $0.trailing.lessThanOrEqualToSuperview().inset(Layout.qualityBadgeInset)
            $0.height.greaterThanOrEqualTo(24)
        }

        repsCaptionLabel.snp.makeConstraints {
            $0.top.equalToSuperview().offset(Layout.repsCardInnerInset - 2)
            $0.horizontalEdges.equalToSuperview().inset(Layout.repsCardInnerInset)
        }

        repsLabel.snp.makeConstraints {
            $0.top.equalTo(repsCaptionLabel.snp.bottom).offset(4)
            $0.horizontalEdges.equalToSuperview().inset(Layout.repsCardInnerInset)
            $0.bottom.equalToSuperview().inset(Layout.repsCardInnerInset - 2)
        }

        fallbackButton.snp.makeConstraints {
            $0.height.greaterThanOrEqualTo(48)
        }

        let previewLayer = viewModel.output.poseRepCounterService.makePreviewLayer()
        previewContainer.layer.addSublayer(previewLayer)
    }

    func bindViewModel() {
        viewModel.output.repsText
            .asDriver()
            .drive(onNext: { [weak self] in
                self?.repsLabel.text = $0
            })
            .disposed(by: disposeBag)

        viewModel.output.statusText
            .asDriver()
            .drive(onNext: { [weak self] in
                self?.statusLabel.text = $0
            })
            .disposed(by: disposeBag)

        viewModel.output.qualityText
            .asDriver()
            .drive(onNext: { [weak self] in
                self?.qualityBadgeLabel.text = "  \($0)  "
            })
            .disposed(by: disposeBag)

        viewModel.output.canUseSafetyFallback
            .asDriver()
            .drive(onNext: { [weak self] isEnabled in
                self?.fallbackButton.isEnabled = isEnabled
                if !isEnabled {
                    self?.fallbackButton.setTitle("Safety unlock cooling down", for: .normal)
                } else {
                    self?.fallbackButton.setTitle("I can’t do sit-ups now", for: .normal)
                }
            })
            .disposed(by: disposeBag)

        fallbackButton.rx.tap
            .subscribe(onNext: { [weak self] in
                self?.errorLabel.isHidden = true
                self?.viewModel.input.useSafetyFallback()
            })
            .disposed(by: disposeBag)

        viewModel.output.errorOccured
            .subscribe(onNext: { [weak self] in
                self?.errorLabel.text = $0.presentationDescription
                self?.errorLabel.isHidden = false
            })
            .disposed(by: disposeBag)
    }

}

import AVFoundation
import AudioToolbox
import SwiftUI
import UIKit
import Vision

struct CameraScannerView: UIViewControllerRepresentable {
    @Binding var recognizedText: String
    let onSupplement: (Supplement, String) -> Void

    func makeUIViewController(context: Context) -> CameraScannerViewController {
        let controller = CameraScannerViewController()
        controller.onText = { recognizedText = $0 }
        controller.onSupplement = onSupplement
        return controller
    }

    func updateUIViewController(_ uiViewController: CameraScannerViewController, context: Context) {
        uiViewController.onText = { recognizedText = $0 }
    }
}

final class CameraScannerViewController: UIViewController, AVCaptureVideoDataOutputSampleBufferDelegate {
    var onText: ((String) -> Void)?
    var onSupplement: ((Supplement, String) -> Void)?

    private let session = AVCaptureSession()
    private let videoQueue = DispatchQueue(label: "ar-for-pharmacies.camera-ocr")
    private var previewLayer: AVCaptureVideoPreviewLayer?
    private var didScan = false
    private var isProcessing = false
    private var lastAnalysis = Date.distantPast

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        configureCamera()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = view.bounds
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if !session.isRunning {
            DispatchQueue.global(qos: .userInitiated).async { self.session.startRunning() }
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if session.isRunning {
            session.stopRunning()
        }
    }

    private func configureCamera() {
        session.sessionPreset = .high

        guard let device = AVCaptureDevice.default(for: .video),
              let input = try? AVCaptureDeviceInput(device: device),
              session.canAddInput(input) else {
            showCameraUnavailable()
            return
        }

        session.addInput(input)

        let output = AVCaptureVideoDataOutput()
        guard session.canAddOutput(output) else {
            showCameraUnavailable()
            return
        }

        session.addOutput(output)
        output.alwaysDiscardsLateVideoFrames = true
        output.setSampleBufferDelegate(self, queue: videoQueue)

        let previewLayer = AVCaptureVideoPreviewLayer(session: session)
        previewLayer.videoGravity = .resizeAspectFill
        view.layer.addSublayer(previewLayer)
        self.previewLayer = previewLayer
    }

    private func showCameraUnavailable() {
        let label = UILabel()
        label.text = "Camera unavailable"
        label.textColor = .white
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard !didScan, !isProcessing, Date().timeIntervalSince(lastAnalysis) > 0.8 else { return }
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }

        isProcessing = true
        lastAnalysis = Date()

        let request = VNRecognizeTextRequest { [weak self] request, _ in
            guard let self else { return }
            defer { self.isProcessing = false }

            let text = (request.results as? [VNRecognizedTextObservation])?
                .compactMap { $0.topCandidates(1).first?.string }
                .joined(separator: " ") ?? ""

            DispatchQueue.main.async {
                guard !self.didScan else { return }
                self.onText?(text)
            }

            guard let supplement = SafetyEngine.matchSupplement(in: text), !self.didScan else { return }

            DispatchQueue.main.async {
                guard !self.didScan else { return }
                self.didScan = true
                AudioServicesPlaySystemSound(SystemSoundID(kSystemSoundID_Vibrate))
                self.session.stopRunning()
                self.onSupplement?(supplement, text)
            }
        }

        request.recognitionLevel = .accurate
        request.recognitionLanguages = ["en-US"]
        request.usesLanguageCorrection = true

        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .right)
        try? handler.perform([request])
    }
}

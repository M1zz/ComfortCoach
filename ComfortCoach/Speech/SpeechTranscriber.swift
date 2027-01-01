import AVFoundation
import Foundation
import Observation
import Speech

/// Live dictation for the practice screen.
///
/// On-device recognition is requested whenever the device supports it, so a
/// practice session normally never leaves the phone. When it is unsupported the
/// system falls back to Apple's servers — the app states this in Settings
/// rather than quietly claiming more privacy than it delivers.
@MainActor
@Observable
final class SpeechTranscriber {

    enum Status: Equatable {
        case idle
        case recording
        case denied(String)
        case failed(String)
    }

    private(set) var status: Status = .idle
    private(set) var transcript: String = ""
    /// 0...1, drives the waveform. Smoothed so it does not flicker.
    private(set) var level: Double = 0
    private(set) var isOnDevice: Bool = false

    private let recognizer = SFSpeechRecognizer(locale: PracticeLanguage.current.speechLocale)
    private let audioEngine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?

    var isRecording: Bool { status == .recording }

    var isAvailable: Bool { recognizer?.isAvailable ?? false }

    // MARK: - Permissions

    func requestPermissions() async -> Bool {
        let speechGranted = await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { authStatus in
                continuation.resume(returning: authStatus == .authorized)
            }
        }
        guard speechGranted else {
            status = .denied(String(localized: "음성 인식 권한이 필요합니다. 설정 앱에서 허용하거나, 아래에서 직접 입력해 연습할 수 있습니다."))
            return false
        }

        let micGranted = await withCheckedContinuation { continuation in
            AVAudioApplication.requestRecordPermission { granted in
                continuation.resume(returning: granted)
            }
        }
        guard micGranted else {
            status = .denied(String(localized: "마이크 권한이 필요합니다. 설정 앱에서 허용하거나, 아래에서 직접 입력해 연습할 수 있습니다."))
            return false
        }

        return true
    }

    // MARK: - Recording

    func start() async {
        guard !isRecording else { return }
        guard await requestPermissions() else { return }
        guard let recognizer, recognizer.isAvailable else {
            status = .failed(String(localized: "지금은 음성 인식을 쓸 수 없습니다. 직접 입력해서 연습해 주세요."))
            return
        }

        transcript = ""
        level = 0

        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.record, mode: .measurement, options: .duckOthers)
            try session.setActive(true, options: .notifyOthersOnDeactivation)

            let request = SFSpeechAudioBufferRecognitionRequest()
            request.shouldReportPartialResults = true
            if recognizer.supportsOnDeviceRecognition {
                request.requiresOnDeviceRecognition = true
                isOnDevice = true
            } else {
                isOnDevice = false
            }
            if #available(iOS 16.0, *) {
                request.addsPunctuation = true
            }
            self.request = request

            let inputNode = audioEngine.inputNode
            let format = inputNode.outputFormat(forBus: 0)
            inputNode.removeTap(onBus: 0)
            inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
                request.append(buffer)
                let peak = Self.peakLevel(of: buffer)
                Task { @MainActor [weak self] in
                    self?.updateLevel(peak)
                }
            }

            audioEngine.prepare()
            try audioEngine.start()
            status = .recording

            task = recognizer.recognitionTask(with: request) { [weak self] result, error in
                Task { @MainActor [weak self] in
                    guard let self else { return }
                    if let result {
                        self.transcript = result.bestTranscription.formattedString
                        if result.isFinal { self.finishAudio() }
                    }
                    if error != nil {
                        // A cancelled task after stop() is expected; only surface
                        // errors that arrive while still recording.
                        if self.isRecording, self.transcript.isEmpty {
                            self.status = .failed(String(localized: "인식에 실패했습니다. 다시 시도하거나 직접 입력해 주세요."))
                        }
                        self.finishAudio()
                    }
                }
            }
        } catch {
            status = .failed(String(localized: "녹음을 시작하지 못했습니다. 직접 입력해서 연습해 주세요."))
            finishAudio()
        }
    }

    func stop() {
        guard isRecording else { return }
        request?.endAudio()
        finishAudio()
        status = .idle
    }

    func reset() {
        stop()
        transcript = ""
        level = 0
        status = .idle
    }

    /// Lets the user correct what dictation heard before it is scored.
    func overrideTranscript(_ text: String) {
        transcript = text
    }

    // MARK: - Internals

    private func finishAudio() {
        if audioEngine.isRunning {
            audioEngine.stop()
        }
        audioEngine.inputNode.removeTap(onBus: 0)
        task?.cancel()
        task = nil
        request = nil
        level = 0
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    private func updateLevel(_ peak: Double) {
        // Exponential smoothing keeps the waveform readable instead of jittery.
        level = level * 0.7 + peak * 0.3
    }

    private nonisolated static func peakLevel(of buffer: AVAudioPCMBuffer) -> Double {
        guard let channelData = buffer.floatChannelData else { return 0 }
        let frameLength = Int(buffer.frameLength)
        guard frameLength > 0 else { return 0 }

        var sum: Float = 0
        let samples = channelData[0]
        for index in 0..<frameLength {
            sum += samples[index] * samples[index]
        }
        let rms = sqrt(sum / Float(frameLength))
        // Map roughly -50 dB ... 0 dB onto 0 ... 1.
        let decibels = 20 * log10(max(rms, 0.000_001))
        let normalized = (Double(decibels) + 50) / 50
        return min(max(normalized, 0), 1)
    }
}

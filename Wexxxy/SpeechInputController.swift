import AVFoundation
import Speech

final class SpeechInputController {
    var onTranscript: ((String) -> Void)?
    var onError: ((String) -> Void)?
    private let engine = AVAudioEngine()
    private var recognizer = SFSpeechRecognizer()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?

    func start() {
        guard let recognizer = recognizer, recognizer.isAvailable else { report("speech recognition is unavailable right now"); return }
        SFSpeechRecognizer.requestAuthorization { [weak self] status in
            guard let self = self else { return }
            guard status == .authorized else { self.report("allow speech recognition in settings to use voice input"); return }
            AVAudioSession.sharedInstance().requestRecordPermission { granted in
                guard granted else { self.report("allow microphone access in settings to use voice input"); return }
                DispatchQueue.main.async { self.beginRecognition(using: recognizer) }
            }
        }
    }

    private func beginRecognition(using recognizer: SFSpeechRecognizer) {
        stop()
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.record, mode: .measurement, options: .duckOthers)
            try session.setActive(true, options: .notifyOthersOnDeactivation)
            request = SFSpeechAudioBufferRecognitionRequest()
            guard let request = request else { report("could not start voice input"); return }
            request.shouldReportPartialResults = true
            let input = engine.inputNode
            input.installTap(onBus: 0, bufferSize: 1024, format: input.outputFormat(forBus: 0)) { [weak self] buffer, _ in self?.request?.append(buffer) }
            engine.prepare(); try engine.start()
            task = recognizer.recognitionTask(with: request) { [weak self] result, error in
                if let result = result { DispatchQueue.main.async { self?.onTranscript?(result.bestTranscription.formattedString) } }
                if error != nil || (result?.isFinal ?? false) { self?.stop() }
            }
        } catch { report("voice input could not start") }
    }

    func stop() {
        if engine.isRunning { engine.stop() }
        if engine.inputNode.numberOfInputs > 0 { engine.inputNode.removeTap(onBus: 0) }
        request?.endAudio(); task?.cancel(); request = nil; task = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    private func report(_ message: String) { DispatchQueue.main.async { self.onError?(message) } }
    deinit { stop() }
}

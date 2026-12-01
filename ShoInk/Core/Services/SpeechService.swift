import AVFoundation

/// Đọc tiếng Nhật. Luôn truyền **kana** (trường `reading`) để tránh đọc sai kanji nhiều âm.
protocol SpeechServicing: AnyObject {
    var isSpeaking: Bool { get }
    func speak(_ text: String)
    func stop()
}

final class SpeechService: NSObject, SpeechServicing {
    private let synthesizer = AVSpeechSynthesizer()
    private let voice = AVSpeechSynthesisVoice(language: "ja-JP")

    var isSpeaking: Bool { synthesizer.isSpeaking }

    func speak(_ text: String) {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = voice
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.85
        synthesizer.speak(utterance)
    }

    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
    }
}

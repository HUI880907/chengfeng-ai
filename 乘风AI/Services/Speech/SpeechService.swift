import Foundation
import AVFoundation
import Combine

class SpeechService: ObservableObject {
    @Published var isSpeaking: Bool = false
    
    private let synthesizer = AVSpeechSynthesizer()
    private var currentUtterance: AVSpeechUtterance?
    
    func speak(text: String, rate: Double = 0.5, pitch: Double = 1.0, language: String = "zh-CN") {
        if synthesizer.isSpeaking {
            stop()
        }
        
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * Float(rate)
        utterance.pitchMultiplier = Float(pitch)
        utterance.voice = AVSpeechSynthesisVoice(language: language)
        currentUtterance = utterance
        
        DispatchQueue.main.async {
            self.isSpeaking = true
        }
        synthesizer.speak(utterance)
    }
    
    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
        DispatchQueue.main.async {
            self.isSpeaking = false
        }
    }
    
    func pause() {
        synthesizer.pauseSpeaking(at: .immediate)
    }
    
    func resume() {
        synthesizer.continueSpeaking()
    }
    
    func availableLanguages() -> [String] {
        let voices = AVSpeechSynthesisVoice.speechVoices()
        let languages = Set(voices.map { $0.language })
        return Array(languages).sorted()
    }
}

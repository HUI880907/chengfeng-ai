import Foundation

class SpeechSettings: ObservableObject {
    @Published var rate: Double = 0.5
    @Published var pitch: Double = 1.0
    @Published var language: String = "zh-CN"
}

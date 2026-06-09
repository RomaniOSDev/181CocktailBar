import Foundation

struct InstructionStep: Identifiable, Codable, Equatable {
    let id: UUID
    var text: String
    var timerSeconds: Int?

    init(id: UUID = UUID(), text: String, timerSeconds: Int? = nil) {
        self.id = id
        self.text = text
        self.timerSeconds = timerSeconds
    }

    var timerLabel: String? {
        guard let timerSeconds, timerSeconds > 0 else { return nil }
        if timerSeconds >= 60 {
            let minutes = timerSeconds / 60
            let seconds = timerSeconds % 60
            if seconds == 0 { return "\(minutes) min" }
            return "\(minutes)m \(seconds)s"
        }
        return "\(timerSeconds) sec"
    }
}

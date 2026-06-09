import SwiftUI

struct InstructionStepsView: View {
    let steps: [InstructionStep]

    var body: some View {
        VStack(spacing: 10) {
            ForEach(Array(steps.enumerated()), id: \.element.id) { index, step in
                HStack(alignment: .top, spacing: 12) {
                    Text("\(index + 1)")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AppTheme.background)
                        .frame(width: 28, height: 28)
                        .background { Circle().fill(AppTheme.accent) }

                    VStack(alignment: .leading, spacing: 8) {
                        Text(step.text)
                            .foregroundStyle(AppTheme.textPrimary)
                            .font(.body)
                            .fixedSize(horizontal: false, vertical: true)

                        if let seconds = step.timerSeconds, seconds > 0 {
                            StepTimerView(totalSeconds: seconds)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(12)
                .depthInset(radius: 12)
            }
        }
    }
}

struct StepTimerView: View {
    let totalSeconds: Int

    @State private var remaining: Int = 0
    @State private var isRunning = false
    @State private var timer: Timer?

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: isRunning ? "timer.circle.fill" : "timer")
                .foregroundStyle(AppTheme.accent)

            Text(timeString(remaining > 0 ? remaining : totalSeconds))
                .font(.subheadline.monospacedDigit().weight(.semibold))
                .foregroundStyle(AppTheme.textPrimary)

            Spacer()

            Button(isRunning ? "Pause" : "Start") { toggleTimer() }
                .font(.caption.weight(.bold))
                .foregroundStyle(AppTheme.background)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background { Capsule().fill(AppTheme.accent) }
                .clipShape(Capsule())

            if remaining > 0 && remaining < totalSeconds {
                Button("Reset") { resetTimer() }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppTheme.textSecondary)
            }
        }
        .padding(10)
        .background {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(AppTheme.accent.opacity(0.08))
                .overlay {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(AppTheme.accent.opacity(0.18), lineWidth: 1)
                }
        }
        .onDisappear { stopTimer() }
    }

    private func toggleTimer() {
        if isRunning { stopTimer() }
        else {
            if remaining == 0 { remaining = totalSeconds }
            isRunning = true
            timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
                if remaining > 0 { remaining -= 1 }
                else { stopTimer() }
            }
        }
    }

    private func resetTimer() {
        stopTimer()
        remaining = 0
    }

    private func stopTimer() {
        isRunning = false
        timer?.invalidate()
        timer = nil
    }

    private func timeString(_ seconds: Int) -> String {
        String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}

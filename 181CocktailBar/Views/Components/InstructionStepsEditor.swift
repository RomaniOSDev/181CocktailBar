import SwiftUI

struct InstructionStepsEditor: View {
    @Binding var steps: [InstructionStep]

    var body: some View {
        VStack(spacing: 10) {
            ForEach($steps) { $step in
                VStack(alignment: .leading, spacing: 8) {
                    TextField("Step description", text: $step.text, axis: .vertical)
                        .lineLimit(2...4)
                        .foregroundStyle(AppTheme.textPrimary)
                        .padding(10)
                        .depthInset()

                    HStack {
                        Image(systemName: "timer")
                            .foregroundStyle(AppTheme.accent)
                            .font(.caption)
                        Text("Timer (sec)")
                            .font(.caption)
                            .foregroundStyle(AppTheme.textSecondary)
                        Spacer()
                        TextField("0", value: timerBinding(for: $step), format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 64)
                            .padding(6)
                            .depthInset(radius: 8)
                            .foregroundStyle(AppTheme.textPrimary)
                    }
                }
                .padding(10)
                .depthInset(radius: 12)
            }
            .onDelete { offsets in
                steps.remove(atOffsets: offsets)
                if steps.isEmpty { steps = [InstructionStep(text: "")] }
            }

            Button { steps.append(InstructionStep(text: "")) } label: {
                Label("Add Step", systemImage: "plus.circle.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.accent)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(AppTheme.accent.opacity(0.08))
                            .overlay {
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .strokeBorder(AppTheme.accent.opacity(0.18), lineWidth: 1)
                            }
                    }
            }
        }
    }

    private func timerBinding(for step: Binding<InstructionStep>) -> Binding<Int> {
        Binding(
            get: { step.wrappedValue.timerSeconds ?? 0 },
            set: { step.wrappedValue.timerSeconds = $0 > 0 ? $0 : nil }
        )
    }
}

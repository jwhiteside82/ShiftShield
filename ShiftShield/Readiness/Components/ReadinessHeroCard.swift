import SwiftUI

struct ReadinessHeroCard: View {
    let entry: ReadinessEntry?

    private var score: Int { entry?.readinessScore ?? 0 }
    private var label: String { entry?.readinessLabel ?? "Not Logged" }

    private var scoreColor: Color {
        switch score {
        case 80...100: return AppColors.positiveGreen
        case 60..<80:  return AppColors.accent
        case 40..<60:  return AppColors.warningAmber
        default:       return AppColors.heavyRed
        }
    }

    var body: some View {
        HStack(spacing: 20) {
            scoreDial
            VStack(alignment: .leading, spacing: 6) {
                Text("Shift Readiness")
                    .font(.caption).fontWeight(.medium)
                    .foregroundStyle(.white.opacity(0.75))
                Text(label)
                    .font(.title2).fontWeight(.bold)
                    .foregroundStyle(.white)
                if let e = entry {
                    HStack(spacing: 12) {
                        statPill(icon: "moon.fill", value: String(format: "%.1fh", e.sleepHours))
                        statPill(icon: "bolt.fill", value: "Fatigue \(e.fatigueLevel)/5")
                    }
                } else {
                    Text("Tap + to log your pre-shift status")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                }
            }
            Spacer()
        }
        .padding(20)
        .background(AppColors.heroGradient)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private var scoreDial: some View {
        ZStack {
            Circle()
                .stroke(.white.opacity(0.2), lineWidth: 6)
            Circle()
                .trim(from: 0, to: CGFloat(score) / 100.0)
                .stroke(.white, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 0.8), value: score)
            VStack(spacing: 0) {
                Text("\(score)")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text("/ 100")
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(.white.opacity(0.7))
            }
        }
        .frame(width: 72, height: 72)
    }

    private func statPill(icon: String, value: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 9))
            Text(value).font(.caption2).fontWeight(.medium)
        }
        .foregroundStyle(.white.opacity(0.85))
        .padding(.horizontal, 8).padding(.vertical, 4)
        .background(.white.opacity(0.15))
        .clipShape(Capsule())
    }
}

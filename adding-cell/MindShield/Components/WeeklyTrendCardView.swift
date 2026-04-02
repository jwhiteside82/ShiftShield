import SwiftUI

struct WeeklyTrendCardView: View {
    private let data = SampleData.weeklyTrend
    private let maxScore: Double = 5.0

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            headerRow
            trendChart
        }
        .padding(18)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var headerRow: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Your Week")
                    .font(.headline)
                Text("Wellness trend across shifts")
                    .font(.caption)
                    .foregroundStyle(AppColors.subtleText)
            }
            Spacer()
            trendBadge
        }
    }

    private var trendBadge: some View {
        let avg = data.map(\.score).reduce(0, +) / Double(data.count)
        let label = avg >= 3.5 ? "Steady" : avg >= 2.5 ? "Watch" : "Support"
        let color = avg >= 3.5 ? AppColors.positiveGreen : avg >= 2.5 ? AppColors.warningAmber : AppColors.heavyRed
        return Text(label)
            .font(.caption).fontWeight(.semibold)
            .foregroundStyle(color)
            .padding(.horizontal, 10).padding(.vertical, 5)
            .background(color.opacity(0.14))
            .clipShape(Capsule())
    }

    private var trendChart: some View {
        HStack(alignment: .bottom, spacing: 10) {
            ForEach(data) { point in
                VStack(spacing: 6) {
                    barView(for: point)
                    Text(point.day)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(AppColors.subtleText)
                }
            }
        }
        .frame(height: 120)
        .frame(maxWidth: .infinity)
    }

    private func barView(for point: TrendPoint) -> some View {
        let fraction = CGFloat(point.score / maxScore)
        let color = point.score >= 3.5 ? AppColors.positiveGreen : point.score >= 2.5 ? AppColors.warningAmber : AppColors.heavyRed
        return RoundedRectangle(cornerRadius: 6, style: .continuous)
            .fill(color.gradient)
            .frame(width: 28, height: max(12, 100 * fraction))
    }
}

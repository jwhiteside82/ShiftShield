import SwiftUI
import HealthKit

// MARK: - Sleep Import Sheet

struct SleepImportSheet: View {
    @Binding var isPresented: Bool
    var onImport: (NightlySleepSummary) -> Void

    @StateObject private var hk = HealthKitManager.shared
    @State private var selected: NightlySleepSummary?
    @State private var didAuthorize = false

    var body: some View {
        NavigationStack {
            Group {
                if !hk.isAvailable {
                    unavailableView
                } else if hk.authorizationStatus == .notDetermined && !didAuthorize {
                    permissionView
                } else if hk.isLoading {
                    loadingView
                } else if hk.recentSleepSummaries.isEmpty {
                    emptyView
                } else {
                    summaryList
                }
            }
            .navigationTitle("Import Sleep")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { isPresented = false }
                }
            }
            .task {
                if hk.authorizationStatus == .sharingAuthorized {
                    await hk.fetchRecentSleep(nights: 7)
                }
            }
        }
        .presentationDetents([.large])
    }

    // MARK: - States

    private var permissionView: some View {
        VStack(spacing: 28) {
            Spacer()
            Image(systemName: "applewatch")
                .font(.system(size: 64))
                .foregroundStyle(AppColors.accent)
            VStack(spacing: 10) {
                Text("Import Sleep from Apple Watch")
                    .font(.title2).fontWeight(.bold)
                    .multilineTextAlignment(.center)
                Text("ShiftShield reads your sleep data to pre-fill your readiness log so you don't have to guess how long you slept.")
                    .font(.subheadline)
                    .foregroundStyle(AppColors.subtleText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
            }
            VStack(spacing: 12) {
                featurePill(icon: "moon.zzz.fill", text: "Sleep duration & stages")
                featurePill(icon: "chart.bar.fill", text: "7-night trend tracking")
                featurePill(icon: "checkmark.shield.fill", text: "Auto-fills fatigue level")
            }
            Button {
                Task {
                    didAuthorize = true
                    await hk.requestAuthorization()
                    await hk.fetchRecentSleep(nights: 7)
                }
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "heart.fill")
                    Text("Connect Health")
                }
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(AppColors.accent)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .padding(.horizontal, 28)
            Spacer()
        }
        .background(AppColors.surfaceBackground.ignoresSafeArea())
    }

    private func featurePill(icon: String, text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(AppColors.accent)
                .frame(width: 28)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(AppColors.primaryText)
            Spacer()
            Image(systemName: "checkmark")
                .font(.caption)
                .foregroundStyle(AppColors.positiveGreen)
        }
        .padding(.horizontal, 20).padding(.vertical, 12)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .padding(.horizontal, 28)
    }

    private var loadingView: some View {
        VStack(spacing: 20) {
            Spacer()
            ProgressView().scaleEffect(1.4)
            Text("Reading sleep data…")
                .font(.subheadline).foregroundStyle(AppColors.subtleText)
            Spacer()
        }
    }

    private var unavailableView: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "heart.slash.fill")
                .font(.system(size: 52))
                .foregroundStyle(AppColors.subtleText)
            Text("HealthKit Not Available")
                .font(.headline)
            Text("Sleep import requires an iPhone with HealthKit support.")
                .font(.subheadline).foregroundStyle(AppColors.subtleText)
                .multilineTextAlignment(.center).padding(.horizontal, 32)
            Spacer()
        }
    }

    private var emptyView: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "moon.stars.fill")
                .font(.system(size: 52))
                .foregroundStyle(AppColors.subtleText)
            Text("No Sleep Data Found")
                .font(.headline)
            Text("Make sure your Apple Watch is tracking sleep in the Health app and try again.")
                .font(.subheadline).foregroundStyle(AppColors.subtleText)
                .multilineTextAlignment(.center).padding(.horizontal, 32)
            if let err = hk.lastError {
                Text(err).font(.caption).foregroundStyle(AppColors.heavyRed)
                    .multilineTextAlignment(.center).padding(.horizontal, 32)
            }
            Spacer()
        }
    }

    // MARK: - Summary List

    private var summaryList: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                importBanner
                    .padding(.horizontal, 16).padding(.top, 12).padding(.bottom, 4)
                ForEach(hk.recentSleepSummaries) { summary in
                    SleepSummaryRow(summary: summary, isSelected: selected?.id == summary.id)
                        .onTapGesture { selected = summary }
                        .padding(.horizontal, 16).padding(.vertical, 6)
                }
                if let sel = selected {
                    importButton(sel)
                        .padding(.horizontal, 16).padding(.top, 12).padding(.bottom, 32)
                }
            }
        }
        .background(AppColors.surfaceBackground.ignoresSafeArea())
    }

    private var importBanner: some View {
        HStack(spacing: 10) {
            Image(systemName: "applewatch")
                .foregroundStyle(AppColors.accent)
            Text("Select a night to import into your readiness log")
                .font(.caption).foregroundStyle(AppColors.subtleText)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.accent.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func importButton(_ summary: NightlySleepSummary) -> some View {
        Button {
            onImport(summary)
            isPresented = false
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "arrow.down.circle.fill")
                Text("Import \(String(format: "%.1f", summary.totalSleepHours))h Sleep")
            }
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(AppColors.accent)
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }
}

// MARK: - Sleep Summary Row

struct SleepSummaryRow: View {
    let summary: NightlySleepSummary
    let isSelected: Bool

    private var dateLabel: String {
        let f = DateFormatter()
        f.dateFormat = "EEE, MMM d"
        return f.string(from: summary.date)
    }

    private var timeRangeLabel: String {
        guard let last = summary.samples.sorted(by: { $0.endDate > $1.endDate }).first else { return "" }
        let f = DateFormatter(); f.dateStyle = .none; f.timeStyle = .short
        return "\(f.string(from: summary.date)) – \(f.string(from: last.endDate))"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(dateLabel)
                        .font(.subheadline).fontWeight(.bold)
                        .foregroundStyle(AppColors.primaryText)
                    Text(summary.sourceDevice)
                        .font(.caption2).foregroundStyle(AppColors.subtleText)
                }
                Spacer()
                qualityBadge
            }
            sleepBar
            stageRow
        }
        .padding(16)
        .background(isSelected ? AppColors.accent.opacity(0.08) : AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(isSelected ? AppColors.accent : Color.clear, lineWidth: 2)
        )
        .animation(.easeOut(duration: 0.2), value: isSelected)
    }

    private var qualityBadge: some View {
        let color: Color = summary.totalSleepHours >= 7 ? AppColors.positiveGreen
                         : summary.totalSleepHours >= 5.5 ? AppColors.warningAmber
                         : AppColors.heavyRed
        return VStack(alignment: .trailing, spacing: 2) {
            Text(String(format: "%.1fh", summary.totalSleepHours))
                .font(.title3).fontWeight(.bold).foregroundStyle(color)
            Text(summary.qualityLabel)
                .font(.caption2).foregroundStyle(color)
        }
    }

    private var sleepBar: some View {
        let total = summary.timeInBedHours
        let deepFrac = total > 0 ? CGFloat(summary.deepSleepMinutes) / (total * 60) : 0
        let remFrac  = total > 0 ? CGFloat(summary.remSleepMinutes)  / (total * 60) : 0
        let lightFrac = total > 0 ? CGFloat(summary.lightSleepMinutes) / (total * 60) : 0
        let awakeFrac = total > 0 ? CGFloat(summary.awakeMinutes) / (total * 60) : 0

        return GeometryReader { geo in
            HStack(spacing: 2) {
                if deepFrac > 0 {
                    RoundedRectangle(cornerRadius: 3).fill(Color.indigo)
                        .frame(width: geo.size.width * deepFrac)
                }
                if remFrac > 0 {
                    RoundedRectangle(cornerRadius: 3).fill(Color.purple)
                        .frame(width: geo.size.width * remFrac)
                }
                if lightFrac > 0 {
                    RoundedRectangle(cornerRadius: 3).fill(AppColors.accent.opacity(0.7))
                        .frame(width: geo.size.width * lightFrac)
                }
                if awakeFrac > 0 {
                    RoundedRectangle(cornerRadius: 3).fill(AppColors.warningAmber.opacity(0.5))
                        .frame(width: max(4, geo.size.width * awakeFrac))
                }
            }
        }
        .frame(height: 10)
        .clipShape(RoundedRectangle(cornerRadius: 5))
    }

    private var stageRow: some View {
        HStack(spacing: 16) {
            if summary.deepSleepMinutes > 0 {
                stagePill(color: .indigo, label: "Deep", minutes: summary.deepSleepMinutes)
            }
            if summary.remSleepMinutes > 0 {
                stagePill(color: .purple, label: "REM", minutes: summary.remSleepMinutes)
            }
            if summary.lightSleepMinutes > 0 {
                stagePill(color: AppColors.accent.opacity(0.8), label: "Light", minutes: summary.lightSleepMinutes)
            }
            if summary.awakeMinutes > 0 {
                stagePill(color: AppColors.warningAmber.opacity(0.7), label: "Awake", minutes: summary.awakeMinutes)
            }
            Spacer()
            HStack(spacing: 4) {
                Image(systemName: "shield.checkered")
                    .font(.caption2).foregroundStyle(AppColors.subtleText)
                Text("\(summary.efficiency)% eff.")
                    .font(.caption2).foregroundStyle(AppColors.subtleText)
            }
        }
    }

    private func stagePill(color: Color, label: String, minutes: Int) -> some View {
        let h = minutes / 60
        let m = minutes % 60
        let text = h > 0 ? "\(h)h\(m)m" : "\(m)m"
        return VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Circle().fill(color).frame(width: 6, height: 6)
                Text(label).font(.caption2).foregroundStyle(AppColors.subtleText)
            }
            Text(text).font(.caption).fontWeight(.semibold).foregroundStyle(AppColors.primaryText)
        }
    }
}

// MARK: - Preview helper

extension NightlySleepSummary: Identifiable {
    var id: Date { date }
}

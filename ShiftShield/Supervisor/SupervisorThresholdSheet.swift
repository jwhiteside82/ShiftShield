import SwiftUI

struct SupervisorThresholdSheet: View {
    @Binding var isPresented: Bool
    @EnvironmentObject private var state: AppState
    @State private var threshold: Double = 60

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    hero
                    slider
                    explainer
                }
                .padding(20)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Supervisor Alert")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { isPresented = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        state.supervisorAlertThreshold = Int(threshold)
                        isPresented = false
                    }
                    .fontWeight(.semibold).tint(AppColors.accent)
                }
            }
            .onAppear { threshold = Double(state.supervisorAlertThreshold) }
        }
    }

    private var color: Color {
        let t = Int(threshold)
        return t >= 70 ? AppColors.heavyRed : t >= 50 ? AppColors.warningAmber : AppColors.positiveGreen
    }

    private var hero: some View {
        VStack(spacing: 6) {
            Text("\(Int(threshold))")
                .font(.system(size: 64, weight: .black, design: .rounded))
                .foregroundStyle(color)
            Text("Readiness Alert Threshold")
                .font(.subheadline).foregroundStyle(AppColors.subtleText)
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .background(color.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var slider: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("30").font(.caption2).foregroundStyle(AppColors.subtleText)
                Slider(value: $threshold, in: 30...90, step: 5).tint(color)
                Text("90").font(.caption2).foregroundStyle(AppColors.subtleText)
            }
        }
        .padding(14)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var explainer: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("How it works", systemImage: "info.circle.fill")
                .font(.subheadline).fontWeight(.semibold)
                .foregroundStyle(AppColors.accent)
            Text("When your daily readiness score drops below \(Int(threshold))/100, your supervisor will receive an immediate push notification so they can check in with you.")
                .font(.footnote).foregroundStyle(AppColors.subtleText)
            Text("Alerts fire at most once per day to avoid noise.")
                .font(.caption2).foregroundStyle(AppColors.subtleText)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

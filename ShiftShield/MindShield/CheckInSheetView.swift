import SwiftUI

struct CheckInSheetView: View {
    @Binding var isPresented: Bool
    @EnvironmentObject private var state: AppState
    @State private var heaviness: Double = 3
    @State private var teamSupport: Double = 3
    @State private var bandwidth: Double = 3
    @State private var note = ""
    @State private var saved = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 28) {
                    privacyBanner
                    sliderSection(title: "How heavy does today feel?", value: $heaviness, low: "Light", high: "Heavy")
                    sliderSection(title: "How supported by your team?", value: $teamSupport, low: "Alone", high: "Supported")
                    sliderSection(title: "Mental bandwidth right now?", value: $bandwidth, low: "Stretched", high: "Clear")
                    noteSection
                }
                .padding(20)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Check‑In")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { isPresented = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveEntry() }
                        .fontWeight(.semibold)
                        .tint(AppColors.accent)
                }
            }
            .overlay { if saved { savedOverlay } }
        }
    }

    // MARK: - Sub-views

    private var privacyBanner: some View {
        HStack(spacing: 10) {
            Image(systemName: "lock.shield.fill").foregroundStyle(AppColors.accent)
            Text("Your answers are private. Only anonymous trends are ever visible to leadership.")
                .font(.caption).foregroundStyle(AppColors.subtleText)
        }
        .padding(14)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func sliderSection(title: String, value: Binding<Double>, low: String, high: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.subheadline).fontWeight(.semibold)
            HStack {
                Text(low).font(.caption).foregroundStyle(AppColors.subtleText)
                Slider(value: value, in: 1...5, step: 1).tint(AppColors.accent)
                Text(high).font(.caption).foregroundStyle(AppColors.subtleText)
            }
            Text("\(Int(value.wrappedValue)) / 5")
                .font(.caption2).foregroundStyle(AppColors.subtleText)
        }
    }

    private var noteSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Anything on your mind? (optional)")
                .font(.subheadline).fontWeight(.semibold)
            TextField("e.g. Tough call this morning…", text: $note, axis: .vertical)
                .lineLimit(3...5)
                .padding(12)
                .background(AppColors.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }

    private var savedOverlay: some View {
        VStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 52)).foregroundStyle(AppColors.positiveGreen)
            Text("Check‑in saved").font(.headline)
            Text("Take care of yourself out there.")
                .font(.subheadline).foregroundStyle(AppColors.subtleText)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial)
        .transition(.opacity)
    }

    // MARK: - Action

    private func saveEntry() {
        let entry = WellnessCheckIn(
            heaviness: Int(heaviness),
            teamSupport: Int(teamSupport),
            bandwidth: Int(bandwidth),
            note: note.isEmpty ? nil : note
        )
        state.addCheckIn(entry)
        withAnimation { saved = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { isPresented = false }
    }
}

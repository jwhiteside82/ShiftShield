import SwiftUI

// MARK: - Road Closure Card (shown in Handoff Dashboard)

struct RoadClosureCard: View {
    @ObservedObject private var store = RoadClosureStore.shared
    let onAddTapped: () -> Void
    let onRouteTapped: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            headerRow
            if store.closures.isEmpty {
                emptyState
            } else {
                ForEach(store.closures) { closure in
                    closureRow(closure)
                    if closure.id != store.closures.last?.id {
                        Divider().padding(.leading, 42)
                    }
                }
            }
            if !store.activeClosures.isEmpty {
                routeButton
            }
        }
        .padding(18)
        .background(
            LinearGradient(
                colors: [AppColors.heavyRed.opacity(0.07), AppColors.cardBackground],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(AppColors.heavyRed.opacity(0.2), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    // MARK: - Header

    private var headerRow: some View {
        HStack {
            Label("Construction & Road Closures", systemImage: "cone.fill")
                .font(.headline)
                .foregroundStyle(.primary)
            Spacer()
            Button(action: onAddTapped) {
                Label("Add", systemImage: "plus")
                    .font(.caption).fontWeight(.semibold)
                    .foregroundStyle(AppColors.heavyRed)
                    .padding(.horizontal, 10).padding(.vertical, 5)
                    .background(AppColors.heavyRed.opacity(0.12))
                    .clipShape(Capsule())
            }
        }
    }

    // MARK: - Closure Row

    private func closureRow(_ closure: RoadClosure) -> some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle()
                    .fill(closure.severity.color.opacity(0.15))
                    .frame(width: 32, height: 32)
                Image(systemName: closure.severity.icon)
                    .font(.caption)
                    .foregroundStyle(closure.severity.color)
            }
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(closure.title)
                        .font(.subheadline).fontWeight(.semibold)
                        .foregroundStyle(closure.isActive ? .primary : AppColors.subtleText)
                    if !closure.isActive {
                        Text("CLEARED")
                            .font(.system(size: 9, weight: .black))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 6).padding(.vertical, 2)
                            .background(AppColors.positiveGreen)
                            .clipShape(Capsule())
                    }
                }
                if !closure.affectedArea.isEmpty {
                    Text(closure.affectedArea)
                        .font(.caption)
                        .foregroundStyle(closure.severity.color)
                }
                if !closure.details.isEmpty {
                    Text(closure.details)
                        .font(.caption)
                        .foregroundStyle(AppColors.subtleText)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                HStack(spacing: 8) {
                    Text(closure.addedBy)
                        .font(.caption2).fontWeight(.medium)
                        .foregroundStyle(AppColors.subtleText)
                    Text("·")
                        .font(.caption2).foregroundStyle(AppColors.subtleText)
                    Text(relativeTime(closure.date))
                        .font(.caption2).foregroundStyle(AppColors.subtleText)
                }
            }
            Spacer()
            // Toggle active/cleared
            Button {
                store.toggle(closure)
            } label: {
                Image(systemName: closure.isActive ? "checkmark.circle" : "arrow.uturn.left.circle")
                    .font(.callout)
                    .foregroundStyle(closure.isActive ? AppColors.subtleText : AppColors.accent)
            }
        }
        .padding(.vertical, 4)
        .opacity(closure.isActive ? 1.0 : 0.6)
    }

    // MARK: - Route Button

    private var routeButton: some View {
        Button(action: onRouteTapped) {
            HStack(spacing: 8) {
                Image(systemName: "arrow.triangle.turn.up.right.circle.fill")
                    .font(.callout)
                Text("Find Alternate Route")
                    .font(.subheadline).fontWeight(.semibold)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption).fontWeight(.semibold)
            }
            .foregroundStyle(.white)
            .padding(12)
            .background(
                LinearGradient(
                    colors: [AppColors.accent, AppColors.accent.opacity(0.75)],
                    startPoint: .leading, endPoint: .trailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        HStack(spacing: 10) {
            Image(systemName: "road.lanes").foregroundStyle(AppColors.subtleText)
            Text("No closures reported — tap Add to post one")
                .font(.caption).foregroundStyle(AppColors.subtleText)
        }
        .padding(.vertical, 6)
    }

    private func relativeTime(_ date: Date) -> String {
        let diff = Int(-date.timeIntervalSinceNow / 3600)
        if diff < 1 { return "Just now" }
        if diff < 24 { return "\(diff)h ago" }
        return "\(diff / 24)d ago"
    }
}

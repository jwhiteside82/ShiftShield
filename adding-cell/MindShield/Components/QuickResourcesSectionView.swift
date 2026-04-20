import SwiftUI

struct QuickResourcesSectionView: View {
    @EnvironmentObject private var state: AppState
    private let resources = SampleData.resources
    @State private var selectedResource: WellnessResource?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Support & Resources")
                .font(.headline)
            LazyVGrid(
                columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)],
                spacing: 12
            ) {
                ForEach(resources) { res in
                    Button {
                        selectedResource = res
                    } label: {
                        resourceCard(res)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .sheet(item: $selectedResource) { res in
            ResourceDetailView(resource: res)
                .environmentObject(state)
        }
    }

    private func resourceCard(_ res: WellnessResource) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: res.icon)
                    .font(.title3)
                    .foregroundStyle(namedColor(res.color))
                Spacer()
                if res.detail != nil {
                    Image(systemName: "chevron.right")
                        .font(.caption2)
                        .foregroundStyle(AppColors.subtleText)
                }
            }
            Text(res.title)
                .font(.subheadline).fontWeight(.semibold)
                .foregroundStyle(.primary)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
            Text(res.subtitle)
                .font(.caption)
                .foregroundStyle(AppColors.subtleText)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func namedColor(_ name: String) -> Color {
        switch name {
        case "AccentTeal":    return AppColors.accent
        case "PositiveGreen": return AppColors.positiveGreen
        case "WarningAmber":  return AppColors.warningAmber
        case "HeavyRed":      return AppColors.heavyRed
        case "PurpleVibe":    return Color.purple
        case "BlueCalm":      return Color.blue
        case "IndigoVibe":    return Color.indigo
        default:              return AppColors.accent
        }
    }
}

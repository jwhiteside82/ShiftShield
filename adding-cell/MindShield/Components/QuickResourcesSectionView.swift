import SwiftUI

struct QuickResourcesSectionView: View {
    private let resources = SampleData.resources

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Support & Resources")
                .font(.headline)
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                ForEach(resources) { res in
                    resourceCard(res)
                }
            }
        }
    }

    private func resourceCard(_ res: WellnessResource) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: res.icon)
                .font(.title3)
                .foregroundStyle(Color(res.color))
            Text(res.title)
                .font(.subheadline).fontWeight(.semibold)
                .lineLimit(1)
            Text(res.subtitle)
                .font(.caption)
                .foregroundStyle(AppColors.subtleText)
                .lineLimit(2)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

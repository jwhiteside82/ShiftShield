import SwiftUI

struct ResourceDetailView: View {
    let resource: WellnessResource

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    if let detail = resource.detail {
                        descriptionCard(detail)
                        if !detail.techniques.isEmpty {
                            techniquesSection(detail.techniques)
                        }
                        if detail.phone != nil || detail.website != nil || detail.email != nil {
                            contactSection(detail)
                        }
                    }
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle(resource.title)
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: - Description

    private func descriptionCard(_ detail: ResourceDetail) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color(resource.color).opacity(0.15))
                        .frame(width: 48, height: 48)
                    Image(systemName: resource.icon)
                        .font(.title3)
                        .foregroundStyle(Color(resource.color))
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(resource.title)
                        .font(.headline)
                    Text(resource.subtitle)
                        .font(.caption)
                        .foregroundStyle(AppColors.subtleText)
                }
            }
            Text(detail.description)
                .font(.body)
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(18)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    // MARK: - Techniques

    private func techniquesSection(_ techniques: [AnxietyTechnique]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Techniques")
                .font(.headline)
                .padding(.horizontal, 4)
            ForEach(techniques) { technique in
                techniqueCard(technique)
            }
        }
    }

    private func techniqueCard(_ technique: AnxietyTechnique) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: technique.icon)
                    .font(.headline)
                    .foregroundStyle(AppColors.accent)
                    .frame(width: 28)
                Text(technique.title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Spacer()
                Label(technique.durationLabel, systemImage: "clock")
                    .font(.caption2)
                    .foregroundStyle(AppColors.subtleText)
            }
            VStack(alignment: .leading, spacing: 8) {
                ForEach(Array(technique.steps.enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .top, spacing: 10) {
                        Text("\(index + 1)")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)
                            .frame(width: 20, height: 20)
                            .background(AppColors.accent)
                            .clipShape(Circle())
                        Text(step)
                            .font(.caption)
                            .foregroundStyle(.primary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    // MARK: - Contact

    private func contactSection(_ detail: ResourceDetail) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Contact")
                .font(.headline)
                .padding(.horizontal, 4)
            VStack(spacing: 0) {
                if let phone = detail.phone {
                    contactRow(
                        icon: "phone.fill",
                        label: "Phone",
                        value: phone,
                        url: URL(string: "tel://\(phone.filter { $0.isNumber })")
                    )
                    Divider().padding(.leading, 52)
                }
                if let website = detail.website {
                    contactRow(
                        icon: "globe",
                        label: "Website",
                        value: websiteDisplay(website),
                        url: URL(string: website)
                    )
                    if detail.email != nil { Divider().padding(.leading, 52) }
                }
                if let email = detail.email {
                    contactRow(
                        icon: "envelope.fill",
                        label: "Email",
                        value: email,
                        url: URL(string: "mailto:\(email)")
                    )
                }
            }
            .background(AppColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private func contactRow(icon: String, label: String, value: String, url: URL?) -> some View {
        Group {
            if let url = url {
                Link(destination: url) {
                    contactRowContent(icon: icon, label: label, value: value)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            } else {
                contactRowContent(icon: icon, label: label, value: value)
            }
        }
    }

    private func contactRowContent(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundStyle(AppColors.accent)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption)
                    .foregroundStyle(AppColors.subtleText)
                Text(value)
                    .font(.subheadline)
                    .foregroundStyle(AppColors.accent)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(AppColors.subtleText)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
    }

    private func websiteDisplay(_ url: String) -> String {
        url.replacingOccurrences(of: "https://www.", with: "")
            .replacingOccurrences(of: "https://", with: "")
    }
}

// MARK: - Color extension for named colors

private extension Color {
    init(_ named: String) {
        switch named {
        case "AccentTeal":    self = AppColors.accent
        case "PositiveGreen": self = AppColors.positiveGreen
        case "WarningAmber":  self = AppColors.warningAmber
        case "HeavyRed":      self = AppColors.heavyRed
        default:              self = AppColors.accent
        }
    }
}

import SwiftUI

// MARK: - Butler County EAP View

struct EAPView: View {
    private let eap = SampleData.butlerCountyEAP

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    heroBanner
                    contactCard
                    servicesCard
                    confidentialityCard
                    crisisFootnote
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Butler County EAP")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: - Hero

    private var heroBanner: some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.blue.opacity(0.14))
                    .frame(width: 48, height: 48)
                Image(systemName: "building.2.crop.circle.fill")
                    .font(.title3)
                    .foregroundStyle(Color.blue)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text(eap.organization).font(.headline)
                Text(eap.description)
                    .font(.footnote).foregroundStyle(AppColors.subtleText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    // MARK: - Contact

    private var contactCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Contact").font(.headline).padding(.horizontal, 4)
            VStack(spacing: 0) {
                if let url = URL(string: "tel://\(eap.phone.filter { $0.isNumber })") {
                    Link(destination: url) {
                        contactRow(icon: "phone.fill", label: "24/7 Crisis Line", value: eap.phone, color: AppColors.heavyRed)
                    }
                    .buttonStyle(.plain)
                }
                Divider().padding(.leading, 52)
                HStack(spacing: 14) {
                    Image(systemName: "clock.fill")
                        .font(.subheadline).foregroundStyle(Color.blue).frame(width: 28)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Hours").font(.caption).foregroundStyle(AppColors.subtleText)
                        Text(eap.hours).font(.subheadline).foregroundStyle(.primary)
                    }
                    Spacer()
                }
                .padding(.horizontal, 18).padding(.vertical, 14)
                if let website = eap.website, let url = URL(string: website) {
                    Divider().padding(.leading, 52)
                    Link(destination: url) {
                        contactRow(icon: "globe", label: "Website",
                                   value: website.replacingOccurrences(of: "https://www.", with: "")
                                              .replacingOccurrences(of: "https://", with: ""),
                                   color: Color.blue)
                    }
                    .buttonStyle(.plain)
                }
            }
            .background(AppColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private func contactRow(icon: String, label: String, value: String, color: Color) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.subheadline).foregroundStyle(color).frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(label).font(.caption).foregroundStyle(AppColors.subtleText)
                Text(value).font(.subheadline).foregroundStyle(color)
            }
            Spacer()
            Image(systemName: "chevron.right").font(.caption).foregroundStyle(AppColors.subtleText)
        }
        .padding(.horizontal, 18).padding(.vertical, 14)
    }

    // MARK: - Services

    private var servicesCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Services Provided").font(.headline).padding(.horizontal, 4)
            VStack(spacing: 0) {
                ForEach(Array(eap.services.enumerated()), id: \.offset) { idx, service in
                    HStack(spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.caption).foregroundStyle(AppColors.positiveGreen)
                        Text(service).font(.subheadline).foregroundStyle(.primary)
                        Spacer()
                    }
                    .padding(.horizontal, 16).padding(.vertical, 12)
                    if idx < eap.services.count - 1 {
                        Divider().padding(.leading, 44)
                    }
                }
            }
            .background(AppColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    // MARK: - Confidentiality

    private var confidentialityCard: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "lock.shield.fill")
                .font(.title3).foregroundStyle(AppColors.accent)
            VStack(alignment: .leading, spacing: 6) {
                Text("Confidential & Voluntary").font(.subheadline).fontWeight(.semibold)
                Text("EAP services are completely confidential. Your employer is never notified that you used the program. Use of the EAP will not affect your employment status or security clearance.")
                    .font(.footnote).foregroundStyle(AppColors.subtleText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(16)
        .background(AppColors.accent.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    // MARK: - Crisis Footnote

    private var crisisFootnote: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "phone.badge.plus.fill")
                    .font(.footnote).foregroundStyle(AppColors.heavyRed)
                Text("If you are in immediate crisis, call one of these confidential first-responder lines:")
                    .font(.footnote).foregroundStyle(AppColors.subtleText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            VStack(alignment: .leading, spacing: 6) {
                if let url = URL(string: "tel://988") {
                    Link(destination: url) {
                        Label("988 — Suicide & Crisis Lifeline", systemImage: "phone.fill")
                            .font(.caption).fontWeight(.semibold).foregroundStyle(AppColors.heavyRed)
                    }
                }
                if let url = URL(string: "tel://12064593020") {
                    Link(destination: url) {
                        Label("Safe Call Now: 1-206-459-3020", systemImage: "phone.fill")
                            .font(.caption).fontWeight(.semibold).foregroundStyle(AppColors.heavyRed)
                    }
                }
            }
            .padding(.leading, 24)
        }
        .padding(14)
        .background(AppColors.heavyRed.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

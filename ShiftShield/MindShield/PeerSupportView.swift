import SwiftUI

// MARK: - Butler County Peer Support

struct PeerSupportView: View {
    @State private var selectedMember: PeerSupportMember?
    @State private var showConfirmation = false
    @State private var notificationSent = false

    private let members = SampleData.peerSupportMembers

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    heroBanner
                    confidentialityNote
                    Text("Team Members")
                        .font(.headline)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 4)
                    ForEach(members) { member in
                        memberCard(member)
                    }
                    crisisFootnote
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Butler County Peer Support")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(item: $selectedMember) { member in
            PeerSupportRequestSheet(member: member, onSent: {
                notificationSent = true
            })
        }
        .overlay(alignment: .top) {
            if notificationSent {
                sentBanner
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                            withAnimation { notificationSent = false }
                        }
                    }
            }
        }
        .animation(.easeInOut, value: notificationSent)
    }

    // MARK: - Hero

    private var heroBanner: some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(AppColors.warningAmber.opacity(0.15))
                    .frame(width: 48, height: 48)
                Image(systemName: "person.3.fill")
                    .font(.title3)
                    .foregroundStyle(AppColors.warningAmber)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("Butler County Peer Support").font(.headline)
                Text("Trained first responders ready to listen — peer-to-peer, confidential, and voluntary. You don't have to face it alone.")
                    .font(.footnote).foregroundStyle(AppColors.subtleText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    // MARK: - Confidentiality

    private var confidentialityNote: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "lock.shield.fill")
                .font(.footnote)
                .foregroundStyle(AppColors.accent)
            Text("All peer support conversations are confidential. Peer supporters are volunteers who have been through similar experiences and are trained to help.")
                .font(.footnote).foregroundStyle(AppColors.subtleText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .background(AppColors.accent.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    // MARK: - Member Card

    private func memberCard(_ member: PeerSupportMember) -> some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(AppColors.warningAmber.opacity(0.15))
                    .frame(width: 44, height: 44)
                Text(initials(member.name))
                    .font(.subheadline).fontWeight(.bold)
                    .foregroundStyle(AppColors.warningAmber)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(member.name).font(.subheadline).fontWeight(.semibold)
                if let role = member.role {
                    Text(role).font(.caption).foregroundStyle(AppColors.warningAmber)
                }
                if let url = URL(string: "tel://\(member.phone.filter { $0.isNumber })") {
                    Link(destination: url) {
                        Label(member.phone, systemImage: "phone.fill")
                            .font(.caption).foregroundStyle(AppColors.accent)
                    }
                }
            }
            Spacer()
            Button {
                selectedMember = member
            } label: {
                Text("Request Help")
                    .font(.caption).fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(AppColors.warningAmber)
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(14)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    // MARK: - Crisis Footnote

    private var crisisFootnote: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "phone.badge.plus.fill")
                    .font(.footnote).foregroundStyle(AppColors.heavyRed)
                Text("If you are in immediate crisis, please call one of these confidential lines:")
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

    // MARK: - Sent Banner

    private var sentBanner: some View {
        HStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill").foregroundStyle(.white)
            Text("Peer support notification sent").font(.subheadline).fontWeight(.semibold).foregroundStyle(.white)
        }
        .padding(.horizontal, 20).padding(.vertical, 14)
        .background(AppColors.positiveGreen)
        .clipShape(Capsule())
        .shadow(radius: 8)
        .padding(.top, 12)
    }

    // MARK: - Helpers

    private func initials(_ name: String) -> String {
        let parts = name.split(separator: " ")
        let letters = parts.prefix(2).compactMap { $0.first.map { String($0) } }
        return letters.joined()
    }
}

// MARK: - Request Sheet

struct PeerSupportRequestSheet: View {
    let member: PeerSupportMember
    let onSent: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var note: String = ""
    @State private var sent = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    // Member info
                    HStack(spacing: 14) {
                        ZStack {
                            Circle()
                                .fill(AppColors.warningAmber.opacity(0.15))
                                .frame(width: 56, height: 56)
                            Text(initials(member.name))
                                .font(.title3).fontWeight(.bold)
                                .foregroundStyle(AppColors.warningAmber)
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            Text(member.name).font(.headline)
                            if let role = member.role {
                                Text(role).font(.subheadline).foregroundStyle(AppColors.warningAmber)
                            }
                            if let url = URL(string: "tel://\(member.phone.filter { $0.isNumber })") {
                                Link(destination: url) {
                                    Label(member.phone, systemImage: "phone.fill")
                                        .font(.caption).foregroundStyle(AppColors.accent)
                                }
                            }
                        }
                        Spacer()
                    }
                    .padding(16)
                    .background(AppColors.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                    // Explanation
                    VStack(alignment: .leading, spacing: 8) {
                        Text("What happens when I request help?")
                            .font(.subheadline).fontWeight(.semibold)
                        Text("Tapping 'Send Request' will send a notification alerting \(member.name) that you are seeking peer support. They will reach out to you directly. This is completely voluntary and confidential.")
                            .font(.footnote).foregroundStyle(AppColors.subtleText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(16)
                    .background(AppColors.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                    // Optional note
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Optional Note").font(.subheadline).fontWeight(.semibold)
                        Text("Add context if you'd like (optional — not required).")
                            .font(.caption).foregroundStyle(AppColors.subtleText)
                        TextEditor(text: $note)
                            .frame(minHeight: 80)
                            .padding(10)
                            .background(AppColors.surfaceBackground)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                            )
                    }
                    .padding(16)
                    .background(AppColors.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                    // Send button
                    Button {
                        let nm = NotificationManager.shared
                        nm.sendPeerSupportAlert(memberName: member.name)
                        sent = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                            dismiss()
                            onSent()
                        }
                    } label: {
                        HStack {
                            if sent {
                                Image(systemName: "checkmark.circle.fill")
                                Text("Request Sent!")
                            } else {
                                Image(systemName: "paperplane.fill")
                                Text("Send Request to \(member.name.components(separatedBy: " ").first ?? member.name)")
                            }
                        }
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(sent ? AppColors.positiveGreen : AppColors.warningAmber)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .animation(.easeInOut, value: sent)

                    crisisNote
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Request Peer Support")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(AppColors.accent)
                }
            }
        }
    }

    private var crisisNote: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.footnote).foregroundStyle(AppColors.warningAmber)
            Text("If you are in immediate danger or crisis, call 988 or 911 immediately. Peer support is not a substitute for emergency services.")
                .font(.caption).foregroundStyle(AppColors.subtleText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .background(AppColors.warningAmber.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func initials(_ name: String) -> String {
        let parts = name.split(separator: " ")
        let letters = parts.prefix(2).compactMap { $0.first.map { String($0) } }
        return letters.joined()
    }
}

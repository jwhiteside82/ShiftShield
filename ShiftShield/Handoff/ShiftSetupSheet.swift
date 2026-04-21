import SwiftUI

// MARK: - Shift Setup Sheet

struct ShiftSetupSheet: View {
    @Binding var isPresented: Bool
    @ObservedObject private var config = ShiftConfig.shared

    @State private var localShift: ShiftIdentifier = ShiftConfig.shared.shift
    @State private var localTruck: String = ShiftConfig.shared.truckNumber
    @State private var localCrewIds: Set<UUID> = Set(ShiftConfig.shared.selectedCrewIds)
    @State private var searchText = ""

    private var filteredRoster: [CrewRosterMember] {
        if searchText.isEmpty { return CrewRoster.all }
        return CrewRoster.all.filter {
            $0.lastName.localizedCaseInsensitiveContains(searchText) ||
            $0.license.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                shiftSection
                truckSection
                crewSection
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Shift Setup")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always),
                        prompt: "Search crew members")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { isPresented = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { applyAndClose() }
                        .fontWeight(.semibold)
                        .tint(AppColors.accent)
                }
            }
        }
    }

    // MARK: Shift Picker

    private var shiftSection: some View {
        Section {
            HStack(spacing: 0) {
                ForEach(ShiftIdentifier.allCases) { s in
                    Button {
                        withAnimation(.spring(response: 0.3)) { localShift = s }
                    } label: {
                        VStack(spacing: 4) {
                            Text(s.rawValue)
                                .font(.system(size: 22, weight: .bold, design: .rounded))
                                .foregroundStyle(localShift == s ? .white : s.color)
                            Text("Shift")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(localShift == s ? .white.opacity(0.8) : AppColors.subtleText)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(localShift == s ? s.color : s.color.opacity(0.10))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    if s != .c { Spacer().frame(width: 8) }
                }
            }
            .padding(.vertical, 4)
        } header: {
            Label("Shift", systemImage: "calendar.badge.clock")
        }
    }

    // MARK: Truck Number

    private var truckSection: some View {
        Section {
            HStack(spacing: 12) {
                Image(systemName: "truck.box.fill")
                    .foregroundStyle(AppColors.accent)
                    .frame(width: 28)
                TextField("e.g. 7, 12, Medic-4…", text: $localTruck)
                    .keyboardType(.default)
                    .submitLabel(.done)
            }
        } header: {
            Label("Unit / Truck Number", systemImage: "number.square.fill")
        }
    }

    // MARK: Crew Selection

    private var crewSection: some View {
        Section {
            ForEach(filteredRoster) { member in
                crewRow(member)
            }
        } header: {
            HStack {
                Label("Crew Members", systemImage: "person.2.fill")
                Spacer()
                Text("\(localCrewIds.count) selected")
                    .font(.caption)
                    .foregroundStyle(AppColors.subtleText)
            }
        }
    }

    private func crewRow(_ member: CrewRosterMember) -> some View {
        let selected = localCrewIds.contains(member.id)
        return Button {
            withAnimation(.spring(response: 0.25)) {
                if selected { localCrewIds.remove(member.id) }
                else { localCrewIds.insert(member.id) }
            }
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(member.licenseColor.opacity(0.15))
                        .frame(width: 38, height: 38)
                    Text(member.initials)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(member.licenseColor)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(member.lastName)
                        .font(.subheadline).fontWeight(.semibold)
                        .foregroundStyle(.primary)
                    Text(member.license)
                        .font(.caption)
                        .foregroundStyle(member.licenseColor)
                }
                Spacer()
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundStyle(selected ? AppColors.accent : Color.secondary.opacity(0.4))
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: Apply

    private func applyAndClose() {
        config.shift = localShift
        config.truckNumber = localTruck
        config.selectedCrewIds = Array(localCrewIds)
        isPresented = false
    }
}

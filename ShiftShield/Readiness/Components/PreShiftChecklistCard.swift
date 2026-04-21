import SwiftUI

struct PreShiftChecklistCard: View {
    @State private var items: [ChecklistItem] = SampleData.defaultChecklist
    @State private var isExpanded = true

    private var isExpiredMedsDay: Bool {
        Calendar.current.component(.day, from: Date()) == 25
    }

    private var completedCount: Int { items.filter(\.isChecked).count }
    private var progress: Double { Double(completedCount) / Double(items.count) }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            headerRow
            if isExpanded {
                progressBar
                ForEach($items) { $item in
                    checklistRow(item: $item)
                }
            }
        }
        .padding(18)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .animation(.spring(response: 0.35), value: isExpanded)
    }

    private var headerRow: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Shift Checklist")
                    .font(.headline)
                Text("\(completedCount) of \(items.count) complete")
                    .font(.caption)
                    .foregroundStyle(AppColors.subtleText)
            }
            Spacer()
            Button {
                withAnimation { isExpanded.toggle() }
            } label: {
                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .font(.caption.bold())
                    .foregroundStyle(AppColors.subtleText)
                    .padding(6)
                    .background(AppColors.surfaceBackground)
                    .clipShape(Circle())
            }
        }
    }

    private var progressBar: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(AppColors.surfaceBackground).frame(height: 6)
                Capsule()
                    .fill(progress >= 1 ? AppColors.positiveGreen : AppColors.accent)
                    .frame(width: geo.size.width * CGFloat(progress), height: 6)
                    .animation(.easeOut, value: progress)
            }
        }
        .frame(height: 6)
    }

    private func checklistRow(item: Binding<ChecklistItem>) -> some View {
        let isExpiredMeds = item.wrappedValue.title == "Expired Medications/Supplies"
        return Button {
            withAnimation(.spring(response: 0.25)) { item.isChecked.wrappedValue.toggle() }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: item.isChecked.wrappedValue ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(item.isChecked.wrappedValue ? AppColors.positiveGreen : AppColors.subtleText)
                    .font(.title3)
                Image(systemName: item.wrappedValue.icon)
                    .font(.caption)
                    .foregroundStyle(isExpiredMeds ? AppColors.warningAmber : AppColors.accent)
                    .frame(width: 20)
                Text(item.wrappedValue.title)
                    .font(.subheadline)
                    .foregroundStyle(item.isChecked.wrappedValue ? AppColors.subtleText : .primary)
                    .strikethrough(item.isChecked.wrappedValue, color: AppColors.subtleText)
                Spacer()
                if isExpiredMeds {
                    Text("Monthly")
                        .font(.caption2).fontWeight(.semibold)
                        .foregroundStyle(AppColors.warningAmber)
                        .padding(.horizontal, 7).padding(.vertical, 3)
                        .background(AppColors.warningAmber.opacity(0.15))
                        .clipShape(Capsule())
                }
            }
        }
        .buttonStyle(.plain)
    }
}

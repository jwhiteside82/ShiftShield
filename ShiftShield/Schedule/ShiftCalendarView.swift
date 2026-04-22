import SwiftUI

// MARK: - Shift Calendar View

struct ShiftCalendarView: View {
    @EnvironmentObject private var config: ShiftConfig
    @State private var displayedMonth: Date = {
        let c = Calendar.current
        return c.date(from: c.dateComponents([.year, .month], from: .now)) ?? .now
    }()

    private let cal = Calendar.current

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    legendRow
                    monthNavigator
                    calendarGrid
                    shiftSummaryCards
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 32)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Shift Schedule")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: Legend
    private var legendRow: some View {
        HStack(spacing: 16) {
            ForEach(ShiftIdentifier.allCases) { shift in
                HStack(spacing: 6) {
                    Circle()
                        .fill(shift.color)
                        .frame(width: 12, height: 12)
                    Text(shift.label)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(.primary)
                }
            }
            Spacer()
            HStack(spacing: 6) {
                Circle()
                    .strokeBorder(Color.secondary, lineWidth: 1.5)
                    .frame(width: 12, height: 12)
                Text("Off")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.top, 8)
    }

    // MARK: Month Navigator
    private var monthNavigator: some View {
        HStack {
            Button { changeMonth(by: -1) } label: {
                Image(systemName: "chevron.left")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(AppColors.accent)
                    .frame(width: 44, height: 44)
            }
            Spacer()
            Text(displayedMonth, format: .dateTime.month(.wide).year())
                .font(.title3.weight(.bold))
                .animation(.none, value: displayedMonth)
            Spacer()
            Button { changeMonth(by: 1) } label: {
                Image(systemName: "chevron.right")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(AppColors.accent)
                    .frame(width: 44, height: 44)
            }
        }
    }

    // MARK: Calendar Grid
    private var calendarGrid: some View {
        VStack(spacing: 0) {
            weekdayHeader
            Divider().padding(.bottom, 4)
            daysGrid
        }
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
    }

    private var weekdayHeader: some View {
        let symbols = cal.veryShortWeekdaySymbols
        return HStack(spacing: 0) {
            ForEach(symbols.indices, id: \.self) { i in
                Text(symbols[i])
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
            }
        }
    }

    private var daysGrid: some View {
        let days = buildDays()
        let rows = days.chunked(into: 7)
        return VStack(spacing: 2) {
            ForEach(rows.indices, id: \.self) { rowIdx in
                HStack(spacing: 2) {
                    ForEach(rows[rowIdx].indices, id: \.self) { colIdx in
                        let cell = rows[rowIdx][colIdx]
                        DayCell(cell: cell, today: cal.isDateInToday(cell.date ?? .distantPast))
                    }
                }
            }
        }
        .padding(.bottom, 8)
    }

    // MARK: Shift Summary Cards
    private var shiftSummaryCards: some View {
        VStack(spacing: 12) {
            ForEach(ShiftIdentifier.allCases) { shift in
                let days = BerkeleyShiftSchedule.dates(for: shift, in: displayedMonth)
                ShiftSummaryCard(shift: shift, workDays: days, isMyShift: shift == config.myShift)
            }
        }
    }

    // MARK: Helpers
    private func changeMonth(by value: Int) {
        guard let next = cal.date(byAdding: .month, value: value, to: displayedMonth) else { return }
        withAnimation(.easeInOut(duration: 0.2)) { displayedMonth = next }
    }

    private func buildDays() -> [DayCellData] {
        guard let firstOfMonth = cal.date(from: cal.dateComponents([.year, .month], from: displayedMonth)),
              let range = cal.range(of: .day, in: .month, for: displayedMonth) else { return [] }

        let firstWeekday = (cal.component(.weekday, from: firstOfMonth) - 1 + 7) % 7
        var cells: [DayCellData] = Array(repeating: DayCellData(date: nil, shift: nil), count: firstWeekday)

        for dayNum in range {
            if let date = cal.date(byAdding: .day, value: dayNum - 1, to: firstOfMonth) {
                let shift = BerkeleyShiftSchedule.shiftOrNil(for: date)
                cells.append(DayCellData(date: date, shift: shift))
            }
        }

        // Pad to complete last row
        let remainder = cells.count % 7
        if remainder != 0 {
            cells += Array(repeating: DayCellData(date: nil, shift: nil), count: 7 - remainder)
        }
        return cells
    }
}

// MARK: - Day Cell Data

struct DayCellData {
    let date: Date?
    let shift: ShiftIdentifier?
}

// MARK: - Day Cell View

struct DayCell: View {
    let cell: DayCellData
    let today: Bool

    private var dayNumber: String {
        guard let date = cell.date else { return "" }
        return Calendar.current.component(.day, from: date).description
    }

    var body: some View {
        ZStack {
            if let shift = cell.shift {
                RoundedRectangle(cornerRadius: 8)
                    .fill(shift.color.opacity(today ? 1.0 : 0.18))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .strokeBorder(today ? shift.color : .clear, lineWidth: 2)
                    )
            } else if today {
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(Color.secondary.opacity(0.5), lineWidth: 2)
            }

            VStack(spacing: 2) {
                Text(dayNumber)
                    .font(.system(size: 14, weight: today ? .bold : .regular))
                    .foregroundStyle(labelColor)

                if let shift = cell.shift {
                    Text(shift.rawValue)
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(today ? .white : shift.color)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 48)
        }
        .frame(maxWidth: .infinity)
        .padding(2)
    }

    private var labelColor: Color {
        guard cell.date != nil else { return .clear }
        if today && cell.shift != nil { return .white }
        if cell.shift != nil { return .primary }
        return .secondary
    }
}

// MARK: - Shift Summary Card

struct ShiftSummaryCard: View {
    let shift: ShiftIdentifier
    let workDays: [Date]
    let isMyShift: Bool

    private let cal = Calendar.current

    var body: some View {
        HStack(spacing: 14) {
            Circle()
                .fill(shift.color)
                .frame(width: 36, height: 36)
                .overlay(
                    Text(shift.rawValue)
                        .font(.system(size: 15, weight: .black))
                        .foregroundStyle(.white)
                )

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(shift.label)
                        .font(.subheadline.weight(.semibold))
                    if isMyShift {
                        Text("MY SHIFT")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(shift.color)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(shift.color.opacity(0.12))
                            .clipShape(Capsule())
                    }
                }

                Text(workDaysSummary)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("\(workDays.count)")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(shift.color)
                Text("days")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(isMyShift ? shift.color.opacity(0.4) : .clear, lineWidth: 1.5)
        )
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 1)
    }

    private var workDaysSummary: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        let grouped = groupConsecutive(workDays)
        return grouped.map { group in
            if group.count == 1 {
                return formatter.string(from: group[0])
            } else {
                return "\(formatter.string(from: group[0]))–\(cal.component(.day, from: group.last!).description)"
            }
        }.joined(separator: ", ")
    }

    private func groupConsecutive(_ dates: [Date]) -> [[Date]] {
        var result: [[Date]] = []
        var current: [Date] = []
        for date in dates.sorted() {
            if let last = current.last,
               let diff = cal.dateComponents([.day], from: last, to: date).day, diff == 2 {
                // not consecutive (day-off in between), start new group
                result.append(current)
                current = [date]
            } else if current.isEmpty {
                current = [date]
            } else {
                // consecutive calendar day
                current.append(date)
            }
        }
        if !current.isEmpty { result.append(current) }
        return result
    }
}

// MARK: - Array Chunked Extension

extension Array {
    func chunked(into size: Int) -> [[Element]] {
        stride(from: 0, to: count, by: size).map {
            Array(self[$0..<Swift.min($0 + size, count)])
        }
    }
}

#Preview {
    ShiftCalendarView()
        .environmentObject(ShiftConfig.shared)
}

import SwiftUI
import SwiftData
import UIKit

// MARK: - Completion / Tamkeel

struct CompletionView: View {
    @Query(sort: \EmployeeRecord.updatedAt, order: .reverse) private var employees: [EmployeeRecord]

    @State private var selectedPeriod = "الأولى"
    @State private var dayText = "19"
    @State private var monthText = "07"
    @State private var yearText = "1448"
    @State private var hasFetched = false
    @State private var fetchedPeriod = "الأولى"
    @State private var fetchedDate = "19/07/1448"

    @FocusState private var focusedField: CompletionDateField?

    private enum CompletionDateField: Hashable {
        case day, month, year
    }

    private let periodOptions = ["الأولى", "الثانية", "الثالثة"]
    // These records keep the details column visible with empty content.
    private let emptyDetailsStatuses: Set<String> = [
        "غائب", "غياب", "إجازة", "اجازة", "استراحة", "دورة", "مهمة", "مهمه", "مكلف",
        "رخصة", "حالة وفاة", "تنويم"
    ]

    // Column widths follow the longest content, while header and rows stay aligned.
    private let completionHeaderHeight: CGFloat = 48
    private let completionRowHeight: CGFloat = 76
    private let completionColumnDividerWidth: CGFloat = 1

    private var attendanceLogs: [EmployeeRecord] {
        employees.filter { $0.employeeID != nil }
    }

    private var enteredDate: String {
        [
            dayText.trimmingCharacters(in: .whitespacesAndNewlines),
            monthText.trimmingCharacters(in: .whitespacesAndNewlines),
            yearText.trimmingCharacters(in: .whitespacesAndNewlines)
        ]
        .joined(separator: "/")
    }

    private var canFetch: Bool {
        [dayText, monthText, yearText].allSatisfy {
            !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }

    private var fetchedRecords: [EmployeeRecord] {
        attendanceLogs.filter { record in
            record.displayPeriod == fetchedPeriod
                && (record.dateString ?? "").trimmingCharacters(in: .whitespacesAndNewlines) == fetchedDate
        }
    }

    private var summaryRecords: [EmployeeRecord] {
        hasFetched ? fetchedRecords : []
    }

    // Match the admin panel's canonical roster total, including hidden employees.
    private var teamCount: Int {
        employees.filter { $0.employeeID == nil }.count
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    SectionHeading(
                        title: "التكميل",
                        subtitle: "اختر الفترة والتاريخ ثم اضغط جلب لعرض سجلات البصمة المطابقة",
                        icon: "checkmark.seal"
                    )

                    filterCard

                    DailySummaryView(records: summaryRecords, teamCount: teamCount)

                    resultsHeading

                    if !hasFetched {
                        EmptyStateView(
                            icon: "arrow.down.circle",
                            title: "جاهز لجلب السجلات",
                            subtitle: "اختر إحدى الفترات وأدخل التاريخ، ثم اضغط زر جلب."
                        )
                    } else if fetchedRecords.isEmpty {
                        EmptyStateView(
                            icon: "tray.fill",
                            title: "لا توجد نتائج مطابقة",
                            subtitle: "جرّب فترة أو تاريخاً آخر ثم اضغط جلب مرة أخرى."
                        )
                    } else {
                        completionTable
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .appScreenBackground()
            .navigationTitle("التكميل")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(AppTheme.canvas, for: .navigationBar)
        }
        .onTapGesture {
            focusedField = nil
        }
    }

    private var filterCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 10) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("الفترة")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 4)

                        periodDropdown
                    }
                    .frame(width: 116)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("التاريخ")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 4)

                        dateInput
                    }
                    .frame(width: 190)
                }
            }

            Button {
                fetchRecords()
            } label: {
                Label("جلب", systemImage: "arrow.down.circle.fill")
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(!canFetch)
            .opacity(canFetch ? 1 : 0.48)
        }
        .appCard(padding: 16, radius: 24)
    }

    private var periodDropdown: some View {
        Menu {
            ForEach(periodOptions, id: \.self) { option in
                Button {
                    selectedPeriod = option
                } label: {
                    HStack {
                        Text(option)
                        if selectedPeriod == option {
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }
        } label: {
            HStack {
                Text(selectedPeriod)
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundStyle(.primary)

                Spacer(minLength: 0)

                Image(systemName: "chevron.down")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .appInputStyle()
        }
        .accessibilityLabel("اختيار الفترة")
    }

    // Day is on the right, followed by month and then year to its left.
    private var dateInput: some View {
        HStack(spacing: 4) {
            dateTextField(placeholder: "يوم", text: $dayText, field: .day, width: 36)

            Text("/")
                .foregroundStyle(.secondary)
                .fontWeight(.bold)

            dateTextField(placeholder: "شهر", text: $monthText, field: .month, width: 36)

            Text("/")
                .foregroundStyle(.secondary)
                .fontWeight(.bold)

            dateTextField(placeholder: "سنة", text: $yearText, field: .year, width: 54)
        }
        .frame(maxWidth: .infinity)
        .appInputStyle()
        .environment(\.layoutDirection, .rightToLeft)
    }

    private func dateTextField(
        placeholder: String,
        text: Binding<String>,
        field: CompletionDateField,
        width: CGFloat
    ) -> some View {
        TextField(placeholder, text: text)
            .keyboardType(.numberPad)
            .textFieldStyle(.plain)
            .font(.caption)
            .fontWeight(.bold)
            .foregroundStyle(AppTheme.brand)
            .focused($focusedField, equals: field)
            .submitLabel(.done)
            .onSubmit {
                focusedField = nil
            }
            .frame(width: width)
    }

    private func fetchRecords() {
        fetchedPeriod = selectedPeriod
        fetchedDate = enteredDate
        hasFetched = true
        focusedField = nil
    }

    private var resultsHeading: some View {
        HStack {
            Text("نتائج التكميل")
                .font(.headline)
                .fontWeight(.bold)

            Spacer(minLength: 0)

            if hasFetched {
                Text("\(fetchedRecords.count) سجل")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.top, 4)
    }

    private var completionTable: some View {
        VStack(spacing: 0) {
            tableHeader
            Divider()

            ForEach(fetchedRecords, id: \.id) { record in
                completionRow(record)
                Divider()
            }
        }
        .frame(maxWidth: .infinity)
        .appCard(padding: 0, radius: 20)
    }

    private var tableHeader: some View {
        GeometryReader { geometry in
            let widths = completionColumnWidths(totalWidth: geometry.size.width)

            HStack(spacing: 0) {
                tableHeaderCell("التاريخ", width: widths[0])
                columnDivider(height: completionHeaderHeight)
                tableHeaderCell("ايضاحات", width: widths[1])
                columnDivider(height: completionHeaderHeight)
                tableHeaderCell("الملاحظة", width: widths[2])
                columnDivider(height: completionHeaderHeight)
                tableHeaderCell("الفترة", width: widths[3])
                columnDivider(height: completionHeaderHeight)
                tableHeaderCell("الاسم", width: widths[4])
            }
            .environment(\.layoutDirection, .leftToRight)
        }
        .frame(maxWidth: .infinity)
        .frame(height: completionHeaderHeight)
        .background(AppTheme.softSurface)
    }

    private func completionRow(_ record: EmployeeRecord) -> some View {
        GeometryReader { geometry in
            let widths = completionColumnWidths(totalWidth: geometry.size.width)
            let displayedStatus = normalizedAttendanceStatus(for: record.status)

            HStack(spacing: 0) {
                tableValueCell(resultDateText(record.dateString), width: widths[0])
                columnDivider(height: completionRowHeight)
                tableValueCell(detailsText(record), width: widths[1])
                columnDivider(height: completionRowHeight)
                tableValueCell(
                    Text(displayedStatus)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundStyle(appStatusColor(for: displayedStatus))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.65),
                    width: widths[2]
                )
                columnDivider(height: completionRowHeight)
                tableValueCell(
                    Text(record.displayPeriod)
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundStyle(AppTheme.brand)
                        .multilineTextAlignment(.center)
                        .lineLimit(1)
                        .minimumScaleFactor(0.65),
                    width: widths[3]
                )
                columnDivider(height: completionRowHeight)
                tableValueCell(
                    Text(record.name)
                        .font(.caption)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.65),
                    width: widths[4]
                )
            }
            .environment(\.layoutDirection, .leftToRight)
        }
        .frame(maxWidth: .infinity)
        .frame(height: completionRowHeight)
        .background(AppTheme.card)
    }

    private func completionColumnWidths(totalWidth: CGFloat) -> [CGFloat] {
        // Four one-point dividers are included in the available table width.
        let availableWidth = max(0, totalWidth - completionColumnDividerWidth * 4)
        guard availableWidth > 0 else {
            return Array<CGFloat>(repeating: 0, count: 5)
        }

        let minimumWidths: [CGFloat] = [52, 54, 48, 44, 52]
        let idealWidths = zip(completionIdealColumnWidths(), minimumWidths).map {
            max($0, $1)
        }
        let minimumTotal = minimumWidths.reduce(CGFloat(0), +)
        let idealTotal = idealWidths.reduce(CGFloat(0), +)

        if minimumTotal > availableWidth {
            let scale = availableWidth / minimumTotal
            var widths = minimumWidths.map { $0 * scale }
            widths[4] = availableWidth - widths[0] - widths[1] - widths[2] - widths[3]
            return widths
        }

        if idealTotal <= availableWidth {
            let scale = availableWidth / idealTotal
            var widths = idealWidths.map { $0 * scale }
            widths[4] = availableWidth - widths[0] - widths[1] - widths[2] - widths[3]
            return widths
        }

        // Keep the minimum widths and distribute the remaining space by content need.
        let remainingWidth = availableWidth - minimumTotal
        let desiredExtras = zip(idealWidths, minimumWidths).map { $0 - $1 }
        let desiredTotal = desiredExtras.reduce(CGFloat(0), +)
        var widths = minimumWidths.indices.map { index in
            minimumWidths[index] + remainingWidth * desiredExtras[index] / desiredTotal
        }
        widths[4] = availableWidth - widths[0] - widths[1] - widths[2] - widths[3]
        return widths
    }

    private func completionIdealColumnWidths() -> [CGFloat] {
        var dateColumnWidth = measureTextWidth("التاريخ", style: .caption2, weight: .bold) + 8
        var detailsColumnWidth = measureTextWidth("ايضاحات", style: .caption2, weight: .bold) + 8
        var noteColumnWidth = measureTextWidth("الملاحظة", style: .caption2, weight: .bold) + 8
        var periodColumnWidth = measureTextWidth("الفترة", style: .caption2, weight: .bold) + 8
        var nameColumnWidth = measureTextWidth("الاسم", style: .caption2, weight: .bold) + 8

        for record in fetchedRecords {
            let dateValue = record.dateString ?? ""
            let measuredDate = dateValue.isEmpty ? "—" : dateValue
            dateColumnWidth = max(
                dateColumnWidth,
                measureTextWidth(measuredDate, style: .caption2, weight: .semibold) + 16
            )
            detailsColumnWidth = max(detailsColumnWidth, detailsContentWidth(for: record) + 12)
            noteColumnWidth = max(
                noteColumnWidth,
                measureTextWidth(record.status, style: .caption1, weight: .semibold) + 12
            )
            periodColumnWidth = max(
                periodColumnWidth,
                measureTextWidth(record.displayPeriod, style: .caption1, weight: .bold) + 12
            )
            nameColumnWidth = max(
                nameColumnWidth,
                measureTextWidth(record.name, style: .caption1, weight: .bold) + 12
            )
        }

        return [dateColumnWidth, detailsColumnWidth, noteColumnWidth, periodColumnWidth, nameColumnWidth]
    }

    private func detailsContentWidth(for record: EmployeeRecord) -> CGFloat {
        detailLines(for: record).reduce(CGFloat(0)) { partialWidth, line in
            max(partialWidth, measureTextWidth(line, style: .caption2))
        }
    }

    private func measureTextWidth(
        _ text: String,
        style: UIFont.TextStyle,
        weight: UIFont.Weight = .regular
    ) -> CGFloat {
        guard !text.isEmpty else { return 0 }
        let preferredFont = UIFont.preferredFont(forTextStyle: style)
        let font = UIFont.systemFont(ofSize: preferredFont.pointSize, weight: weight)
        let width = (text as NSString).size(withAttributes: [.font: font]).width
        return ceil(width)
    }

    private func columnDivider(height: CGFloat) -> some View {
        Rectangle()
            .fill(AppTheme.border)
            .frame(width: completionColumnDividerWidth, height: height)
    }

    private func tableHeaderCell(_ title: String, width: CGFloat) -> some View {
        Text(title)
            .font(.caption2)
            .fontWeight(.bold)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
            .lineLimit(1)
            .minimumScaleFactor(0.65)
            .padding(.horizontal, 4)
            .frame(width: width, height: completionHeaderHeight, alignment: .center)
            .environment(\.layoutDirection, .rightToLeft)
    }

    private func tableValueCell<Content: View>(_ content: Content, width: CGFloat) -> some View {
        content
            .padding(.horizontal, 6)
            .frame(width: width, height: completionRowHeight, alignment: .center)
            .environment(\.layoutDirection, .rightToLeft)
    }

    private func detailLines(for record: EmployeeRecord) -> [String] {
        if record.status == "منصرف" {
            return ["انصراف: \(record.checkOut)"]
        }
        if record.status == "متأخر" {
            return ["حضر: \(record.checkIn)"]
        }
        if emptyDetailsStatuses.contains(record.status) {
            return [""]
        }
        return [
            "حضور: \(record.checkIn)",
            "انصراف: \(record.checkOut)",
            "ساعات: \(record.workHours)"
        ]
    }

    private func detailsText(_ record: EmployeeRecord) -> some View {
        VStack(alignment: .center, spacing: 3) {
            ForEach(detailLines(for: record), id: \.self) { line in
                Text(line)
                    .multilineTextAlignment(.center)
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
            }
        }
        .font(.caption2)
        .foregroundStyle(.secondary)
        .environment(\.layoutDirection, .rightToLeft)
    }

    private func resultDateText(_ value: String?) -> some View {
        let parts = (value ?? "")
            .split(separator: "/", omittingEmptySubsequences: false)
            .map { String($0) }
        let day = parts.count > 0 && !parts[0].isEmpty ? parts[0] : "—"
        let month = parts.count > 1 && !parts[1].isEmpty ? parts[1] : "—"
        let year = parts.count > 2 && !parts[2].isEmpty ? parts[2] : "—"

        return Group {
            if let date = value, !date.isEmpty {
                // RTL order: day on the right, then month, then year on the left.
                HStack(spacing: 1) {
                    Text(day)
                    Text("/")
                    Text(month)
                    Text("/")
                    Text(year)
                }
            } else {
                Text("—")
            }
        }
        .font(.caption2)
        .fontWeight(.semibold)
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .environment(\.layoutDirection, .rightToLeft)
    }


}

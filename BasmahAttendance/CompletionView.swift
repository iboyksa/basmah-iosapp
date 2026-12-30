import SwiftUI
import SwiftData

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
    private let hiddenDetailsStatuses: Set<String> = [
        "غائب", "إجازة", "اجازة", "استراحة", "دورة", "مهمة", "مهمه", "مكلف"
    ]

    // Responsive columns keep all five fields visible without horizontal clipping.
    // Visual left-to-right order: date, details, note, period, name.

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
        Grid(
            columns: [
                GridItem(.fixed(68)),  // date
                GridItem(.flexible()), // details
                GridItem(.fixed(58)),  // note
                GridItem(.fixed(48)),  // period
                GridItem(.flexible())  // name
            ],
            alignment: .leading,
            horizontalSpacing: 0,
            verticalSpacing: 0
        ) {
            GridRow {
                gridHeaderCell("التاريخ")
                gridHeaderCell("ايضاحات")
                gridHeaderCell("الملاحظة")
                gridHeaderCell("الفترة")
                gridHeaderCell("الاسم")
            }
            .background(AppTheme.softSurface)
            .overlay(alignment: .bottom) {
                Divider()
            }

            ForEach(fetchedRecords, id: \.id) { record in
                GridRow {
                    gridValueCell(resultDateText(record.dateString))
                    gridValueCell(detailsText(record))
                    gridValueCell(
                        Text(record.status)
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundStyle(appStatusColor(for: record.status))
                            .lineLimit(2)
                            .minimumScaleFactor(0.65)
                    )
                    gridValueCell(
                        Text(record.displayPeriod)
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundStyle(AppTheme.brand)
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)
                    )
                    gridValueCell(
                        Text(record.name)
                            .font(.caption)
                            .fontWeight(.bold)
                            .lineLimit(2)
                            .minimumScaleFactor(0.65)
                    )
                }
                .background(AppTheme.card)
                .overlay(alignment: .bottom) {
                    Divider()
                }
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .frame(maxWidth: .infinity)
        .appCard(padding: 0, radius: 20)
    }

    private func detailsText(_ record: EmployeeRecord) -> some View {
        Group {
            if record.status == "منصرف" {
                Text("انصراف: \(record.checkOut)")
            } else if hiddenDetailsStatuses.contains(record.status) {
                EmptyView()
            } else {
                VStack(alignment: .leading, spacing: 3) {
                    Text("حضور: \(record.checkIn)")
                    Text("انصراف: \(record.checkOut)")
                    Text("ساعات: \(record.workHours)")
                }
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

    private func gridHeaderCell(_ title: String) -> some View {
        Text(title)
            .font(.caption2)
            .fontWeight(.bold)
            .foregroundStyle(.secondary)
            .lineLimit(1)
            .minimumScaleFactor(0.65)
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(minHeight: 44)
            .padding(.horizontal, 5)
            .environment(\.layoutDirection, .rightToLeft)
    }

    private func gridValueCell<Content: View>(_ content: Content) -> some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(minHeight: 68)
            .padding(.horizontal, 5)
            .padding(.vertical, 8)
            .environment(\.layoutDirection, .rightToLeft)
    }

}

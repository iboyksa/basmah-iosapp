import SwiftUI
import SwiftData

// MARK: - Login

struct FirebaseLoginView: View {
    @Binding var isLoggedIn: Bool
    @Binding var loggedInRole: String
    @Binding var loggedInUsername: String

    @State private var username = "iboyksa"
    @State private var password = ""
    @State private var isAdminTab = true
    @State private var errorMessage = ""
    @State private var isAuthenticating = false
    @State private var showPassword = false
    @FocusState private var focusedField: LoginField?

    private enum LoginField: Hashable {
        case username, password
    }

    let adminUser = "iboyksa"
    let adminEmail = "iboyksa@basmah.app"
    let adminPass = "0508690386"

    var body: some View {
        ZStack {
            AppTheme.canvas.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 22) {
                    loginHero

                    VStack(alignment: .leading, spacing: 20) {
                        VStack(alignment: .leading, spacing: 5) {
                            Text("أهلاً بك مجدداً")
                                .font(.title2)
                                .fontWeight(.bold)

                            Text("اختر نوع الحساب وأدخل بياناتك للمتابعة")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }

                        accountTypeSwitcher

                        VStack(alignment: .leading, spacing: 16) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("اسم المستخدم أو البريد الإلكتروني")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)

                                HStack(spacing: 11) {
                                    Image(systemName: "person.fill")
                                        .font(.subheadline)
                                        .foregroundStyle(AppTheme.brand)

                                    TextField("أدخل اسم المستخدم", text: $username)
                                        .font(.body)
                                        .textInputAutocapitalization(.never)
                                        .autocorrectionDisabled()
                                        .textContentType(.username)
                                        .focused($focusedField, equals: .username)
                                        .submitLabel(.next)
                                        .onSubmit {
                                            focusedField = .password
                                        }
                                }
                                .appInputStyle()
                            }

                            VStack(alignment: .leading, spacing: 8) {
                                Text("الرقم السري")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)

                                HStack(spacing: 11) {
                                    Image(systemName: "lock.fill")
                                        .font(.subheadline)
                                        .foregroundStyle(AppTheme.brand)

                                    Group {
                                        if showPassword {
                                            TextField("أدخل الرقم السري", text: $password)
                                        } else {
                                            SecureField("أدخل الرقم السري", text: $password)
                                        }
                                    }
                                    .font(.body)
                                    .textInputAutocapitalization(.never)
                                    .autocorrectionDisabled()
                                    .textContentType(.password)
                                    .focused($focusedField, equals: .password)
                                    .submitLabel(.go)
                                    .onSubmit {
                                        authenticateWithFirebase()
                                    }

                                    Button {
                                        showPassword.toggle()
                                    } label: {
                                        Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                                            .font(.subheadline)
                                            .foregroundStyle(.secondary)
                                            .frame(width: 30, height: 30)
                                            .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityLabel(showPassword ? "إخفاء الرقم السري" : "إظهار الرقم السري")
                                }
                                .appInputStyle()
                            }
                        }

                        if !errorMessage.isEmpty {
                            HStack(alignment: .top, spacing: 10) {
                                Image(systemName: "exclamationmark.circle.fill")
                                    .font(.subheadline)

                                Text(errorMessage)
                                    .font(.caption)
                                    .fontWeight(.medium)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .foregroundStyle(.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(13)
                            .background(Color.red.opacity(0.09), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .transition(.opacity.combined(with: .move(edge: .top)))
                        }

                        Button {
                            focusedField = nil
                            authenticateWithFirebase()
                        } label: {
                            HStack(spacing: 10) {
                                if isAuthenticating {
                                    ProgressView()
                                        .tint(.white)
                                    Text("جارٍ تسجيل الدخول...")
                                } else {
                                    Image(systemName: "arrow.right.to.line")
                                    Text("تسجيل الدخول")
                                }
                            }
                        }
                        .buttonStyle(PrimaryButtonStyle())
                        .disabled(isAuthenticating)
                        .opacity(isAuthenticating ? 0.85 : 1)

                        if isAdminTab {
                            demoAccessCard
                        }
                    }
                    .appCard(padding: 22, radius: 28)

                    Label("نظام إدارة الحضور والانصراف الذكي", systemImage: "checkmark.shield.fill")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 20)
                .padding(.top, 24)
                .padding(.bottom, 36)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
        }
        .animation(.easeInOut(duration: 0.22), value: errorMessage)
        .animation(.easeInOut(duration: 0.2), value: isAdminTab)
    }

    private var loginHero: some View {
        VStack(spacing: 15) {
            BrandLogoView(size: 78)

            VStack(spacing: 7) {
                Text("تكميل")
                    .font(.system(size: 32, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)

                Text("يومك يبدأ ببصمة، ومتابعتك تصبح أبسط")
                    .font(.subheadline)
                    .foregroundStyle(Color.white.opacity(0.76))
            }

            Label("حسابات إدارية وموظفين في تطبيق واحد", systemImage: "person.2.fill")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(Color.white.opacity(0.92))
                .padding(.horizontal, 13)
                .padding(.vertical, 7)
                .background(Color.white.opacity(0.12), in: Capsule())
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 20)
        .padding(.vertical, 30)
        .background(AppTheme.brandGradient, in: RoundedRectangle(cornerRadius: 32, style: .continuous))
        .overlay(alignment: .topTrailing) {
            Circle()
                .fill(Color.white.opacity(0.055))
                .frame(width: 170, height: 170)
                .offset(x: 55, y: -65)
                .allowsHitTesting(false)
        }
        .overlay(alignment: .bottomLeading) {
            Circle()
                .fill(AppTheme.mint.opacity(0.11))
                .frame(width: 120, height: 120)
                .offset(x: -38, y: 48)
                .allowsHitTesting(false)
        }
        .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
        .shadow(color: AppTheme.brandDeep.opacity(0.2), radius: 22, x: 0, y: 12)
    }

    private var accountTypeSwitcher: some View {
        HStack(spacing: 5) {
            accountButton(
                title: "المسؤول",
                icon: "shield.fill",
                isSelected: isAdminTab
            ) {
                selectAccountType(admin: true)
            }

            accountButton(
                title: "الموظفون",
                icon: "person.fill",
                isSelected: !isAdminTab
            ) {
                selectAccountType(admin: false)
            }
        }
        .padding(4)
        .background(AppTheme.softSurface, in: RoundedRectangle(cornerRadius: 17, style: .continuous))
    }

    private func accountButton(
        title: String,
        icon: String,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(.subheadline)
                .fontWeight(.bold)
                .foregroundStyle(isSelected ? Color.white : Color.primary)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 44)
                .background(
                    isSelected ? AppTheme.brand : Color.clear,
                    in: RoundedRectangle(cornerRadius: 13, style: .continuous)
                )
        }
        .buttonStyle(.plain)
    }

    private var demoAccessCard: some View {
        HStack(spacing: 12) {
            Image(systemName: "bolt.fill")
                .font(.headline)
                .foregroundStyle(AppTheme.brand)
                .frame(width: 40, height: 40)
                .background(AppTheme.brand.opacity(0.11), in: RoundedRectangle(cornerRadius: 12, style: .continuous))

            VStack(alignment: .leading, spacing: 3) {
                Text("دخول سريع للمعاينة")
                    .font(.subheadline)
                    .fontWeight(.bold)
                Text("تعبئة بيانات المسؤول تلقائياً")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 8)

            Button("تعبئة") {
                isAdminTab = true
                username = adminUser
                password = adminPass
                errorMessage = ""
                focusedField = nil
            }
            .font(.caption)
            .fontWeight(.bold)
            .foregroundStyle(AppTheme.brand)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(AppTheme.brand.opacity(0.11), in: Capsule())
        }
        .padding(13)
        .background(AppTheme.softSurface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func selectAccountType(admin: Bool) {
        isAdminTab = admin
        errorMessage = ""
        password = ""
        focusedField = nil
        username = admin ? adminUser : "أحمد الغامدي"
    }

    private func authenticateWithFirebase() {
        guard !isAuthenticating else { return }

        let trimmedUser = username.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPass = password.trimmingCharacters(in: .whitespacesAndNewlines)

        isAuthenticating = true
        errorMessage = ""

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            isAuthenticating = false
            if (trimmedUser.lowercased() == adminUser || trimmedUser.lowercased() == adminEmail) && trimmedPass == adminPass {
                loggedInRole = "admin"
                loggedInUsername = adminUser
                isLoggedIn = true
                errorMessage = ""
            } else if !isAdminTab && !trimmedUser.isEmpty && trimmedPass.count >= 4 {
                loggedInRole = "employee"
                loggedInUsername = trimmedUser
                isLoggedIn = true
                errorMessage = ""
            } else {
                errorMessage = "بيانات الدخول غير صحيحة. تأكد من اسم المستخدم والرقم السري ثم حاول مرة أخرى."
            }
        }
    }
}

// MARK: - Main Navigation

struct MainTabView: View {
    @Binding var isLoggedIn: Bool
    @Binding var loggedInRole: String
    @Binding var loggedInUsername: String

    @Environment(\.modelContext) private var context
    @Query(sort: \EmployeeRecord.updatedAt, order: .reverse) private var employees: [EmployeeRecord]

    var body: some View {
        TabView {
            PunchView(isLoggedIn: $isLoggedIn, loggedInUsername: loggedInUsername)
                .tabItem {
                    Label("البصمة", systemImage: "touchid")
                }

            CompletionView()
                .tabItem {
                    Label("التكميل", systemImage: "checkmark.seal")
                }

            LogsListView()
                .tabItem {
                    Label("السجل", systemImage: "list.clipboard.fill")
                }

            LeaveRequestView()
                .tabItem {
                    Label("الإجازات", systemImage: "calendar")
                }

            if loggedInRole == "admin" {
                AdminDashboardView(isLoggedIn: $isLoggedIn)
                    .tabItem {
                        Label("الإدارة", systemImage: "chart.bar.xaxis")
                    }
            }
        }
        .tint(AppTheme.brand)
        .onAppear {
            seedDefaultDataIfNeeded()
            normalizeAbsentStatuses()
        }
    }

    private func normalizeAbsentStatuses() {
        var didChange = false
        for record in employees where record.status == "غائب" {
            record.status = "غياب"
            didChange = true
        }
        if didChange {
            try? context.save()
        }
    }

    private func seedDefaultDataIfNeeded() {
        guard employees.isEmpty else { return }
        let samples = [
            EmployeeRecord(name: "أحمد الغامدي", department: "تطوير البرمجيات", checkIn: "07:55 AM", checkOut: "--:--", workHours: "06:35", status: "حاضر"),
            EmployeeRecord(name: "سارة القحطاني", department: "الموارد البشرية", checkIn: "08:02 AM", checkOut: "04:05 PM", workHours: "08:03", status: "منصرف"),
            EmployeeRecord(name: "خالد العتيبي", department: "المبيعات والتسويق", checkIn: "09:18 AM", checkOut: "--:--", workHours: "05:12", status: "متأخر"),
            EmployeeRecord(name: "نورة الدوسري", department: "الشؤون المالية", checkIn: "07:50 AM", checkOut: "04:00 PM", workHours: "08:10", status: "منصرف"),
            EmployeeRecord(name: "فهد الزهراني", department: "العمليات والجودة", checkIn: "--:--", checkOut: "--:--", workHours: "00:00", status: "غياب")
        ]
        samples.forEach { context.insert($0) }
    }
}

// MARK: - Punch Screen

private struct PunchStatusOption {
    let title: String
    let icon: String
    let color: Color
}

private struct PunchButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

struct PunchView: View {
    @Binding var isLoggedIn: Bool
    var loggedInUsername: String

    @Environment(\.modelContext) private var context
    @Query(sort: \EmployeeRecord.updatedAt, order: .reverse) private var employees: [EmployeeRecord]
    @State private var selectedEmployeeID = UUID()
    // periodNames is ordered for the visual row; index 2 is الأولى.
    @State private var selectedPeriod = 2
    @State private var dayText = "19"
    @State private var monthText = "07"
    @State private var yearText = "1448"
    @State private var feedbackTrigger = 0

    @FocusState private var focusedField: PunchField?

    private enum PunchField: Hashable {
        case day, month, year
    }

    private let periodNames = ["الثالثة", "الثانية", "الأولى"]

    // Roster employees only, oldest addition first; punch logs are excluded.
    private var rosterEmployees: [EmployeeRecord] {
        employees
            .filter { $0.employeeID == nil }
            .sorted { left, right in
                (left.createdAt ?? left.updatedAt) < (right.createdAt ?? right.updatedAt)
            }
    }

    private var currentEmp: EmployeeRecord? {
        rosterEmployees.first(where: { $0.id == selectedEmployeeID }) ?? rosterEmployees.first
    }

    // The roster record for this employee is never modified by punch-status updates,
    // so the effective status is the latest punch-status log; otherwise the roster status.
    private var currentStatusLog: EmployeeRecord? {
        employees
            .filter { $0.employeeID != nil && $0.employeeID == currentEmp?.id }
            .max { $0.updatedAt < $1.updatedAt }
    }

    private var effectiveStatus: String {
        normalizedAttendanceStatus(for: currentStatusLog?.status ?? currentEmp?.status ?? "لم يسجل")
    }

    private var isCheckedIn: Bool {
        effectiveStatus == "حاضر" || effectiveStatus == "متأخر"
    }

    private var actionColor: Color {
        isCheckedIn ? Color(red: 0.94, green: 0.48, blue: 0.2) : AppTheme.brand
    }

    private var actionGradient: LinearGradient {
        LinearGradient(
            colors: isCheckedIn
                ? [Color(red: 0.98, green: 0.62, blue: 0.27), Color(red: 0.91, green: 0.39, blue: 0.15)]
                : [AppTheme.mint, AppTheme.brand, AppTheme.brandDark],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private var statusOptions: [PunchStatusOption] {
        [
            PunchStatusOption(title: "متأخر", icon: "exclamationmark.circle.fill", color: appStatusColor(for: "متأخر")),
            PunchStatusOption(title: "منصرف", icon: "arrow.right.circle.fill", color: appStatusColor(for: "منصرف")),
            PunchStatusOption(title: "غياب", icon: "xmark.circle.fill", color: appStatusColor(for: "غياب")),
            PunchStatusOption(title: "إجازة", icon: "calendar.badge.checkmark", color: appStatusColor(for: "إجازة")),
            PunchStatusOption(title: "استراحة", icon: "cup.and.saucer.fill", color: appStatusColor(for: "استراحة")),
            PunchStatusOption(title: "دورة", icon: "graduationcap.fill", color: appStatusColor(for: "دورة")),
            PunchStatusOption(title: "مهمة", icon: "briefcase.fill", color: appStatusColor(for: "مهمة")),
            PunchStatusOption(title: "مكلف", icon: "person.text.rectangle.fill", color: appStatusColor(for: "مكلف")),
            PunchStatusOption(title: "رخصة", icon: appStatusIcon(for: "رخصة"), color: appStatusColor(for: "رخصة")),
            PunchStatusOption(title: "حالة وفاة", icon: appStatusIcon(for: "حالة وفاة"), color: appStatusColor(for: "حالة وفاة")),
            PunchStatusOption(title: "تنويم", icon: appStatusIcon(for: "تنويم"), color: appStatusColor(for: "تنويم"))
        ]
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    greetingHeader
                    clockCard

                    if !rosterEmployees.isEmpty {
                        employeeSelector
                    }

                    if currentEmp != nil {
                        statusSection
                    }

                    punchControl
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .appScreenBackground()
            .navigationTitle("البصمة")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(AppTheme.canvas, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        isLoggedIn = false
                    } label: {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(.red)
                            .frame(width: 38, height: 38)
                            .background(Color.red.opacity(0.1), in: Circle())
                    }
                    .accessibilityLabel("تسجيل الخروج")
                }
            }
            .onAppear {
                syncSelectedEmployeeIfNeeded()
            }
            .onChange(of: employees.map(\.id)) { _, _ in
                syncSelectedEmployeeIfNeeded()
            }
            .sensoryFeedback(.success, trigger: feedbackTrigger)
        }
        .onTapGesture {
            focusedField = nil
        }
    }

    private var greetingHeader: some View {
        HStack(spacing: 11) {
            AvatarView(name: loggedInUsername, size: 42)

            VStack(alignment: .leading, spacing: 2) {
                Text("مرحباً، \(loggedInUsername)")
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .lineLimit(1)

                Text("جاهز لتسجيل يومك بكل سهولة")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)
        }
    }

    private var clockCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Label("الوقت الآن", systemImage: "clock.fill")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(Color.white.opacity(0.84))

                Spacer()

                if currentEmp != nil {
                    Text(effectiveStatus)
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 6)
                        .background(Color.white.opacity(0.15), in: Capsule())
                }
            }

            TimelineView(.periodic(from: .now, by: 1)) { timeline in
                VStack(alignment: .leading, spacing: 7) {
                    Text(timeline.date.formatted(date: .omitted, time: .shortened))
                        .font(.system(size: 46, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)

                    Text(Self.ummAlQuraHijriDateString(for: timeline.date))
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(Color.white.opacity(0.78))
                        .lineLimit(2)
                }
            }

            HStack(spacing: 7) {
                Circle()
                    .fill(Color(red: 0.42, green: 0.94, blue: 0.65))
                    .frame(width: 8, height: 8)
                Text("داخل النطاق الجغرافي")
                    .font(.caption)
                    .fontWeight(.semibold)
                Text("•")
                    .foregroundStyle(Color.white.opacity(0.45))
                Text("جدة — المقر الرئيسي")
                    .font(.caption)
                    .foregroundStyle(Color.white.opacity(0.78))
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.white.opacity(0.1), in: Capsule())
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.brandGradient, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(alignment: .bottomLeading) {
            Image(systemName: "touchid")
                .font(.system(size: 150, weight: .light))
                .foregroundStyle(Color.white.opacity(0.055))
                .offset(x: -32, y: 44)
                .allowsHitTesting(false)
        }
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: AppTheme.brandDeep.opacity(0.2), radius: 20, x: 0, y: 11)
    }

    private var employeeSelector: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("الموظف المحدد")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 4)

            Menu {
                ForEach(rosterEmployees) { employee in
                    Button {
                        selectedEmployeeID = employee.id
                    } label: {
                        HStack {
                            Text("\(employee.name) — \(employee.department)")
                            if currentEmp?.id == employee.id {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                HStack(spacing: 12) {
                    if let employee = currentEmp {
                        AvatarView(name: employee.name, size: 46)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(employee.name)
                                .font(.subheadline)
                                .fontWeight(.bold)
                                .foregroundStyle(.primary)
                            Text(employee.department)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }

                    Spacer(minLength: 8)

                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppTheme.brand)
                        .frame(width: 32, height: 32)
                        .background(AppTheme.brand.opacity(0.1), in: Circle())
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .appCard(padding: 14, radius: 22)
        }
    }

    private func timeSummaryCard(employee: EmployeeRecord) -> some View {
        HStack(spacing: 0) {
            TimeSummaryItem(title: "الحضور", value: employee.checkIn, icon: "sunrise.fill", color: AppTheme.brand)
            Divider().frame(height: 44)
            TimeSummaryItem(title: "الانصراف", value: employee.checkOut, icon: "sunset.fill", color: Color(red: 0.91, green: 0.48, blue: 0.2))
            Divider().frame(height: 44)
            TimeSummaryItem(title: "ساعات العمل", value: employee.workHours, icon: "clock.fill", color: Color(red: 0.35, green: 0.4, blue: 0.88))
        }
        .appCard(padding: 15, radius: 22)
    }

    private var punchControl: some View {
        VStack(spacing: 12) {
            VStack(spacing: 4) {
                Text(isCheckedIn ? "تسجيل انصراف" : "تسجيل حضور")
                    .font(.title3)
                    .fontWeight(.bold)

                Text(isCheckedIn ? "سيتم تحديث وقت الانصراف وساعات الدوام" : "بصمة واحدة تكفي لبدء تسجيل دوامك")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 2)
    }

    private var statusSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeading(
                title: "تحديث الحالة",
                subtitle: "اختر الحالة المناسبة لتسجيلها مباشرة",
                icon: "slider.horizontal.3"
            )

            dateField

            periodSelector

            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4),
                spacing: 10
            ) {
                ForEach(statusOptions, id: \.title) { option in
                    statusTile(option)
                }
            }
        }
        .appCard(padding: 16, radius: 24)
    }

    // Manual date entry: day (right) / month / year (left) — default 19/07/1448.
    private var dateField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("التاريخ")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 4)

            HStack(spacing: 4) {
                TextField("يوم", text: $dayText)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.plain)
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundStyle(AppTheme.brand)
                    .focused($focusedField, equals: .day)
                    .submitLabel(.done)
                    .onSubmit {
                        focusedField = nil
                    }
                    .frame(maxWidth: 44)

                Text("/")
                    .foregroundStyle(.secondary)
                    .fontWeight(.bold)

                TextField("شهر", text: $monthText)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.plain)
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundStyle(AppTheme.brand)
                    .focused($focusedField, equals: .month)
                    .submitLabel(.done)
                    .onSubmit {
                        focusedField = nil
                    }
                    .frame(maxWidth: 44)

                Text("/")
                    .foregroundStyle(.secondary)
                    .fontWeight(.bold)

                TextField("سنة", text: $yearText)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.plain)
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundStyle(AppTheme.brand)
                    .focused($focusedField, equals: .year)
                    .submitLabel(.done)
                    .onSubmit {
                        focusedField = nil
                    }
                    .frame(maxWidth: 64)
            }
            .frame(maxWidth: .infinity)
            .appInputStyle()
        }
    }

    // Pinned LTR row: الثالثة (left), الثانية, الأولى (right).
    private var periodSelector: some View {
        HStack(spacing: 8) {
            ForEach(periodNames.indices, id: \.self) { index in
                let isSelected = selectedPeriod == index
                Button {
                    withAnimation(.easeInOut(duration: 0.18)) {
                        selectedPeriod = index
                    }
                } label: {
                    Text(periodNames[index])
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundStyle(isSelected ? Color.white : Color.primary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 10)
                        .frame(maxWidth: .infinity)
                        .background(
                            isSelected ? AppTheme.brand : AppTheme.softSurface,
                            in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .environment(\.layoutDirection, .leftToRight)
    }

    private func statusTile(_ option: PunchStatusOption) -> some View {
        let isSelected = effectiveStatus == option.title

        return Button {
            applyStatus(option.title)
        } label: {
            VStack(spacing: 8) {
                Image(systemName: option.icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(option.color)
                    .frame(width: 34, height: 34)
                    .background(option.color.opacity(isSelected ? 0.2 : 0.11), in: Circle())

                Text(option.title)
                    .font(.caption2)
                    .fontWeight(.bold)
                    .foregroundStyle(isSelected ? option.color : Color.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 11)
            .background(
                isSelected ? option.color.opacity(0.12) : AppTheme.softSurface,
                in: RoundedRectangle(cornerRadius: 16, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(isSelected ? option.color.opacity(0.75) : Color.clear, lineWidth: 1.5)
            }
        }
        .buttonStyle(.plain)
    }

    private func syncSelectedEmployeeIfNeeded() {
        guard !rosterEmployees.isEmpty else { return }
        if !rosterEmployees.contains(where: { $0.id == selectedEmployeeID }), let first = rosterEmployees.first {
            selectedEmployeeID = first.id
        }
    }

    private func recordPunch() {
        guard let emp = currentEmp else { return }
        let nowStr = Date.now.formatted(date: .omitted, time: .shortened)

        if effectiveStatus == "حاضر" || effectiveStatus == "متأخر" {
            emp.checkOut = nowStr
            emp.workHours = "08:00"
            emp.status = "منصرف"
        } else {
            emp.checkIn = nowStr
            emp.checkOut = "--:--"
            emp.workHours = "00:01"
            emp.status = "حاضر"
        }
        emp.updatedAt = .now
        feedbackTrigger += 1
    }

    private func applyStatus(_ status: String) {
        guard let emp = currentEmp else { return }
        let nowStr = Date.now.formatted(date: .omitted, time: .shortened)
        let periodName = periodNames[selectedPeriod]
        let dateString = "\(dayText)/\(monthText)/\(yearText)"

        // Match the employee name, period and date as requested. Prefer the
        // log linked to this employee if duplicate names already exist.
        let matchingLogs = employees.filter { record in
            record.employeeID != nil
                && record.name == emp.name
                && record.displayPeriod == periodName
                && (record.dateString ?? "") == dateString
        }
        let existingLog = matchingLogs.first(where: { $0.employeeID == emp.id }) ?? matchingLogs.first
        let baseRecord = existingLog ?? emp

        var checkIn = baseRecord.checkIn
        var checkOut = baseRecord.checkOut
        var workHours = baseRecord.workHours
        switch status {
        case "حاضر", "متأخر":
            checkIn = nowStr
            checkOut = "--:--"
            workHours = "00:01"
        case "منصرف":
            checkOut = nowStr
        case "غائب", "غياب":
            checkIn = "--:--"
            checkOut = "--:--"
            workHours = "00:00"
        default:
            if baseRecord.checkIn == "--:--" {
                checkIn = nowStr
            }
            workHours = status
        }

        // Status updates only affect attendance logs, never the roster record
        // shown in the admin panel. Reuse a matching log instead of duplicating it.
        if let logToUpdate = existingLog {
            logToUpdate.status = status
            logToUpdate.checkIn = checkIn
            logToUpdate.checkOut = checkOut
            logToUpdate.workHours = workHours
            logToUpdate.period = periodName
            logToUpdate.dateString = dateString
            logToUpdate.updatedAt = .now
        } else {
            context.insert(EmployeeRecord(
                name: emp.name,
                department: emp.department,
                checkIn: checkIn,
                checkOut: checkOut,
                workHours: workHours,
                status: status,
                employeeID: emp.id,
                period: periodName,
                dateString: dateString
            ))
        }
        feedbackTrigger += 1
    }

    static func ummAlQuraHijriDateString(for date: Date = .now) -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .islamicUmmAlQura)
        formatter.locale = Locale(identifier: "ar_SA")
        formatter.dateFormat = "EEEE، d MMMM yyyy هـ"
        return formatter.string(from: date)
    }
}

private struct TimeSummaryItem: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 7) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(color)

            Text(value)
                .font(.subheadline)
                .fontWeight(.bold)
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Attendance Logs

fileprivate func logDisplayStatus(for status: String) -> String {
    let normalizedStatus = normalizedAttendanceStatus(for: status)
    return (normalizedStatus == "اجازة" || normalizedStatus == "إجازة") ? "استراحة" : normalizedStatus
}

struct LogsListView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \EmployeeRecord.updatedAt, order: .reverse) private var employees: [EmployeeRecord]

    @State private var searchText = ""
    @State private var selectedFilter = "الكل"
    @State private var isSelecting = false
    @State private var selectedRecordIDs: Set<UUID> = []
    @State private var showDeleteConfirmation = false

    private let filters = ["الكل", "حاضر", "منصرف", "متأخر", "غياب", "استراحة", "رخصة", "حالة وفاة", "تنويم"]

    // New admin employees stay in the roster but are hidden until a punch log
    // is created. Legacy roster rows remain visible as before.
    private var visibleEmployees: [EmployeeRecord] {
        employees.filter { $0.hideFromLog != true }
    }

    private var filteredEmployees: [EmployeeRecord] {
        visibleEmployees.filter { employee in
            let matchesFilter = selectedFilter == "الكل" || logDisplayStatus(for: employee.status) == selectedFilter
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            let matchesSearch = query.isEmpty
                || employee.name.localizedCaseInsensitiveContains(query)
                || employee.department.localizedCaseInsensitiveContains(query)
            return matchesFilter && matchesSearch
        }
    }

    private var selectableLogs: [EmployeeRecord] {
        filteredEmployees.filter { $0.employeeID != nil }
    }

    private var presentNowCount: Int {
        visibleEmployees.filter { $0.status == "حاضر" || $0.status == "متأخر" }.count
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    summaryStrip

                    searchField

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(filters, id: \.self) { filter in
                                filterButton(filter)
                            }
                        }
                        .padding(.vertical, 2)
                    }

                    if isSelecting {
                        selectionToolbar

                        if selectableLogs.isEmpty {
                            EmptyStateView(
                                icon: "tray.fill",
                                title: "لا توجد سجلات للاختيار",
                                subtitle: "ستظهر تواريخ سجلات البصمة هنا لاختيار السجل المطلوب حذفه."
                            )
                        } else {
                            LazyVStack(spacing: 10) {
                                ForEach(selectableLogs, id: \.id) { record in
                                    logSelectionRow(record)
                                }
                            }
                        }
                    } else {
                        HStack {
                            Text("آخر السجلات")
                                .font(.headline)
                                .fontWeight(.bold)
                            Spacer()
                            Text("\(filteredEmployees.count) سجل")
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.top, 4)

                        if filteredEmployees.isEmpty {
                            EmptyStateView(
                                icon: searchText.isEmpty ? "tray.fill" : "magnifyingglass",
                                title: visibleEmployees.isEmpty ? "لا توجد سجلات بعد" : "لا توجد نتائج مطابقة",
                                subtitle: visibleEmployees.isEmpty
                                    ? "ستظهر عمليات الحضور والانصراف هنا فور تسجيلها."
                                    : "جرّب تغيير عبارة البحث أو اختيار فلتر آخر."
                            )
                        } else {
                            LazyVStack(spacing: 12) {
                                ForEach(filteredEmployees) { employee in
                                    LogRecordCard(employee: employee)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.immediately)
            .appScreenBackground()
            .navigationTitle("سجل الدوام")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(AppTheme.canvas, for: .navigationBar)
            .toolbar {
                // The app uses RTL, so topBarTrailing places the trash icon on the left.
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        if isSelecting {
                            requestDelete()
                        } else {
                            startSelection()
                        }
                    } label: {
                        Image(systemName: isSelecting ? "trash.fill" : "trash")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(.red)
                            .frame(width: 38, height: 38)
                            .background(Color.red.opacity(0.1), in: Circle())
                    }
                    .buttonStyle(.plain)
                    .disabled(isSelecting && selectedRecordIDs.isEmpty)
                    .opacity(isSelecting && selectedRecordIDs.isEmpty ? 0.4 : 1)
                    .accessibilityLabel(isSelecting ? "حذف السجلات المحددة" : "تحديد السجلات للحذف")
                }
            }
            .confirmationDialog(
                "حذف السجلات المحددة؟",
                isPresented: $showDeleteConfirmation,
                titleVisibility: .visible
            ) {
                Button("حذف", role: .destructive) {
                    deleteSelectedLogs()
                }
                Button("إلغاء", role: .cancel) {
                    showDeleteConfirmation = false
                }
            } message: {
                Text("سيتم حذف السجلات المحددة فقط. لن تُحذف بقية سجلات الموظف أو سجله الأساسي في الإدارة.")
            }
        }
    }

    private var selectionToolbar: some View {
        HStack(spacing: 10) {
            Button("اختيار الكل") {
                selectedRecordIDs = Set(selectableLogs.map(\.id))
            }
            .font(.caption)
            .fontWeight(.bold)
            .foregroundStyle(AppTheme.brand)

            Spacer(minLength: 0)

            Text("\(selectedRecordIDs.count) محدد")
                .font(.caption)
                .foregroundStyle(.secondary)

            Button("إلغاء") {
                cancelSelection()
            }
            .font(.caption)
            .fontWeight(.bold)
            .foregroundStyle(.red)
        }
        .padding(.horizontal, 4)
    }

    private func logSelectionRow(_ record: EmployeeRecord) -> some View {
        let isSelected = selectedRecordIDs.contains(record.id)
        let displayedStatus = logDisplayStatus(for: record.status)

        return Button {
            toggleLogSelection(record)
        } label: {
            HStack(spacing: 10) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isSelected ? AppTheme.brand : Color.secondary)

                AvatarView(name: record.name, size: 40)

                VStack(alignment: .leading, spacing: 4) {
                    Text(record.name)
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .lineLimit(1)

                    HStack(spacing: 5) {
                        Image(systemName: "calendar")
                            .font(.caption)
                            .foregroundStyle(AppTheme.brand)

                        Text(record.dateString ?? "بلا تاريخ")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundStyle(AppTheme.brand)
                            .lineLimit(1)
                    }

                    if let period = record.period {
                        Text(record.displayPeriod)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }

                Spacer(minLength: 4)

                Text(displayedStatus)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(appStatusColor(for: displayedStatus))
                    .lineLimit(1)
            }
            .padding(12)
            .background(
                isSelected ? AppTheme.brand.opacity(0.12) : AppTheme.card,
                in: RoundedRectangle(cornerRadius: 16, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(isSelected ? AppTheme.brand : AppTheme.border, lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
    }

    private func toggleLogSelection(_ record: EmployeeRecord) {
        if selectedRecordIDs.contains(record.id) {
            selectedRecordIDs.remove(record.id)
        } else {
            selectedRecordIDs.insert(record.id)
        }
    }

    private func startSelection() {
        isSelecting = true
        selectedRecordIDs.removeAll()
    }

    private func cancelSelection() {
        isSelecting = false
        selectedRecordIDs.removeAll()
        showDeleteConfirmation = false
    }

    private func requestDelete() {
        guard !selectedRecordIDs.isEmpty else { return }
        showDeleteConfirmation = true
    }

    private func deleteSelectedLogs() {
        let idsToDelete = selectedRecordIDs
        let recordsToDelete = employees.filter { record in
            record.employeeID != nil && idsToDelete.contains(record.id)
        }
        recordsToDelete.forEach { context.delete($0) }
        cancelSelection()
    }

    private var summaryStrip: some View {
        HStack(spacing: 12) {
                            Image(systemName: "chart.bar.fill")
                .font(.title2)
                .foregroundStyle(AppTheme.brand)
                .frame(width: 50, height: 50)
                .background(AppTheme.brand.opacity(0.11), in: RoundedRectangle(cornerRadius: 15, style: .continuous))

            VStack(alignment: .leading, spacing: 3) {
                Text("ملخص سجلات الدوام")
                    .font(.subheadline)
                    .fontWeight(.bold)
                Text("الحاضرون حالياً: \(presentNowCount) من أصل \(visibleEmployees.count) سجل")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)
        }
        .appCard(padding: 15, radius: 22)
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            TextField("ابحث بالاسم أو القسم...", text: $searchText)
                .font(.subheadline)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("مسح البحث")
            }
        }
        .appInputStyle()
    }

    private func filterButton(_ filter: String) -> some View {
        let isSelected = selectedFilter == filter
        let color = filter == "الكل" ? AppTheme.brand : appStatusColor(for: filter)

        return Button {
            withAnimation(.easeInOut(duration: 0.18)) {
                selectedFilter = filter
            }
        } label: {
            Text(filter)
                .font(.caption)
                .fontWeight(.bold)
                .foregroundStyle(isSelected ? Color.white : color)
                .padding(.horizontal, 15)
                .padding(.vertical, 9)
                .background(
                    isSelected ? color : AppTheme.card,
                    in: Capsule()
                )
                .overlay {
                    Capsule().stroke(isSelected ? Color.clear : AppTheme.border, lineWidth: 1)
                }
        }
        .buttonStyle(.plain)
    }
}

private struct LogRecordCard: View {
    let employee: EmployeeRecord

    private let statusesWithoutAttendanceTimes: Set<String> = [
        "غائب", "غياب", "اجازة", "إجازة", "استراحة", "دورة", "مهمة", "مهمه", "مكلف",
        "رخصة", "حالة وفاة", "تنويم"
    ]

    private var hidesAttendanceTimes: Bool {
        statusesWithoutAttendanceTimes.contains(employee.status)
    }

    var body: some View {
        VStack(spacing: 14) {
            HStack(alignment: .center, spacing: 12) {
                AvatarView(name: employee.name, size: 46)

                VStack(alignment: .leading, spacing: 3) {
                    Text(employee.name)
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundStyle(.primary)
                        .lineLimit(1)

                    Text(employee.department)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 4)

                StatusBadge(status: logDisplayStatus(for: employee.status))
            }

            HStack(spacing: 9) {
                if !hidesAttendanceTimes && employee.status != "منصرف" {
                    timeBox(title: "الحضور", value: employee.checkIn, icon: "sunrise.fill", color: AppTheme.brand)
                }
                if !hidesAttendanceTimes && employee.status != "متأخر" {
                    timeBox(title: "الانصراف", value: employee.checkOut, icon: "sunset.fill", color: Color(red: 0.91, green: 0.48, blue: 0.2))
                }
                if let period = employee.period {
                    timeBox(title: "الفترة", value: employee.displayPeriod, icon: "clock.fill", color: Color(red: 0.35, green: 0.4, blue: 0.88))
                }
                if let date = employee.dateString {
                    timeBox(title: "التاريخ", value: date, icon: "calendar", color: AppTheme.brand, rtlDate: true)
                }
            }
        }
        .appCard(padding: 16, radius: 22)
    }

    private func timeBox(title: String, value: String, icon: String, color: Color, rtlDate: Bool = false) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(color)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                if rtlDate {
                    logDateText(value)
                } else {
                    Text(value)
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 11)
        .padding(.vertical, 9)
        .background(AppTheme.softSurface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func logDateText(_ value: String) -> some View {
        let parts = value
            .split(separator: "/", omittingEmptySubsequences: false)
            .map { String($0) }
        let day = parts.count > 0 && !parts[0].isEmpty ? parts[0] : "—"
        let month = parts.count > 1 && !parts[1].isEmpty ? parts[1] : "—"
        let year = parts.count > 2 && !parts[2].isEmpty ? parts[2] : "—"

        return HStack(spacing: 1) {
            Text(day)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text("/")
            Text(month)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text("/")
            Text(year)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .font(.caption)
        .fontWeight(.bold)
        .foregroundStyle(.primary)
        .environment(\.layoutDirection, .rightToLeft)
    }
}

// MARK: - Leaves

private func leaveHijriDateString(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.calendar = Calendar(identifier: .islamicUmmAlQura)
    formatter.locale = Locale(identifier: "ar_SA")
    formatter.dateFormat = "d MMMM yyyy هـ"
    return formatter.string(from: date)
}

private func leaveDurationText(_ days: Int) -> String {
    switch days {
    case 1:
        return "يوم واحد"
    case 2:
        return "يومان"
    case 3...10:
        return "\(days) أيام"
    default:
        return "\(days) يومًا"
    }
}

private func legacyLeaveDate(from value: String) -> Date? {
    let formats = ["d/M/yyyy", "d-M-yyyy", "yyyy/M/d", "yyyy-MM-dd", "M/d/yyyy"]
    let locales = ["ar_SA", "en_US_POSIX"]

    for locale in locales {
        for format in formats {
            let formatter = DateFormatter()
            formatter.calendar = Calendar(identifier: .gregorian)
            formatter.locale = Locale(identifier: locale)
            formatter.dateFormat = format
            formatter.isLenient = true
            if let date = formatter.date(from: value) {
                return date
            }
        }
    }
    return nil
}

struct LeaveRequestView: View {
    @Environment(\.modelContext) private var context
    @Query private var leaves: [LeaveRequestRecord]
    @Query(sort: \EmployeeRecord.updatedAt, order: .reverse) private var employees: [EmployeeRecord]

    @State private var selectedEmployeeName = ""
    @State private var leaveDays = 7
    @State private var startDate = Calendar.current.startOfDay(for: Date())
    @State private var feedbackTrigger = 0
    @State private var leaveToDelete: LeaveRequestRecord?

    private var showLeaveDeleteConfirmation: Binding<Bool> {
        Binding(
            get: { leaveToDelete != nil },
            set: { isPresented in
                if !isPresented {
                    leaveToDelete = nil
                }
            }
        )
    }

    private var employeeNames: [String] {
        var names: [String] = []
        for employee in employees where !names.contains(employee.name) {
            names.append(employee.name)
        }
        return names
    }

    private var canSubmit: Bool {
        !selectedEmployeeName.isEmpty && leaveDays > 0
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 22) {
                        leaveBanner

                        VStack(alignment: .leading, spacing: 20) {
                            SectionHeading(
                                title: "إجازة جديدة",
                                subtitle: "حدد البيانات من الأعمدة ثم اضغط اعتماد",
                                icon: "calendar.badge.plus"
                            )

                            HStack(alignment: .top, spacing: 8) {
                                // Column 1: Employee name
                                employeeColumn

                                Divider()
                                    .frame(height: 120)

                                // Column 2: Hijri start date
                                dateColumn

                                Divider()
                                    .frame(height: 120)

                                // Column 3: Leave duration
                                durationColumn
                            }

                            Button {
                                approveLeave(using: proxy)
                            } label: {
                                Label("اعتماد", systemImage: "checkmark.circle.fill")
                            }
                            .buttonStyle(PrimaryButtonStyle())
                            .disabled(!canSubmit)
                            .opacity(canSubmit ? 1 : 0.48)
                        }
                        .appCard(padding: 20, radius: 26)

                        HStack {
                            Text("الإجازات المسجلة")
                                .font(.headline)
                                .fontWeight(.bold)

                            Spacer()

                            if !leaves.isEmpty {
                                Text("\(leaves.count)")
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .foregroundStyle(AppTheme.brand)
                                    .frame(minWidth: 28, minHeight: 28)
                                    .background(AppTheme.brand.opacity(0.11), in: Circle())
                            }
                        }

                        if leaves.isEmpty {
                            EmptyStateView(
                                icon: "calendar.badge.checkmark",
                                title: "لا توجد إجازات مسجلة",
                                subtitle: "بعد الضغط على اعتماد ستظهر الإجازة هنا مع اسم الموظف ومدته وعدّاد الأيام المتبقية."
                            )
                        } else {
                            LazyVStack(spacing: 12) {
                                ForEach(leaves) { request in
                                    RegisteredLeaveVerticalCard(request: request) {
                                        leaveToDelete = request
                                    }
                                    .id(request.id)
                                }
                            }
                        }

                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 28)
                }
                .scrollIndicators(.hidden)
                .appScreenBackground()
                .navigationTitle("الإجازات")
                .navigationBarTitleDisplayMode(.large)
                .toolbarBackground(AppTheme.canvas, for: .navigationBar)
                .onAppear {
                    syncSelectedEmployee()
                }
                .onChange(of: employeeNames) { _, _ in
                    syncSelectedEmployee()
                }
                .sensoryFeedback(.success, trigger: feedbackTrigger)                .sensoryFeedback(.success, trigger: feedbackTrigger)
                .confirmationDialog(
                    "حذف الإجازة المسجلة؟",
                    isPresented: showLeaveDeleteConfirmation,
                    titleVisibility: .visible
                ) {
                    Button("حذف", role: .destructive) {
                        if let leave = leaveToDelete {
                            context.delete(leave)
                        }
                        leaveToDelete = nil
                    }
                    Button("إلغاء", role: .cancel) {
                        leaveToDelete = nil
                    }
                } message: {
                    if let leave = leaveToDelete {
                        Text("سيتم حذف إجازة \(leave.employeeName) نهائياً من السجلات.")
                    }
                }
            }
        }
    }

    private var employeeColumn: some View {
        VStack(spacing: 8) {
            Text("اسم الموظف")
                .font(.caption2)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            Menu {
                ForEach(employeeNames, id: \.self) { name in
                    Button {
                        selectedEmployeeName = name
                    } label: {
                        HStack {
                            Text(name)
                            if selectedEmployeeName == name {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                VStack(spacing: 7) {
                    Image(systemName: "person.fill")
                        .font(.title3)
                        .foregroundStyle(AppTheme.brand)

                    Text(selectedEmployeeName.isEmpty ? "اختر" : selectedEmployeeName)
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.75)

                    Image(systemName: "chevron.down")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, minHeight: 96)
            }
            .buttonStyle(.plain)
            .disabled(employeeNames.isEmpty)
            .opacity(employeeNames.isEmpty ? 0.5 : 1)
            .accessibilityLabel("اختيار اسم الموظف")
        }
        .frame(maxWidth: .infinity)
    }

    private var dateColumn: some View {
        VStack(spacing: 8) {
            Text("التاريخ الهجري")
                .font(.caption2)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            VStack(spacing: 6) {
                Image(systemName: "calendar")
                    .font(.title3)
                    .foregroundStyle(AppTheme.brand)

                DatePicker(
                    "التاريخ",
                    selection: $startDate,
                    displayedComponents: .date
                )
                .labelsHidden()
                .datePickerStyle(.compact)
                .font(.caption2)
                .environment(\.calendar, Calendar(identifier: .islamicUmmAlQura))
                .environment(\.locale, Locale(identifier: "ar_SA"))
                .accessibilityLabel("تاريخ بداية الإجازة بالهجري")
            }
            .frame(maxWidth: .infinity, minHeight: 96)
        }
        .frame(maxWidth: .infinity)
    }

    private var durationColumn: some View {
        VStack(spacing: 8) {
            Text("مدة الإجازة")
                .font(.caption2)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            VStack(spacing: 8) {
                Text(leaveDurationText(leaveDays))
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)

                HStack(spacing: 12) {
                    Button {
                        leaveDays = max(1, leaveDays - 1)
                    } label: {
                        Image(systemName: "minus")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(AppTheme.brand)
                            .frame(width: 28, height: 28)
                            .background(AppTheme.brand.opacity(0.12), in: Circle())
                    }
                    .buttonStyle(.plain)
                    .disabled(leaveDays <= 1)
                    .opacity(leaveDays <= 1 ? 0.4 : 1)
                    .accessibilityLabel("إنقاص مدة الإجازة")

                    Button {
                        leaveDays = min(365, leaveDays + 1)
                    } label: {
                        Image(systemName: "plus")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(AppTheme.brand)
                            .frame(width: 28, height: 28)
                            .background(AppTheme.brand.opacity(0.12), in: Circle())
                    }
                    .buttonStyle(.plain)
                    .disabled(leaveDays >= 365)
                    .opacity(leaveDays >= 365 ? 0.4 : 1)
                    .accessibilityLabel("زيادة مدة الإجازة")
                }
            }
            .frame(maxWidth: .infinity, minHeight: 96)
        }
        .frame(maxWidth: .infinity)
    }

    private var leaveBanner: some View {
        HStack(spacing: 14) {
            Image(systemName: "calendar")
                .font(.system(size: 25, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 54, height: 54)
                .background(Color.white.opacity(0.15), in: RoundedRectangle(cornerRadius: 17, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text("إدارة إجازات الموظفين")
                    .font(.headline)
                    .foregroundStyle(.white)
                Text("اعتماد سهل ومتابعة مباشرة للأيام المتبقية")
                    .font(.caption)
                    .foregroundStyle(Color.white.opacity(0.8))
            }

            Spacer(minLength: 0)
        }
        .padding(18)
        .background(AppTheme.brandGradient, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: AppTheme.brand.opacity(0.16), radius: 16, x: 0, y: 8)
    }

    private func syncSelectedEmployee() {
        let names = employeeNames
        if names.isEmpty {
            selectedEmployeeName = ""
        } else if !names.contains(selectedEmployeeName) {
            selectedEmployeeName = names[0]
        }
    }

    private func approveLeave(using proxy: ScrollViewProxy) {
        guard canSubmit else { return }

        let calendar = Calendar.current
        let normalizedStart = calendar.startOfDay(for: startDate)
        let request = LeaveRequestRecord(
            employeeName: selectedEmployeeName,
            leaveType: "إجازة",
            dateString: leaveHijriDateString(normalizedStart),
            reason: leaveDurationText(leaveDays),
            approvalStatus: "مقبول",
            leaveDurationDays: leaveDays,
            leaveStartDate: normalizedStart
        )
        context.insert(request)
        feedbackTrigger += 1

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
            withAnimation(.easeInOut(duration: 0.3)) {
                proxy.scrollTo(request.id, anchor: .bottom)
            }
        }
    }
}

private struct RegisteredLeaveVerticalCard: View {
    let request: LeaveRequestRecord
    let onDelete: () -> Void

    private var durationDays: Int {
        max(1, request.leaveDurationDays ?? 1)
    }

    private var startDate: Date {
        request.leaveStartDate ?? legacyLeaveDate(from: request.dateString) ?? Date.now
    }

    private var hijriDateParts: DateComponents {
        Calendar(identifier: .islamicUmmAlQura).dateComponents(
            [.day, .month, .year],
            from: startDate
        )
    }

    var body: some View {
        HStack(alignment: .center, spacing: 4) {
            // Explicit LTR positions: remaining (leftmost), duration, date, name (rightmost).
            TimelineView(.periodic(from: .now, by: 60)) { timeline in
                remainingCompactColumn(at: timeline.date)
            }

            Divider().frame(height: 58)

            compactColumn(
                title: "المدة",
                value: leaveDurationText(durationDays),
                color: Color(red: 0.56, green: 0.38, blue: 0.85)
            )

            Divider().frame(height: 58)

            hijriDateCompactColumn

            Divider().frame(height: 58)

            compactColumn(
                title: "اسم الموظف",
                value: request.employeeName,
                color: Color.primary
            )
        }
        .environment(\.layoutDirection, .leftToRight)
        .appCard(padding: 12, radius: 20)
        .contextMenu {
            Button(role: .destructive, action: onDelete) {
                Label("حذف الإجازة", systemImage: "trash")
            }
        }
    }

    private var hijriDateCompactColumn: some View {
        VStack(spacing: 8) {
            Text("تاريخ الإجازة")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            // Visual left-to-right positions: year (left), month, day (right).
            // Reading from the right therefore gives: day, month, year—with no separators on the year.
            HStack(spacing: 5) {
                Text(String(hijriDateParts.year ?? 0))
                Text(String(hijriDateParts.month ?? 0))
                Text(String(hijriDateParts.day ?? 0))
            }
            .environment(\.layoutDirection, .leftToRight)
            .font(.system(size: 11, weight: .bold))
            .foregroundStyle(AppTheme.brand)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
        }
        .frame(maxWidth: .infinity, minHeight: 58)
    }

    private func compactColumn(title: String, value: String, color: Color) -> some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            Text(value)
                .font(.caption)
                .fontWeight(.bold)
                .foregroundStyle(color)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.68)
        }
        .frame(maxWidth: .infinity, minHeight: 58)
    }

    private func remainingCompactColumn(at now: Date) -> some View {
        let remaining = remainingDays(at: now)
        return compactColumn(
            title: "المتبقي",
            value: remaining == 0 ? "انتهت الإجازة" : "\(remaining) يوم",
            color: remaining == 0 ? Color.secondary : AppTheme.brand
        )
    }

    private func remainingDays(at now: Date) -> Int {
        let calendar = Calendar(identifier: .gregorian)
        let today = calendar.startOfDay(for: now)
        let firstDay = calendar.startOfDay(for: startDate)
        let endDate = calendar.date(byAdding: .day, value: durationDays, to: firstDay) ?? firstDay
        let days = calendar.dateComponents([.day], from: today, to: endDate).day ?? 0
        return max(0, days)
    }
}

// MARK: - Admin Dashboard

struct AdminDashboardView: View {
    @Binding var isLoggedIn: Bool

    @Environment(\.modelContext) private var context
    @Query(sort: \EmployeeRecord.updatedAt, order: .reverse) private var employees: [EmployeeRecord]

    @State private var newName = ""
    @State private var newDept = ""
    @State private var showAddedConfirmation = false
    @State private var employeeToDelete: EmployeeRecord?
    @State private var feedbackTrigger = 0
    @State private var employeeForNameEdit: EmployeeRecord?
    @State private var nameEditText = ""

    private let managementStates = ["حاضر", "منصرف", "متأخر", "غياب", "إجازة"]

    // Punch-status logs are excluded — الإدارة shows the canonical roster only.
    // Oldest addition first: the first employee added remains at the top.
    private var rosterEmployees: [EmployeeRecord] {
        employees
            .filter { $0.employeeID == nil }
            .sorted { left, right in
                (left.createdAt ?? left.updatedAt) < (right.createdAt ?? right.updatedAt)
            }
    }

    private var canAddEmployee: Bool {
        !newName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var showDeleteConfirmation: Binding<Bool> {
        Binding(
            get: { employeeToDelete != nil },
            set: { isPresented in
                if !isPresented {
                    employeeToDelete = nil
                }
            }
        )
    }

    private var showNameEditBinding: Binding<Bool> {
        Binding(
            get: { employeeForNameEdit != nil },
            set: { isPresented in
                if !isPresented {
                    employeeForNameEdit = nil
                }
            }
        )
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    adminHero

                    addEmployeeCard

                    VStack(alignment: .leading, spacing: 14) {
                        SectionHeading(
                            title: "إدارة الفريق",
                            subtitle: "اضغط على الموظف لتغيير حالته أو تعديل اسمه",
                            icon: "person.2.fill"
                        )

                        if rosterEmployees.isEmpty {
                            EmptyStateView(
                                icon: "person.3.sequence.fill",
                                title: "لا يوجد موظفون",
                                subtitle: "أضف أول موظف من النموذج بالأعلى ليظهر في هذه القائمة."
                            )
                        } else {
                            VStack(spacing: 0) {
                                ForEach(rosterEmployees) { employee in
                                    managementRow(employee)

                                    if employee.id != rosterEmployees.last?.id {
                                        Divider()
                                            .padding(.leading, 72)
                                    }
                                }
                            }
                            .appCard(padding: 0, radius: 24)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .appScreenBackground()
            .navigationTitle("لوحة التحكم")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(AppTheme.canvas, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        isLoggedIn = false
                    } label: {
                        Label("خروج", systemImage: "rectangle.portrait.and.arrow.right")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundStyle(.red)
                    }
                }
            }
            .alert("تمت إضافة الموظف", isPresented: $showAddedConfirmation) {
                Button("تم", role: .cancel) { }
            } message: {
                Text("تمت إضافة الموظف إلى قائمة الفريق بنجاح.")
            }
            .confirmationDialog(
                "حذف الموظف؟",
                isPresented: showDeleteConfirmation,
                titleVisibility: .visible
            ) {
                Button("حذف الموظف", role: .destructive) {
                    if let employee = employeeToDelete {
                        context.delete(employee)
                    }
                    employeeToDelete = nil
                }
                Button("إلغاء", role: .cancel) {
                    employeeToDelete = nil
                }
            } message: {
                if let employee = employeeToDelete {
                    Text("سيتم حذف سجل \(employee.name). هل تريد المتابعة؟")
                }
            }
            .sheet(isPresented: showNameEditBinding) {
                if let employee = employeeForNameEdit {
                    EmployeeNameEditSheet(
                        text: $nameEditText,
                        employeeName: employee.name,
                        department: employee.department,
                        onSave: { saveEmployeeName() },
                        onCancel: { cancelEditingName() }
                    )
                }
            }
            .sensoryFeedback(.success, trigger: feedbackTrigger)
        }
    }

    private var adminHero: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 7) {
                Label("لوحة المسؤول", systemImage: "shield.fill")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundStyle(Color(red: 0.75, green: 0.98, blue: 0.87))

                Text("متابعة واضحة،\nوقرارات أسرع")
                    .font(.title3)
                    .fontWeight(.heavy)
                    .foregroundStyle(.white)
                    .lineSpacing(3)

                Text("إدارة الحضور وبيانات الفريق من مكان واحد")
                    .font(.caption)
                    .foregroundStyle(Color.white.opacity(0.75))
            }

            Spacer(minLength: 4)

            Image(systemName: "chart.bar.fill")
                .font(.system(size: 34, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 74, height: 74)
                .background(Color.white.opacity(0.13), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .padding(22)
        .background(AppTheme.brandGradient, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: AppTheme.brandDeep.opacity(0.2), radius: 20, x: 0, y: 10)
    }

    private var addEmployeeCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeading(
                title: "إضافة موظف",
                subtitle: "أضف بيانات موظف جديد إلى فريق الإدارة",
                icon: "person.badge.plus"
            )

            VStack(alignment: .leading, spacing: 8) {
                Text("الاسم الكامل")
                    .font(.subheadline)
                    .fontWeight(.semibold)

                HStack(spacing: 10) {
                    Image(systemName: "person.fill")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.brand)
                    TextField("مثال: يحيى همامي", text: $newName)
                        .font(.subheadline)
                        .submitLabel(.done)
                }
                .appInputStyle()
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("القسم")
                    .font(.subheadline)
                    .fontWeight(.semibold)

                HStack(spacing: 10) {
                    Image(systemName: "building.2.fill")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.brand)
                    TextField("اسم القسم", text: $newDept)
                        .font(.subheadline)
                }
                .appInputStyle()
            }

            Button {
                addEmployee()
            } label: {
                Label("إضافة", systemImage: "plus.circle.fill")
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(!canAddEmployee)
            .opacity(canAddEmployee ? 1 : 0.48)
        }
        .appCard(padding: 20, radius: 26)
    }

    private func startEditingName(_ employee: EmployeeRecord) {
        employeeForNameEdit = employee
        nameEditText = employee.name
    }

    private func saveEmployeeName() {
        guard let employee = employeeForNameEdit else { return }
        let trimmed = nameEditText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        employee.name = trimmed
        employee.updatedAt = .now
        employeeForNameEdit = nil
        feedbackTrigger += 1
    }

    private func cancelEditingName() {
        employeeForNameEdit = nil
        nameEditText = ""
    }

    private func managementRow(_ employee: EmployeeRecord) -> some View {
        Menu {
            ForEach(managementStates, id: \.self) { state in
                Button {
                    employee.status = state
                    employee.updatedAt = .now
                } label: {
                    HStack {
                        Label(state, systemImage: appStatusIcon(for: state))
                        if normalizedAttendanceStatus(for: employee.status) == state {
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }

            Divider()

            Button {
                startEditingName(employee)
            } label: {
                Label("تعديل الاسم", systemImage: "pencil")
            }

            Button(role: .destructive) {
                employeeToDelete = employee
            } label: {
                Label("حذف الموظف", systemImage: "trash")
            }
        } label: {
            HStack(spacing: 12) {
                AvatarView(name: employee.name, size: 44)

                VStack(alignment: .leading, spacing: 3) {
                    Text(employee.name)
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundStyle(.primary)
                        .lineLimit(1)

                    Text(employee.department)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 6)

                StatusBadge(status: normalizedAttendanceStatus(for: employee.status))

                Image(systemName: "chevron.down")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func addEmployee() {
        guard canAddEmployee else { return }

        context.insert(EmployeeRecord(
            name: newName.trimmingCharacters(in: .whitespacesAndNewlines),
            department: newDept.trimmingCharacters(in: .whitespacesAndNewlines),
            checkIn: "--:--",
            status: "لم يسجل",
            hideFromLog: true
        ))
        newName = ""
        feedbackTrigger += 1
        showAddedConfirmation = true
    }
}

private struct EmployeeNameEditSheet: View {
    @Binding var text: String
    let employeeName: String
    let department: String
    let onSave: () -> Void
    let onCancel: () -> Void

    private var trimmedName: String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 12) {
                    AvatarView(name: employeeName, size: 44)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(employeeName)
                            .font(.subheadline)
                            .fontWeight(.bold)
                            .foregroundStyle(.primary)
                            .lineLimit(1)

                        Text(department)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                .appCard(padding: 16, radius: 22)

                VStack(alignment: .leading, spacing: 8) {
                    Text("الاسم الكامل")
                        .font(.subheadline)
                        .fontWeight(.semibold)

                    HStack(spacing: 10) {
                        Image(systemName: "person.fill")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.brand)
                        TextField("مثال: يحيى همامي", text: $text)
                            .font(.subheadline)
                            .submitLabel(.done)
                            .onSubmit {
                                if !trimmedName.isEmpty {
                                    onSave()
                                }
                            }
                    }
                    .appInputStyle()
                }

                Spacer(minLength: 8)

                HStack(spacing: 10) {
                    Button {
                        onCancel()
                    } label: {
                        Label("إلغاء", systemImage: "xmark")
                    }
                    .buttonStyle(SecondaryButtonStyle())

                    Button {
                        if !trimmedName.isEmpty {
                            onSave()
                        }
                    } label: {
                        Label("حفظ الاسم", systemImage: "checkmark")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(trimmedName.isEmpty)
                    .opacity(trimmedName.isEmpty ? 0.48 : 1)
                }
            }
            .padding(20)
            .appScreenBackground()
            .navigationTitle("تعديل الاسم")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct DailySummaryView: View {
    let records: [EmployeeRecord]
    let teamCount: Int

    // The total team comes from the same canonical roster as the admin panel.
    private var totalCount: Int { teamCount }

    private let excludedStatuses = [
        "متأخر", "غياب", "دورة", "إجازة", "استراحة", "مهمة", "مكلف",
        "رخصة", "حالة وفاة", "تنويم"
    ]

    private func normalizedSummaryStatus(for status: String) -> String {
        let normalizedStatus = normalizedAttendanceStatus(for: status)
        switch normalizedStatus {
        case "اجازة":
            return "إجازة"
        case "مهمه":
            return "مهمة"
        default:
            return normalizedStatus
        }
    }

    private func count(for status: String) -> Int {
        records.filter {
            normalizedSummaryStatus(for: $0.status) == status
        }.count
    }

    private var presentCount: Int {
        let excludedCount = excludedStatuses.reduce(0) { $0 + count(for: $1) }
        return max(0, totalCount - excludedCount)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeading(
                title: "الملخص اليومي",
                subtitle: "توزيع الحالات المسجلة في سجل اليوم",
                icon: "chart.bar.fill"
            )

            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3),
                spacing: 10
            ) {
                AdminMetricCard(title: "القوة", value: totalCount, icon: "person.3.fill", color: AppTheme.brand)
                AdminMetricCard(title: "النازل", value: presentCount, icon: "checkmark.circle.fill", color: appStatusColor(for: "حاضر"))
                AdminMetricCard(title: "تأخير", value: count(for: "متأخر"), icon: "clock.fill", color: appStatusColor(for: "متأخر"))
                AdminMetricCard(title: "غياب", value: count(for: "غياب"), icon: "xmark.circle.fill", color: appStatusColor(for: "غياب"))
                AdminMetricCard(title: "دورة", value: count(for: "دورة"), icon: appStatusIcon(for: "دورة"), color: appStatusColor(for: "دورة"))
                AdminMetricCard(title: "إجازة", value: count(for: "إجازة"), icon: appStatusIcon(for: "إجازة"), color: appStatusColor(for: "إجازة"))
                AdminMetricCard(title: "استراحة", value: count(for: "استراحة"), icon: appStatusIcon(for: "استراحة"), color: appStatusColor(for: "استراحة"))
                AdminMetricCard(title: "مهمة", value: count(for: "مهمة"), icon: appStatusIcon(for: "مهمة"), color: appStatusColor(for: "مهمة"))
                AdminMetricCard(title: "مكلف", value: count(for: "مكلف"), icon: appStatusIcon(for: "مكلف"), color: appStatusColor(for: "مكلف"))
                AdminMetricCard(title: "رخصة", value: count(for: "رخصة"), icon: appStatusIcon(for: "رخصة"), color: appStatusColor(for: "رخصة"))
                AdminMetricCard(title: "حالة وفاة", value: count(for: "حالة وفاة"), icon: appStatusIcon(for: "حالة وفاة"), color: appStatusColor(for: "حالة وفاة"))
                AdminMetricCard(title: "تنويم", value: count(for: "تنويم"), icon: appStatusIcon(for: "تنويم"), color: appStatusColor(for: "تنويم"))
            }
        }
    }
}

private struct AdminMetricCard: View {
    let title: String
    let value: Int
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundStyle(color)
                    .frame(width: 30, height: 30)
                    .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 10, style: .continuous))

                Spacer(minLength: 2)

                Text("\(value)")
                    .font(.system(size: 23, weight: .heavy, design: .rounded))
                    .foregroundStyle(.primary)
                    .monospacedDigit()
                    .minimumScaleFactor(0.7)
            }

            Text(title)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
        }
        .appCard(padding: 12, radius: 19)
    }
}

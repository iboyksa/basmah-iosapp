import SwiftUI
import UIKit

// MARK: - App Brand & Adaptive Colors

enum AppTheme {
    static let brand = Color(red: 0.075, green: 0.486, blue: 0.392)
    static let brandDark = Color(red: 0.035, green: 0.294, blue: 0.247)
    static let brandDeep = Color(red: 0.025, green: 0.216, blue: 0.184)
    static let mint = Color(red: 0.145, green: 0.725, blue: 0.545)
    static let gold = Color(red: 0.91, green: 0.69, blue: 0.31)

    static var brandGradient: LinearGradient {
        LinearGradient(
            colors: [brand, brandDark],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static let canvas = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.043, green: 0.075, blue: 0.071, alpha: 1)
            : UIColor(red: 0.957, green: 0.969, blue: 0.961, alpha: 1)
    })

    static let card = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.078, green: 0.125, blue: 0.118, alpha: 1)
            : UIColor.white
    })

    static let softSurface = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.11, green: 0.176, blue: 0.161, alpha: 1)
            : UIColor(red: 0.929, green: 0.957, blue: 0.945, alpha: 1)
    })

    static let border = Color.primary.opacity(0.075)
}

// MARK: - Status Styling

func normalizedAttendanceStatus(for status: String) -> String {
    status == "غائب" ? "غياب" : status
}

func appStatusColor(for status: String) -> Color {
    switch status {
    case "حاضر", "مقبول":
        return Color(red: 0.13, green: 0.63, blue: 0.42)
    case "منصرف":
        return Color(red: 0.20, green: 0.48, blue: 0.88)
    case "متأخر", "استراحة", "قيد المراجعة":
        return Color(red: 0.91, green: 0.51, blue: 0.16)
    case "غائب", "غياب", "مرفوض":
        return Color(red: 0.86, green: 0.27, blue: 0.30)
    case "إجازة", "إجازة اعتيادية", "إجازة مرضية":
        return Color(red: 0.56, green: 0.38, blue: 0.85)
    case "دورة":
        return Color(red: 0.39, green: 0.37, blue: 0.88)
    case "مهمة", "مهمة عمل خارجية":
        return Color(red: 0.11, green: 0.59, blue: 0.72)
    case "مكلف":
        return Color(red: 0.09, green: 0.60, blue: 0.56)
    case "رخصة":
        return Color(red: 0.56, green: 0.38, blue: 0.85)
    case "حالة وفاة":
        return Color(red: 0.86, green: 0.27, blue: 0.30)
    case "تنويم":
        return Color(red: 0.20, green: 0.48, blue: 0.88)
    default:
        return Color.secondary
    }
}

func appStatusIcon(for status: String) -> String {
    switch status {
    case "حاضر":
        return "checkmark.circle.fill"
    case "منصرف":
        return "arrow.right.circle.fill"
    case "متأخر":
        return "exclamationmark.circle.fill"
    case "غائب", "غياب":
        return "xmark.circle.fill"
    case "إجازة":
        return "calendar.badge.checkmark"
    case "استراحة":
        return "cup.and.saucer.fill"
    case "دورة":
        return "graduationcap.fill"
    case "مهمة":
        return "briefcase.fill"
    case "مكلف":
        return "person.text.rectangle.fill"
    case "رخصة":
        return "doc.text.fill"
    case "حالة وفاة":
        return "cross.case.fill"
    case "تنويم":
        return "bed.double.fill"
    case "قيد المراجعة":
        return "clock.fill"
    case "مقبول":
        return "checkmark.seal.fill"
    case "مرفوض":
        return "xmark.seal.fill"
    default:
        return "circle.fill"
    }
}

func leaveTypeIcon(for type: String) -> String {
    switch type {
    case "استئذان ساعي":
        return "clock.fill"
    case "إجازة مرضية":
        return "cross.case.fill"
    case "إجازة اعتيادية":
        return "sun.max.fill"
    case "مهمة عمل خارجية":
        return "briefcase.fill"
    default:
        return "calendar"
    }
}

// MARK: - Reusable View Styling

private struct AppCardModifier: ViewModifier {
    var padding: CGFloat
    var radius: CGFloat

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                AppTheme.card,
                in: RoundedRectangle(cornerRadius: radius, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(AppTheme.border, lineWidth: 1)
            }
            .shadow(color: Color.black.opacity(0.04), radius: 18, x: 0, y: 7)
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .fontWeight(.bold)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 54)
            .padding(.horizontal, 18)
            .background(AppTheme.brandGradient, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
            }
            .shadow(color: AppTheme.brand.opacity(0.24), radius: 12, x: 0, y: 7)
            .opacity(configuration.isPressed ? 0.86 : 1)
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
            .animation(.easeOut(duration: 0.16), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .fontWeight(.bold)
            .foregroundStyle(.primary)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 54)
            .padding(.horizontal, 18)
            .background(AppTheme.softSurface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(AppTheme.border, lineWidth: 1)
            }
            .opacity(configuration.isPressed ? 0.86 : 1)
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
            .animation(.easeOut(duration: 0.16), value: configuration.isPressed)
    }
}

extension View {
    func appCard(padding: CGFloat = 18, radius: CGFloat = 24) -> some View {
        modifier(AppCardModifier(padding: padding, radius: radius))
    }

    func appInputStyle() -> some View {
        self
            .padding(.horizontal, 16)
            .frame(minHeight: 54)
            .background(AppTheme.softSurface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(AppTheme.border, lineWidth: 1)
            }
    }

    func appScreenBackground() -> some View {
        background(AppTheme.canvas.ignoresSafeArea())
    }
}

// MARK: - Shared Components

struct BrandLogoView: View {
    var size: CGFloat = 72

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.29, style: .continuous)
                .fill(AppTheme.brandGradient)

            RoundedRectangle(cornerRadius: size * 0.29, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.32), Color.white.opacity(0.04)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )

            Image(systemName: "touchid")
                .font(.system(size: size * 0.53, weight: .medium))
                .foregroundStyle(.white)
        }
        .frame(width: size, height: size)
        .shadow(color: AppTheme.brandDeep.opacity(0.24), radius: size * 0.16, x: 0, y: size * 0.1)
        .accessibilityHidden(true)
    }
}

struct AvatarView: View {
    let name: String
    var size: CGFloat = 46

    private var initial: String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "؟" : String(trimmed.prefix(1))
    }

    private var tint: Color {
        let palette: [Color] = [
            AppTheme.brand,
            Color(red: 0.35, green: 0.38, blue: 0.85),
            Color(red: 0.85, green: 0.43, blue: 0.24),
            Color(red: 0.15, green: 0.58, blue: 0.68)
        ]
        let hash = name.unicodeScalars.reduce(0) { partial, scalar in
            (partial + Int(scalar.value)) % 10_000
        }
        return palette[hash % palette.count]
    }

    var body: some View {
        Text(initial)
            .font(.system(size: size * 0.38, weight: .bold))
            .foregroundStyle(tint)
            .frame(width: size, height: size)
            .background(tint.opacity(0.13), in: Circle())
            .overlay {
                Circle().stroke(tint.opacity(0.12), lineWidth: 1)
            }
            .accessibilityHidden(true)
    }
}

struct StatusBadge: View {
    let status: String

    private var color: Color { appStatusColor(for: status) }

    var body: some View {
        HStack(spacing: 5) {
            Circle()
                .fill(color)
                .frame(width: 6, height: 6)
            Text(status)
                .font(.caption)
                .fontWeight(.semibold)
                .lineLimit(1)
        }
        .foregroundStyle(color)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(color.opacity(0.11), in: Capsule())
        .fixedSize(horizontal: true, vertical: false)
        .accessibilityLabel("الحالة: \(status)")
    }
}

struct SectionHeading: View {
    let title: String
    var subtitle: String? = nil
    var icon: String? = nil

    var body: some View {
        HStack(alignment: .top, spacing: 11) {
            if let icon {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(AppTheme.brand)
                    .frame(width: 36, height: 36)
                    .background(AppTheme.brand.opacity(0.11), in: RoundedRectangle(cornerRadius: 11, style: .continuous))
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundStyle(.primary)

                if let subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Spacer(minLength: 0)
        }
    }
}

struct EmptyStateView: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 30, weight: .medium))
                .foregroundStyle(AppTheme.brand)
                .frame(width: 68, height: 68)
                .background(AppTheme.brand.opacity(0.1), in: Circle())

            Text(title)
                .font(.headline)
                .foregroundStyle(.primary)

            Text(subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
        .padding(.horizontal, 20)
        .appCard()
    }
}

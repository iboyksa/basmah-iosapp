import Foundation
import SwiftData

@Model
class EmployeeRecord {
    var id: UUID
    var name: String
    var department: String
    var checkIn: String
    var checkOut: String
    var workHours: String
    var status: String // حاضر، منصرف، متأخر، غياب، إجازة
    var updatedAt: Date

    // Optional creation timestamp keeps roster ordering stable for legacy data.
    var createdAt: Date?

    // Optional: when set, this record is a punch-status log linked to its roster employee.
    // A nil employeeID marks the canonical roster record.
    var employeeID: UUID?

    // Optional: the punch period this record carries, e.g. "الفترة الأولى".
    var period: String?

    // Optional: the punch date entered manually, e.g. "19/07/1448".
    var dateString: String?

    // New admin roster employees can be hidden from the log until their first
    // punch-status log exists. Nil keeps legacy roster records visible.
    var hideFromLog: Bool?

    // Keep older log entries readable after shortening the period labels.
    var displayPeriod: String {
        let value = period?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        switch value {
        case "الأولى", "الفترة الأولى":
            return "الأولى"
        case "الثانية", "الفترة الثانية":
            return "الثانية"
        case "الثالثة", "الفترة الثالثة":
            return "الثالثة"
        default:
            return value.isEmpty ? "—" : value
        }
    }

    init(
        name: String,
        department: String,
        checkIn: String = "--:--",
        checkOut: String = "--:--",
        workHours: String = "00:00",
        status: String = "لم يسجل",
        employeeID: UUID? = nil,
        period: String? = nil,
        dateString: String? = nil,
        hideFromLog: Bool? = nil
    ) {
        self.id = UUID()
        self.name = name
        self.department = department
        self.checkIn = checkIn
        self.checkOut = checkOut
        self.workHours = workHours
        self.status = status
        self.updatedAt = .now
        self.createdAt = .now
        self.employeeID = employeeID
        self.period = period
        self.dateString = dateString
        self.hideFromLog = hideFromLog
    }
}

@Model
class LeaveRequestRecord {
    var id: UUID
    var employeeName: String
    var leaveType: String
    var dateString: String
    var reason: String
    var approvalStatus: String // قيد المراجعة، مقبول، مرفوض
    // Optional fields allow existing stored leave requests to migrate safely.
    var leaveDurationDays: Int?
    var leaveStartDate: Date?

    init(
        employeeName: String,
        leaveType: String,
        dateString: String,
        reason: String,
        approvalStatus: String = "قيد المراجعة",
        leaveDurationDays: Int? = nil,
        leaveStartDate: Date? = nil
    ) {
        self.id = UUID()
        self.employeeName = employeeName
        self.leaveType = leaveType
        self.dateString = dateString
        self.reason = reason
        self.approvalStatus = approvalStatus
        self.leaveDurationDays = leaveDurationDays
        self.leaveStartDate = leaveStartDate
    }
}

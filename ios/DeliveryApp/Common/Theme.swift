import UIKit

enum Theme {
    static let primary = UIColor(red: 0.18, green: 0.46, blue: 0.84, alpha: 1)
    static let success = UIColor(red: 0.18, green: 0.72, blue: 0.38, alpha: 1)
    static let warning = UIColor(red: 0.96, green: 0.62, blue: 0.04, alpha: 1)
    static let danger  = UIColor(red: 0.88, green: 0.22, blue: 0.22, alpha: 1)
    static let surface = UIColor.systemGroupedBackground
    static let card    = UIColor.secondarySystemGroupedBackground

    static func statusColor(for status: String) -> UIColor {
        switch status {
        case "pending":          return warning
        case "assigned":         return primary
        case "in_transit":       return UIColor.systemPurple
        case "out_for_delivery": return UIColor.systemOrange
        case "delivered":        return success
        case "failed":           return danger
        default:                 return .systemGray
        }
    }

    static func statusIcon(for status: String) -> String {
        switch status {
        case "pending":          return "clock"
        case "assigned":         return "person.badge.clock"
        case "in_transit":       return "truck.box"
        case "out_for_delivery": return "location"
        case "delivered":        return "checkmark.circle.fill"
        case "failed":           return "xmark.circle.fill"
        default:                 return "questionmark.circle"
        }
    }
}

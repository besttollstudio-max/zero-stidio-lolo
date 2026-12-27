import SwiftUI
import UIKit

/// Bảng màu Dark Mode tối giản đồng bộ 100% với ZERO ADMIN · CONTROL CORE
enum ZeroTheme {
    // Nền & Thẻ
    static let bgOuter       = Color(red: 12/255, green: 14/255, blue: 18/255)   // #0C0E12
    static let bgInner       = Color(red: 18/255, green: 21/255, blue: 28/255)   // #12151C
    static let bgRow         = Color(red: 23/255, green: 27/255, blue: 36/255)   // #171B24
    static let bgInput       = Color(red: 26/255, green: 30/255, blue: 40/255)   // #1A1E28

    // Nền Badge
    static let badgeRedBg    = Color(red: 46/255, green: 20/255, blue: 26/255)   // #2E141A

    // Viền & Đường kẻ
    static let borderOuter   = Color(red: 46/255, green: 52/255, blue: 66/255)   // #2E3442
    static let borderCard    = Color(red: 50/255, green: 56/255, blue: 70/255)   // #323846
    static let borderRow     = Color(red: 44/255, green: 50/255, blue: 64/255)   // #2C3240
    static let borderRed     = Color(red: 112/255, green: 42/255, blue: 52/255)  // #702A34
    static let hairline      = Color(red: 36/255, green: 41/255, blue: 54/255)   // #242936

    // Chữ & Nhấn màu
    static let textMuted     = Color(red: 118/255, green: 128/255, blue: 148/255) // #768094
    static let textSecondary = Color(red: 158/255, green: 168/255, blue: 186/255) // #9EA8BA
    static let textPrimary   = Color(red: 218/255, green: 225/255, blue: 238/255) // #DAE1EE
    static let textWhite     = Color(red: 248/255, green: 250/255, blue: 255/255) // #F8FAFF

    static let green         = Color(red: 64/255, green: 232/255, blue: 148/255)  // #40E894
    static let cyan          = Color(red: 86/255, green: 214/255, blue: 248/255)  // #56D6F8
    static let amber         = Color(red: 248/255, green: 192/255, blue: 64/255)  // #F8C040
    static let slate         = Color(red: 138/255, green: 148/255, blue: 168/255) // #8A94A8
    static let red           = Color(red: 248/255, green: 82/255, blue: 94/255)   // #F8525E

    // Logo LED ZERO màu nền & đỉnh quét sáng trắng bạc
    static let logoBaseRGB: (r: Double, g: Double, b: Double) = (112.0 / 255.0, 120.0 / 255.0, 138.0 / 255.0)
    static let logoPeakRGB: (r: Double, g: Double, b: Double) = (250.0 / 255.0, 252.0 / 255.0, 255.0 / 255.0)
}

enum ZeroHaptics {
    static func soft() {
        let gen = UIImpactFeedbackGenerator(style: .soft)
        gen.impactOccurred()
    }

    static func light() {
        let gen = UIImpactFeedbackGenerator(style: .light)
        gen.impactOccurred()
    }

    static func warning() {
        let gen = UINotificationFeedbackGenerator()
        gen.notificationOccurred(.warning)
    }
}

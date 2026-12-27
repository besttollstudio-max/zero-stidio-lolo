import SwiftUI
import UIKit

/// Bảng màu Dark Mode tối giản đồng bộ 100% với ZERO ADMIN · CONTROL CORE
enum ZeroTheme {
    // Nền & Thẻ
    static let bgOuter       = Color(red: 12/255, green: 14/255, blue: 18/255)   // #0C0E12
    static let bgInner       = Color(red: 20/255, green: 23/255, blue: 31/255)   // #14171F
    static let bgRow         = Color(red: 21/255, green: 24/255, blue: 33/255)   // #151821
    static let bgInput       = Color(red: 26/255, green: 30/255, blue: 40/255)   // #1A1E28

    // Nền Badge / Icon
    static let badgeRedBg    = Color(red: 46/255, green: 20/255, blue: 26/255)   // #2E141A
    static let badgeGreenBg  = Color(red: 18/255, green: 42/255, blue: 33/255)   // #122A21
    static let badgeCyanBg   = Color(red: 18/255, green: 38/255, blue: 50/255)   // #122632
    static let badgePurpleBg = Color(red: 33/255, green: 29/255, blue: 54/255)   // #211D36
    static let badgeAmberBg  = Color(red: 46/255, green: 36/255, blue: 18/255)   // #2E2412
    static let badgeOrangeBg = Color(red: 46/255, green: 31/255, blue: 20/255)   // #2E1F14
    static let badgeSlateBg  = Color(red: 27/255, green: 34/255, blue: 46/255)   // #1B222E

    // Viền & Đường kẻ
    static let borderOuter   = Color(red: 50/255, green: 56/255, blue: 70/255)   // #323846
    static let borderCard    = Color(red: 54/255, green: 60/255, blue: 74/255)   // #363C4A
    static let borderRow     = Color(red: 43/255, green: 49/255, blue: 63/255)   // #2B313F
    static let borderRed     = Color(red: 112/255, green: 42/255, blue: 52/255)  // #702A34
    static let hairline      = Color(red: 38/255, green: 43/255, blue: 56/255)   // #262B38

    // Chữ & Nhấn màu
    static let textMuted     = Color(red: 118/255, green: 128/255, blue: 148/255) // #768094
    static let textSecondary = Color(red: 162/255, green: 171/255, blue: 189/255) // #A2ABBD
    static let textPrimary   = Color(red: 214/255, green: 221/255, blue: 235/255) // #D6DDEB
    static let textWhite     = Color(red: 248/255, green: 250/255, blue: 255/255) // #F8FAFF

    static let green         = Color(red: 64/255, green: 232/255, blue: 148/255)  // #40E894
    static let cyan          = Color(red: 86/255, green: 214/255, blue: 248/255)  // #56D6F8
    static let purple        = Color(red: 158/255, green: 140/255, blue: 252/255) // #9E8CFC
    static let amber         = Color(red: 248/255, green: 192/255, blue: 64/255)  // #F8C040
    static let orange        = Color(red: 245/255, green: 158/255, blue: 86/255)  // #F59E56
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

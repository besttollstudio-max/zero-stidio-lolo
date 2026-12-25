import SwiftUI
import UIKit

enum StudioFontDesign: String, CaseIterable, Identifiable, Codable {
    case standard = "standard"
    case mono     = "mono"
    case rounded  = "rounded"
    case serif    = "serif"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .standard: return "Chuẩn"
        case .mono:     return "Code"
        case .rounded:  return "Bo Tròn"
        case .serif:    return "Cổ Điển"
        }
    }

    var swiftUIDesign: Font.Design {
        switch self {
        case .standard: return .default
        case .mono:     return .monospaced
        case .rounded:  return .rounded
        case .serif:    return .serif
        }
    }
}

enum StudioFontWeight: String, CaseIterable, Identifiable, Codable {
    case regular  = "regular"
    case medium   = "medium"
    case semibold = "semibold"
    case bold     = "bold"
    case heavy    = "heavy"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .regular:  return "Thường"
        case .medium:   return "Vừa"
        case .semibold: return "Đậm"
        case .bold:     return "Rất Đậm"
        case .heavy:    return "Siêu Đậm"
        }
    }

    var swiftUIWeight: Font.Weight {
        switch self {
        case .regular:  return .regular
        case .medium:   return .medium
        case .semibold: return .semibold
        case .bold:     return .bold
        case .heavy:    return .heavy
        }
    }
}

enum StudioTextAlign: String, CaseIterable, Identifiable, Codable {
    case leading  = "leading"
    case center   = "center"
    case trailing = "trailing"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .leading:  return "Trái"
        case .center:   return "Giữa"
        case .trailing: return "Phải"
        }
    }

    var icon: String {
        switch self {
        case .leading:  return "text.alignleft"
        case .center:   return "text.aligncenter"
        case .trailing: return "text.alignright"
        }
    }

    var horizontalAlignment: HorizontalAlignment {
        switch self {
        case .leading:  return .leading
        case .center:   return .center
        case .trailing: return .trailing
        }
    }

    var frameAlignment: Alignment {
        switch self {
        case .leading:  return .leading
        case .center:   return .center
        case .trailing: return .trailing
        }
    }

    var multilineAlignment: TextAlignment {
        switch self {
        case .leading:  return .leading
        case .center:   return .center
        case .trailing: return .trailing
        }
    }
}

enum StudioTextColorPreset: String, CaseIterable, Identifiable, Codable {
    case auto    = "auto"
    case primary = "primary"
    case accent  = "accent"
    case second  = "second"
    case muted   = "muted"
    case gold    = "gold"
    case danger  = "danger"
    case custom  = "custom"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .auto:    return "Tự động"
        case .primary: return "Chính"
        case .accent:  return "Nhấn"
        case .second:  return "Phụ"
        case .muted:   return "Xám"
        case .gold:    return "Vàng"
        case .danger:  return "Đỏ"
        case .custom:  return "Tự chọn"
        }
    }
}

struct StudioTextConfig: Equatable, Codable {
    var fontSize: Double? = nil
    var fontDesign: StudioFontDesign = .standard
    var fontWeight: StudioFontWeight = .semibold
    var alignment: StudioTextAlign = .leading
    var colorPreset: StudioTextColorPreset = .auto
    var customColorHex: String = "#FFFFFF"
    var isUppercase: Bool = false
    var letterSpacing: Double = 0.0

    init(
        fontSize: Double? = nil,
        fontDesign: StudioFontDesign = .standard,
        fontWeight: StudioFontWeight = .semibold,
        alignment: StudioTextAlign = .leading,
        colorPreset: StudioTextColorPreset = .auto,
        customColorHex: String = "#FFFFFF",
        isUppercase: Bool = false,
        letterSpacing: Double = 0.0
    ) {
        self.fontSize = fontSize
        self.fontDesign = fontDesign
        self.fontWeight = fontWeight
        self.alignment = alignment
        self.colorPreset = colorPreset
        self.customColorHex = customColorHex
        self.isUppercase = isUppercase
        self.letterSpacing = letterSpacing
    }

    enum CodingKeys: String, CodingKey {
        case fontSize, fontDesign, fontWeight, alignment
        case colorPreset, customColorHex, isUppercase, letterSpacing
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        fontSize = try c.decodeIfPresent(Double.self, forKey: .fontSize)
        fontDesign = try c.decodeIfPresent(StudioFontDesign.self, forKey: .fontDesign) ?? .standard
        fontWeight = try c.decodeIfPresent(StudioFontWeight.self, forKey: .fontWeight) ?? .semibold
        alignment = try c.decodeIfPresent(StudioTextAlign.self, forKey: .alignment) ?? .leading
        colorPreset = try c.decodeIfPresent(StudioTextColorPreset.self, forKey: .colorPreset) ?? .auto
        customColorHex = try c.decodeIfPresent(String.self, forKey: .customColorHex) ?? "#FFFFFF"
        isUppercase = try c.decodeIfPresent(Bool.self, forKey: .isUppercase) ?? false
        letterSpacing = try c.decodeIfPresent(Double.self, forKey: .letterSpacing) ?? 0.0
    }

    func resolvedSize(defaultSize: CGFloat) -> CGFloat {
        if let fs = fontSize { return CGFloat(fs) }
        return defaultSize
    }

    func resolvedFont(defaultSize: CGFloat, defaultWeight: Font.Weight? = nil, defaultDesign: Font.Design? = nil) -> Font {
        let sz = resolvedSize(defaultSize: defaultSize)
        let wt: Font.Weight = (fontWeight == .semibold && defaultWeight != nil) ? defaultWeight! : fontWeight.swiftUIWeight
        let ds: Font.Design = (fontDesign == .standard && defaultDesign != nil) ? defaultDesign! : fontDesign.swiftUIDesign
        return .system(size: sz, weight: wt, design: ds)
    }

    func resolvedSubFont(defaultSize: CGFloat) -> Font {
        let sz = max(9.5, resolvedSize(defaultSize: defaultSize) * 0.72)
        return .system(size: sz, weight: .regular, design: fontDesign.swiftUIDesign)
    }

    func resolvedColor(theme: StudioThemePack, fallback: Color) -> Color {
        switch colorPreset {
        case .auto:    return fallback
        case .primary: return theme.primaryText
        case .accent:  return theme.accent
        case .second:  return theme.second
        case .muted:   return theme.mutedText
        case .gold:    return Color(studioHex: "#F8C040")
        case .danger:  return Color(studioHex: "#F8525E")
        case .custom:  return Color(studioHex: customColorHex)
        }
    }

    func formatted(_ raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        return isUppercase ? trimmed.uppercased() : trimmed
    }

    var isDefaultFormatting: Bool {
        fontSize == nil &&
        fontDesign == .standard &&
        fontWeight == .semibold &&
        alignment == .leading &&
        colorPreset == .auto &&
        !isUppercase &&
        abs(letterSpacing) < 0.05
    }
}

extension Color {
    func studioToHexString() -> String {
        let ui = UIColor(self)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        guard ui.getRed(&r, green: &g, blue: &b, alpha: &a) else { return "#FFFFFF" }
        let ri = Int(round(max(0, min(1, r)) * 255))
        let gi = Int(round(max(0, min(1, g)) * 255))
        let bi = Int(round(max(0, min(1, b)) * 255))
        return String(format: "#%02X%02X%02X", ri, gi, bi)
    }
}

enum StudioQuickTextSnippets {
    static let all: [String] = [
        "ONLINE · 28ms",
        "2.950.000đ",
        "Doanh thu hôm nay",
        "HẠNG VIP 3",
        "+ Nạp Nhanh",
        "Đặt Đơn",
        "Quản Lý User",
        "Đăng Nhập Ngay",
        "Chế độ bảo trì",
        "42 ONL"
    ]
}

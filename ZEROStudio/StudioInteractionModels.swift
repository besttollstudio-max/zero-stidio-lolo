import SwiftUI

enum StudioTapActionType: String, CaseIterable, Identifiable, Codable {
    case none              = "none"
    case navigatePage      = "navigate_page"
    case openSheet         = "open_sheet"
    case openAlert         = "open_alert"
    case showErrorAlert    = "show_error_alert"
    case showPushBanner    = "show_push_banner"
    case triggerShakeError = "trigger_shake_error"
    case showLoadingThen   = "show_loading_then"
    case toggleState       = "toggle_state"
    case toggleVisibility  = "toggle_visibility"
    case goBack            = "go_back"
    case showToast         = "show_toast"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .none:              return "Không"
        case .navigatePage:      return "Chuyển Trang"
        case .openSheet:         return "Mở Bảng"
        case .openAlert:         return "Hộp Thoại"
        case .showErrorAlert:    return "Lỗi Chặn"
        case .showPushBanner:    return "Banner Đẩy"
        case .triggerShakeError: return "Lắc Báo Lỗi"
        case .showLoadingThen:   return "Đang Xử Lý"
        case .toggleState:       return "Đổi Trạng Thái"
        case .toggleVisibility:  return "Hiện / Ẩn Ô"
        case .goBack:            return "Quay Lại"
        case .showToast:         return "Thông Báo"
        }
    }

    var icon: String {
        switch self {
        case .none:              return "hand.tap"
        case .navigatePage:      return "arrow.right.square.fill"
        case .openSheet:         return "rectangle.bottomhalf.inset.filled"
        case .openAlert:         return "exclamationmark.bubble.fill"
        case .showErrorAlert:    return "exclamationmark.octagon.fill"
        case .showPushBanner:    return "bell.and.waves.left.and.right.fill"
        case .triggerShakeError: return "exclamationmark.triangle.fill"
        case .showLoadingThen:   return "arrow.triangle.2.circlepath"
        case .toggleState:       return "arrow.2.squarepath"
        case .toggleVisibility:  return "eye.slash.fill"
        case .goBack:            return "chevron.left.circle.fill"
        case .showToast:         return "bell.fill"
        }
    }
}

enum StudioMotionEffect: String, CaseIterable, Identifiable, Codable {
    case none        = "none"
    case spin        = "spin"
    case pulse       = "pulse"
    case progressRun = "progress_run"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .none:        return "Tĩnh"
        case .spin:        return "Xoay"
        case .pulse:       return "Nhịp Thở"
        case .progressRun: return "Chạy Tiến Độ"
        }
    }

    var icon: String {
        switch self {
        case .none:        return "circle.slash"
        case .spin:        return "arrow.triangle.2.circlepath"
        case .pulse:       return "dot.radiowaves.left.and.right"
        case .progressRun: return "chart.bar.xaxis"
        }
    }
}

enum StudioPinMode: String, CaseIterable, Identifiable, Codable {
    case none   = "none"
    case top    = "top"
    case bottom = "bottom"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .none:   return "Cuộn"
        case .top:    return "Ghim Đầu"
        case .bottom: return "Ghim Đáy"
        }
    }
}

struct StudioAlertPayload: Identifiable, Equatable {
    let id: String = UUID().uuidString
    let title: String
    let message: String
    let confirmLabel: String
    let cancelLabel: String
    let targetPageId: String
    let confirmToast: String
    let isError: Bool
    let iconSymbol: String

    init(
        title: String,
        message: String,
        confirmLabel: String = "Xác nhận",
        cancelLabel: String = "Hủy",
        targetPageId: String = "",
        confirmToast: String = "",
        isError: Bool = false,
        iconSymbol: String = "exclamationmark.circle.fill"
    ) {
        self.title = title
        self.message = message
        self.confirmLabel = confirmLabel
        self.cancelLabel = cancelLabel
        self.targetPageId = targetPageId
        self.confirmToast = confirmToast
        self.isError = isError
        self.iconSymbol = iconSymbol
    }
}

struct StudioPushBannerPayload: Identifiable, Equatable {
    let id: String = UUID().uuidString
    let appLabel: String
    let title: String
    let message: String
    let iconSymbol: String
    let tone: StudioSemanticTone
    let targetPageId: String
}

struct StudioLoadingOverlayPayload: Identifiable, Equatable {
    let id: String = UUID().uuidString
    let title: String
}

enum StudioPageKind: String, CaseIterable, Identifiable, Codable {
    case screen = "screen"
    case sheet  = "sheet"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .screen: return "Trang Màn Hình"
        case .sheet:  return "Bảng Trượt"
        }
    }
}

struct StudioPage: Identifiable, Equatable, Codable {
    var id: String = "pg_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))"
    var name: String
    var kind: StudioPageKind = .screen
    var sheetHeight: Double = 360
    var contentHeight: Double = 0
    var builtHeight: Double = 0
    var topSafeAreaAccent: Bool = false
    var topOverscrollAccent: Bool = false
    var bottomSafeAreaSurface: Bool = false
    var pieces: [CanvasPiece] = []

    enum CodingKeys: String, CodingKey {
        case id, name, kind, sheetHeight, contentHeight, builtHeight, topSafeAreaAccent, topOverscrollAccent, bottomSafeAreaSurface, pieces
    }

    init(
        id: String = "pg_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))",
        name: String,
        kind: StudioPageKind = .screen,
        sheetHeight: Double = 360,
        contentHeight: Double = 0,
        builtHeight: Double = 0,
        topSafeAreaAccent: Bool = false,
        topOverscrollAccent: Bool = false,
        bottomSafeAreaSurface: Bool = false,
        pieces: [CanvasPiece] = []
    ) {
        self.id = id
        self.name = name
        self.kind = kind
        self.sheetHeight = sheetHeight
        self.contentHeight = contentHeight
        self.builtHeight = builtHeight
        self.topSafeAreaAccent = topSafeAreaAccent
        self.topOverscrollAccent = topOverscrollAccent
        self.bottomSafeAreaSurface = bottomSafeAreaSurface
        self.pieces = pieces
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(String.self, forKey: .id) ?? "pg_\(Int.random(in: 1000...9999))"
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? "Trang 1"
        kind = try c.decodeIfPresent(StudioPageKind.self, forKey: .kind) ?? .screen
        sheetHeight = try c.decodeIfPresent(Double.self, forKey: .sheetHeight) ?? 360
        contentHeight = try c.decodeIfPresent(Double.self, forKey: .contentHeight) ?? 0
        builtHeight = try c.decodeIfPresent(Double.self, forKey: .builtHeight) ?? 0
        topSafeAreaAccent = try c.decodeIfPresent(Bool.self, forKey: .topSafeAreaAccent) ?? false
        topOverscrollAccent = try c.decodeIfPresent(Bool.self, forKey: .topOverscrollAccent) ?? false
        bottomSafeAreaSurface = try c.decodeIfPresent(Bool.self, forKey: .bottomSafeAreaSurface) ?? false
        pieces = try c.decodeIfPresent([CanvasPiece].self, forKey: .pieces) ?? []
    }
}

enum StudioNavDirection {
    case tab
    case push
    case pop
}

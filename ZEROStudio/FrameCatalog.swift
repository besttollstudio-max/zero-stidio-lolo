import SwiftUI

enum PieceCategory: String, CaseIterable, Identifiable, Codable {
    case large  = "large"
    case medium = "medium"
    case small  = "small"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .large:  return "Khung Lớn (10)"
        case .medium: return "Khung Vừa (14)"
        case .small:  return "Ô Nhỏ (20)"
        }
    }

    var icon: String {
        switch self {
        case .large:  return "rectangle.fill"
        case .medium: return "square.grid.2x2.fill"
        case .small:  return "cube.fill"
        }
    }
}

// MARK: - 44 Pure Standalone Frames (No Forced Outer Wrapper!)

enum StudioPieceKind: String, CaseIterable, Identifiable, Codable {
    // 1. KHUNG LỚN (10)
    case heroCard       = "hero_card"
    case mediumBanner   = "medium_banner"
    case tallContainer  = "tall_container"
    case largeSquare    = "large_square"
    case media16x9      = "media_16x9"
    case sheetCard      = "sheet_card"
    case topBar         = "top_bar"
    case floatingDock   = "floating_dock"
    case progressCard   = "progress_card"
    case sunkenPanel    = "sunken_panel"

    // 2. KHUNG VỪA & THANH (14)
    case bentoSquare    = "bento_square"
    case bentoTall      = "bento_tall"
    case bentoWide      = "bento_wide"
    case kpiThirdTile   = "kpi_third_tile"
    case shortcutTile   = "shortcut_tile"
    case singleRow      = "single_row"
    case richRow        = "rich_row"
    case inputField     = "input_field"
    case textArea       = "text_area"
    case segmentedBar   = "segmented_bar"
    case primaryBtnWide = "primary_btn_wide"
    case outlineBtnWide = "outline_btn_wide"
    case searchBar      = "search_bar"
    case alertStrip     = "alert_strip"

    // 3. Ô NHỎ & LINH KIỆN LẺ (20)
    case pillSingle     = "pill_single"
    case statusPill     = "status_pill"
    case vipBadge       = "vip_badge"
    case compactTag     = "compact_tag"
    case countBubble    = "count_bubble"
    case pulseDot       = "pulse_dot"
    case iconBoxSmall   = "icon_box_small"
    case iconBoxLarge   = "icon_box_large"
    case circleIcon     = "circle_icon"
    case avatarSmall    = "avatar_small"
    case avatarLarge    = "avatar_large"
    case qrMiniBox      = "qr_mini_box"
    case miniBtnPrimary = "mini_btn_primary"
    case miniBtnSub     = "mini_btn_sub"
    case switchToggle   = "switch_toggle"
    case stepperBox     = "stepper_box"
    case progressThin   = "progress_thin"
    case sliderThin     = "slider_thin"
    case dividerLine    = "divider_line"
    case dashedBox      = "dashed_box"

    var id: String { rawValue }

    var category: PieceCategory {
        switch self {
        case .heroCard, .mediumBanner, .tallContainer, .largeSquare, .media16x9,
             .sheetCard, .topBar, .floatingDock, .progressCard, .sunkenPanel:
            return .large
        case .bentoSquare, .bentoTall, .bentoWide, .kpiThirdTile, .shortcutTile,
             .singleRow, .richRow, .inputField, .textArea, .segmentedBar,
             .primaryBtnWide, .outlineBtnWide, .searchBar, .alertStrip:
            return .medium
        default:
            return .small
        }
    }

    var code: String {
        let idx = (Self.allCases.firstIndex(of: self) ?? 0) + 1
        return String(format: "%02d", idx)
    }

    var title: String {
        switch self {
        case .heroCard:       return "Khung Đại"
        case .mediumBanner:   return "Khung Banner Vừa"
        case .tallContainer:  return "Khung Cao"
        case .largeSquare:    return "Khung Vuông Lớn"
        case .media16x9:      return "Khung Ảnh / QR"
        case .sheetCard:      return "Khung Bảng Trượt"
        case .topBar:         return "Thanh Đầu Trang"
        case .floatingDock:   return "Dock Đáy"
        case .progressCard:   return "Thẻ Tiến Độ"
        case .sunkenPanel:    return "Khung Nền Chìm"

        case .bentoSquare:    return "Ô Vuông Bento"
        case .bentoTall:      return "Ô Chữ Nhật Đứng"
        case .bentoWide:      return "Ô Chữ Nhật Ngang"
        case .kpiThirdTile:   return "Ô Chỉ Số (1/3)"
        case .shortcutTile:   return "Ô Lối Tắt (1/4)"
        case .singleRow:      return "Thanh Dòng Đơn"
        case .richRow:        return "Thanh Dòng 2 Tầng"
        case .inputField:     return "Ô Nhập Dài"
        case .textArea:       return "Ô Nhập Đoạn Văn"
        case .segmentedBar:   return "Thanh Chuyển Mục"
        case .primaryBtnWide: return "Nút Chính Dài"
        case .outlineBtnWide: return "Nút Viền Dài"
        case .searchBar:      return "Thanh Tìm Kiếm"
        case .alertStrip:     return "Dải Cảnh Báo"

        case .pillSingle:     return "Viên Thuốc"
        case .statusPill:     return "Viên Chấm Xanh"
        case .vipBadge:       return "Nhãn VIP"
        case .compactTag:     return "Thẻ Nhãn Góc"
        case .countBubble:    return "Bong Bóng Số"
        case .pulseDot:       return "Chấm Tín Hiệu"
        case .iconBoxSmall:   return "Hộp Icon Nhỏ"
        case .iconBoxLarge:   return "Hộp Icon Vừa"
        case .circleIcon:     return "Nút Icon Tròn"
        case .avatarSmall:    return "Khung Tròn Nhỏ"
        case .avatarLarge:    return "Khung Tròn Lớn"
        case .qrMiniBox:      return "Ô QR Nhỏ"
        case .miniBtnPrimary: return "Nút Chính Nhỏ"
        case .miniBtnSub:     return "Nút Phụ Nhỏ"
        case .switchToggle:   return "Công Tắc Gạt"
        case .stepperBox:     return "Cụm - / +"
        case .progressThin:   return "Rãnh Tiến Độ"
        case .sliderThin:     return "Thanh Trượt"
        case .dividerLine:    return "Đường Ngăn"
        case .dashedBox:      return "Ô Viền Nét Đứt"
        }
    }

    var defaultSize: CGSize {
        switch self {
        case .heroCard:       return CGSize(width: 344, height: 168)
        case .mediumBanner:   return CGSize(width: 344, height: 96)
        case .tallContainer:  return CGSize(width: 344, height: 224)
        case .largeSquare:    return CGSize(width: 220, height: 220)
        case .media16x9:      return CGSize(width: 344, height: 156)
        case .sheetCard:      return CGSize(width: 344, height: 170)
        case .topBar:         return CGSize(width: 344, height: 48)
        case .floatingDock:   return CGSize(width: 324, height: 58)
        case .progressCard:   return CGSize(width: 344, height: 64)
        case .sunkenPanel:    return CGSize(width: 344, height: 136)

        case .bentoSquare:    return CGSize(width: 166, height: 120)
        case .bentoTall:      return CGSize(width: 166, height: 184)
        case .bentoWide:      return CGSize(width: 240, height: 84)
        case .kpiThirdTile:   return CGSize(width: 108, height: 80)
        case .shortcutTile:   return CGSize(width: 80,  height: 80)
        case .singleRow:      return CGSize(width: 344, height: 50)
        case .richRow:        return CGSize(width: 344, height: 72)
        case .inputField:     return CGSize(width: 320, height: 46)
        case .textArea:       return CGSize(width: 320, height: 100)
        case .segmentedBar:   return CGSize(width: 320, height: 42)
        case .primaryBtnWide: return CGSize(width: 320, height: 46)
        case .outlineBtnWide: return CGSize(width: 320, height: 44)
        case .searchBar:      return CGSize(width: 320, height: 40)
        case .alertStrip:     return CGSize(width: 320, height: 42)

        case .pillSingle:     return CGSize(width: 86,  height: 28)
        case .statusPill:     return CGSize(width: 96,  height: 28)
        case .vipBadge:       return CGSize(width: 82,  height: 28)
        case .compactTag:     return CGSize(width: 72,  height: 24)
        case .countBubble:    return CGSize(width: 36,  height: 26)
        case .pulseDot:       return CGSize(width: 26,  height: 26)
        case .iconBoxSmall:   return CGSize(width: 40,  height: 40)
        case .iconBoxLarge:   return CGSize(width: 56,  height: 56)
        case .circleIcon:     return CGSize(width: 42,  height: 42)
        case .avatarSmall:    return CGSize(width: 38,  height: 38)
        case .avatarLarge:    return CGSize(width: 60,  height: 60)
        case .qrMiniBox:      return CGSize(width: 72,  height: 72)
        case .miniBtnPrimary: return CGSize(width: 124, height: 38)
        case .miniBtnSub:     return CGSize(width: 96,  height: 38)
        case .switchToggle:   return CGSize(width: 50,  height: 28)
        case .stepperBox:     return CGSize(width: 86,  height: 32)
        case .progressThin:   return CGSize(width: 200, height: 18)
        case .sliderThin:     return CGSize(width: 200, height: 26)
        case .dividerLine:    return CGSize(width: 260, height: 12)
        case .dashedBox:      return CGSize(width: 128, height: 64)
        }
    }

    var minSize: CGSize {
        switch self {
        case .pulseDot, .countBubble: return CGSize(width: 22, height: 22)
        case .dividerLine:            return CGSize(width: 40, height: 10)
        case .progressThin:           return CGSize(width: 60, height: 12)
        default:                      return CGSize(width: 28, height: 24)
        }
    }

    var defaultAccent: Bool {
        switch self {
        case .primaryBtnWide, .miniBtnPrimary, .vipBadge: return true
        default: return false
        }
    }
}

// MARK: - 6 Multi-Piece Sets (Drop Completely Separate Movable Pieces — NO Outer Box!)

enum StudioSeparateSet: String, CaseIterable, Identifiable {
    case grid2x2      = "set_grid_2x2"
    case pair1x2      = "set_pair_1x2"
    case cols1x3      = "set_cols_1x3"
    case shortcuts1x4 = "set_shortcuts_1x4"
    case bentoAsym    = "set_bento_asym"
    case dualButtons  = "set_dual_buttons"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .grid2x2:      return "Lưới 2×2 (4 ô rời)"
        case .pair1x2:      return "Đôi Trái–Phải (2 ô rời)"
        case .cols1x3:      return "3 Cột Chỉ Số (3 ô rời)"
        case .shortcuts1x4: return "4 Ô Lối Tắt (4 ô rời)"
        case .bentoAsym:    return "Bento Lệch (3 ô rời)"
        case .dualButtons:  return "Cặp Nút (2 nút rời)"
        }
    }
}

// MARK: - Canvas Piece Model & Store (Supports Standalone Frames, Standalone Icons & Standalone Badges!)

enum CanvasPieceType: String, Codable {
    case frame = "frame"
    case icon  = "icon"
    case badge = "badge"
}

struct CanvasPiece: Identifiable, Equatable, Codable {
    var id: String = "pc_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))"
    var pieceType: CanvasPieceType = .frame
    var kind: StudioPieceKind = .heroCard
    var x: Double
    var y: Double
    var width: Double
    var height: Double
    var zIndex: Int
    var customRadius: Double? = nil
    var customBorder: StudioBorderStyle? = nil
    var customSurface: StudioSurfaceStyle? = nil
    var accentOn: Bool = false
    var isToggledOn: Bool = true

    // v2.3: Standalone Icon & Standalone Badge Properties
    var iconSymbol: String = ""
    var badgeText: String = ""
    var badgeStyle: StudioBadgeStyle = .softPill
    var semanticTone: StudioSemanticTone = .accent

    enum CodingKeys: String, CodingKey {
        case id, pieceType, kind, x, y, width, height, zIndex
        case customRadius, customBorder, customSurface, accentOn, isToggledOn
        case iconSymbol, badgeText, badgeStyle, semanticTone
    }

    init(
        id: String = "pc_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))",
        pieceType: CanvasPieceType = .frame,
        kind: StudioPieceKind = .heroCard,
        x: Double,
        y: Double,
        width: Double,
        height: Double,
        zIndex: Int,
        customRadius: Double? = nil,
        customBorder: StudioBorderStyle? = nil,
        customSurface: StudioSurfaceStyle? = nil,
        accentOn: Bool = false,
        isToggledOn: Bool = true,
        iconSymbol: String = "",
        badgeText: String = "",
        badgeStyle: StudioBadgeStyle = .softPill,
        semanticTone: StudioSemanticTone = .accent
    ) {
        self.id = id
        self.pieceType = pieceType
        self.kind = kind
        self.x = x
        self.y = y
        self.width = width
        self.height = height
        self.zIndex = zIndex
        self.customRadius = customRadius
        self.customBorder = customBorder
        self.customSurface = customSurface
        self.accentOn = accentOn
        self.isToggledOn = isToggledOn
        self.iconSymbol = iconSymbol
        self.badgeText = badgeText
        self.badgeStyle = badgeStyle
        self.semanticTone = semanticTone
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(String.self, forKey: .id) ?? "pc_\(Int.random(in: 1000...9999))"
        pieceType = try c.decodeIfPresent(CanvasPieceType.self, forKey: .pieceType) ?? .frame
        kind = try c.decodeIfPresent(StudioPieceKind.self, forKey: .kind) ?? .heroCard
        x = try c.decodeIfPresent(Double.self, forKey: .x) ?? 180
        y = try c.decodeIfPresent(Double.self, forKey: .y) ?? 180
        width = try c.decodeIfPresent(Double.self, forKey: .width) ?? 140
        height = try c.decodeIfPresent(Double.self, forKey: .height) ?? 80
        zIndex = try c.decodeIfPresent(Int.self, forKey: .zIndex) ?? 100
        customRadius = try c.decodeIfPresent(Double.self, forKey: .customRadius)
        customBorder = try c.decodeIfPresent(StudioBorderStyle.self, forKey: .customBorder)
        customSurface = try c.decodeIfPresent(StudioSurfaceStyle.self, forKey: .customSurface)
        accentOn = try c.decodeIfPresent(Bool.self, forKey: .accentOn) ?? false
        isToggledOn = try c.decodeIfPresent(Bool.self, forKey: .isToggledOn) ?? true
        iconSymbol = try c.decodeIfPresent(String.self, forKey: .iconSymbol) ?? ""
        badgeText = try c.decodeIfPresent(String.self, forKey: .badgeText) ?? ""
        badgeStyle = try c.decodeIfPresent(StudioBadgeStyle.self, forKey: .badgeStyle) ?? .softPill
        semanticTone = try c.decodeIfPresent(StudioSemanticTone.self, forKey: .semanticTone) ?? .accent
    }

    var displayTitle: String {
        switch pieceType {
        case .frame: return kind.title
        case .icon:  return "Icon"
        case .badge: return badgeText.isEmpty ? "Nhãn" : badgeText
        }
    }

    var minSize: CGSize {
        switch pieceType {
        case .frame: return kind.minSize
        case .icon:  return CGSize(width: 18, height: 18)
        case .badge: return CGSize(width: 40, height: 22)
        }
    }

    func effectiveRadius(global: Double) -> CGFloat {
        if let cr = customRadius { return CGFloat(cr) }
        if pieceType == .frame && kind.category == .small { return CGFloat(min(global, 14)) }
        return CGFloat(global)
    }

    func effectiveBorder(global: StudioBorderStyle) -> StudioBorderStyle {
        customBorder ?? global
    }

    func effectiveSurface(global: StudioSurfaceStyle) -> StudioSurfaceStyle {
        customSurface ?? global
    }
}

struct PureWorkspaceSnapshot: Codable {
    var themeId: String
    var globalRadius: Double
    var globalBorder: StudioBorderStyle
    var globalSurface: StudioSurfaceStyle
    var pieces: [CanvasPiece]
}

@MainActor
final class CanvasStore: ObservableObject {
    @Published var themeId: String = "zero_admin"
    @Published var globalRadius: Double = 14
    @Published var globalBorder: StudioBorderStyle = .thin
    @Published var globalSurface: StudioSurfaceStyle = .flat
    @Published var pieces: [CanvasPiece] = []
    @Published var selectedId: String? = nil
    @Published var canvasSize: CGSize = CGSize(width: 390, height: 740)
    @Published var toastText: String? = nil

    private let storageKey = "zero_studio_v2_pure_canvas"
    private var toastTask: Task<Void, Never>? = nil

    var theme: StudioThemePack { StudioThemeCatalog.pack(id: themeId) }
    var sortedPieces: [CanvasPiece] { pieces.sorted { $0.zIndex < $1.zIndex } }
    var selectedPiece: CanvasPiece? {
        guard let sid = selectedId else { return nil }
        return pieces.first(where: { $0.id == sid })
    }

    init() { load() }

    func selectTheme(_ pack: StudioThemePack) {
        StudioHaptics.selection()
        withAnimation(.easeInOut(duration: 0.2)) {
            themeId = pack.id
            globalRadius = pack.defaultRadius
            globalBorder = pack.defaultBorder
            globalSurface = pack.defaultSurface
        }
        save()
        showToast("Phong cách: \(pack.name)")
    }

    func setGlobalRadius(_ val: Double) {
        globalRadius = val
        save()
    }

    func setGlobalBorder(_ style: StudioBorderStyle) {
        StudioHaptics.selection()
        withAnimation(.easeInOut(duration: 0.16)) { globalBorder = style }
        save()
    }

    func setGlobalSurface(_ style: StudioSurfaceStyle) {
        StudioHaptics.selection()
        withAnimation(.easeInOut(duration: 0.16)) { globalSurface = style }
        save()
    }

    private func nextZ(for cat: PieceCategory) -> Int {
        switch cat {
        case .large:
            let maxL = pieces.filter { $0.kind.category == .large }.map(\.zIndex).max() ?? 10
            return min(90, maxL + 1)
        case .medium:
            let maxM = pieces.filter { $0.kind.category != .small }.map(\.zIndex).max() ?? 100
            return max(100, min(190, maxM + 1))
        case .small:
            let maxAll = pieces.map(\.zIndex).max() ?? 200
            return max(200, maxAll + 1)
        }
    }

    func addPiece(_ kind: StudioPieceKind) {
        StudioHaptics.medium()
        let cw = max(320, Double(canvasSize.width))
        let ch = max(560, Double(canvasSize.height))
        let sz = kind.defaultSize
        let w = min(Double(sz.width), cw - 28)
        let h = Double(sz.height)

        let step = Double(pieces.count % 6) * 14.0
        let cx = min(cw - w / 2 - 10, max(w / 2 + 10, cw / 2 + (kind.category == .small ? step - 28 : 0)))
        let cy = min(ch - h / 2 - 80, max(h / 2 + 16, ch * 0.34 + step))

        let p = CanvasPiece(
            kind: kind,
            x: cx,
            y: cy,
            width: w,
            height: h,
            zIndex: nextZ(for: kind.category),
            accentOn: kind.defaultAccent
        )
        pieces.append(p)
        selectedId = p.id
        save()
        showToast("+ \(kind.title)")
    }

    func addIcon(_ preset: StudioIconPreset) {
        StudioHaptics.medium()
        let cw = max(320, Double(canvasSize.width))
        let ch = max(560, Double(canvasSize.height))
        let step = Double(pieces.count % 7) * 14.0
        let cx = min(cw - 32, max(32, cw / 2 + step - 42))
        let cy = min(ch - 96, max(44, ch * 0.36 + step - 20))
        let maxZ = pieces.map(\.zIndex).max() ?? 300

        let p = CanvasPiece(
            pieceType: .icon,
            kind: .iconBoxSmall,
            x: cx,
            y: cy,
            width: 34,
            height: 34,
            zIndex: max(300, maxZ + 1),
            iconSymbol: preset.symbol,
            semanticTone: preset.tone
        )
        pieces.append(p)
        selectedId = p.id
        save()
        showToast("+ Icon: \(preset.title)")
    }

    func addBadge(_ preset: StudioBadgePreset) {
        StudioHaptics.medium()
        let cw = max(320, Double(canvasSize.width))
        let ch = max(560, Double(canvasSize.height))
        let step = Double(pieces.count % 7) * 14.0
        let estW = max(56.0, min(190.0, Double(preset.text.count) * 8.4 + (preset.style == .iconPill || preset.style == .dotPill ? 40.0 : 26.0)))
        let cx = min(cw - estW / 2 - 12, max(estW / 2 + 12, cw / 2 + step - 36))
        let cy = min(ch - 96, max(44, ch * 0.36 + step - 10))
        let maxZ = pieces.map(\.zIndex).max() ?? 320

        let p = CanvasPiece(
            pieceType: .badge,
            kind: .pillSingle,
            x: cx,
            y: cy,
            width: estW,
            height: 28,
            zIndex: max(320, maxZ + 1),
            iconSymbol: preset.symbol,
            badgeText: preset.text,
            badgeStyle: preset.style,
            semanticTone: preset.tone
        )
        pieces.append(p)
        selectedId = p.id
        save()
        showToast("+ Nhãn: \(preset.text)")
    }

    func applyAppBlueprint(for pack: StudioThemePack) {
        StudioHaptics.medium()
        withAnimation(.easeInOut(duration: 0.2)) {
            themeId = pack.id
            globalRadius = pack.defaultRadius
            globalBorder = pack.defaultBorder
            globalSurface = pack.defaultSurface
            pieces = AppTemplateBuilder.build(for: pack, canvasSize: canvasSize)
            selectedId = nil
        }
        save()
        showToast("Đã dựng mẫu: \(pack.name)")
    }

    // Spawns COMPLETELY SEPARATE movable pieces arranged cleanly — NO outer wrapper box!
    func addSeparateSet(_ set: StudioSeparateSet) {
        StudioHaptics.medium()
        let cw = max(320, Double(canvasSize.width))
        let ch = max(560, Double(canvasSize.height))
        let fullW = cw - 32
        let left = 16.0
        let baseY = min(ch - 220, max(120, ch * 0.32 + Double((pieces.count % 3) * 20)))
        let gap = 10.0
        var z = nextZ(for: .medium)

        func push(_ kind: StudioPieceKind, x: Double, y: Double, w: Double, h: Double, accent: Bool = false) {
            z += 1
            pieces.append(CanvasPiece(kind: kind, x: x, y: y, width: w, height: h, zIndex: z, accentOn: accent))
        }

        switch set {
        case .grid2x2:
            let tw = (fullW - gap) / 2
            let th = 104.0
            push(.bentoSquare, x: left + tw / 2, y: baseY, w: tw, h: th)
            push(.bentoSquare, x: left + tw + gap + tw / 2, y: baseY, w: tw, h: th)
            push(.bentoSquare, x: left + tw / 2, y: baseY + th + gap, w: tw, h: th)
            push(.bentoSquare, x: left + tw + gap + tw / 2, y: baseY + th + gap, w: tw, h: th)

        case .pair1x2:
            let tw = (fullW - gap) / 2
            push(.bentoSquare, x: left + tw / 2, y: baseY, w: tw, h: 106)
            push(.bentoSquare, x: left + tw + gap + tw / 2, y: baseY, w: tw, h: 106)

        case .cols1x3:
            let tw = (fullW - gap * 2) / 3
            for i in 0..<3 {
                push(.kpiThirdTile, x: left + Double(i) * (tw + gap) + tw / 2, y: baseY, w: tw, h: 82)
            }

        case .shortcuts1x4:
            let tw = (fullW - gap * 3) / 4
            for i in 0..<4 {
                push(.shortcutTile, x: left + Double(i) * (tw + gap) + tw / 2, y: baseY, w: tw, h: tw)
            }

        case .bentoAsym:
            let tw = (fullW - gap) / 2
            let smallH = 82.0
            let bigH = smallH * 2 + gap
            push(.bentoTall, x: left + tw / 2, y: baseY + bigH / 2 - smallH / 2, w: tw, h: bigH)
            push(.bentoSquare, x: left + tw + gap + tw / 2, y: baseY, w: tw, h: smallH)
            push(.bentoSquare, x: left + tw + gap + tw / 2, y: baseY + smallH + gap, w: tw, h: smallH)

        case .dualButtons:
            let w1 = (fullW - gap) * 0.64
            let w2 = (fullW - gap) * 0.36
            push(.miniBtnPrimary, x: left + w1 / 2, y: baseY, w: w1, h: 46, accent: true)
            push(.miniBtnSub, x: left + w1 + gap + w2 / 2, y: baseY, w: w2, h: 46)
        }

        selectedId = pieces.last?.id
        save()
        showToast("+ \(set.title) — kéo từng ô riêng!")
    }

    func commitPosition(id: String, dx: Double, dy: Double) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        let cw = max(320, Double(canvasSize.width))
        let ch = max(560, Double(canvasSize.height))
        let hw = pieces[idx].width / 2
        let hh = pieces[idx].height / 2
        pieces[idx].x = max(hw, min(cw - hw, pieces[idx].x + dx))
        pieces[idx].y = max(hh, min(ch - hh, pieces[idx].y + dy))
        save()
    }

    func updatePiece(_ id: String, mutate: (inout CanvasPiece) -> Void) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        mutate(&pieces[idx])
        save()
    }

    func setSize(id: String, width: Double, height: Double) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        let cw = max(320, Double(canvasSize.width))
        let ch = max(560, Double(canvasSize.height))
        pieces[idx].width = max(Double(pieces[idx].minSize.width), min(cw - 8, width))
        pieces[idx].height = max(Double(pieces[idx].minSize.height), min(ch - 24, height))
        save()
    }

    func bringToFront(_ id: String) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        StudioHaptics.light()
        let maxZ = pieces.map(\.zIndex).max() ?? 200
        pieces[idx].zIndex = maxZ + 1
        save()
        showToast("Đã đưa lên trên")
    }

    func sendToBack(_ id: String) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        StudioHaptics.light()
        let minZ = pieces.map(\.zIndex).min() ?? 10
        pieces[idx].zIndex = minZ - 1
        save()
        showToast("Đã đưa xuống dưới")
    }

    func duplicate(_ id: String) {
        guard let orig = pieces.first(where: { $0.id == id }) else { return }
        StudioHaptics.medium()
        let cw = max(320, Double(canvasSize.width))
        let ch = max(560, Double(canvasSize.height))
        var copy = orig
        copy.id = "pc_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))"
        copy.x = min(cw - copy.width / 2 - 6, orig.x + 16)
        copy.y = min(ch - copy.height / 2 - 20, orig.y + 16)
        copy.zIndex = (pieces.map(\.zIndex).max() ?? 200) + 1
        pieces.append(copy)
        selectedId = copy.id
        save()
        showToast("Đã nhân đôi")
    }

    func delete(_ id: String) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        StudioHaptics.light()
        pieces.remove(at: idx)
        if selectedId == id { selectedId = nil }
        save()
    }

    func clearAll() {
        StudioHaptics.medium()
        pieces.removeAll()
        selectedId = nil
        save()
        showToast("Đã xóa sạch màn hình")
    }

    func showToast(_ msg: String) {
        toastTask?.cancel()
        withAnimation(.easeOut(duration: 0.18)) { toastText = msg }
        toastTask = Task {
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            if !Task.isCancelled {
                withAnimation(.easeOut(duration: 0.2)) { toastText = nil }
            }
        }
    }

    private func save() {
        let snap = PureWorkspaceSnapshot(
            themeId: themeId,
            globalRadius: globalRadius,
            globalBorder: globalBorder,
            globalSurface: globalSurface,
            pieces: pieces
        )
        if let data = try? JSONEncoder().encode(snap) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let snap = try? JSONDecoder().decode(PureWorkspaceSnapshot.self, from: data) else { return }
        themeId = snap.themeId
        globalRadius = snap.globalRadius
        globalBorder = snap.globalBorder
        globalSurface = snap.globalSurface
        pieces = snap.pieces
    }
}

import SwiftUI

enum StudioFrameCategory: String, CaseIterable, Identifiable, Codable {
    case large = "large"
    case bento = "bento"
    case bars  = "bars"
    case micro = "micro"
    case nav   = "nav"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .large: return "Khung To"
        case .bento: return "Lưới Bento"
        case .bars:  return "Thanh & Ô"
        case .micro: return "Khung Nhỏ"
        case .nav:   return "Điều Hướng"
        }
    }

    var icon: String {
        switch self {
        case .large: return "rectangle.fill"
        case .bento: return "square.grid.2x2.fill"
        case .bars:  return "rectangle.split.1x2.fill"
        case .micro: return "capsule.fill"
        case .nav:   return "dock.rectangle"
        }
    }
}

enum StudioFrameKind: String, CaseIterable, Identifiable, Codable {
    // 1. Khung To (4)
    case heroCard       = "hero_card"
    case mediumBanner   = "medium_banner"
    case containerBox   = "container_box"
    case media16x9      = "media_16x9"

    // 2. Lưới Bento (7)
    case grid2x2        = "grid_2x2"
    case split1x2       = "split_1x2"
    case cols1x3        = "cols_1x3"
    case shortcuts1x4   = "shortcuts_1x4"
    case bentoAsym      = "bento_asym"
    case topPlusTwo     = "top_plus_two"
    case carouselRow    = "carousel_row"

    // 3. Thanh & Ô Nhập (7)
    case singleRow      = "single_row"
    case richRow        = "rich_row"
    case inputField     = "input_field"
    case textArea       = "text_area"
    case segmentedBar   = "segmented_bar"
    case dualButtons    = "dual_buttons"
    case progressBar    = "progress_bar"

    // 4. Khung Nhỏ (3)
    case pillRow        = "pill_row"
    case iconBoxRow     = "icon_box_row"
    case circleFrame    = "circle_frame"

    // 5. Điều Hướng & Khung Nổi (3)
    case topBar         = "top_bar"
    case floatingDock   = "floating_dock"
    case sheetCard      = "sheet_card"

    var id: String { rawValue }

    var category: StudioFrameCategory {
        switch self {
        case .heroCard, .mediumBanner, .containerBox, .media16x9:
            return .large
        case .grid2x2, .split1x2, .cols1x3, .shortcuts1x4, .bentoAsym, .topPlusTwo, .carouselRow:
            return .bento
        case .singleRow, .richRow, .inputField, .textArea, .segmentedBar, .dualButtons, .progressBar:
            return .bars
        case .pillRow, .iconBoxRow, .circleFrame:
            return .micro
        case .topBar, .floatingDock, .sheetCard:
            return .nav
        }
    }

    var numberCode: String {
        let idx = (Self.allCases.firstIndex(of: self) ?? 0) + 1
        return String(format: "%02d", idx)
    }

    var title: String {
        switch self {
        case .heroCard:     return "Khung Đại"
        case .mediumBanner: return "Khung Banner Vừa"
        case .containerBox: return "Khung Vỏ Bọc Lớn"
        case .media16x9:    return "Khung Ảnh / QR 16:9"
        case .grid2x2:      return "Lưới 2×2 Ô Vuông"
        case .split1x2:     return "Khung Đôi Trái–Phải"
        case .cols1x3:      return "Khung 3 Cột Chỉ Số"
        case .shortcuts1x4: return "Hàng 4 Ô Lối Tắt"
        case .bentoAsym:    return "Bento Lệch (1 To + 2 Nhỏ)"
        case .topPlusTwo:   return "1 Ngang + 2 Vuông"
        case .carouselRow:  return "Dải Thẻ Vuốt Ngang"
        case .singleRow:    return "Thanh Dòng Đơn"
        case .richRow:      return "Thanh Dòng 2 Tầng"
        case .inputField:   return "Ô Nhập Liệu Dài"
        case .textArea:     return "Khung Nhập Đoạn Văn"
        case .segmentedBar: return "Thanh Chuyển Mục"
        case .dualButtons:  return "Cặp Nút Chính & Phụ"
        case .progressBar:  return "Thanh Tiến Độ / Wake"
        case .pillRow:      return "Hàng 3 Viên Thuốc"
        case .iconBoxRow:   return "Hàng 4 Hộp Icon"
        case .circleFrame:  return "Khung Tròn / Avatar"
        case .topBar:       return "Thanh Đầu Trang"
        case .floatingDock: return "Dock Đáy Lơ Lửng"
        case .sheetCard:    return "Khung Bảng Trượt"
        }
    }

    var subtitle: String {
        switch self {
        case .heroCard:     return "Khung chính nổi bật — kéo ô nhỏ đặt tự do lên trên"
        case .mediumBanner: return "Khung vừa đựng trạng thái hoặc tin ghim"
        case .containerBox: return "Vỏ bọc lớn chứa nhiều ô nhỏ xếp bất kỳ đâu"
        case .media16x9:    return "Tỷ lệ ngang 16:9 để mã QR Bank hoặc ảnh"
        case .grid2x2:      return "4 ô vuông đều nhau làm trung tâm chức năng"
        case .split1x2:     return "2 ô vừa đặt cạnh nhau so sánh 2 chỉ số"
        case .cols1x3:      return "3 ô chỉ số gọn trên cùng 1 hàng ngang"
        case .shortcuts1x4: return "4 ô vuông nhỏ sát nhau làm lối tắt nhanh"
        case .bentoAsym:    return "1 ô đứng bên trái ghép khít 2 ô nhỏ bên phải"
        case .topPlusTwo:   return "1 khung dài phía trên khớp khít 2 ô vuông dưới"
        case .carouselRow:  return "Dãy khung vuốt ngang cho gói dịch vụ hoặc thẻ VIP"
        case .singleRow:    return "Thanh mỏng cao 52pt cho menu hoặc công tắc gạt"
        case .richRow:      return "Thanh cao 72pt cho dòng đơn hàng hoặc tài khoản"
        case .inputField:   return "Khung chìm tối hơn 1 tông để nhập chữ"
        case .textArea:     return "Khung nhập nhiều dòng cho thông báo hoặc ghi chú"
        case .segmentedBar: return "Thanh gạt 3 ngăn chuyển trạng thái"
        case .dualButtons:  return "Nút chính 65% nổi bật ghép nút phụ 35%"
        case .progressBar:  return "Khung chứa rãnh tiến độ đánh thức server / VIP"
        case .pillRow:      return "Dãy 3 viên thuốc — muốn 1 cái lẻ chọn bên Ô Nhỏ"
        case .iconBoxRow:   return "Dãy 4 hộp icon — muốn 1 cái lẻ chọn bên Ô Nhỏ"
        case .circleFrame:  return "Khung tròn cân đối cho avatar hoặc nút nguồn"
        case .topBar:       return "Thanh tiêu đề mảnh sát đỉnh màn hình"
        case .floatingDock: return "Thanh điều hướng nổi lơ lửng cuối màn"
        case .sheetCard:    return "Khung bo đỉnh có vạch kéo kiểu bảng trượt iOS"
        }
    }

    var baseHeight: CGFloat {
        switch self {
        case .heroCard:     return 168
        case .mediumBanner: return 96
        case .containerBox: return 196
        case .media16x9:    return 152
        case .grid2x2:      return 192
        case .split1x2:     return 106
        case .cols1x3:      return 84
        case .shortcuts1x4: return 78
        case .bentoAsym:    return 172
        case .topPlusTwo:   return 176
        case .carouselRow:  return 112
        case .singleRow:    return 52
        case .richRow:      return 74
        case .inputField:   return 48
        case .textArea:     return 104
        case .segmentedBar: return 46
        case .dualButtons:  return 50
        case .progressBar:  return 58
        case .pillRow:      return 34
        case .iconBoxRow:   return 48
        case .circleFrame:  return 76
        case .topBar:       return 48
        case .floatingDock: return 58
        case .sheetCard:    return 152
        }
    }

    var isFullWidthDefault: Bool {
        self != .circleFrame
    }

    var cellSlotNames: [String] {
        switch self {
        case .grid2x2:      return ["Ô 1 (Trái Trên)", "Ô 2 (Phải Trên)", "Ô 3 (Trái Dưới)", "Ô 4 (Phải Dưới)"]
        case .split1x2:     return ["Ô Trái", "Ô Phải"]
        case .cols1x3:      return ["Cột 1", "Cột 2", "Cột 3"]
        case .shortcuts1x4: return ["Lối tắt 1", "Lối tắt 2", "Lối tắt 3", "Lối tắt 4"]
        case .bentoAsym:    return ["Ô Lớn Trái", "Ô Nhỏ Trên", "Ô Nhỏ Dưới"]
        case .topPlusTwo:   return ["Ô Ngang Trên", "Ô Vuông Trái", "Ô Vuông Phải"]
        case .carouselRow:  return ["Thẻ 1", "Thẻ 2", "Thẻ 3"]
        case .segmentedBar: return ["Mục 1", "Mục 2", "Mục 3"]
        case .dualButtons:  return ["Nút Chính (Trái)", "Nút Phụ (Phải)"]
        case .pillRow:      return ["Viên Thuốc 1", "Viên Thuốc 2", "Viên Thuốc 3"]
        case .floatingDock: return ["Tab 1", "Tab 2", "Tab 3", "Tab 4"]
        default:            return []
        }
    }

    var hasMultiCellText: Bool {
        !cellSlotNames.isEmpty
    }

}

// MARK: - Unified Free-Form Canvas Item (Large Frame OR Small Atom — Move & Resize ANYWHERE!)

enum StudioCanvasItemType: String, Codable {
    case frame = "frame"
    case atom  = "atom"
}

struct StudioCanvasItem: Identifiable, Equatable, Codable {
    var id: String = "itm_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))"
    var itemType: StudioCanvasItemType
    var frameKind: StudioFrameKind?
    var atomKind: StudioAtomKind?

    // Exact Free-Form Position (Center X/Y) & Size (Width/Height) in Canvas Points
    var x: Double
    var y: Double
    var width: Double
    var height: Double
    var zIndex: Int

    var isLocked: Bool = false
    var customRadius: Double? = nil
    var customBorder: StudioBorderStyle? = nil
    var customSurface: StudioSurfaceStyle? = nil
    var accentHighlight: Bool = false
    var isToggledOn: Bool = true
    var customLabel: String = ""
    var customSubtitle: String = ""
    var customIcon: String = ""
    var cellLabels: [String] = []
    var textConfig: StudioTextConfig = StudioTextConfig()

    enum CodingKeys: String, CodingKey {
        case id, itemType, frameKind, atomKind, x, y, width, height, zIndex
        case isLocked, customRadius, customBorder, customSurface, accentHighlight, isToggledOn
        case customLabel, customSubtitle, customIcon, cellLabels, textConfig
    }

    init(
        id: String = "itm_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))",
        itemType: StudioCanvasItemType,
        frameKind: StudioFrameKind?,
        atomKind: StudioAtomKind?,
        x: Double,
        y: Double,
        width: Double,
        height: Double,
        zIndex: Int,
        isLocked: Bool = false,
        customRadius: Double? = nil,
        customBorder: StudioBorderStyle? = nil,
        customSurface: StudioSurfaceStyle? = nil,
        accentHighlight: Bool = false,
        isToggledOn: Bool = true,
        customLabel: String = "",
        customSubtitle: String = "",
        customIcon: String = "",
        cellLabels: [String] = [],
        textConfig: StudioTextConfig = StudioTextConfig()
    ) {
        self.id = id
        self.itemType = itemType
        self.frameKind = frameKind
        self.atomKind = atomKind
        self.x = x
        self.y = y
        self.width = width
        self.height = height
        self.zIndex = zIndex
        self.isLocked = isLocked
        self.customRadius = customRadius
        self.customBorder = customBorder
        self.customSurface = customSurface
        self.accentHighlight = accentHighlight
        self.isToggledOn = isToggledOn
        self.customLabel = customLabel
        self.customSubtitle = customSubtitle
        self.customIcon = customIcon
        self.cellLabels = cellLabels
        self.textConfig = textConfig
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(String.self, forKey: .id) ?? "itm_\(Int.random(in: 1000...9999))"
        itemType = try c.decodeIfPresent(StudioCanvasItemType.self, forKey: .itemType) ?? .frame
        frameKind = try c.decodeIfPresent(StudioFrameKind.self, forKey: .frameKind)
        atomKind = try c.decodeIfPresent(StudioAtomKind.self, forKey: .atomKind)
        x = try c.decodeIfPresent(Double.self, forKey: .x) ?? 180
        y = try c.decodeIfPresent(Double.self, forKey: .y) ?? 180
        width = try c.decodeIfPresent(Double.self, forKey: .width) ?? 200
        height = try c.decodeIfPresent(Double.self, forKey: .height) ?? 100
        zIndex = try c.decodeIfPresent(Int.self, forKey: .zIndex) ?? 10
        isLocked = try c.decodeIfPresent(Bool.self, forKey: .isLocked) ?? false
        customRadius = try c.decodeIfPresent(Double.self, forKey: .customRadius)
        customBorder = try c.decodeIfPresent(StudioBorderStyle.self, forKey: .customBorder)
        customSurface = try c.decodeIfPresent(StudioSurfaceStyle.self, forKey: .customSurface)
        accentHighlight = try c.decodeIfPresent(Bool.self, forKey: .accentHighlight) ?? false
        isToggledOn = try c.decodeIfPresent(Bool.self, forKey: .isToggledOn) ?? true
        customLabel = try c.decodeIfPresent(String.self, forKey: .customLabel) ?? ""
        customSubtitle = try c.decodeIfPresent(String.self, forKey: .customSubtitle) ?? ""
        customIcon = try c.decodeIfPresent(String.self, forKey: .customIcon) ?? ""
        cellLabels = try c.decodeIfPresent([String].self, forKey: .cellLabels) ?? []
        textConfig = try c.decodeIfPresent(StudioTextConfig.self, forKey: .textConfig) ?? StudioTextConfig()
    }

    func cellLabel(at index: Int) -> String {
        guard index >= 0 && index < cellLabels.count else { return "" }
        return cellLabels[index]
    }

    var hasAnyText: Bool {
        if !customLabel.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return true }
        if !customSubtitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return true }
        return cellLabels.contains { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }

    var displayTitle: String {
        if itemType == .atom, let ak = atomKind { return ak.title }
        if itemType == .frame, let fk = frameKind { return fk.title }
        return "Khung"
    }

    var numberCode: String {
        if itemType == .atom, let ak = atomKind { return ak.numberCode }
        if itemType == .frame, let fk = frameKind { return fk.numberCode }
        return "00"
    }

    var minWidth: CGFloat {
        if itemType == .atom, let ak = atomKind { return ak.minSize.width }
        return 64
    }

    var minHeight: CGFloat {
        if itemType == .atom, let ak = atomKind { return ak.minSize.height }
        return 30
    }

    func effectiveRadius(global: Double) -> CGFloat {
        if let cr = customRadius { return CGFloat(cr) }
        if itemType == .atom { return CGFloat(min(global, 14)) }
        return CGFloat(global)
    }

    func effectiveBorder(global: StudioBorderStyle) -> StudioBorderStyle {
        customBorder ?? global
    }

    func effectiveSurface(global: StudioSurfaceStyle) -> StudioSurfaceStyle {
        customSurface ?? global
    }

    var rect: CGRect {
        CGRect(x: x - width / 2, y: y - height / 2, width: width, height: height)
    }
}

struct StudioSnapResult {
    var point: CGPoint
    var guideX: CGFloat?
    var guideY: CGFloat?
}

struct StudioWorkspaceSnapshotV2: Codable {
    var themeId: String
    var globalRadius: Double
    var globalBorder: StudioBorderStyle
    var globalSurface: StudioSurfaceStyle
    var snapEnabled: Bool
    var items: [StudioCanvasItem]
}

// MARK: - Workspace Store (Free 360° Drag, Corner Resize, Magnetic Snap, Layers, Presets)

@MainActor
final class StudioWorkspaceStore: ObservableObject {
    @Published var themeId: String = "zero_admin"
    @Published var globalRadius: Double = 12
    @Published var globalBorder: StudioBorderStyle = .thin
    @Published var globalSurface: StudioSurfaceStyle = .flat
    @Published var snapEnabled: Bool = true
    @Published var items: [StudioCanvasItem] = []

    @Published var selectedItemId: String? = nil
    @Published var isCleanPreview: Bool = false
    @Published var toastMessage: String? = nil
    @Published var canvasSize: CGSize = CGSize(width: 390, height: 680)

    private let storageKey = "zero_studio_v1_2_free_workspace"
    private var toastTask: Task<Void, Never>? = nil

    var theme: StudioThemePack {
        StudioThemeCatalog.pack(id: themeId)
    }

    var sortedItems: [StudioCanvasItem] {
        items.sorted { $0.zIndex < $1.zIndex }
    }

    var selectedItem: StudioCanvasItem? {
        guard let sid = selectedItemId else { return nil }
        return items.first(where: { $0.id == sid })
    }

    init() {
        load()
    }

    func selectTheme(_ pack: StudioThemePack) {
        StudioHaptics.selection()
        withAnimation(.easeInOut(duration: 0.22)) {
            themeId = pack.id
            globalRadius = pack.defaultRadius
            globalBorder = pack.defaultBorder
            globalSurface = pack.defaultSurface
        }
        save()
        showToast("Đã đổi bộ: \(pack.name)")
    }

    func setGlobalRadius(_ value: Double) {
        globalRadius = value
        save()
    }

    func setGlobalBorder(_ style: StudioBorderStyle) {
        StudioHaptics.selection()
        withAnimation(.easeInOut(duration: 0.18)) { globalBorder = style }
        save()
    }

    func setGlobalSurface(_ style: StudioSurfaceStyle) {
        StudioHaptics.selection()
        withAnimation(.easeInOut(duration: 0.18)) { globalSurface = style }
        save()
    }

    func toggleSnap() {
        StudioHaptics.selection()
        snapEnabled.toggle()
        save()
        showToast(snapEnabled ? "Nam châm căn hàng: BẬT" : "Nam châm căn hàng: TẮT")
    }

    // MARK: - Spawning Large Frames & Small Atoms

    private func nextFrameZ() -> Int {
        let maxF = items.filter { $0.itemType == .frame }.map(\.zIndex).max() ?? 10
        return min(95, maxF + 1)
    }

    private func nextAtomZ() -> Int {
        let maxAll = items.map(\.zIndex).max() ?? 100
        return max(100, maxAll + 1)
    }

    func addFrame(_ kind: StudioFrameKind) {
        StudioHaptics.medium()
        let cw = max(320, canvasSize.width)
        let ch = max(540, canvasSize.height)
        let w = kind.isFullWidthDefault ? Double(cw - 32) : Double(kind.baseHeight)
        let h = Double(kind.baseHeight)

        // Stack neatly below lowest existing large frame, or start at y = 16 + h/2
        let existingFrames = items.filter { $0.itemType == .frame }
        let lowestBottom = existingFrames.map { $0.y + $0.height / 2 }.max() ?? 4
        var cy = lowestBottom + 14 + h / 2
        if cy + h / 2 > Double(ch) - 86 {
            cy = Double(ch) * 0.42
        }

        let item = StudioCanvasItem(
            itemType: .frame,
            frameKind: kind,
            atomKind: nil,
            x: Double(cw / 2),
            y: cy,
            width: w,
            height: h,
            zIndex: nextFrameZ()
        )
        withAnimation(.spring(response: 0.28, dampingFraction: 0.80)) {
            items.append(item)
            selectedItemId = item.id
        }
        save()
        showToast("+ Thêm khung: \(kind.title)")
    }

    func addAtom(_ kind: StudioAtomKind) {
        StudioHaptics.medium()
        let cw = max(320, canvasSize.width)
        let ch = max(540, canvasSize.height)
        let sz = kind.defaultSize
        let w = min(Double(sz.width), Double(cw - 40))
        let h = Double(sz.height)

        // Smart spawn: if a Large Frame is currently selected, spawn right inside it!
        var spawnX = Double(cw / 2)
        var spawnY = Double(ch * 0.34)
        if let sel = selectedItem, sel.itemType == .frame {
            let countInside = items.filter { $0.itemType == .atom && sel.rect.contains(CGPoint(x: $0.x, y: $0.y)) }.count
            let step = Double(countInside % 5) * 14.0
            spawnX = min(sel.x + sel.width / 2 - w / 2 - 12, max(sel.x - sel.width / 2 + w / 2 + 12, sel.x - sel.width / 2 + w / 2 + 14 + step))
            spawnY = min(sel.y + sel.height / 2 - h / 2 - 12, max(sel.y - sel.height / 2 + h / 2 + 12, sel.y - sel.height / 2 + h / 2 + 14 + step))
        } else if let selAtom = selectedItem, selAtom.itemType == .atom {
            spawnX = min(Double(cw) - w / 2 - 10, selAtom.x + 18)
            spawnY = min(Double(ch) - h / 2 - 92, selAtom.y + 18)
        } else if let firstFrame = sortedItems.first(where: { $0.itemType == .frame }) {
            let countInside = items.filter { $0.itemType == .atom && firstFrame.rect.contains(CGPoint(x: $0.x, y: $0.y)) }.count
            let step = Double(countInside % 5) * 14.0
            spawnX = firstFrame.x + step - 14
            spawnY = firstFrame.y + step - 14
        }

        let item = StudioCanvasItem(
            itemType: .atom,
            frameKind: nil,
            atomKind: kind,
            x: max(w / 2 + 6, min(Double(cw) - w / 2 - 6, spawnX)),
            y: max(h / 2 + 6, min(Double(ch) - h / 2 - 12, spawnY)),
            width: w,
            height: h,
            zIndex: nextAtomZ(),
            accentHighlight: kind.defaultAccentHighlight
        )
        withAnimation(.spring(response: 0.28, dampingFraction: 0.78)) {
            items.append(item)
            selectedItemId = item.id
        }
        save()
        showToast("+ \(kind.title) — kéo đặt bất kỳ đâu!")
    }

    @discardableResult
    func addFreeText(
        label: String = "Tiêu đề mới",
        isBigNumber: Bool = false,
        intoFrameId: String? = nil
    ) -> String {
        StudioHaptics.medium()
        let cw = max(320, canvasSize.width)
        let ch = max(540, canvasSize.height)
        let kind: StudioAtomKind = isBigNumber ? .bigNumber : .freeText
        let sz = kind.defaultSize
        let w = min(Double(sz.width), Double(cw - 40))
        let h = Double(sz.height)

        var spawnX = Double(cw / 2)
        var spawnY = Double(ch * 0.32)

        let hostFrame: StudioCanvasItem? = {
            if let fid = intoFrameId, let f = items.first(where: { $0.id == fid && $0.itemType == .frame }) {
                return f
            }
            if let sel = selectedItem, sel.itemType == .frame {
                return sel
            }
            return nil
        }()

        if let host = hostFrame {
            let insideCount = items.filter { $0.itemType == .atom && host.rect.contains(CGPoint(x: $0.x, y: $0.y)) }.count
            let yOffset = Double(insideCount % 4) * 26.0
            spawnX = min(host.x + host.width / 2 - w / 2 - 14, max(host.x - host.width / 2 + w / 2 + 14, host.x - host.width / 2 + w / 2 + 14))
            spawnY = min(host.y + host.height / 2 - h / 2 - 12, max(host.y - host.height / 2 + h / 2 + 14, host.y - host.height / 2 + h / 2 + 16 + yOffset))
        }

        let item = StudioCanvasItem(
            itemType: .atom,
            frameKind: nil,
            atomKind: kind,
            x: max(w / 2 + 6, min(Double(cw) - w / 2 - 6, spawnX)),
            y: max(h / 2 + 6, min(Double(ch) - h / 2 - 12, spawnY)),
            width: w,
            height: h,
            zIndex: nextAtomZ(),
            customLabel: label,
            textConfig: StudioTextConfig(
                fontSize: isBigNumber ? 26 : 16,
                fontDesign: isBigNumber ? .mono : .standard,
                fontWeight: isBigNumber ? .bold : .semibold,
                alignment: .leading
            )
        )
        withAnimation(.spring(response: 0.28, dampingFraction: 0.78)) {
            items.append(item)
            selectedItemId = item.id
        }
        save()
        showToast("+ Đã thêm chữ — chạm đúp để sửa!")
        return item.id
    }

    func setCellLabel(itemId: String, index: Int, value: String) {
        guard let idx = items.firstIndex(where: { $0.id == itemId }), index >= 0 else { return }
        while items[idx].cellLabels.count <= index {
            items[idx].cellLabels.append("")
        }
        items[idx].cellLabels[index] = value
        save()
    }

    // MARK: - Free Move, Resize, Snap, Layer, Align

    func computeSnap(for item: StudioCanvasItem, proposed: CGPoint) -> StudioSnapResult {
        let cw = max(320, canvasSize.width)
        let ch = max(540, canvasSize.height)
        let halfW = CGFloat(item.width / 2)
        let halfH = CGFloat(item.height / 2)

        var cx = max(halfW + 4, min(cw - halfW - 4, proposed.x))
        var cy = max(halfH + 4, min(ch - halfH - 4, proposed.y))

        guard snapEnabled else {
            return StudioSnapResult(point: CGPoint(x: cx, y: cy), guideX: nil, guideY: nil)
        }

        let threshold: CGFloat = 6.5
        var bestDx = threshold + 1
        var bestDy = threshold + 1
        var snappedX = cx
        var snappedY = cy
        var guideX: CGFloat? = nil
        var guideY: CGFloat? = nil

        func testX(_ candidateCenter: CGFloat, guide: CGFloat) {
            let d = abs(cx - candidateCenter)
            if d < bestDx {
                bestDx = d
                snappedX = candidateCenter
                guideX = guide
            }
        }
        func testY(_ candidateCenter: CGFloat, guide: CGFloat) {
            let d = abs(cy - candidateCenter)
            if d < bestDy {
                bestDy = d
                snappedY = candidateCenter
                guideY = guide
            }
        }

        // 1. Canvas Center & Safe 16pt Margins
        testX(cw / 2, guide: cw / 2)
        testX(16 + halfW, guide: 16)
        testX(cw - 16 - halfW, guide: cw - 16)
        testY(16 + halfH, guide: 16)

        // 2. Align with Other Items (Edges, Centers, AND Inner 14pt Padding of Large Frames!)
        for other in items where other.id != item.id {
            let oLeft = CGFloat(other.x - other.width / 2)
            let oRight = CGFloat(other.x + other.width / 2)
            let oTop = CGFloat(other.y - other.height / 2)
            let oBottom = CGFloat(other.y + other.height / 2)
            let oMidX = CGFloat(other.x)
            let oMidY = CGFloat(other.y)

            // Center alignment
            testX(oMidX, guide: oMidX)
            testY(oMidY, guide: oMidY)

            // Same-edge alignment
            testX(oLeft + halfW, guide: oLeft)
            testX(oRight - halfW, guide: oRight)
            testY(oTop + halfH, guide: oTop)
            testY(oBottom - halfH, guide: oBottom)

            // Side-by-side neat 10pt gap alignment
            testX(oRight + 10 + halfW, guide: oRight + 10)
            testX(oLeft - 10 - halfW, guide: oLeft - 10)
            testY(oBottom + 10 + halfH, guide: oBottom + 10)
            testY(oTop - 10 - halfH, guide: oTop - 10)

            // Inner 14pt padding snap when dragging a Small Atom inside a Large Frame!
            if item.itemType == .atom && other.itemType == .frame {
                let pad: CGFloat = 14
                testX(oLeft + pad + halfW, guide: oLeft + pad)
                testX(oRight - pad - halfW, guide: oRight - pad)
                testY(oTop + pad + halfH, guide: oTop + pad)
                testY(oBottom - pad - halfH, guide: oBottom - pad)
            }
        }

        return StudioSnapResult(
            point: CGPoint(x: snappedX, y: snappedY),
            guideX: guideX,
            guideY: guideY
        )
    }

    func setItemPosition(_ id: String, point: CGPoint, persist: Bool = false) {
        guard let idx = items.firstIndex(where: { $0.id == id }) else { return }
        items[idx].x = Double(point.x)
        items[idx].y = Double(point.y)
        if persist { save() }
    }

    func setItemSize(_ id: String, size: CGSize, anchorTopLeft: CGPoint? = nil, persist: Bool = false) {
        guard let idx = items.firstIndex(where: { $0.id == id }) else { return }
        let cw = max(320, canvasSize.width)
        let ch = max(540, canvasSize.height)
        let minW = items[idx].minWidth
        let minH = items[idx].minHeight
        let newW = max(minW, min(cw - 12, size.width))
        let newH = max(minH, min(ch - 24, size.height))

        items[idx].width = Double(newW)
        items[idx].height = Double(newH)
        if let tl = anchorTopLeft {
            items[idx].x = Double(max(newW / 2 + 4, min(cw - newW / 2 - 4, tl.x + newW / 2)))
            items[idx].y = Double(max(newH / 2 + 4, min(ch - newH / 2 - 4, tl.y + newH / 2)))
        }
        if persist { save() }
    }

    func nudgeItem(_ id: String, dx: CGFloat, dy: CGFloat) {
        guard let idx = items.firstIndex(where: { $0.id == id }), !items[idx].isLocked else { return }
        StudioHaptics.soft()
        let cw = max(320, canvasSize.width)
        let ch = max(540, canvasSize.height)
        let hw = CGFloat(items[idx].width / 2)
        let hh = CGFloat(items[idx].height / 2)
        items[idx].x = Double(max(hw + 4, min(cw - hw - 4, CGFloat(items[idx].x) + dx)))
        items[idx].y = Double(max(hh + 4, min(ch - hh - 4, CGFloat(items[idx].y) + dy)))
        save()
    }

    func updateItem(_ id: String, mutate: (inout StudioCanvasItem) -> Void) {
        guard let idx = items.firstIndex(where: { $0.id == id }) else { return }
        mutate(&items[idx])
        save()
    }

    func bringToFront(_ id: String) {
        guard let idx = items.firstIndex(where: { $0.id == id }) else { return }
        StudioHaptics.light()
        let maxZ = items.map(\.zIndex).max() ?? 100
        items[idx].zIndex = maxZ + 1
        save()
        showToast("Đã đưa lên trên cùng")
    }

    func sendToBack(_ id: String) {
        guard let idx = items.firstIndex(where: { $0.id == id }) else { return }
        StudioHaptics.light()
        let minZ = items.map(\.zIndex).min() ?? 10
        items[idx].zIndex = minZ - 1
        save()
        showToast("Đã đưa xuống dưới cùng")
    }

    func alignSelectedHorizontal(_ mode: Int) {
        // mode: 0 = Left, 1 = Center, 2 = Right (relative to underlying Large Frame if inside one, else Canvas!)
        guard let id = selectedItemId, let idx = items.firstIndex(where: { $0.id == id }) else { return }
        StudioHaptics.selection()
        let it = items[idx]
        let cw = max(320, canvasSize.width)

        let hostFrame = items.filter { $0.id != id && $0.itemType == .frame && $0.rect.contains(CGPoint(x: it.x, y: it.y)) }
            .sorted { $0.zIndex > $1.zIndex }.first

        let minX = hostFrame != nil ? (hostFrame!.x - hostFrame!.width / 2 + 14) : 16.0
        let maxX = hostFrame != nil ? (hostFrame!.x + hostFrame!.width / 2 - 14) : Double(cw - 16)
        let midX = hostFrame != nil ? hostFrame!.x : Double(cw / 2)

        withAnimation(.spring(response: 0.24, dampingFraction: 0.80)) {
            switch mode {
            case 0: items[idx].x = minX + it.width / 2
            case 1: items[idx].x = midX
            default: items[idx].x = maxX - it.width / 2
            }
        }
        save()
    }

    func duplicateItem(_ id: String) {
        guard let orig = items.first(where: { $0.id == id }) else { return }
        StudioHaptics.medium()
        let cw = max(320, canvasSize.width)
        let ch = max(540, canvasSize.height)
        var copy = orig
        copy.id = "itm_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))"
        copy.x = min(Double(cw) - copy.width / 2 - 8, orig.x + 18)
        copy.y = min(Double(ch) - copy.height / 2 - 16, orig.y + 18)
        copy.zIndex = (orig.itemType == .atom) ? nextAtomZ() : nextFrameZ()
        withAnimation(.spring(response: 0.26, dampingFraction: 0.80)) {
            items.append(copy)
            selectedItemId = copy.id
        }
        save()
        showToast("Đã nhân đôi \(orig.displayTitle)")
    }

    func deleteItem(_ id: String) {
        guard let idx = items.firstIndex(where: { $0.id == id }) else { return }
        StudioHaptics.light()
        withAnimation(.easeOut(duration: 0.18)) {
            items.remove(at: idx)
            if selectedItemId == id { selectedItemId = nil }
        }
        save()
        showToast("Đã xóa")
    }

    func clearAll() {
        StudioHaptics.medium()
        withAnimation(.easeInOut(duration: 0.2)) {
            items.removeAll()
            selectedItemId = nil
        }
        save()
        showToast("Đã làm trống màn hình")
    }

    func toggleSwitch(_ id: String) {
        guard let idx = items.firstIndex(where: { $0.id == id }) else { return }
        StudioHaptics.selection()
        withAnimation(.spring(response: 0.22, dampingFraction: 0.72)) {
            items[idx].isToggledOn.toggle()
        }
        save()
    }

    // MARK: - 3 Free-Form Starter Presets (Every Small Box Independently Movable!)

    func loadStarterPreset(_ index: Int) {
        StudioHaptics.success()
        let cw = Double(max(320, canvasSize.width))
        let cardW = cw - 32
        let midX = cw / 2
        let leftIn = 16.0 + 14.0
        let rightIn = cw - 16.0 - 14.0

        var built: [StudioCanvasItem] = []
        let label: String

        switch index {
        case 0:
            label = "Mẫu Hub 2×2 Tự Do"
            // Hero Card (Background Layer z=10)
            built.append(StudioCanvasItem(itemType: .frame, frameKind: .heroCard, atomKind: nil, x: midX, y: 106, width: cardW, height: 174, zIndex: 10))
            // Small Atoms freely placed INSIDE Hero Card (z=101..106)
            built.append(StudioCanvasItem(itemType: .atom, frameKind: nil, atomKind: .statusDotPill, x: leftIn + 56, y: 46, width: 112, height: 28, zIndex: 101, customLabel: "ONLINE · 28ms"))
            built.append(StudioCanvasItem(itemType: .atom, frameKind: nil, atomKind: .vipBadge, x: rightIn - 44, y: 46, width: 88, height: 28, zIndex: 102, accentHighlight: true, customLabel: "VIP 3"))
            built.append(StudioCanvasItem(itemType: .atom, frameKind: nil, atomKind: .metricHeroSlot, x: leftIn + 104, y: 104, width: 208, height: 48, zIndex: 103, customLabel: "2.950.000đ"))
            let btnW = (cardW - 38) * 0.62
            let btn2W = (cardW - 38) * 0.38
            built.append(StudioCanvasItem(itemType: .atom, frameKind: nil, atomKind: .btnPrimaryMini, x: leftIn + btnW / 2, y: 162, width: btnW, height: 40, zIndex: 104, accentHighlight: true, customLabel: "+ Nạp Nhanh"))
            built.append(StudioCanvasItem(itemType: .atom, frameKind: nil, atomKind: .btnSecondaryMini, x: rightIn - btn2W / 2, y: 162, width: btn2W, height: 40, zIndex: 105, customLabel: "Đặt Đơn"))

            // Bento 2×2 below
            built.append(StudioCanvasItem(itemType: .frame, frameKind: .grid2x2, atomKind: nil, x: midX, y: 312, width: cardW, height: 204, zIndex: 11, cellLabels: ["Đặt Đơn Mới", "Đơn Của Tôi", "Nạp Tiền", "Quà & VIP"]))
            // 4 Icon Boxes dropped neatly into the 4 corners of Bento 2×2 (draggable anywhere!)
            let halfTile = (cardW - 8) / 2
            let t1Left = 16.0 + 14.0 + 21.0
            let t2Left = 16.0 + halfTile + 8.0 + 14.0 + 21.0
            built.append(StudioCanvasItem(itemType: .atom, frameKind: nil, atomKind: .iconBoxSmall, x: t1Left, y: 244, width: 42, height: 42, zIndex: 106, customIcon: "bolt.fill"))
            built.append(StudioCanvasItem(itemType: .atom, frameKind: nil, atomKind: .iconBoxSmall, x: t2Left, y: 244, width: 42, height: 42, zIndex: 107, customIcon: "shippingbox.fill"))
            built.append(StudioCanvasItem(itemType: .atom, frameKind: nil, atomKind: .iconBoxSmall, x: t1Left, y: 350, width: 42, height: 42, zIndex: 108, customIcon: "creditcard.fill"))
            built.append(StudioCanvasItem(itemType: .atom, frameKind: nil, atomKind: .iconBoxSmall, x: t2Left, y: 350, width: 42, height: 42, zIndex: 109, customIcon: "gift.fill"))

        case 1:
            label = "Mẫu Admin Tự Do"
            built.append(StudioCanvasItem(itemType: .frame, frameKind: .containerBox, atomKind: nil, x: midX, y: 122, width: cardW, height: 204, zIndex: 10))
            built.append(StudioCanvasItem(itemType: .atom, frameKind: nil, atomKind: .statusDotPill, x: leftIn + 52, y: 48, width: 104, height: 28, zIndex: 101, customLabel: "SERVER ON"))
            built.append(StudioCanvasItem(itemType: .atom, frameKind: nil, atomKind: .switchToggle, x: rightIn - 25, y: 48, width: 50, height: 28, zIndex: 102))
            built.append(StudioCanvasItem(itemType: .atom, frameKind: nil, atomKind: .sparkChartMini, x: midX, y: 112, width: cardW - 28, height: 68, zIndex: 103))
            let mW = (cardW - 44) / 3
            built.append(StudioCanvasItem(itemType: .atom, frameKind: nil, atomKind: .metricTile, x: leftIn + mW / 2, y: 184, width: mW, height: 54, zIndex: 104, customLabel: "42 ONL"))
            built.append(StudioCanvasItem(itemType: .atom, frameKind: nil, atomKind: .metricTile, x: midX, y: 184, width: mW, height: 54, zIndex: 105, accentHighlight: true, customLabel: "18 ĐƠN"))
            built.append(StudioCanvasItem(itemType: .atom, frameKind: nil, atomKind: .metricTile, x: rightIn - mW / 2, y: 184, width: mW, height: 54, zIndex: 106, customLabel: "7/7 BOT"))

            built.append(StudioCanvasItem(itemType: .frame, frameKind: .singleRow, atomKind: nil, x: midX, y: 266, width: cardW, height: 56, zIndex: 11))
            built.append(StudioCanvasItem(itemType: .atom, frameKind: nil, atomKind: .iconBoxSmall, x: leftIn + 19, y: 266, width: 38, height: 38, zIndex: 107, customIcon: "shield.fill"))
            built.append(StudioCanvasItem(itemType: .atom, frameKind: nil, atomKind: .titleBarSlot, x: leftIn + 114, y: 266, width: 132, height: 28, zIndex: 108, customLabel: "Chế độ bảo trì"))
            built.append(StudioCanvasItem(itemType: .atom, frameKind: nil, atomKind: .switchToggle, x: rightIn - 25, y: 266, width: 50, height: 28, zIndex: 109, isToggledOn: false))

        default:
            label = "Mẫu Cổng Đăng Nhập"
            built.append(StudioCanvasItem(itemType: .frame, frameKind: .containerBox, atomKind: nil, x: midX, y: 256, width: cardW, height: 312, zIndex: 10))
            built.append(StudioCanvasItem(itemType: .atom, frameKind: nil, atomKind: .iconBoxLarge, x: leftIn + 28, y: 146, width: 56, height: 56, zIndex: 101, customIcon: "lock.fill"))
            built.append(StudioCanvasItem(itemType: .atom, frameKind: nil, atomKind: .titleBarSlot, x: leftIn + 100, y: 198, width: 200, height: 30, zIndex: 102, customLabel: "Đăng Nhập Nhanh"))
            built.append(StudioCanvasItem(itemType: .atom, frameKind: nil, atomKind: .inputMini, x: midX, y: 248, width: cardW - 28, height: 42, zIndex: 103, customLabel: "Tài khoản / ADMIN_KEY"))
            built.append(StudioCanvasItem(itemType: .atom, frameKind: nil, atomKind: .inputMini, x: midX, y: 300, width: cardW - 28, height: 42, zIndex: 104, customLabel: "••••••••••••"))
            built.append(StudioCanvasItem(itemType: .atom, frameKind: nil, atomKind: .btnWidePrimary, x: midX, y: 364, width: cardW - 28, height: 46, zIndex: 105, accentHighlight: true, customLabel: "Đăng Nhập Ngay"))
        }

        withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
            items = built
            selectedItemId = nil
        }
        save()
        showToast("Đã nạp \(label) — chạm kéo mọi ô!")
    }

    func showToast(_ msg: String) {
        toastTask?.cancel()
        withAnimation(.spring(response: 0.28, dampingFraction: 0.80)) {
            toastMessage = msg
        }
        toastTask = Task {
            try? await Task.sleep(nanoseconds: 1_900_000_000)
            if !Task.isCancelled {
                withAnimation(.easeOut(duration: 0.2)) {
                    toastMessage = nil
                }
            }
        }
    }

    private func save() {
        let snap = StudioWorkspaceSnapshotV2(
            themeId: themeId,
            globalRadius: globalRadius,
            globalBorder: globalBorder,
            globalSurface: globalSurface,
            snapEnabled: snapEnabled,
            items: items
        )
        if let data = try? JSONEncoder().encode(snap) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let snap = try? JSONDecoder().decode(StudioWorkspaceSnapshotV2.self, from: data) else {
            return
        }
        themeId = snap.themeId
        globalRadius = snap.globalRadius
        globalBorder = snap.globalBorder
        globalSurface = snap.globalSurface
        snapEnabled = snap.snapEnabled
        items = snap.items
    }
}

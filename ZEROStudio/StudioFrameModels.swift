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

    // 6. Khay Trong Suốt Cho Ô Nhỏ Đứng Riêng Ngoài Màn Hình
    case freeTray       = "free_tray"

    var id: String { rawValue }

    static var vaultCases: [StudioFrameKind] {
        allCases.filter { $0 != .freeTray }
    }

    var canContainAtoms: Bool {
        switch self {
        case .heroCard, .mediumBanner, .containerBox, .media16x9,
             .singleRow, .richRow, .topBar, .floatingDock, .sheetCard, .freeTray:
            return true
        default:
            return false
        }
    }

    var category: StudioFrameCategory {
        switch self {
        case .heroCard, .mediumBanner, .containerBox, .media16x9:
            return .large
        case .grid2x2, .split1x2, .cols1x3, .shortcuts1x4, .bentoAsym, .topPlusTwo, .carouselRow:
            return .bento
        case .singleRow, .richRow, .inputField, .textArea, .segmentedBar, .dualButtons, .progressBar:
            return .bars
        case .pillRow, .iconBoxRow, .circleFrame, .freeTray:
            return .micro
        case .topBar, .floatingDock, .sheetCard:
            return .nav
        }
    }

    var numberCode: String {
        if self == .freeTray { return "KHAY" }
        let idx = (Self.vaultCases.firstIndex(of: self) ?? 0) + 1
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
        case .freeTray:     return "Khay Ô Nhỏ Tự Do"
        }
    }

    var subtitle: String {
        switch self {
        case .heroCard:     return "Khung chính nổi bật — thả thoải mái ô nhỏ vào bên trong"
        case .mediumBanner: return "Khung vừa — thả trạng thái, icon hoặc nút nhỏ vào trong"
        case .containerBox: return "Vỏ bọc lớn chuyên chứa nhiều ô nhỏ xếp tự do bên trong"
        case .media16x9:    return "Tỷ lệ ngang 16:9 để mã QR, ảnh hoặc thả ô nhỏ lên trên"
        case .grid2x2:      return "4 ô vuông đều nhau làm trung tâm chức năng"
        case .split1x2:     return "2 ô vừa đặt cạnh nhau so sánh 2 chỉ số"
        case .cols1x3:      return "3 ô chỉ số gọn trên cùng 1 hàng ngang"
        case .shortcuts1x4: return "4 ô vuông nhỏ sát nhau làm lối tắt nhanh"
        case .bentoAsym:    return "1 ô đứng bên trái ghép khít 2 ô nhỏ bên phải"
        case .topPlusTwo:   return "1 khung dài phía trên khớp khít 2 ô vuông dưới"
        case .carouselRow:  return "Dãy khung cuộn ngang cho gói dịch vụ hoặc thẻ VIP"
        case .singleRow:    return "Thanh mỏng — có thể thả công tắc, icon, nhãn vào trong"
        case .richRow:      return "Thanh cao 2 tầng — thả avatar, chữ & nút vào trong"
        case .inputField:   return "Khung chìm tối hơn 1 tông để nhập chữ hoặc mật khẩu"
        case .textArea:     return "Khung nhập nhiều dòng cho thông báo hoặc ghi chú"
        case .segmentedBar: return "Thanh gạt 3 ngăn chuyển trạng thái gọn gàng"
        case .dualButtons:  return "Nút chính 65% nổi bật ghép nút phụ 35%"
        case .progressBar:  return "Khung chứa rãnh tiến độ đánh thức server / VIP"
        case .pillRow:      return "Dãy 3 viên thuốc dính hàng — muốn 1 cái lẻ chọn bên Ô Nhỏ"
        case .iconBoxRow:   return "Dãy 4 hộp icon — muốn 1 hộp lẻ chọn bên Ô Nhỏ"
        case .circleFrame:  return "Khung tròn cân đối cho avatar hoặc nút nguồn"
        case .topBar:       return "Thanh tiêu đề mảnh — có thể thả nút/nhãn vào trong"
        case .floatingDock: return "Thanh điều hướng nổi — có thể thả nút icon vào trong"
        case .sheetCard:    return "Khung bảng trượt có vạch kéo — thả ô nhỏ vào trong"
        case .freeTray:     return "Khay trong suốt gom các ô nhỏ nằm tự do ngoài màn hình"
        }
    }

    var baseHeight: CGFloat {
        switch self {
        case .heroCard:     return 156
        case .mediumBanner: return 94
        case .containerBox: return 186
        case .media16x9:    return 148
        case .grid2x2:      return 196
        case .split1x2:     return 104
        case .cols1x3:      return 84
        case .shortcuts1x4: return 78
        case .bentoAsym:    return 172
        case .topPlusTwo:   return 176
        case .carouselRow:  return 112
        case .singleRow:    return 54
        case .richRow:      return 74
        case .inputField:   return 48
        case .textArea:     return 104
        case .segmentedBar: return 46
        case .dualButtons:  return 50
        case .progressBar:  return 58
        case .pillRow:      return 34
        case .iconBoxRow:   return 48
        case .circleFrame:  return 76
        case .topBar:       return 50
        case .floatingDock: return 58
        case .sheetCard:    return 146
        case .freeTray:     return 44
        }
    }
}

struct StudioCanvasFrame: Identifiable, Equatable, Codable {
    var id: String = "frm_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))"
    var kind: StudioFrameKind
    var customRadius: Double? = nil
    var customBorder: StudioBorderStyle? = nil
    var customSurface: StudioSurfaceStyle? = nil
    var heightScale: StudioHeightScale = .normal

    // v1.1: Nested Small Atoms inside Container Frames
    var children: [StudioChildAtom] = []
    var innerLayout: StudioInnerLayout = .wrap
    var innerPadding: Double = 14
    var innerSpacing: Double = 8

    init(
        kind: StudioFrameKind,
        children: [StudioChildAtom] = [],
        innerLayout: StudioInnerLayout = .wrap,
        innerPadding: Double = 14,
        innerSpacing: Double = 8
    ) {
        self.kind = kind
        self.children = children
        self.innerLayout = innerLayout
        self.innerPadding = innerPadding
        self.innerSpacing = innerSpacing
    }

    enum CodingKeys: String, CodingKey {
        case id, kind, customRadius, customBorder, customSurface, heightScale
        case children, innerLayout, innerPadding, innerSpacing
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(String.self, forKey: .id) ?? "frm_\(Int.random(in: 1000...9999))"
        kind = try c.decodeIfPresent(StudioFrameKind.self, forKey: .kind) ?? .heroCard
        customRadius = try c.decodeIfPresent(Double.self, forKey: .customRadius)
        customBorder = try c.decodeIfPresent(StudioBorderStyle.self, forKey: .customBorder)
        customSurface = try c.decodeIfPresent(StudioSurfaceStyle.self, forKey: .customSurface)
        heightScale = try c.decodeIfPresent(StudioHeightScale.self, forKey: .heightScale) ?? .normal
        children = try c.decodeIfPresent([StudioChildAtom].self, forKey: .children) ?? []
        innerLayout = try c.decodeIfPresent(StudioInnerLayout.self, forKey: .innerLayout) ?? .wrap
        innerPadding = try c.decodeIfPresent(Double.self, forKey: .innerPadding) ?? 14
        innerSpacing = try c.decodeIfPresent(Double.self, forKey: .innerSpacing) ?? 8
    }

    func effectiveRadius(global: Double) -> CGFloat {
        CGFloat(customRadius ?? global)
    }

    func effectiveBorder(global: StudioBorderStyle) -> StudioBorderStyle {
        customBorder ?? global
    }

    func effectiveSurface(global: StudioSurfaceStyle) -> StudioSurfaceStyle {
        customSurface ?? global
    }

    var effectiveHeight: CGFloat {
        kind.baseHeight * heightScale.multiplier
    }
}

struct StudioWorkspaceSnapshot: Codable {
    var themeId: String
    var globalRadius: Double
    var globalBorder: StudioBorderStyle
    var globalSurface: StudioSurfaceStyle
    var gapStyle: StudioGapStyle
    var frames: [StudioCanvasFrame]
}

@MainActor
final class StudioWorkspaceStore: ObservableObject {
    @Published var themeId: String = "minimal"
    @Published var globalRadius: Double = 18
    @Published var globalBorder: StudioBorderStyle = .thin
    @Published var globalSurface: StudioSurfaceStyle = .flat
    @Published var gapStyle: StudioGapStyle = .regular
    @Published var frames: [StudioCanvasFrame] = []

    @Published var selectedFrameId: String? = nil
    @Published var isCleanPreview: Bool = false
    @Published var toastMessage: String? = nil

    private let storageKey = "zero_studio_v1_workspace"
    private var toastTask: Task<Void, Never>? = nil

    var theme: StudioThemePack {
        StudioThemeCatalog.pack(id: themeId)
    }

    var selectedFrame: StudioCanvasFrame? {
        guard let sid = selectedFrameId else { return nil }
        return frames.first(where: { $0.id == sid })
    }

    var containerFrames: [StudioCanvasFrame] {
        frames.filter { $0.kind.canContainAtoms }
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

    func setGapStyle(_ gap: StudioGapStyle) {
        StudioHaptics.selection()
        withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) { gapStyle = gap }
        save()
    }

    // MARK: - Large Frames CRUD

    func addFrame(_ kind: StudioFrameKind) {
        StudioHaptics.medium()
        let item = StudioCanvasFrame(kind: kind)
        withAnimation(.spring(response: 0.30, dampingFraction: 0.80)) {
            frames.append(item)
            selectedFrameId = item.id
        }
        save()
        showToast("+ Đã thêm: \(kind.title)")
    }

    func updateFrame(_ id: String, mutate: (inout StudioCanvasFrame) -> Void) {
        guard let idx = frames.firstIndex(where: { $0.id == id }) else { return }
        mutate(&frames[idx])
        save()
    }

    func moveFrame(_ id: String, offset: Int) {
        guard let idx = frames.firstIndex(where: { $0.id == id }) else { return }
        let target = idx + offset
        guard target >= 0 && target < frames.count else { return }
        StudioHaptics.light()
        withAnimation(.spring(response: 0.26, dampingFraction: 0.80)) {
            let item = frames.remove(at: idx)
            frames.insert(item, at: target)
        }
        save()
    }

    func duplicateFrame(_ id: String) {
        guard let idx = frames.firstIndex(where: { $0.id == id }) else { return }
        StudioHaptics.medium()
        var copy = frames[idx]
        copy.id = "frm_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))"
        copy.children = copy.children.map { child in
            var c = child
            c.id = "atm_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))"
            return c
        }
        withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
            frames.insert(copy, at: idx + 1)
            selectedFrameId = copy.id
        }
        save()
        showToast("Đã nhân đôi khung")
    }

    func deleteFrame(_ id: String) {
        guard let idx = frames.firstIndex(where: { $0.id == id }) else { return }
        StudioHaptics.light()
        withAnimation(.spring(response: 0.26, dampingFraction: 0.82)) {
            frames.remove(at: idx)
            if selectedFrameId == id { selectedFrameId = nil }
        }
        save()
        showToast("Đã xóa khung")
    }

    func clearAllFrames() {
        StudioHaptics.medium()
        withAnimation(.easeInOut(duration: 0.22)) {
            frames.removeAll()
            selectedFrameId = nil
        }
        save()
        showToast("Đã làm trống màn hình")
    }

    // MARK: - Small Atoms CRUD (Nested inside Container OR Standalone Free Tray!)

    func addAtom(_ kind: StudioAtomKind, toFrameId: String?) {
        StudioHaptics.medium()
        let atom = StudioChildAtom(kind: kind)

        if let fid = toFrameId, let idx = frames.firstIndex(where: { $0.id == fid && $0.kind.canContainAtoms }) {
            withAnimation(.spring(response: 0.28, dampingFraction: 0.80)) {
                frames[idx].children.append(atom)
                selectedFrameId = fid
            }
            save()
            showToast("+ Thả '\(kind.title)' vào \(frames[idx].kind.title)")
        } else {
            // Add to a standalone transparent Free Tray (if last frame is already a freeTray & selected, append to it; else create a fresh tray!)
            if let sid = selectedFrameId,
               let idx = frames.firstIndex(where: { $0.id == sid && $0.kind == .freeTray }) {
                withAnimation(.spring(response: 0.28, dampingFraction: 0.80)) {
                    frames[idx].children.append(atom)
                }
                save()
                showToast("+ Thêm '\(kind.title)' vào hàng tự do")
            } else {
                let tray = StudioCanvasFrame(kind: .freeTray, children: [atom], innerLayout: .wrap, innerPadding: 2, innerSpacing: 8)
                withAnimation(.spring(response: 0.28, dampingFraction: 0.80)) {
                    frames.append(tray)
                    selectedFrameId = tray.id
                }
                save()
                showToast("+ Đã thêm ô nhỏ: \(kind.title)")
            }
        }
    }

    func updateAtom(frameId: String, atomId: String, mutate: (inout StudioChildAtom) -> Void) {
        guard let fi = frames.firstIndex(where: { $0.id == frameId }),
              let ai = frames[fi].children.firstIndex(where: { $0.id == atomId }) else { return }
        mutate(&frames[fi].children[ai])
        save()
    }

    func moveAtom(frameId: String, atomId: String, offset: Int) {
        guard let fi = frames.firstIndex(where: { $0.id == frameId }),
              let ai = frames[fi].children.firstIndex(where: { $0.id == atomId }) else { return }
        let target = ai + offset
        guard target >= 0 && target < frames[fi].children.count else { return }
        StudioHaptics.light()
        withAnimation(.spring(response: 0.24, dampingFraction: 0.80)) {
            let item = frames[fi].children.remove(at: ai)
            frames[fi].children.insert(item, at: target)
        }
        save()
    }

    func duplicateAtom(frameId: String, atomId: String) {
        guard let fi = frames.firstIndex(where: { $0.id == frameId }),
              let ai = frames[fi].children.firstIndex(where: { $0.id == atomId }) else { return }
        StudioHaptics.medium()
        var copy = frames[fi].children[ai]
        copy.id = "atm_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))"
        withAnimation(.spring(response: 0.26, dampingFraction: 0.80)) {
            frames[fi].children.insert(copy, at: ai + 1)
        }
        save()
        showToast("Đã nhân đôi ô nhỏ")
    }

    func deleteAtom(frameId: String, atomId: String) {
        guard let fi = frames.firstIndex(where: { $0.id == frameId }),
              let ai = frames[fi].children.firstIndex(where: { $0.id == atomId }) else { return }
        StudioHaptics.light()
        withAnimation(.spring(response: 0.24, dampingFraction: 0.82)) {
            frames[fi].children.remove(at: ai)
            if frames[fi].kind == .freeTray && frames[fi].children.isEmpty {
                let removedId = frames[fi].id
                frames.remove(at: fi)
                if selectedFrameId == removedId { selectedFrameId = nil }
            }
        }
        save()
        showToast("Đã xóa ô nhỏ")
    }

    func toggleAtomSwitch(frameId: String, atomId: String) {
        guard let fi = frames.firstIndex(where: { $0.id == frameId }),
              let ai = frames[fi].children.firstIndex(where: { $0.id == atomId }) else { return }
        StudioHaptics.selection()
        withAnimation(.spring(response: 0.22, dampingFraction: 0.72)) {
            frames[fi].children[ai].isToggledOn.toggle()
        }
        save()
    }

    // MARK: - Starter Presets (Showcasing Nested Small Atoms Inside Containers!)

    func loadStarterPreset(_ index: Int) {
        StudioHaptics.success()
        let built: [StudioCanvasFrame]
        let label: String
        switch index {
        case 0:
            // Hero Card with nested small atoms (Pill + Icon + Tag + Metric Hero + 2 Mini Buttons) + Bento 2x2 + Dock!
            let hero = StudioCanvasFrame(
                kind: .heroCard,
                children: [
                    StudioChildAtom(kind: .statusDotPill),
                    StudioChildAtom(kind: .iconBoxSmall),
                    StudioChildAtom(kind: .tagCompact),
                    StudioChildAtom(kind: .metricHeroSlot, widthMode: .full),
                    StudioChildAtom(kind: .btnPrimaryMini, widthMode: .half),
                    StudioChildAtom(kind: .btnSecondaryMini, widthMode: .half)
                ],
                innerLayout: .wrap,
                innerPadding: 14,
                innerSpacing: 9
            )
            built = [
                hero,
                StudioCanvasFrame(kind: .grid2x2),
                StudioCanvasFrame(kind: .floatingDock)
            ]
            label = "Mẫu Khung Lồng Ô Nhỏ + 2×2"
        case 1:
            let adminBox = StudioCanvasFrame(
                kind: .containerBox,
                children: [
                    StudioChildAtom(kind: .vipBadge),
                    StudioChildAtom(kind: .countBubble),
                    StudioChildAtom(kind: .switchToggle),
                    StudioChildAtom(kind: .sparkChartMini, widthMode: .full),
                    StudioChildAtom(kind: .metricTile, widthMode: .half),
                    StudioChildAtom(kind: .metricTile, widthMode: .half),
                    StudioChildAtom(kind: .progressThin, widthMode: .full)
                ],
                innerLayout: .wrap,
                innerPadding: 14,
                innerSpacing: 8
            )
            let rowBar = StudioCanvasFrame(
                kind: .singleRow,
                children: [
                    StudioChildAtom(kind: .iconBoxSmall),
                    StudioChildAtom(kind: .switchToggle)
                ],
                innerLayout: .wrap,
                innerPadding: 10,
                innerSpacing: 10
            )
            built = [
                StudioCanvasFrame(kind: .topBar),
                adminBox,
                rowBar,
                StudioCanvasFrame(kind: .dualButtons)
            ]
            label = "Mẫu Admin Lồng Linh Kiện"
        default:
            let loginCard = StudioCanvasFrame(
                kind: .containerBox,
                children: [
                    StudioChildAtom(kind: .iconBoxLarge),
                    StudioChildAtom(kind: .titleBarSlot, widthMode: .full),
                    StudioChildAtom(kind: .inputMini, widthMode: .full),
                    StudioChildAtom(kind: .inputMini, widthMode: .full),
                    StudioChildAtom(kind: .btnWidePrimary, widthMode: .full)
                ],
                innerLayout: .wrap,
                innerPadding: 16,
                innerSpacing: 10
            )
            let bottomTags = StudioCanvasFrame(
                kind: .freeTray,
                children: [
                    StudioChildAtom(kind: .statusDotPill),
                    StudioChildAtom(kind: .tagCompact)
                ],
                innerLayout: .wrap,
                innerPadding: 2,
                innerSpacing: 8
            )
            built = [loginCard, bottomTags]
            label = "Mẫu Cổng Đăng Nhập Lồng Ô"
        }

        withAnimation(.spring(response: 0.34, dampingFraction: 0.82)) {
            frames = built
            selectedFrameId = built.first?.id
        }
        save()
        showToast("Đã nạp \(label)")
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
        let snap = StudioWorkspaceSnapshot(
            themeId: themeId,
            globalRadius: globalRadius,
            globalBorder: globalBorder,
            globalSurface: globalSurface,
            gapStyle: gapStyle,
            frames: frames
        )
        if let data = try? JSONEncoder().encode(snap) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let snap = try? JSONDecoder().decode(StudioWorkspaceSnapshot.self, from: data) else {
            return
        }
        themeId = snap.themeId
        globalRadius = snap.globalRadius
        globalBorder = snap.globalBorder
        globalSurface = snap.globalSurface
        gapStyle = snap.gapStyle
        frames = snap.frames
    }
}

import SwiftUI
import UIKit

@MainActor
final class CanvasStore: ObservableObject {
    @Published var pages: [StudioPage] = [StudioPage(id: "pg_main", name: "Trang 1", kind: .screen, pieces: [])]
    @Published var currentPageId: String = "pg_main"
    @Published var selectedId: String? = nil
    @Published var canvasSize: CGSize = CGSize(width: 390, height: 780)
    @Published var toastText: String? = nil
    @Published var customBadges: [ZeroBadgeSpec] = []

    // Full-Screen Live Preview Runtime
    @Published var isPreviewMode: Bool = false
    @Published var previewPageId: String = "pg_main"
    @Published var previewNavStack: [String] = []
    @Published var previewSheetStack: [String] = []
    @Published var previewAltStateIds: Set<String> = []
    @Published var previewExpandedIds: Set<String> = []
    @Published var previewToggledVisibilityIds: Set<String> = []
    @Published var previewChipIndex: [String: Int] = [:]
    @Published var previewInputText: [String: String] = [:]
    @Published var previewAlert: StudioAlertPayload? = nil
    @Published var previewEnteredAt: Date = Date()

    private let storageKey = "zero_studio_v3_clean_workspace"
    private let customBadgesKey = "zero_studio_v3_custom_badges"
    private var toastTask: Task<Void, Never>? = nil

    var currentPageIndex: Int {
        pages.firstIndex(where: { $0.id == currentPageId }) ?? 0
    }

    var currentPage: StudioPage {
        pages.indices.contains(currentPageIndex) ? pages[currentPageIndex] : StudioPage(id: "pg_main", name: "Trang 1")
    }

    var screenPages: [StudioPage] {
        pages.filter { $0.kind == .screen }
    }

    var sheetPages: [StudioPage] {
        pages.filter { $0.kind == .sheet }
    }

    var pieces: [CanvasPiece] {
        get { currentPage.pieces }
        set {
            guard pages.indices.contains(currentPageIndex) else { return }
            pages[currentPageIndex].pieces = newValue
        }
    }

    var sortedPieces: [CanvasPiece] {
        pieces.sorted { $0.zIndex < $1.zIndex }
    }

    var selectedPiece: CanvasPiece? {
        guard let sid = selectedId else { return nil }
        return pieces.first(where: { $0.id == sid })
    }

    var activePreviewPage: StudioPage {
        if let p = pages.first(where: { $0.id == previewPageId }) { return p }
        return screenPages.first ?? currentPage
    }

    var activePreviewSheet: StudioPage? {
        guard let topId = previewSheetStack.last else { return nil }
        return pages.first(where: { $0.id == topId })
    }

    init() {
        load()
        loadCustomBadges()
        if pages.isEmpty {
            pages = [StudioPage(id: "pg_main", name: "Trang 1", kind: .screen, pieces: [])]
        }
        if !pages.contains(where: { $0.id == currentPageId }) {
            currentPageId = pages[0].id
        }
        previewPageId = screenPages.first?.id ?? pages[0].id
    }

    // MARK: - Preview Runtime

    func enterPreview() {
        StudioHaptics.medium()
        selectedId = nil
        dismissKeyboard()
        let startPage: String = {
            if currentPage.kind == .screen { return currentPage.id }
            return screenPages.first?.id ?? pages[0].id
        }()
        previewPageId = startPage
        previewNavStack = []
        previewSheetStack = currentPage.kind == .sheet ? [currentPage.id] : []
        previewAltStateIds = []
        previewExpandedIds = []
        previewToggledVisibilityIds = []
        previewChipIndex = [:]
        previewInputText = [:]
        previewAlert = nil
        previewEnteredAt = Date()
        withAnimation(.easeInOut(duration: 0.2)) {
            isPreviewMode = true
        }
    }

    func exitPreview() {
        StudioHaptics.light()
        dismissKeyboard()
        withAnimation(.easeInOut(duration: 0.18)) {
            isPreviewMode = false
            previewSheetStack = []
            previewNavStack = []
            previewAlert = nil
        }
    }

    func dismissTopPreviewSheet() {
        guard !previewSheetStack.isEmpty else { return }
        StudioHaptics.soft()
        withAnimation(.spring(response: 0.28, dampingFraction: 0.85)) {
            _ = previewSheetStack.popLast()
        }
    }

    func dismissPreviewAlert() {
        StudioHaptics.soft()
        withAnimation(.easeOut(duration: 0.16)) { previewAlert = nil }
    }

    func confirmPreviewAlert() {
        guard let alert = previewAlert else { return }
        StudioHaptics.medium()
        withAnimation(.easeOut(duration: 0.16)) { previewAlert = nil }
        if !alert.targetPageId.isEmpty {
            navigateToPreviewPage(alert.targetPageId)
        }
        showToast("Đã xác nhận ✓")
    }

    func navigateToPreviewPage(_ targetId: String) {
        guard let dest = pages.first(where: { $0.id == targetId }) else { return }
        if dest.kind == .sheet {
            withAnimation(.spring(response: 0.30, dampingFraction: 0.85)) {
                if previewSheetStack.last != dest.id { previewSheetStack.append(dest.id) }
            }
        } else {
            withAnimation(.easeInOut(duration: 0.22)) {
                previewSheetStack = []
                if previewPageId != dest.id {
                    previewNavStack.append(previewPageId)
                    previewPageId = dest.id
                }
            }
        }
    }

    func isPieceVisibleInPreview(_ piece: CanvasPiece) -> Bool {
        let flipped = previewToggledVisibilityIds.contains(piece.id)
        return piece.isHiddenByDefault ? flipped : !flipped
    }

    func resolvedPieceForPreview(_ piece: CanvasPiece) -> CanvasPiece {
        var p = piece
        if previewAltStateIds.contains(piece.id) {
            switch piece.pieceType {
            case .frame:
                if p.frameKind == .switchRow || p.frameKind == .compactTwoTierRow {
                    p.isToggledOn.toggle()
                }
                if let at = p.altTone { p.tone = at }
                if !p.altText.isEmpty { p.titleText = p.altText }
            case .icon:
                if !p.altSymbol.isEmpty { p.iconSymbol = p.altSymbol }
                if let at = p.altTone { p.tone = at }
            case .badge:
                if !p.altText.isEmpty {
                    p.titleText = p.altText
                    p.fxBadge?.text = p.altText
                }
                if let at = p.altTone { p.tone = at }
            }
        }
        return p
    }

    func togglePreviewAlt(_ id: String) {
        StudioHaptics.selection()
        withAnimation(.spring(response: 0.24, dampingFraction: 0.78)) {
            if previewAltStateIds.contains(id) {
                previewAltStateIds.remove(id)
            } else {
                previewAltStateIds.insert(id)
            }
        }
    }

    func togglePreviewExpanded(_ id: String) {
        StudioHaptics.light()
        withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) {
            if previewExpandedIds.contains(id) {
                previewExpandedIds.remove(id)
            } else {
                previewExpandedIds.insert(id)
            }
        }
    }

    func handlePreviewTap(_ piece: CanvasPiece) {
        guard !piece.isDisabled else { return }
        dismissKeyboard()

        let effAction: StudioTapActionType = {
            if piece.tapAction != .none { return piece.tapAction }
            if piece.pieceType == .frame && (piece.frameKind == .switchRow || piece.frameKind == .compactTwoTierRow) {
                return .toggleState
            }
            return .none
        }()

        guard effAction != .none else { return }

        switch effAction {
        case .none:
            break
        case .toggleState:
            togglePreviewAlt(piece.id)
            if !piece.actionToast.isEmpty { showToast(piece.actionToast) }
        case .navigatePage:
            StudioHaptics.light()
            navigateToPreviewPage(piece.targetPageId)
            if !piece.actionToast.isEmpty { showToast(piece.actionToast) }
        case .openSheet:
            StudioHaptics.medium()
            navigateToPreviewPage(piece.targetPageId)
            if !piece.actionToast.isEmpty { showToast(piece.actionToast) }
        case .openAlert:
            StudioHaptics.medium()
            let t = piece.altText.isEmpty ? "Xác nhận thao tác?" : piece.altText
            let m = piece.actionToast.isEmpty ? "Bạn có chắc chắn muốn thực hiện hành động này không?" : piece.actionToast
            withAnimation(.spring(response: 0.26, dampingFraction: 0.82)) {
                previewAlert = StudioAlertPayload(title: t, message: m, targetPageId: piece.targetPageId)
            }
        case .toggleVisibility:
            StudioHaptics.selection()
            withAnimation(.spring(response: 0.24, dampingFraction: 0.80)) {
                if !piece.targetPieceId.isEmpty {
                    if previewToggledVisibilityIds.contains(piece.targetPieceId) {
                        previewToggledVisibilityIds.remove(piece.targetPieceId)
                    } else {
                        previewToggledVisibilityIds.insert(piece.targetPieceId)
                    }
                }
            }
            if !piece.actionToast.isEmpty { showToast(piece.actionToast) }
        case .goBack:
            StudioHaptics.light()
            if !previewSheetStack.isEmpty {
                withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
                    _ = previewSheetStack.popLast()
                }
            } else if let prev = previewNavStack.popLast() {
                withAnimation(.easeInOut(duration: 0.22)) {
                    previewPageId = prev
                }
            }
            if !piece.actionToast.isEmpty { showToast(piece.actionToast) }
        case .showToast:
            StudioHaptics.light()
            showToast(piece.actionToast.isEmpty ? "Đã thực hiện ✓" : piece.actionToast)
        }
    }

    func dismissKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    // MARK: - Page & Sheet CRUD

    @discardableResult
    func addPage(name: String? = nil, kind: StudioPageKind = .screen, switchToIt: Bool = true) -> StudioPage {
        StudioHaptics.medium()
        let countOfKind = pages.filter { $0.kind == kind }.count + 1
        let defaultName = kind == .screen ? "Trang \(countOfKind)" : "Bảng \(countOfKind)"
        let pg = StudioPage(name: (name?.isEmpty == false ? name! : defaultName), kind: kind, sheetHeight: 360, pieces: [])
        pages.append(pg)
        if switchToIt {
            currentPageId = pg.id
            selectedId = nil
        }
        save()
        showToast("+ \(pg.name)")
        return pg
    }

    func switchEditPage(_ id: String) {
        guard pages.contains(where: { $0.id == id }) else { return }
        StudioHaptics.selection()
        currentPageId = id
        selectedId = nil
        save()
    }

    func renamePage(_ id: String, name: String) {
        guard let idx = pages.firstIndex(where: { $0.id == id }) else { return }
        let cleaned = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else { return }
        pages[idx].name = cleaned
        save()
    }

    func updateSheetHeight(_ id: String, height: Double) {
        guard let idx = pages.firstIndex(where: { $0.id == id }) else { return }
        pages[idx].sheetHeight = max(220, min(560, height))
        save()
    }

    func duplicatePage(_ id: String) {
        guard let orig = pages.first(where: { $0.id == id }) else { return }
        StudioHaptics.medium()
        var copy = orig
        copy.id = "pg_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))"
        copy.name = "\(orig.name) (2)"
        copy.pieces = orig.pieces.map { p in
            var np = p
            np.id = "pc_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))"
            return np
        }
        pages.append(copy)
        currentPageId = copy.id
        selectedId = nil
        save()
        showToast("Đã nhân đôi \(orig.name)")
    }

    func deletePage(_ id: String) {
        guard let idx = pages.firstIndex(where: { $0.id == id }) else { return }
        if pages[idx].kind == .screen && screenPages.count <= 1 {
            showToast("Cần giữ ít nhất 1 trang chính")
            return
        }
        StudioHaptics.light()
        pages.remove(at: idx)
        if currentPageId == id {
            currentPageId = pages.first?.id ?? "pg_main"
            selectedId = nil
        }
        save()
        showToast("Đã xóa trang")
    }

    // MARK: - Spawn 15 Frames, 270+ Icons, Static & FX Badges

    func addFrame(_ kind: StudioFrameKind) {
        StudioHaptics.medium()
        let cw = max(320, Double(canvasSize.width))
        let ch = currentPage.kind == .sheet ? currentPage.sheetHeight : max(580, Double(canvasSize.height))
        let sz = kind.defaultSize
        let w = min(Double(sz.width), cw - 16)
        let h = min(Double(sz.height), ch - 28)

        let step = Double(pieces.count % 6) * 14.0
        let cx = cw / 2.0
        let cy = min(ch - h / 2 - 20, max(h / 2 + 16, ch * 0.34 + step))
        let zBase = kind.defaultZLayer
        let maxSame = pieces.filter { $0.zIndex >= zBase && $0.zIndex < zBase + 80 }.map(\.zIndex).max() ?? zBase

        let defMotion: StudioMotionEffect = {
            switch kind {
            case .statusStrip2Tier, .coloredBanner: return .pulse
            case .statMetricCard: return .progressRun
            default: return .none
            }
        }()

        let p = CanvasPiece(
            pieceType: .frame,
            frameKind: kind,
            x: cx,
            y: cy,
            width: w,
            height: h,
            zIndex: maxSame + 1,
            cornerRadius: kind.defaultRadius,
            titleText: kind.defaultTitleText,
            subText: kind.defaultSubText,
            tone: kind.defaultTone,
            isToggledOn: true,
            motionEffect: defMotion
        )
        pieces.append(p)
        selectedId = p.id
        save()
        showToast("+ \(kind.title)")
    }

    func addIcon(_ preset: StudioIconPreset) {
        StudioHaptics.medium()
        let cw = max(320, Double(canvasSize.width))
        let ch = currentPage.kind == .sheet ? currentPage.sheetHeight : max(580, Double(canvasSize.height))
        let step = Double(pieces.count % 7) * 14.0
        let cx = min(cw - 28, max(28, cw / 2.0 + step - 42))
        let cy = min(ch - 28, max(28, ch * 0.38 + step - 20))
        let maxZ = pieces.map(\.zIndex).max() ?? 300

        let p = CanvasPiece(
            pieceType: .icon,
            x: cx,
            y: cy,
            width: 30,
            height: 30,
            zIndex: max(300, maxZ + 1),
            iconSymbol: preset.symbol,
            tone: preset.tone,
            motionEffect: preset.defaultMotion
        )
        pieces.append(p)
        selectedId = p.id
        save()
        showToast("+ Icon: \(preset.title)")
    }

    func addStaticBadge(_ preset: StudioBadgePreset) {
        StudioHaptics.medium()
        let cw = max(320, Double(canvasSize.width))
        let ch = currentPage.kind == .sheet ? currentPage.sheetHeight : max(580, Double(canvasSize.height))
        let step = Double(pieces.count % 7) * 14.0

        let estW: Double
        let estH: Double
        switch preset.style {
        case .counterDot:
            estW = preset.text.count <= 1 ? 20.0 : (preset.text.count == 2 ? 28.0 : 36.0)
            estH = 20.0
        case .starRating:
            estW = 112.0; estH = 26.0
        case .countdown:
            estW = 92.0; estH = 26.0
        case .strikePrice:
            estW = max(62.0, Double(preset.text.count) * 8.2 + 12.0); estH = 22.0
        default:
            estW = max(54.0, min(190.0, Double(preset.text.count) * 8.4 + (preset.style == .iconPill || preset.style == .dotPill ? 40.0 : 26.0)))
            estH = 28.0
        }

        let cx = min(cw - estW / 2 - 10, max(estW / 2 + 10, cw / 2.0 + step - 36))
        let cy = min(ch - 32, max(32, ch * 0.38 + step - 10))
        let maxZ = pieces.map(\.zIndex).max() ?? 320

        let p = CanvasPiece(
            pieceType: .badge,
            x: cx,
            y: cy,
            width: estW,
            height: estH,
            zIndex: max(320, maxZ + 1),
            titleText: preset.text,
            iconSymbol: preset.symbol,
            badgeStyle: preset.style,
            tone: preset.tone,
            motionEffect: preset.defaultMotion
        )
        pieces.append(p)
        selectedId = p.id
        save()
        showToast("+ Nhãn: \(preset.text)")
    }

    func addFxBadge(_ spec: ZeroBadgeSpec) {
        StudioHaptics.medium()
        let cw = max(320, Double(canvasSize.width))
        let ch = currentPage.kind == .sheet ? currentPage.sheetHeight : max(580, Double(canvasSize.height))
        let step = Double(pieces.count % 7) * 14.0

        let estW: Double = (spec.shape == .iconOnly) ? 34.0 : max(66.0, min(240.0, Double(spec.text.count) * 8.6 + (spec.icon.isEmpty ? 30.0 : 48.0)))
        let estH: Double = (spec.shape == .iconOnly) ? 34.0 : 28.0

        let cx = min(cw - estW / 2 - 10, max(estW / 2 + 10, cw / 2.0 + step - 36))
        let cy = min(ch - 32, max(32, ch * 0.38 + step - 10))
        let maxZ = pieces.map(\.zIndex).max() ?? 340

        let p = CanvasPiece(
            pieceType: .badge,
            x: cx,
            y: cy,
            width: estW,
            height: estH,
            zIndex: max(340, maxZ + 1),
            titleText: spec.text.isEmpty ? spec.name : spec.text,
            iconSymbol: spec.icon,
            badgeStyle: .solidPill,
            tone: .cyan,
            fxBadge: spec
        )
        pieces.append(p)
        selectedId = p.id
        save()
        showToast("+ Nhãn FX: \(spec.text.isEmpty ? spec.name : spec.text)")
    }

    // MARK: - Custom Badges (Unlimited)

    func saveCustomBadge(_ spec: ZeroBadgeSpec) {
        StudioHaptics.success()
        var saved = spec
        if saved.id.isEmpty {
            saved.id = "custom_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))"
        }
        customBadges.removeAll { $0.id == saved.id }
        customBadges.insert(saved, at: 0)
        if let data = try? JSONEncoder().encode(customBadges) {
            UserDefaults.standard.set(data, forKey: customBadgesKey)
        }
        showToast("✓ Đã lưu nhãn: \(saved.text.isEmpty ? saved.name : saved.text)")
    }

    func deleteCustomBadge(_ id: String) {
        StudioHaptics.light()
        customBadges.removeAll { $0.id == id }
        if let data = try? JSONEncoder().encode(customBadges) {
            UserDefaults.standard.set(data, forKey: customBadgesKey)
        }
        showToast("Đã xóa nhãn tự tạo")
    }

    private func loadCustomBadges() {
        if let data = UserDefaults.standard.data(forKey: customBadgesKey),
           let decoded = try? JSONDecoder().decode([ZeroBadgeSpec].self, from: data) {
            customBadges = decoded
        }
    }

    // MARK: - Piece Manipulation

    func commitPosition(id: String, dx: Double, dy: Double) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        let cw = max(320, Double(canvasSize.width))
        let ch = currentPage.kind == .sheet ? currentPage.sheetHeight : max(580, Double(canvasSize.height))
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
        let ch = currentPage.kind == .sheet ? currentPage.sheetHeight : max(580, Double(canvasSize.height))
        pieces[idx].width = max(Double(pieces[idx].minSize.width), min(cw - 4, width))
        pieces[idx].height = max(Double(pieces[idx].minSize.height), min(ch - 12, height))
        save()
    }

    func togglePieceLock(_ id: String) {
        StudioHaptics.medium()
        var nowLocked = false
        updatePiece(id) {
            $0.isLocked.toggle()
            nowLocked = $0.isLocked
        }
        showToast(nowLocked ? "🔒 Đã khóa vị trí ô này" : "🔓 Đã mở khóa kéo thả")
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
        let ch = currentPage.kind == .sheet ? currentPage.sheetHeight : max(580, Double(canvasSize.height))
        var copy = orig
        copy.id = "pc_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))"
        copy.x = min(cw - copy.width / 2 - 4, orig.x + 14)
        copy.y = min(ch - copy.height / 2 - 12, orig.y + 14)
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

    func clearCurrentPage() {
        StudioHaptics.medium()
        pieces.removeAll()
        selectedId = nil
        save()
        showToast("Đã xóa sạch trang này")
    }

    func clearAllPages() {
        StudioHaptics.medium()
        pages = [StudioPage(id: "pg_main", name: "Trang 1", kind: .screen, pieces: [])]
        currentPageId = "pg_main"
        selectedId = nil
        save()
        showToast("Đã làm trống toàn bộ")
    }

    func showToast(_ msg: String) {
        toastTask?.cancel()
        withAnimation(.easeOut(duration: 0.18)) { toastText = msg }
        toastTask = Task {
            try? await Task.sleep(nanoseconds: 1_800_000_000)
            if !Task.isCancelled {
                withAnimation(.easeOut(duration: 0.2)) { toastText = nil }
            }
        }
    }

    private func save() {
        let snap = StudioWorkspaceSnapshot(currentPageId: currentPageId, pages: pages)
        if let data = try? JSONEncoder().encode(snap) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let snap = try? JSONDecoder().decode(StudioWorkspaceSnapshot.self, from: data),
           !snap.pages.isEmpty {
            pages = snap.pages
            currentPageId = snap.currentPageId
        }
    }
}

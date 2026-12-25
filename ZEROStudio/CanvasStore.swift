import SwiftUI
import UIKit

struct PieceLinkBadge: Equatable {
    let text: String
    let icon: String
    let color: Color
    let isBroken: Bool
}

struct PageLinkEdge: Identifiable {
    let id: String
    let fromPage: StudioPage
    let piece: CanvasPiece
    let targetPage: StudioPage?
    let isBack: Bool
    let isBroken: Bool
    let actionLabel: String
}

@MainActor
final class CanvasStore: ObservableObject {
    @Published var pages: [StudioPage] = [StudioPage(id: "pg_main", name: "Trang 1", kind: .screen, pieces: [])]
    @Published var currentPageId: String = "pg_main"
    @Published var selectedId: String? = nil
    @Published var canvasSize: CGSize = CGSize(width: 390, height: 780)
    @Published var toastText: String? = nil
    @Published var customBadges: [ZeroBadgeSpec] = []
    @Published var showLinkTagsInEdit: Bool = true

    // Live 100% Precision Alignment Guides (While Dragging or Nudging)
    @Published var activeGuides: [SnapGuideLine] = []
    @Published var dragCoordLabel: String? = nil

    // 20-Step Undo History
    @Published private(set) var undoCount: Int = 0
    private var undoStack: [StudioWorkspaceSnapshot] = []
    private var guideClearTask: Task<Void, Never>? = nil

    // Full-Screen Live Preview Runtime
    @Published var isPreviewMode: Bool = false
    @Published var previewPageId: String = "pg_main"
    @Published var previewNavStack: [String] = []
    @Published var previewTransitionStack: [StudioPageTransition] = []
    @Published var previewTransition: StudioPageTransition = .slideRight
    @Published var previewIsGoingBack: Bool = false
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

    var canUndo: Bool { !undoStack.isEmpty }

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

    // MARK: - 20-Step Undo

    func recordUndoCheckpoint() {
        let snap = StudioWorkspaceSnapshot(currentPageId: currentPageId, pages: pages)
        if let last = undoStack.last, last.pages == snap.pages && last.currentPageId == snap.currentPageId {
            return
        }
        undoStack.append(snap)
        if undoStack.count > 20 {
            undoStack.removeFirst(undoStack.count - 20)
        }
        undoCount = undoStack.count
    }

    func undo() {
        guard let prev = undoStack.popLast() else { return }
        StudioHaptics.medium()
        undoCount = undoStack.count
        pages = prev.pages
        currentPageId = prev.currentPageId
        if let sid = selectedId, !pieces.contains(where: { $0.id == sid }) {
            selectedId = nil
        }
        activeGuides = []
        save()
        showToast("↩ Đã hoàn tác")
    }

    // MARK: - 100% Precision Smart Snap & Alignment Engine

    private var activeCanvasBounds: (w: Double, h: Double) {
        let cw = max(320, Double(canvasSize.width))
        let ch = currentPage.kind == .sheet ? currentPage.sheetHeight : max(580, Double(canvasSize.height))
        return (cw, ch)
    }

    func computeSnappedPosition(
        pieceId: String,
        proposedX: Double,
        proposedY: Double,
        threshold: Double = 4.5
    ) -> (x: Double, y: Double, guides: [SnapGuideLine]) {
        guard let piece = pieces.first(where: { $0.id == pieceId }) else {
            return (proposedX, proposedY, [])
        }
        let bounds = activeCanvasBounds
        let hw = piece.width / 2.0
        let hh = piece.height / 2.0

        let clampedX = max(hw, min(bounds.w - hw, proposedX))
        let clampedY = max(hh, min(bounds.h - hh, proposedY))

        let margin = 12.0
        var bestX = clampedX
        var bestDX = threshold + 1.0
        var vGuidePos: Double? = nil
        var vGuideCenter = false

        var xCandidates: [(targetX: Double, guideLine: Double, isCenter: Bool)] = [
            (bounds.w / 2.0, bounds.w / 2.0, true),
            (margin + hw, margin, false),
            (bounds.w - margin - hw, bounds.w - margin, false)
        ]

        var bestY = clampedY
        var bestDY = threshold + 1.0
        var hGuidePos: Double? = nil
        var hGuideCenter = false

        var yCandidates: [(targetY: Double, guideLine: Double, isCenter: Bool)] = [
            (bounds.h / 2.0, bounds.h / 2.0, true),
            (margin + hh, margin, false),
            (bounds.h - margin - hh, bounds.h - margin, false)
        ]

        for other in pieces where other.id != pieceId {
            let oLeft = other.x - other.width / 2.0
            let oRight = other.x + other.width / 2.0
            let oTop = other.y - other.height / 2.0
            let oBottom = other.y + other.height / 2.0

            // X alignments: center-to-center, left-to-left, right-to-right, adjacent flush
            xCandidates.append((other.x, other.x, true))
            xCandidates.append((oLeft + hw, oLeft, false))
            xCandidates.append((oRight - hw, oRight, false))
            xCandidates.append((oRight + hw, oRight, false))
            xCandidates.append((oLeft - hw, oLeft, false))

            // Y alignments: center-to-center, top-to-top, bottom-to-bottom, adjacent flush
            yCandidates.append((other.y, other.y, true))
            yCandidates.append((oTop + hh, oTop, false))
            yCandidates.append((oBottom - hh, oBottom, false))
            yCandidates.append((oBottom + hh, oBottom, false))
            yCandidates.append((oTop - hh, oTop, false))
        }

        for cand in xCandidates {
            let d = abs(clampedX - cand.targetX)
            if d <= threshold && d < bestDX {
                bestDX = d
                bestX = cand.targetX
                vGuidePos = cand.guideLine
                vGuideCenter = cand.isCenter
            }
        }

        for cand in yCandidates {
            let d = abs(clampedY - cand.targetY)
            if d <= threshold && d < bestDY {
                bestDY = d
                bestY = cand.targetY
                hGuidePos = cand.guideLine
                hGuideCenter = cand.isCenter
            }
        }

        var guides: [SnapGuideLine] = []
        if let vx = vGuidePos {
            guides.append(SnapGuideLine(id: "v_\(Int(vx * 10))", isVertical: true, position: CGFloat(vx), isCenter: vGuideCenter))
        }
        if let hy = hGuidePos {
            guides.append(SnapGuideLine(id: "h_\(Int(hy * 10))", isVertical: false, position: CGFloat(hy), isCenter: hGuideCenter))
        }

        // Round to crisp 0.5pt precision
        let rx = (bestX * 2.0).rounded() / 2.0
        let ry = (bestY * 2.0).rounded() / 2.0
        return (rx, ry, guides)
    }

    func updateLiveGuides(_ guides: [SnapGuideLine], x: Double?, y: Double?) {
        guideClearTask?.cancel()
        activeGuides = guides
        if let x = x, let y = y {
            dragCoordLabel = "X:\(formatCoord(x))  Y:\(formatCoord(y))"
        } else {
            dragCoordLabel = nil
        }
    }

    func clearLiveGuides() {
        guideClearTask?.cancel()
        activeGuides = []
        dragCoordLabel = nil
    }

    func flashMatchingGuides(for pieceId: String) {
        guard let piece = pieces.first(where: { $0.id == pieceId }) else { return }
        let snap = computeSnappedPosition(pieceId: pieceId, proposedX: piece.x, proposedY: piece.y, threshold: 0.6)
        guideClearTask?.cancel()
        activeGuides = snap.guides
        if !snap.guides.isEmpty {
            guideClearTask = Task {
                try? await Task.sleep(nanoseconds: 750_000_000)
                if !Task.isCancelled {
                    withAnimation(.easeOut(duration: 0.18)) {
                        self.activeGuides = []
                    }
                }
            }
        }
    }

    func nudgePiece(id: String, dx: Double, dy: Double, recordUndo: Bool = false) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        if pieces[idx].isLocked {
            StudioHaptics.error()
            showToast("🔒 Ô đang khóa — mở khóa trước khi dịch")
            return
        }
        if recordUndo { recordUndoCheckpoint() }
        let bounds = activeCanvasBounds
        let hw = pieces[idx].width / 2.0
        let hh = pieces[idx].height / 2.0
        let nextX = max(hw, min(bounds.w - hw, ((pieces[idx].x + dx) * 2.0).rounded() / 2.0))
        let nextY = max(hh, min(bounds.h - hh, ((pieces[idx].y + dy) * 2.0).rounded() / 2.0))
        pieces[idx].x = nextX
        pieces[idx].y = nextY
        StudioHaptics.selection()
        flashMatchingGuides(for: id)
        save()
    }

    func alignPiece(id: String, axis: StudioAlignAxis) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        if pieces[idx].isLocked {
            StudioHaptics.error()
            showToast("🔒 Ô đang khóa vị trí")
            return
        }
        recordUndoCheckpoint()
        let bounds = activeCanvasBounds
        let margin = 12.0
        let hw = pieces[idx].width / 2.0
        let hh = pieces[idx].height / 2.0

        withAnimation(.easeOut(duration: 0.14)) {
            switch axis {
            case .left:    pieces[idx].x = margin + hw
            case .centerX: pieces[idx].x = (bounds.w / 2.0 * 2.0).rounded() / 2.0
            case .right:   pieces[idx].x = bounds.w - margin - hw
            case .top:     pieces[idx].y = margin + hh
            case .centerY: pieces[idx].y = (bounds.h / 2.0 * 2.0).rounded() / 2.0
            case .bottom:  pieces[idx].y = bounds.h - margin - hh
            }
        }
        StudioHaptics.selection()
        flashMatchingGuides(for: id)
        save()
    }

    func matchCanvasWidth(id: String) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        recordUndoCheckpoint()
        let bounds = activeCanvasBounds
        let targetW = max(Double(pieces[idx].minSize.width), bounds.w - 24.0)
        withAnimation(.easeOut(duration: 0.16)) {
            pieces[idx].width = targetW
            pieces[idx].x = bounds.w / 2.0
        }
        StudioHaptics.selection()
        flashMatchingGuides(for: id)
        save()
        showToast("↔ Đã căn full chiều ngang")
    }

    private func formatCoord(_ v: Double) -> String {
        if v.truncatingRemainder(dividingBy: 1) == 0 { return "\(Int(v))" }
        return String(format: "%.1f", v)
    }

    // MARK: - Visual Page-Link Inspection & 1-Tap Linking

    func page(by id: String) -> StudioPage? {
        guard !id.isEmpty else { return nil }
        return pages.first(where: { $0.id == id })
    }

    func pieceDisplayName(_ piece: CanvasPiece) -> String {
        let raw = piece.titleText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !raw.isEmpty {
            let clean = raw.replacingOccurrences(of: "|", with: " / ").replacingOccurrences(of: "\n", with: " ")
            return clean.count > 18 ? String(clean.prefix(17)) + "…" : clean
        }
        return piece.displayTitle
    }

    func linkBadge(for piece: CanvasPiece) -> PieceLinkBadge? {
        switch piece.tapAction {
        case .none:
            return nil
        case .navigatePage:
            if let dest = page(by: piece.targetPageId) {
                return PieceLinkBadge(text: "→ \(dest.name)", icon: "arrow.right", color: ZeroTheme.green, isBroken: false)
            }
            return PieceLinkBadge(text: "⚠ Chưa chọn trang", icon: "exclamationmark.triangle.fill", color: ZeroTheme.red, isBroken: true)
        case .openSheet:
            if let dest = page(by: piece.targetPageId) {
                return PieceLinkBadge(text: "↑ \(dest.name)", icon: "arrow.up.square.fill", color: ZeroTheme.cyan, isBroken: false)
            }
            return PieceLinkBadge(text: "⚠ Chưa chọn bảng", icon: "exclamationmark.triangle.fill", color: ZeroTheme.red, isBroken: true)
        case .goBack:
            return PieceLinkBadge(text: "← Quay lại", icon: "chevron.left", color: ZeroTheme.amber, isBroken: false)
        case .toggleState:
            return PieceLinkBadge(text: "⇄ Đổi", icon: "arrow.2.squarepath", color: ZeroTheme.purple, isBroken: false)
        case .toggleVisibility:
            if let t = pieces.first(where: { $0.id == piece.targetPieceId }) {
                return PieceLinkBadge(text: "Hiện/Ẩn \(pieceDisplayName(t))", icon: "eye.fill", color: ZeroTheme.cyan, isBroken: false)
            }
            return PieceLinkBadge(text: "Hiện/Ẩn ô", icon: "eye.fill", color: ZeroTheme.cyan, isBroken: false)
        case .openAlert:
            return PieceLinkBadge(text: "Hộp thoại", icon: "exclamationmark.bubble.fill", color: ZeroTheme.amber, isBroken: false)
        case .showToast:
            return PieceLinkBadge(text: "Thông báo", icon: "bell.fill", color: ZeroTheme.cyan, isBroken: false)
        }
    }

    func outgoingNavEdges(from page: StudioPage) -> [PageLinkEdge] {
        var result: [PageLinkEdge] = []
        for p in page.pieces {
            switch p.tapAction {
            case .navigatePage:
                let dest = self.page(by: p.targetPageId)
                result.append(PageLinkEdge(
                    id: "\(page.id)_\(p.id)",
                    fromPage: page,
                    piece: p,
                    targetPage: dest,
                    isBack: false,
                    isBroken: dest == nil,
                    actionLabel: dest != nil ? "→ \(dest!.name)" : "⚠ Trang đã xóa"
                ))
            case .openSheet:
                let dest = self.page(by: p.targetPageId)
                result.append(PageLinkEdge(
                    id: "\(page.id)_\(p.id)",
                    fromPage: page,
                    piece: p,
                    targetPage: dest,
                    isBack: false,
                    isBroken: dest == nil,
                    actionLabel: dest != nil ? "↑ \(dest!.name)" : "⚠ Bảng đã xóa"
                ))
            case .goBack:
                result.append(PageLinkEdge(
                    id: "\(page.id)_\(p.id)",
                    fromPage: page,
                    piece: p,
                    targetPage: nil,
                    isBack: true,
                    isBroken: false,
                    actionLabel: "← Quay lại"
                ))
            default:
                break
            }
        }
        return result
    }

    func incomingNavEdges(to pageId: String) -> [PageLinkEdge] {
        var result: [PageLinkEdge] = []
        for pg in pages where pg.id != pageId {
            for p in pg.pieces {
                if (p.tapAction == .navigatePage || p.tapAction == .openSheet) && p.targetPageId == pageId {
                    result.append(PageLinkEdge(
                        id: "in_\(pg.id)_\(p.id)",
                        fromPage: pg,
                        piece: p,
                        targetPage: page(by: pageId),
                        isBack: false,
                        isBroken: false,
                        actionLabel: pg.name
                    ))
                }
            }
        }
        return result
    }

    var allNavigationEdges: [PageLinkEdge] {
        pages.flatMap { outgoingNavEdges(from: $0) }
    }

    func linkPiece(_ pieceId: String, toPage dest: StudioPage) {
        recordUndoCheckpoint()
        StudioHaptics.success()
        updatePiece(pieceId) {
            $0.tapAction = (dest.kind == .sheet) ? .openSheet : .navigatePage
            $0.targetPageId = dest.id
        }
        showToast("✓ Đã nối → \(dest.name)")
    }

    func createAndLinkPage(from pieceId: String, kind: StudioPageKind, jumpToNewPage: Bool = true) {
        recordUndoCheckpoint()
        StudioHaptics.success()
        let countOfKind = pages.filter { $0.kind == kind }.count + 1
        let defaultName = kind == .screen ? "Trang \(countOfKind)" : "Bảng \(countOfKind)"
        let newPg = StudioPage(name: defaultName, kind: kind, sheetHeight: 360, pieces: [])
        pages.append(newPg)

        if let idx = pieces.firstIndex(where: { $0.id == pieceId }) {
            pieces[idx].tapAction = (kind == .sheet) ? .openSheet : .navigatePage
            pieces[idx].targetPageId = newPg.id
        }

        if jumpToNewPage {
            currentPageId = newPg.id
            selectedId = nil
            showToast("✓ Đã nối → \(newPg.name) · Đang sửa \(newPg.name)")
        } else {
            showToast("✓ Đã tạo & nối → \(newPg.name)")
        }
        save()
    }

    func unlinkPiece(_ pieceId: String) {
        recordUndoCheckpoint()
        StudioHaptics.light()
        updatePiece(pieceId) {
            $0.tapAction = .none
            $0.targetPageId = ""
            $0.targetPieceId = ""
            $0.actionToast = ""
        }
        showToast("Đã hủy nối")
    }

    func unlinkPieceOnAnyPage(pageId: String, pieceId: String) {
        guard let pgIdx = pages.firstIndex(where: { $0.id == pageId }),
              let pIdx = pages[pgIdx].pieces.firstIndex(where: { $0.id == pieceId }) else { return }
        recordUndoCheckpoint()
        StudioHaptics.light()
        pages[pgIdx].pieces[pIdx].tapAction = .none
        pages[pgIdx].pieces[pIdx].targetPageId = ""
        save()
        showToast("Đã gỡ liên kết")
    }

    // MARK: - Preview Runtime

    func enterPreview() {
        StudioHaptics.medium()
        selectedId = nil
        clearLiveGuides()
        dismissKeyboard()
        let startPage: String = {
            if currentPage.kind == .screen { return currentPage.id }
            return screenPages.first?.id ?? pages[0].id
        }()
        previewPageId = startPage
        previewNavStack = []
        previewTransitionStack = []
        previewTransition = .slideRight
        previewIsGoingBack = false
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

    func navigateToPreviewPage(_ targetId: String, transition: StudioPageTransition = .slideRight) {
        guard let dest = pages.first(where: { $0.id == targetId }) else { return }
        if dest.kind == .sheet {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
                if previewSheetStack.last != dest.id { previewSheetStack.append(dest.id) }
            }
        } else {
            previewTransition = transition
            previewIsGoingBack = false
            withAnimation(.spring(response: 0.34, dampingFraction: 0.86)) {
                previewSheetStack = []
                if previewPageId != dest.id {
                    previewNavStack.append(previewPageId)
                    previewTransitionStack.append(transition)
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
            case .text:
                if !p.altText.isEmpty { p.titleText = p.altText }
                if let at = p.altTone { p.tone = at }
            case .widget:
                p.isToggledOn.toggle()
                if !p.altText.isEmpty { p.titleText = p.altText }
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
            if piece.pieceType == .widget {
                return .toggleState
            }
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
            navigateToPreviewPage(piece.targetPageId, transition: piece.transitionStyle)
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
                withAnimation(.spring(response: 0.30, dampingFraction: 0.86)) {
                    _ = previewSheetStack.popLast()
                }
            } else if let prev = previewNavStack.popLast() {
                let lastTrans = previewTransitionStack.popLast() ?? .slideRight
                previewTransition = lastTrans
                previewIsGoingBack = true
                withAnimation(.spring(response: 0.34, dampingFraction: 0.86)) {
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
        recordUndoCheckpoint()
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
        clearLiveGuides()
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
        recordUndoCheckpoint()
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
        recordUndoCheckpoint()
        StudioHaptics.light()
        pages.remove(at: idx)
        if currentPageId == id {
            currentPageId = pages.first?.id ?? "pg_main"
            selectedId = nil
        }
        save()
        showToast("Đã xóa trang")
    }

    // MARK: - Spawn Text, 15 Frames, 270+ Icons, Static & FX Badges

    @discardableResult
    func addText(initialText: String = "Tiêu đề mới") -> String {
        recordUndoCheckpoint()
        StudioHaptics.medium()
        let bounds = activeCanvasBounds
        let step = Double(pieces.count % 6) * 14.0
        let w = min(220.0, bounds.w - 32.0)
        let h = 28.0
        let cx = bounds.w / 2.0
        let cy = min(bounds.h - 40, max(40, bounds.h * 0.34 + step))
        let maxZ = pieces.map(\.zIndex).max() ?? 340

        let p = CanvasPiece(
            pieceType: .text,
            x: cx,
            y: cy,
            width: w,
            height: h,
            zIndex: max(350, maxZ + 1),
            titleText: initialText,
            tone: .onColor,
            fontSize: 15,
            isBoldText: true,
            textAlign: .leading,
            useMonoFont: true
        )
        pieces.append(p)
        selectedId = p.id
        save()
        showToast("+ Text · Chạm Sửa để gõ chữ")
        return p.id
    }


    func addWidget(_ kind: StudioWidgetKind) {
        recordUndoCheckpoint()
        StudioHaptics.medium()
        let bounds = activeCanvasBounds
        let sz = kind.defaultSize
        let w = min(Double(sz.width), bounds.w - 20)
        let h = min(Double(sz.height), bounds.h - 28)
        let step = Double(pieces.count % 7) * 14.0
        let cx = bounds.w / 2.0
        let cy = min(bounds.h - h / 2 - 20, max(h / 2 + 20, bounds.h * 0.36 + step))
        let maxZ = pieces.map(\.zIndex).max() ?? 340

        let p = CanvasPiece(
            pieceType: .widget,
            widgetKind: kind,
            x: cx,
            y: cy,
            width: w,
            height: h,
            zIndex: max(360, maxZ + 1),
            titleText: kind.defaultTitleText,
            tone: kind.defaultTone,
            isToggledOn: true
        )
        pieces.append(p)
        selectedId = p.id
        save()
        showToast("+ \(kind.title)")
    }

    func addFrame(_ kind: StudioFrameKind) {
        recordUndoCheckpoint()
        StudioHaptics.medium()
        let bounds = activeCanvasBounds
        let sz = kind.defaultSize
        let w = min(Double(sz.width), bounds.w - 16)
        let h = min(Double(sz.height), bounds.h - 28)

        let step = Double(pieces.count % 6) * 14.0
        let cx = bounds.w / 2.0
        let cy = min(bounds.h - h / 2 - 20, max(h / 2 + 16, bounds.h * 0.34 + step))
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
        recordUndoCheckpoint()
        StudioHaptics.medium()
        let bounds = activeCanvasBounds
        let step = Double(pieces.count % 7) * 14.0
        let cx = min(bounds.w - 28, max(28, bounds.w / 2.0 + step - 42))
        let cy = min(bounds.h - 28, max(28, bounds.h * 0.38 + step - 20))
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
        recordUndoCheckpoint()
        StudioHaptics.medium()
        let bounds = activeCanvasBounds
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

        let cx = min(bounds.w - estW / 2 - 10, max(estW / 2 + 10, bounds.w / 2.0 + step - 36))
        let cy = min(bounds.h - 32, max(32, bounds.h * 0.38 + step - 10))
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
        recordUndoCheckpoint()
        StudioHaptics.medium()
        let bounds = activeCanvasBounds
        let step = Double(pieces.count % 7) * 14.0

        let estW: Double = (spec.shape == .iconOnly) ? 34.0 : max(66.0, min(240.0, Double(spec.text.count) * 8.6 + (spec.icon.isEmpty ? 30.0 : 48.0)))
        let estH: Double = (spec.shape == .iconOnly) ? 34.0 : 28.0

        let cx = min(bounds.w - estW / 2 - 10, max(estW / 2 + 10, bounds.w / 2.0 + step - 36))
        let cy = min(bounds.h - 32, max(32, bounds.h * 0.38 + step - 10))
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

    func commitExactPosition(id: String, x: Double, y: Double) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        recordUndoCheckpoint()
        let bounds = activeCanvasBounds
        let hw = pieces[idx].width / 2
        let hh = pieces[idx].height / 2
        pieces[idx].x = max(hw, min(bounds.w - hw, x))
        pieces[idx].y = max(hh, min(bounds.h - hh, y))
        clearLiveGuides()
        save()
    }

    func updatePiece(_ id: String, mutate: (inout CanvasPiece) -> Void) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        mutate(&pieces[idx])
        save()
    }

    func setSize(id: String, width: Double, height: Double) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        let bounds = activeCanvasBounds
        pieces[idx].width = max(Double(pieces[idx].minSize.width), min(bounds.w - 4, width))
        pieces[idx].height = max(Double(pieces[idx].minSize.height), min(bounds.h - 12, height))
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
        recordUndoCheckpoint()
        StudioHaptics.medium()
        let bounds = activeCanvasBounds
        var copy = orig
        copy.id = "pc_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))"
        copy.x = min(bounds.w - copy.width / 2 - 4, orig.x + 14)
        copy.y = min(bounds.h - copy.height / 2 - 12, orig.y + 14)
        copy.zIndex = (pieces.map(\.zIndex).max() ?? 200) + 1
        pieces.append(copy)
        selectedId = copy.id
        save()
        showToast("Đã nhân đôi")
    }

    func delete(_ id: String) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        recordUndoCheckpoint()
        StudioHaptics.light()
        pieces.remove(at: idx)
        if selectedId == id { selectedId = nil }
        clearLiveGuides()
        save()
    }

    func clearCurrentPage() {
        recordUndoCheckpoint()
        StudioHaptics.medium()
        pieces.removeAll()
        selectedId = nil
        clearLiveGuides()
        save()
        showToast("Đã xóa sạch trang này")
    }

    func clearAllPages() {
        recordUndoCheckpoint()
        StudioHaptics.medium()
        pages = [StudioPage(id: "pg_main", name: "Trang 1", kind: .screen, pieces: [])]
        currentPageId = "pg_main"
        selectedId = nil
        clearLiveGuides()
        save()
        showToast("Đã làm trống toàn bộ")
    }

    func showToast(_ msg: String) {
        toastTask?.cancel()
        withAnimation(.easeOut(duration: 0.18)) { toastText = msg }
        toastTask = Task {
            try? await Task.sleep(nanoseconds: 2_000_000_000)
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

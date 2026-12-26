import SwiftUI
import UIKit

struct PageNavStep: Equatable {
    let pageId: String
    let effect: StudioPageEffect
}

struct SiblingExpandEffect: Equatable {
    var offsetY: CGFloat = 0
    var heightDelta: CGFloat = 0
    var opacity: Double = 1.0
    var pushOffsetY: CGFloat = 0
    var shrinkTop: CGFloat = 0
    var shrinkBot: CGFloat = 0
}

struct SelectionBarChip: Identifiable, Equatable {
    let id: String
    let label: String
    let isParent: Bool
    let isSelected: Bool
    let tone: StudioSemanticTone
}

private struct MigratedTabV4: Codable {
    var id: String
    var name: String
    var pieces: [CanvasPiece]
}

private struct MigratedWorkspaceV4: Codable {
    var rootTabId: String
    var tabs: [MigratedTabV4]
}

@MainActor
final class CanvasStore: ObservableObject {
    @Published var pieces: [CanvasPiece] = []
    @Published var innerPages: [StudioInnerPage] = []
    @Published var screenConfig: StudioScreenConfig = StudioScreenConfig()

    // Per-container in-frame page navigation stacks (outer frame & canvas stay 100% fixed!)
    @Published var containerNavStacks: [String: [PageNavStep]] = [:]
    @Published var containerLastTransition: [String: (effect: StudioPageEffect, isBack: Bool)] = [:]
    private var navContainerOrder: [String] = []

    @Published var selectedId: String? = nil
    @Published var canvasSize: CGSize = CGSize(width: 390, height: 780)
    @Published var toastText: String? = nil
    @Published var customBadges: [ZeroBadgeSpec] = []
    @Published var spawnEmptyShellByDefault: Bool = true
    @Published var isFullscreenPreview: Bool = false

    // Live interactive runtime states
    @Published var liveExpandedIds: Set<String> = []
    @Published var liveForceExpandedIds: Set<String> = []
    @Published var liveHiddenPieceIds: Set<String> = []
    @Published var liveChipIndex: [String: Int] = [:]
    @Published var liveLiquidPulseIds: Set<String> = []
    @Published var liveLiquidLensX: [String: CGFloat] = [:]
    @Published var liveLiquidLensRadius: [String: CGFloat] = [:]
    @Published var liveShakeCounts: [String: Int] = [:]
    @Published var liveErrorFlashIds: Set<String> = []
    @Published var liveTabFeedbackSeq: [String: Int] = [:]
    @Published var liveTabToggledKeys: Set<String> = []
    @Published var liveTabCounters: [String: Int] = [:]
    @Published var liveInputText: [String: String] = [:]
    @Published var liveClockSeed: Date = Date()

    // Liquid Tab Bar Page & Overlay Navigation States
    @Published var activeTabPageId: String? = nil
    @Published var activeTabPageBarId: String? = nil
    @Published var activeTabPageTitle: String = ""
    @Published var activeTabPageEffect: StudioPageEffect = .fade
    @Published var activeOverlay: StudioTabOverlay? = nil
    @Published var liveTopBanner: StudioTopBannerPayload? = nil

    // 20-step Undo
    private var undoStack: [StudioWorkspaceV5] = []
    var canUndo: Bool { !undoStack.isEmpty }

    private let storageKey = "zero_studio_v4_3_workspace"
    private let legacyV41Key = "zero_studio_v4_1_workspace"
    private let legacyV40Key = "zero_studio_v4_minimal_canvas"
    private let customBadgesKey = "zero_studio_v3_custom_badges"

    private var toastTask: Task<Void, Never>? = nil
    private var saveTask: Task<Void, Never>? = nil
    private var lastUndoCoalesceAt: TimeInterval = 0

    init() {
        load()
        loadCustomBadges()
    }

    // MARK: - Basic Lookups

    var selectedPiece: CanvasPiece? {
        guard let sid = selectedId else { return nil }
        return pieces.first(where: { $0.id == sid })
    }

    func piece(by id: String) -> CanvasPiece? {
        pieces.first(where: { $0.id == id })
    }

    var topLevelPieces: [CanvasPiece] {
        pieces
            .filter { $0.parentId == nil && $0.pageId == nil }
            .sorted { $0.zIndex < $1.zIndex }
    }

    var pinnedLiquidBars: [CanvasPiece] {
        pieces
            .filter { $0.parentId == nil && $0.pageId == nil && $0.pieceType == .frame && $0.frameKind == .liquidTabBar }
            .sorted { $0.zIndex < $1.zIndex }
    }

    var activeMainPagePieces: [CanvasPiece] {
        let curPg = activeTabPageId
        return pieces
            .filter { p in
                guard p.parentId == nil else { return false }
                if p.pageId == nil && p.pieceType == .frame && p.frameKind == .liquidTabBar {
                    return false
                }
                return p.pageId == curPg
            }
            .sorted { $0.zIndex < $1.zIndex }
    }

    var activeOverlayPieces: [CanvasPiece] {
        guard let ov = activeOverlay else { return [] }
        return pieces
            .filter { $0.parentId == nil && $0.pageId == ov.pageId }
            .sorted { $0.zIndex < $1.zIndex }
    }

    func overlayBoxSize(for kind: StudioTabOverlayKind, customSize: CGSize? = nil) -> CGSize {
        switch kind {
        case .bottomSheet:
            return CGSize(width: boundsW, height: min(460.0, max(280.0, boundsH * 0.56)))
        case .dialog:
            return CGSize(width: min(334.0, max(240.0, boundsW - 36.0)), height: min(340.0, max(220.0, boundsH * 0.44)))
        case .sideDrawer:
            return CGSize(width: min(296.0, max(220.0, boundsW * 0.76)), height: boundsH)
        case .popoverMenu:
            return CGSize(width: min(264.0, max(196.0, boundsW - 44.0)), height: min(256.0, max(172.0, boundsH * 0.32)))
        case .morphMenu:
            let w = customSize.map { Double($0.width) } ?? 238.0
            let h = customSize.map { Double($0.height) } ?? 224.0
            return CGSize(
                width: min(boundsW - 28.0, max(156.0, w)),
                height: min(boundsH - 140.0, max(120.0, h))
            )
        }
    }

    func overlayBoxSize(for overlay: StudioTabOverlay) -> CGSize {
        overlayBoxSize(for: overlay.kind, customSize: overlay.customSize)
    }

    var isEditingTabScope: Bool {
        activeOverlay != nil || activeTabPageId != nil
    }

    func exitTabScope() {
        StudioHaptics.light()
        withAnimation(.spring(response: 0.30, dampingFraction: 0.86)) {
            if activeOverlay != nil {
                activeOverlay = nil
                selectedId = nil
            } else if activeTabPageId != nil {
                activeTabPageId = nil
                activeTabPageBarId = nil
                activeTabPageTitle = ""
                selectedId = nil
            }
        }
    }


    // MARK: - Default Phone Screen Scroll & Edge Fade ("Màn hình điện thoại mặc định")

    var effectiveMainScrollHeight: CGFloat {
        let baseH = max(420.0, boundsH)
        guard screenConfig.scrollEnabled else { return CGFloat(baseH) }
        let items = activeMainPagePieces
        let maxBottom = items.map { $0.y + $0.height / 2.0 + 110.0 }.max() ?? (baseH + 140.0)
        let manual = screenConfig.scrollHeight > 0 ? screenConfig.scrollHeight : (baseH + 160.0)
        return CGFloat(max(baseH + 120.0, max(manual, maxBottom)))
    }

    func updateScreenConfig(_ mutate: (inout StudioScreenConfig) -> Void) {
        recordCoalescedUndoCheckpoint()
        mutate(&screenConfig)
        scheduleSave()
    }

    func extendMainScrollHeight(delta: Double = 180) {
        recordUndoCheckpoint()
        StudioHaptics.selection()
        screenConfig.scrollEnabled = true
        let cur = max(Double(effectiveMainScrollHeight), boundsH + 120.0)
        screenConfig.scrollHeight = cur + delta
        save()
        showToast("+ Dài màn hình (\(Int(screenConfig.scrollHeight))pt)")
    }

    func resetMainScrollHeight() {
        recordUndoCheckpoint()
        StudioHaptics.light()
        screenConfig.scrollHeight = 0
        save()
        showToast("Đã đặt lại độ dài màn hình tự động")
    }

    func currentPageId(for containerId: String) -> String? {
        containerNavStacks[containerId]?.last?.pageId
    }

    func isContainerOnSubPage(_ containerId: String) -> Bool {
        !(containerNavStacks[containerId]?.isEmpty ?? true)
    }

    var activeOpenContainerId: String? {
        if let sel = selectedPiece {
            if sel.pieceType == .frame && sel.frameRole == .scrollParent && isContainerOnSubPage(sel.id) {
                return sel.id
            }
            if let pid = sel.parentId, isContainerOnSubPage(pid) {
                return pid
            }
        }
        for cid in navContainerOrder.reversed() {
            if isContainerOnSubPage(cid) {
                return cid
            }
        }
        return containerNavStacks.first(where: { !$0.value.isEmpty })?.key
    }

    var canGoBackInAnyContainer: Bool {
        activeOpenContainerId != nil
    }

    func pageName(for pageId: String) -> String {
        innerPages.first(where: { $0.id == pageId })?.name ?? "Trang con"
    }

    func renameInnerPage(_ pageId: String, to newName: String) {
        guard let idx = innerPages.firstIndex(where: { $0.id == pageId }) else { return }
        recordCoalescedUndoCheckpoint()
        innerPages[idx].name = newName
        scheduleSave()
    }

    func visibleChildren(of containerId: String) -> [CanvasPiece] {
        let curPage = currentPageId(for: containerId)
        return pieces
            .filter { $0.parentId == containerId && $0.pageId == curPage }
            .sorted { $0.zIndex < $1.zIndex }
    }

    func isExpandHost(_ p: CanvasPiece) -> Bool {
        p.pieceType == .frame && p.frameRole != .scrollParent && (p.touchMode == .expand || liveForceExpandedIds.contains(p.id))
    }

    func expandChildren(of frameId: String) -> [CanvasPiece] {
        pieces
            .filter { $0.parentId == frameId }
            .sorted { $0.zIndex < $1.zIndex }
    }

    func expandHostFrame(for pieceId: String) -> CanvasPiece? {
        guard let p = piece(by: pieceId) else { return nil }
        if isExpandHost(p) { return p }
        if let pid = p.parentId, let parent = piece(by: pid), isExpandHost(parent) {
            return parent
        }
        return nil
    }

    func effectiveVisualSize(of p: CanvasPiece) -> CGSize {
        let expanded = isExpandHost(p) && liveExpandedIds.contains(p.id)
        let w: Double
        if expanded && p.expandDirection == .zoom {
            let maxW: Double
            if let pid = p.parentId, let parent = piece(by: pid) {
                maxW = parent.width - 8.0
            } else if let ov = activeOverlay, p.pageId == ov.pageId {
                maxW = Double(overlayBoxSize(for: ov).width) - 16.0
            } else {
                maxW = boundsW - 16.0
            }
            w = min(maxW, p.width + 24.0)
        } else {
            w = p.width
        }
        let h = expanded ? p.effectiveExpandHeight : p.height
        return CGSize(width: w, height: h)
    }

    func visualFrameRect(of p: CanvasPiece) -> CGRect {
        let sz = effectiveVisualSize(of: p)
        let expanded = isExpandHost(p) && liveExpandedIds.contains(p.id)
        var centerY = p.y
        if expanded {
            let delta = max(0.0, Double(sz.height) - p.height)
            switch p.expandDirection {
            case .down: centerY += delta / 2.0
            case .up:   centerY -= delta / 2.0
            case .zoom: break
            }
        }
        return CGRect(
            x: p.x - Double(sz.width) / 2.0,
            y: centerY - Double(sz.height) / 2.0,
            width: Double(sz.width),
            height: Double(sz.height)
        )
    }

    func effectiveScrollContentHeight(for parent: CanvasPiece, preloadedKids: [CanvasPiece]? = nil) -> CGFloat {
        let kids = preloadedKids ?? visibleChildren(of: parent.id)
        let hasExpandedChild = !liveExpandedIds.isEmpty && kids.contains(where: { liveExpandedIds.contains($0.id) })

        let maxBottom: Double
        if !hasExpandedChild {
            var mb: Double = 0
            for k in kids {
                let b = k.y + k.height / 2.0
                if b > mb { mb = b }
            }
            maxBottom = mb
        } else {
            var mb: Double = 0
            for k in kids {
                let sib = siblingExpandEffect(for: k)
                let isKExp = (k.touchMode == .expand || liveForceExpandedIds.contains(k.id)) && liveExpandedIds.contains(k.id)
                let baseH = isKExp ? k.effectiveExpandHeight : k.height
                let effH = max(4.0, baseH + Double(sib.heightDelta))
                let selfExtra: Double = {
                    guard isKExp else { return 0 }
                    let d = max(0, k.effectiveExpandHeight - k.height)
                    switch k.expandDirection {
                    case .down: return d / 2.0
                    case .up:   return -d / 2.0
                    case .zoom: return 0
                    }
                }()
                let b = k.y + selfExtra + Double(sib.offsetY) + effH / 2.0
                if b > mb { mb = b }
            }
            maxBottom = mb
        }
        let autoH = max(parent.height + 64.0, maxBottom + 56.0)
        return CGFloat(max(autoH, parent.scrollContentHeight))
    }

    /// Tính độ dịch chuyển (Đẩy tụt) hoặc độ co (Ép co) mượt mà khi khung cùng tầng phía trên/dưới đang bung ra.
    /// Zero-allocation O(N) scan: chỉ duyệt các phần tử đang nằm trong liveExpandedIds cùng tầng.
    func siblingExpandEffect(for target: CanvasPiece) -> SiblingExpandEffect {
        guard !liveExpandedIds.isEmpty else { return SiblingExpandEffect() }

        let tLeft = target.x - target.width / 2.0
        let tRight = target.x + target.width / 2.0
        let tTop = target.y - target.height / 2.0
        let tBottom = target.y + target.height / 2.0

        var pushFromAbove: Double = 0
        var pushFromBelow: Double = 0
        var shrinkFromAbove: Double = 0
        var shrinkFromBelow: Double = 0
        var matchedAny = false

        for e in pieces {
            guard liveExpandedIds.contains(e.id),
                  e.id != target.id,
                  e.parentId == target.parentId,
                  e.pageId == target.pageId,
                  (e.touchMode == .expand || liveForceExpandedIds.contains(e.id)),
                  e.expandPushMode != .none else { continue }

            let eLeft = e.x - e.width / 2.0
            let eRight = e.x + e.width / 2.0
            let overlapX = min(eRight, tRight) - max(eLeft, tLeft)
            if overlapX <= 8.0 { continue }

            let eTop = e.y - e.height / 2.0
            let eBottom = e.y + e.height / 2.0
            let delta = max(0.0, e.effectiveExpandHeight - e.height)
            if delta <= 0.5 { continue }

            let isBelow = (tTop >= eBottom - 18.0) && (target.y > e.y)
            let isAbove = (tBottom <= eTop + 18.0) && (target.y < e.y)

            switch e.expandDirection {
            case .down:
                if isBelow {
                    matchedAny = true
                    if e.expandPushMode == .push { pushFromAbove += delta }
                    else if e.expandPushMode == .shrink { shrinkFromAbove += delta }
                }
            case .up:
                if isAbove {
                    matchedAny = true
                    if e.expandPushMode == .push { pushFromBelow += delta }
                    else if e.expandPushMode == .shrink { shrinkFromBelow += delta }
                }
            case .zoom:
                let half = delta / 2.0
                if isBelow {
                    matchedAny = true
                    if e.expandPushMode == .push { pushFromAbove += half }
                    else if e.expandPushMode == .shrink { shrinkFromAbove += half }
                } else if isAbove {
                    matchedAny = true
                    if e.expandPushMode == .push { pushFromBelow += half }
                    else if e.expandPushMode == .shrink { shrinkFromBelow += half }
                }
            }
        }

        if !matchedAny { return SiblingExpandEffect() }

        let minKeepH = min(target.height, 4.0)
        let maxTotalShrink = max(0.0, target.height - minKeepH)
        let shrinkTop = min(maxTotalShrink, shrinkFromAbove)
        let shrinkBot = min(max(0.0, maxTotalShrink - shrinkTop), shrinkFromBelow)
        let newHeight = max(minKeepH, target.height - shrinkTop - shrinkBot)

        let pushOffsetY = CGFloat(((pushFromAbove - pushFromBelow) * 2.0).rounded() / 2.0)
        let shrinkTopCG = CGFloat((shrinkTop * 2.0).rounded() / 2.0)
        let shrinkBotCG = CGFloat((shrinkBot * 2.0).rounded() / 2.0)
        let offsetY = CGFloat(((pushFromAbove - pushFromBelow + (shrinkTop - shrinkBot) / 2.0) * 2.0).rounded() / 2.0)
        let heightDelta = CGFloat(((newHeight - target.height) * 2.0).rounded() / 2.0)

        var opacity = 1.0
        if (shrinkTop + shrinkBot) > 0.5 && newHeight < 36.0 {
            opacity = max(0.0, min(1.0, (newHeight - 8.0) / 28.0))
        }

        return SiblingExpandEffect(
            offsetY: offsetY,
            heightDelta: heightDelta,
            opacity: opacity,
            pushOffsetY: pushOffsetY,
            shrinkTop: shrinkTopCG,
            shrinkBot: shrinkBotCG
        )
    }

    func pieceDisplayName(_ piece: CanvasPiece) -> String {
        let raw = piece.titleText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !raw.isEmpty {
            let clean = raw.replacingOccurrences(of: "|", with: " / ").replacingOccurrences(of: "\n", with: " ")
            return clean.count > 14 ? String(clean.prefix(13)) + "…" : clean
        }
        if piece.touchMode == .openPage && !piece.targetPageId.isEmpty {
            return pageName(for: piece.targetPageId)
        }
        if piece.touchMode == .goBack {
            return "Quay lại"
        }
        return piece.displayTitle
    }

    // MARK: - Child Picker Strip Under Toolbar

    func selectionBarChips(for selected: CanvasPiece) -> [SelectionBarChip] {
        if let pid = selected.parentId, let parent = piece(by: pid) {
            let isExpHost = isExpandHost(parent)
            let kids = isExpHost ? expandChildren(of: pid) : visibleChildren(of: pid)
            var out: [SelectionBarChip] = [
                SelectionBarChip(id: parent.id, label: isExpHost ? "Khung bung" : "Khung mẹ", isParent: true, isSelected: false, tone: parent.tone)
            ]
            out.append(contentsOf: kids.map { k in
                SelectionBarChip(id: k.id, label: pieceDisplayName(k), isParent: false, isSelected: k.id == selected.id, tone: k.tone)
            })
            return out
        }

        if isExpandHost(selected) {
            let kids = expandChildren(of: selected.id)
            if !kids.isEmpty {
                var out: [SelectionBarChip] = [
                    SelectionBarChip(id: selected.id, label: "Khung bung", isParent: true, isSelected: true, tone: selected.tone)
                ]
                out.append(contentsOf: kids.map { k in
                    SelectionBarChip(id: k.id, label: pieceDisplayName(k), isParent: false, isSelected: false, tone: k.tone)
                })
                return out
            }
        }

        if selected.pieceType == .frame && selected.frameRole == .scrollParent {
            let kids = visibleChildren(of: selected.id)
            guard !kids.isEmpty else { return [] }
            var out: [SelectionBarChip] = [
                SelectionBarChip(id: selected.id, label: "Khung mẹ", isParent: true, isSelected: true, tone: selected.tone)
            ]
            out.append(contentsOf: kids.map { k in
                SelectionBarChip(id: k.id, label: pieceDisplayName(k), isParent: false, isSelected: false, tone: k.tone)
            })
            return out
        }

        if selected.pieceType == .frame {
            let contained = spatiallyContainedPieces(inside: selected)
            if !contained.isEmpty {
                var out: [SelectionBarChip] = [
                    SelectionBarChip(id: selected.id, label: "Khung", isParent: true, isSelected: true, tone: selected.tone)
                ]
                out.append(contentsOf: contained.map { k in
                    SelectionBarChip(id: k.id, label: pieceDisplayName(k), isParent: false, isSelected: false, tone: k.tone)
                })
                return out
            }
        }

        if let container = enclosingFrame(for: selected) {
            let siblings = spatiallyContainedPieces(inside: container)
            var out: [SelectionBarChip] = [
                SelectionBarChip(id: container.id, label: pieceDisplayName(container), isParent: true, isSelected: false, tone: container.tone)
            ]
            out.append(contentsOf: siblings.map { k in
                SelectionBarChip(id: k.id, label: pieceDisplayName(k), isParent: false, isSelected: k.id == selected.id, tone: k.tone)
            })
            return out
        }

        return []
    }

    func rectOf(_ p: CanvasPiece) -> CGRect {
        CGRect(x: p.x - p.width / 2.0, y: p.y - p.height / 2.0, width: p.width, height: p.height)
    }

    func spatiallyContainedPieces(inside frame: CanvasPiece) -> [CanvasPiece] {
        let fRect = rectOf(frame).insetBy(dx: -4, dy: -4)
        let fArea = frame.width * frame.height
        return pieces
            .filter { other in
                other.id != frame.id &&
                other.parentId == nil &&
                other.zIndex >= frame.zIndex &&
                (other.width * other.height) < fArea * 0.96 &&
                fRect.contains(CGPoint(x: other.x, y: other.y))
            }
            .sorted { $0.zIndex < $1.zIndex }
    }

    func enclosingFrame(for item: CanvasPiece) -> CanvasPiece? {
        guard item.parentId == nil else { return nil }
        let pt = CGPoint(x: item.x, y: item.y)
        let itemArea = item.width * item.height
        return pieces
            .filter { cand in
                cand.id != item.id &&
                cand.parentId == nil &&
                cand.pieceType == .frame &&
                cand.frameRole != .scrollParent &&
                cand.zIndex <= item.zIndex &&
                (cand.width * cand.height) > itemArea * 1.15 &&
                rectOf(cand).contains(pt)
            }
            .sorted { ($0.width * $0.height) < ($1.width * $1.height) }
            .first
    }

    // MARK: - Liquid Glass Shell Helpers (Kiểu 1: Tự ghép vào vỏ bất kỳ & Kiểu 2: Thanh tác vụ mẫu)

    func liquidShellItems(for shell: CanvasPiece) -> [CanvasPiece] {
        guard shell.pieceType == .frame && shell.frameKind != .liquidTabBar else { return [] }
        if shell.frameRole == .scrollParent {
            return visibleChildren(of: shell.id).sorted { $0.x < $1.x }
        }
        return spatiallyContainedPieces(inside: shell).sorted { $0.x < $1.x }
    }

    func enclosingLiquidGlassShell(for item: CanvasPiece) -> CanvasPiece? {
        if let pid = item.parentId, let parent = piece(by: pid),
           parent.pieceType == .frame && parent.touchMode == .liquidGlass {
            return parent
        }
        if let frame = enclosingFrame(for: item),
           frame.touchMode == .liquidGlass && frame.frameKind != .liquidTabBar {
            return frame
        }
        return nil
    }

    func liquidLensFocusIntensity(for item: CanvasPiece) -> (intensity: CGFloat, isTouching: Bool) {
        guard let shell = enclosingLiquidGlassShell(for: item) else { return (0, false) }
        let isTouching = liveLiquidLensX[shell.id] != nil || liveLiquidPulseIds.contains(shell.id)
        if let dragX = liveLiquidLensX[shell.id] {
            let shellLeft = shell.x - shell.width / 2.0
            let localX: CGFloat = (item.parentId == shell.id) ? CGFloat(item.x) : CGFloat(item.x - shellLeft)
            let rad = max(32.0, liveLiquidLensRadius[shell.id] ?? 48.0)
            let dist = abs(localX - dragX)
            let factor = max(0.0, min(1.0, 1.0 - dist / rad))
            return (factor, true)
        }
        let items = liquidShellItems(for: shell)
        guard !items.isEmpty else { return (0, false) }
        let idx = max(0, min(items.count - 1, liveChipIndex[shell.id] ?? 0))
        return (items[idx].id == item.id ? 1.0 : 0.0, isTouching)
    }

    func distributeLiquidItemsHorizontally(in shellId: String) {
        guard let shell = piece(by: shellId), shell.pieceType == .frame else { return }
        let items = liquidShellItems(for: shell)
        guard !items.isEmpty else {
            showToast("Thả Icon, Chữ hoặc Nhãn vào khung trước nhé")
            return
        }
        recordUndoCheckpoint()
        StudioHaptics.medium()
        let padX: Double = 14.0
        let usableW = max(40.0, shell.width - padX * 2.0)
        let slotW = usableW / Double(items.count)
        let shellLeft = shell.x - shell.width / 2.0

        withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) {
            for (i, item) in items.enumerated() {
                guard let idx = pieces.firstIndex(where: { $0.id == item.id }) else { continue }
                let localX = padX + (Double(i) + 0.5) * slotW
                if pieces[idx].parentId == shell.id {
                    pieces[idx].x = (localX * 2.0).rounded() / 2.0
                    pieces[idx].y = ((shell.height / 2.0) * 2.0).rounded() / 2.0
                } else {
                    pieces[idx].x = ((shellLeft + localX) * 2.0).rounded() / 2.0
                    pieces[idx].y = (shell.y * 2.0).rounded() / 2.0
                }
            }
        }
        save()
        showToast("✓ Đã căn đều ngang \(items.count) mục trong khung")
    }

    func triggerLiquidGlassPreviewSweep(for pieceId: String) {
        guard let p = piece(by: pieceId) else { return }
        let count: Int
        if p.frameKind == .liquidTabBar {
            count = p.liquidTabItems.count
        } else {
            let items = liquidShellItems(for: p)
            count = max(2, items.isEmpty ? 4 : items.count)
        }
        let cur = liveChipIndex[pieceId] ?? 0
        let next = (cur + 1) % max(1, count)
        let b = max(0.2, min(1.0, p.liquidBounce))
        let spring = Animation.spring(response: max(0.22, 0.38 - b * 0.12), dampingFraction: max(0.50, 0.86 - b * 0.32))
        StudioHaptics.selection()
        withAnimation(spring) {
            liveLiquidPulseIds.insert(pieceId)
            liveChipIndex[pieceId] = next
        }
        Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 340_000_000)
            guard let self else { return }
            withAnimation(spring) {
                _ = self.liveLiquidPulseIds.remove(pieceId)
            }
        }
    }

    func setLiquidTabCount(id: String, count: Int) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        let target = max(2, min(5, count))
        let defaultNames = ["Hôm nay", "Trò chơi", "Ứng dụng", "Arcade", "Tìm kiếm"]
        let defaultIcons = ["house.fill", "gamecontroller.fill", "square.grid.2x2.fill", "arcade.stick", "magnifyingglass"]
        var items = pieces[idx].liquidTabItems
        recordUndoCheckpoint()
        StudioHaptics.selection()

        if items.count < target {
            while items.count < target {
                let i = items.count
                items.append(LiquidTabItemSpec(id: i, title: defaultNames[i % defaultNames.count], icon: defaultIcons[i % defaultIcons.count]))
            }
        } else if items.count > target {
            items = Array(items.prefix(target))
        }

        pieces[idx].titleText = items.map(\.title).joined(separator: "|")
        pieces[idx].subText = items.map(\.icon).joined(separator: "|")
        if let cur = liveChipIndex[id], cur >= target {
            liveChipIndex[id] = target - 1
        }
        save()
    }

    func updateLiquidTabItem(id: String, index: Int, title: String? = nil, icon: String? = nil) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        var items = pieces[idx].liquidTabItems
        guard index >= 0 && index < items.count else { return }
        recordCoalescedUndoCheckpoint()
        let newTitle = title ?? items[index].title
        let newIcon = icon ?? items[index].icon
        items[index] = LiquidTabItemSpec(id: index, title: newTitle, icon: newIcon)
        pieces[idx].titleText = items.map(\.title).joined(separator: "|")
        pieces[idx].subText = items.map(\.icon).joined(separator: "|")
        scheduleSave()
    }

    // MARK: - Per-Tab Interactive Actions (8 Actions × 7 Transitions for Liquid Glass Tab Bar)

    func updateLiquidTabAction(barId: String, tabIndex: Int, _ mutate: (inout LiquidTabActionConfig) -> Void) {
        guard let idx = pieces.firstIndex(where: { $0.id == barId }) else { return }
        let count = pieces[idx].liquidTabItems.count
        guard tabIndex >= 0 && tabIndex < count else { return }
        recordCoalescedUndoCheckpoint()

        while pieces[idx].liquidTabActions.count < count {
            pieces[idx].liquidTabActions.append(LiquidTabActionConfig())
        }
        var cfg = pieces[idx].liquidTabActions[tabIndex]
        mutate(&cfg)

        if cfg.type.ownsPage {
            if cfg.targetId.isEmpty || !innerPages.contains(where: { $0.id == cfg.targetId && $0.containerId == barId }) {
                let newPageId = "tabpg_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))"
                let title = pieces[idx].liquidTabItems[tabIndex].title
                innerPages.append(StudioInnerPage(id: newPageId, containerId: barId, name: title))
                cfg.targetId = newPageId
            }
        }
        pieces[idx].liquidTabActions[tabIndex] = cfg
        pruneOrphans()
        save()
    }

    func updateLiquidTabColor(barId: String, tabIndex: Int, _ mutate: (inout LiquidTabColorConfig) -> Void) {
        guard let idx = pieces.firstIndex(where: { $0.id == barId }) else { return }
        let count = pieces[idx].liquidTabItems.count
        guard tabIndex >= 0 && tabIndex < count else { return }
        recordCoalescedUndoCheckpoint()

        while pieces[idx].liquidTabColors.count < count {
            pieces[idx].liquidTabColors.append(LiquidTabColorConfig())
        }
        var cfg = pieces[idx].liquidTabColors[tabIndex]
        mutate(&cfg)
        pieces[idx].liquidTabColors[tabIndex] = cfg
        scheduleSave()
    }

    func targetablePiecesForTabAction(excluding barId: String) -> [CanvasPiece] {
        pieces
            .filter { $0.id != barId && $0.parentId == nil && $0.pageId == activeTabPageId }
            .sorted { $0.y < $1.y }
    }

    func fireTapFeedback(key: String, feedback: StudioTapFeedback) {
        guard feedback != .none else { return }
        liveTabFeedbackSeq[key] = (liveTabFeedbackSeq[key] ?? 0) + 1
        if feedback == .toggleState {
            if liveTabToggledKeys.contains(key) {
                liveTabToggledKeys.remove(key)
            } else {
                liveTabToggledKeys.insert(key)
            }
        }
        switch feedback {
        case .jelly, .press3D, .shineSweep, .spin360:
            StudioHaptics.light()
        case .ripple, .toggleState:
            StudioHaptics.selection()
        case .starBurst, .heartBurst, .heartbeat:
            StudioHaptics.medium()
        case .none:
            break
        }
    }

    func resetTabCounter(barId: String, tabIndex: Int) {
        let key = "\(barId)_\(tabIndex)"
        StudioHaptics.light()
        withAnimation(.spring(response: 0.24, dampingFraction: 0.8)) {
            liveTabCounters[key] = 0
        }
    }

    private func overlayKind(for actionType: LiquidTabActionType) -> StudioTabOverlayKind? {
        switch actionType {
        case .bottomSheet: return .bottomSheet
        case .dialog:      return .dialog
        case .sideDrawer:  return .sideDrawer
        case .popoverMenu: return .popoverMenu
        case .morphMenu:   return .morphMenu
        default:           return nil
        }
    }

    func tabAnchorPoint(bar: CanvasPiece, tabIndex: Int) -> (point: CGPoint, size: CGSize) {
        let count = max(1, bar.liquidTabItems.count)
        let idx = max(0, min(count - 1, tabIndex))
        let barLeft = bar.x - bar.width / 2.0
        let slotW = bar.width / Double(count)
        let cx = max(24.0, min(boundsW - 24.0, barLeft + (Double(idx) + 0.5) * slotW))
        let cy = max(56.0, min(boundsH - 36.0, bar.y))
        return (CGPoint(x: cx, y: cy), CGSize(width: max(42, slotW - 8), height: max(38, bar.height - 8)))
    }

    func pieceAnchorPoint(for target: CanvasPiece) -> (point: CGPoint, size: CGSize) {
        let rawX: Double
        let rawY: Double
        if let pid = target.parentId, let parent = piece(by: pid) {
            let rect = visualFrameRect(of: parent)
            rawX = Double(rect.minX) + target.x
            rawY = Double(rect.minY) + target.y
        } else {
            rawX = target.x
            rawY = target.y
        }
        let cx = max(24.0, min(boundsW - 24.0, rawX))
        let cy = max(56.0, min(boundsH - 44.0, rawY))
        return (
            CGPoint(x: cx, y: cy),
            CGSize(width: max(36, target.width), height: max(36, target.height))
        )
    }

    func enterLiquidTabContentEditor(barId: String, tabIndex: Int) {
        guard let bar = piece(by: barId) else { return }
        let items = bar.liquidTabItems
        guard tabIndex >= 0 && tabIndex < items.count else { return }
        let item = items[tabIndex]
        var act = bar.liquidAction(at: tabIndex)
        guard act.type.ownsPage else { return }

        if act.targetId.isEmpty || !innerPages.contains(where: { $0.id == act.targetId && $0.containerId == barId }) {
            updateLiquidTabAction(barId: barId, tabIndex: tabIndex) { _ in }
            guard let refreshed = piece(by: barId) else { return }
            act = refreshed.liquidAction(at: tabIndex)
        }

        StudioHaptics.medium()
        selectedId = nil
        liveChipIndex[barId] = tabIndex
        let anc = tabAnchorPoint(bar: bar, tabIndex: tabIndex)

        withAnimation(.spring(response: 0.30, dampingFraction: 0.86)) {
            if act.type == .switchPage {
                activeOverlay = nil
                activeTabPageEffect = act.effect
                activeTabPageBarId = barId
                activeTabPageTitle = item.title
                activeTabPageId = act.targetId
            } else if let kind = overlayKind(for: act.type) {
                activeOverlay = StudioTabOverlay(
                    barId: barId,
                    tabIndex: tabIndex,
                    kind: kind,
                    pageId: act.targetId,
                    effect: act.effect,
                    title: item.title,
                    isEditing: true,
                    hideShell: act.hideOverlayShell,
                    anchorPoint: anc.point,
                    sourceSize: anc.size,
                    customSize: kind == .morphMenu ? CGSize(width: bar.morphMenuWidth, height: bar.morphMenuHeight) : nil,
                    ownerPieceId: barId
                )
            }
        }
    }

    func triggerLiquidTabAction(barId: String, tabIndex: Int) {
        guard let bar = piece(by: barId) else { return }
        let items = bar.liquidTabItems
        guard tabIndex >= 0 && tabIndex < items.count else { return }
        let item = items[tabIndex]
        let act = bar.liquidAction(at: tabIndex)
        let key = "\(barId)_\(tabIndex)"

        // 1. Always fire the tab's instant tactile feedback!
        fireTapFeedback(key: key, feedback: act.feedback)

        // 2. Execute the tab's action
        switch act.type {
        case .off:
            withAnimation(.spring(response: 0.30, dampingFraction: 0.86)) {
                if activeOverlay != nil {
                    activeOverlay = nil
                }
                if activeTabPageId != nil && (activeTabPageBarId == nil || activeTabPageBarId == barId) {
                    activeTabPageId = nil
                    activeTabPageBarId = nil
                    activeTabPageTitle = ""
                }
            }

        case .switchPage:
            guard !act.targetId.isEmpty else { return }
            activeTabPageEffect = act.effect
            withAnimation(.spring(response: 0.34, dampingFraction: 0.86)) {
                activeOverlay = nil
                activeTabPageBarId = barId
                activeTabPageTitle = item.title
                activeTabPageId = act.targetId
            }

        case .bottomSheet, .dialog, .sideDrawer, .popoverMenu, .morphMenu:
            guard !act.targetId.isEmpty, let kind = overlayKind(for: act.type) else { return }
            let anc = tabAnchorPoint(bar: bar, tabIndex: tabIndex)
            withAnimation(.spring(response: 0.36, dampingFraction: 0.80)) {
                if activeOverlay?.pageId == act.targetId {
                    activeOverlay = nil
                } else {
                    activeOverlay = StudioTabOverlay(
                        barId: barId,
                        tabIndex: tabIndex,
                        kind: kind,
                        pageId: act.targetId,
                        effect: act.effect,
                        title: item.title,
                        isEditing: false,
                        hideShell: act.hideOverlayShell,
                        anchorPoint: anc.point,
                        sourceSize: anc.size,
                        customSize: kind == .morphMenu ? CGSize(width: bar.morphMenuWidth, height: bar.morphMenuHeight) : nil,
                        ownerPieceId: barId
                    )
                }
            }

        case .loadingFlow:
            let doneMsg = act.message.trimmingCharacters(in: .whitespacesAndNewlines)
            let loadPayload = StudioTopBannerPayload(
                icon: item.icon,
                title: "Đang xử lý \(item.title)...",
                isError: false,
                isSuccess: false,
                isLoading: true,
                tintHex: bar.liquidTabHex(at: tabIndex)
            )
            StudioHaptics.soft()
            withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                liveTopBanner = loadPayload
            }
            let loadToken = loadPayload.id
            Task { @MainActor [weak self] in
                try? await Task.sleep(nanoseconds: 1_100_000_000)
                guard let self, self.liveTopBanner?.id == loadToken else { return }
                StudioHaptics.success()
                self.showLiveTopBanner(
                    icon: "checkmark.circle.fill",
                    title: doneMsg.isEmpty ? "\(item.title) thành công!" : doneMsg,
                    isError: false,
                    isSuccess: true,
                    tintHex: nil
                )
            }

        case .topBanner:
            let msg = act.message.trimmingCharacters(in: .whitespacesAndNewlines)
            showLiveTopBanner(
                icon: item.icon,
                title: msg.isEmpty ? item.title : msg,
                isError: false,
                isSuccess: false,
                tintHex: bar.liquidTabHex(at: tabIndex)
            )

        case .toggleVisible:
            guard !act.targetId.isEmpty, piece(by: act.targetId) != nil else {
                showToast("Chọn 1 khung đích trong tab Chạm")
                return
            }
            StudioHaptics.light()
            withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) {
                if liveHiddenPieceIds.contains(act.targetId) {
                    liveHiddenPieceIds.remove(act.targetId)
                } else {
                    liveHiddenPieceIds.insert(act.targetId)
                }
            }

        case .triggerExpand:
            guard !act.targetId.isEmpty, piece(by: act.targetId) != nil else {
                showToast("Chọn 1 khung đích trong tab Chạm")
                return
            }
            liveForceExpandedIds.insert(act.targetId)
            toggleLiveExpanded(act.targetId)

        case .counterPlus:
            StudioHaptics.soft()
            withAnimation(.spring(response: 0.24, dampingFraction: 0.65)) {
                liveTabCounters[key] = (liveTabCounters[key] ?? 0) + 1
            }

        case .copyText:
            let raw = act.message.trimmingCharacters(in: .whitespacesAndNewlines)
            let copyVal = raw.isEmpty ? item.title : raw
            UIPasteboard.general.string = copyVal
            StudioHaptics.success()
            showLiveTopBanner(
                icon: "doc.on.doc.fill",
                title: "Đã sao chép: \(copyVal)",
                isError: false,
                isSuccess: true,
                tintHex: nil
            )

        case .shakeError:
            StudioHaptics.error()
            liveShakeCounts[barId] = (liveShakeCounts[barId] ?? 0) + 1
            liveErrorFlashIds.insert(barId)
            let msg = act.message.trimmingCharacters(in: .whitespacesAndNewlines)
            if !msg.isEmpty {
                showLiveTopBanner(icon: "exclamationmark.triangle.fill", title: msg, isError: true, isSuccess: false, tintHex: nil)
            }
            Task { @MainActor [weak self] in
                try? await Task.sleep(nanoseconds: 420_000_000)
                self?.liveErrorFlashIds.remove(barId)
            }
        }
    }

    func showLiveTopBanner(icon: String, title: String, isError: Bool, isSuccess: Bool = false, tintHex: String?) {
        let payload = StudioTopBannerPayload(icon: icon, title: title, isError: isError, isSuccess: isSuccess, isLoading: false, tintHex: tintHex)
        withAnimation(.spring(response: 0.30, dampingFraction: 0.80)) {
            liveTopBanner = payload
        }
        let token = payload.id
        Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 2_200_000_000)
            guard let self, self.liveTopBanner?.id == token else { return }
            withAnimation(.easeOut(duration: 0.22)) {
                self.liveTopBanner = nil
            }
        }
    }

    // MARK: - Touch Interaction ("Chạm") Logic: Tắt · Bung khung · Mở trang · Quay lại

    func setTouchMode(id: String, mode: StudioTouchMode) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        let oldMode = pieces[idx].touchMode
        recordUndoCheckpoint()
        StudioHaptics.selection()

        if oldMode == .expand && mode != .expand {
            releaseExpandChildren(of: id)
        }
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }

        switch mode {
        case .off:
            pieces[idx].touchMode = .off
            pieces[idx].targetPageId = ""
            liveExpandedIds.remove(id)
            pruneOrphans()
            save()

        case .expand:
            pieces[idx].touchMode = .expand
            pieces[idx].targetPageId = ""
            if pieces[idx].expandHeight < pieces[idx].height + 40.0 {
                pieces[idx].expandHeight = max(pieces[idx].height + 160.0, 240.0)
            }
            pruneOrphans()
            save()

        case .openPage:
            liveExpandedIds.remove(id)
            // If standalone, try auto-adopting into an overlapping Khung mẹ or upgrading enclosing big frame
            if pieces[idx].parentId == nil && pieces[idx].frameRole != .scrollParent {
                let p = pieces[idx]
                if let existingParent = pieces.first(where: {
                    $0.id != p.id &&
                    $0.parentId == nil &&
                    $0.pieceType == .frame &&
                    $0.frameRole == .scrollParent &&
                    rectOf($0).contains(CGPoint(x: p.x, y: p.y))
                }) {
                    adoptPiece(p.id, into: existingParent.id)
                } else if let bigFrame = enclosingFrame(for: p) {
                    setFrameRole(id: bigFrame.id, role: .scrollParent)
                }
            }

            guard let freshIdx = pieces.firstIndex(where: { $0.id == id }) else { return }
            pieces[freshIdx].touchMode = .openPage
            if pieces[freshIdx].parentId != nil {
                _ = ensureInnerPage(for: id)
                showToast("✓ Đã gắn trang con bên trong Khung to")
            }
            save()

        case .morphMenu:
            liveExpandedIds.remove(id)
            pieces[idx].touchMode = .morphMenu
            _ = ensureMorphMenuPage(for: id)
            save()
            showToast("✓ Đã bật Menu biến hình từ nút này")

        case .goBack:
            pieces[idx].touchMode = .goBack
            pieces[idx].targetPageId = ""
            liveExpandedIds.remove(id)
            pruneOrphans()
            save()
            showToast("✓ Đã gắn nút Quay lại")

        case .liquidGlass:
            pieces[idx].touchMode = .liquidGlass
            pieces[idx].targetPageId = ""
            liveExpandedIds.remove(id)
            if liveChipIndex[id] == nil {
                liveChipIndex[id] = 0
            }
            pruneOrphans()
            save()
            showToast("✓ Đã bật Kính lỏng · Trượt mượt khi Khóa / Xem")
        }
    }

    /// 1-tap helper when user picks "Mở trang" on a standalone piece: wraps it in a clean Khung to!
    func wrapInNewContainerAndEnableOpenPage(pieceId: String) {
        guard let idx = pieces.firstIndex(where: { $0.id == pieceId }) else { return }
        let target = pieces[idx]
        guard target.parentId == nil && target.frameRole != .scrollParent else { return }

        recordUndoCheckpoint()
        StudioHaptics.medium()

        let cW = min(boundsW - 20.0, max(target.width + 28.0, 340.0))
        let cH = min(boundsH - 140.0, max(target.height + 240.0, 360.0))
        let cX = boundsW / 2.0
        let cY = max(cH / 2.0 + 70.0, min(boundsH - cH / 2.0 - 40.0, target.y + cH / 2.0 - target.height / 2.0 - 24.0))
        let minZ = pieces.filter { $0.parentId == nil }.map(\.zIndex).min() ?? 20

        let container = CanvasPiece(
            pieceType: .frame,
            frameKind: .sectionContainer,
            x: cX,
            y: cY,
            width: cW,
            height: cH,
            zIndex: max(1, minZ - 1),
            cornerRadius: 16,
            tone: .cyan,
            isCleanEmptyFrame: true,
            frameRole: .scrollParent
        )
        pieces.append(container)
        adoptPiece(pieceId, into: container.id)

        if let freshIdx = pieces.firstIndex(where: { $0.id == pieceId }) {
            pieces[freshIdx].touchMode = .openPage
            _ = ensureInnerPage(for: pieceId)
        }
        save()
        showToast("✓ Đã tạo Khung to & gắn trang con bên trong")
    }

    @discardableResult
    func ensureInnerPage(for pieceId: String) -> String? {
        guard let idx = pieces.firstIndex(where: { $0.id == pieceId }),
              let containerId = pieces[idx].parentId else { return nil }

        let existingId = pieces[idx].targetPageId
        if !existingId.isEmpty, innerPages.contains(where: { $0.id == existingId && $0.containerId == containerId }) {
            return existingId
        }

        let newId = "pg_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))"
        let rawTitle = pieces[idx].titleText.trimmingCharacters(in: .whitespacesAndNewlines)
        let countInContainer = innerPages.filter { $0.containerId == containerId }.count + 1
        let pageTitle = rawTitle.isEmpty ? "Trang \(countInContainer)" : rawTitle

        innerPages.append(StudioInnerPage(id: newId, containerId: containerId, name: pageTitle))
        pieces[idx].targetPageId = newId
        save()
        return newId
    }

    func openInnerPage(for piece: CanvasPiece) {
        guard let containerId = piece.parentId else {
            showToast("Đặt ô này vào Khung mẹ để mở trang bên trong")
            return
        }
        guard let destPageId = ensureInnerPage(for: piece.id) else { return }
        if currentPageId(for: containerId) == destPageId { return }

        StudioHaptics.light()
        dismissKeyboard()
        selectedId = nil

        containerLastTransition[containerId] = (effect: piece.pageEffect, isBack: false)
        navContainerOrder.removeAll { $0 == containerId }
        navContainerOrder.append(containerId)

        withAnimation(.spring(response: 0.34, dampingFraction: 0.85)) {
            var stack = containerNavStacks[containerId] ?? []
            stack.append(PageNavStep(pageId: destPageId, effect: piece.pageEffect))
            containerNavStacks[containerId] = stack
        }
    }

    func goBackInContainer(_ containerId: String? = nil) {
        guard let cid = containerId ?? activeOpenContainerId else { return }
        guard var stack = containerNavStacks[cid], let popped = stack.popLast() else { return }

        StudioHaptics.light()
        dismissKeyboard()

        if let sel = selectedPiece, sel.parentId == cid {
            selectedId = nil
        }

        containerLastTransition[cid] = (effect: popped.effect, isBack: true)
        withAnimation(.spring(response: 0.34, dampingFraction: 0.85)) {
            if stack.isEmpty {
                containerNavStacks.removeValue(forKey: cid)
                navContainerOrder.removeAll { $0 == cid }
            } else {
                containerNavStacks[cid] = stack
            }
        }
    }


    // MARK: - Morph Menu ("Menu biến hình từ nút") For Any Piece

    @discardableResult
    func ensureMorphMenuPage(for pieceId: String) -> String? {
        guard let idx = pieces.firstIndex(where: { $0.id == pieceId }) else { return nil }
        let existing = pieces[idx].targetPageId
        if !existing.isEmpty, innerPages.contains(where: { $0.id == existing && $0.containerId == pieceId }) {
            return existing
        }
        let newId = "morph_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))"
        let name = pieceDisplayName(pieces[idx])
        innerPages.append(StudioInnerPage(id: newId, containerId: pieceId, name: name))
        pieces[idx].targetPageId = newId
        save()
        return newId
    }

    func openMorphMenu(for target: CanvasPiece, isEditing: Bool) {
        guard let pageId = ensureMorphMenuPage(for: target.id),
              let fresh = piece(by: target.id) else { return }
        let anc = pieceAnchorPoint(for: fresh)
        StudioHaptics.medium()
        dismissKeyboard()
        if isEditing { selectedId = nil }

        withAnimation(.spring(response: 0.36, dampingFraction: 0.78)) {
            if !isEditing && activeOverlay?.pageId == pageId {
                activeOverlay = nil
            } else {
                activeOverlay = StudioTabOverlay(
                    barId: fresh.id,
                    tabIndex: 0,
                    kind: .morphMenu,
                    pageId: pageId,
                    effect: fresh.pageEffect,
                    title: pieceDisplayName(fresh),
                    isEditing: isEditing,
                    hideShell: false,
                    anchorPoint: anc.point,
                    sourceSize: anc.size,
                    customSize: CGSize(width: fresh.morphMenuWidth, height: fresh.morphMenuHeight),
                    ownerPieceId: fresh.id
                )
            }
        }
    }

    // MARK: - Smart-Split Text Slot Editors ("Tách thông minh từng chữ, chấm ● & dấu •")

    func updateFrameTextSlot(pieceId: String, slotId: String, _ mutate: (inout StudioFrameTextSlot) -> Void) {
        guard let idx = pieces.firstIndex(where: { $0.id == pieceId }) else { return }
        recordCoalescedUndoCheckpoint()

        var slots = pieces[idx].resolvedSmartSlots
        guard let sIdx = slots.firstIndex(where: { $0.id == slotId }) else { return }
        mutate(&slots[sIdx])

        var stored = pieces[idx].textSlots
        if pieces[idx].isCleanEmptyFrame {
            stored.removeAll { $0.id.hasPrefix("clean_") }
            stored.append(contentsOf: slots)
            pieces[idx].textSlots = stored
            if let first = slots.first {
                pieces[idx].titleText = first.value
            }
        } else {
            if let existingIdx = stored.firstIndex(where: { $0.id == slotId }) {
                stored[existingIdx] = slots[sIdx]
            } else {
                stored.append(slots[sIdx])
            }
            pieces[idx].textSlots = stored

            if slotId == "title" {
                pieces[idx].titleText = slots[sIdx].value
            } else if slotId == "dot" {
                pieces[idx].showStatusDot = !slots[sIdx].isHidden
            } else if pieces[idx].frameKind == .statusStrip2Tier && (slotId == "ver" || slotId == "ping") {
                let v = slots.first(where: { $0.id == "ver" })?.value ?? ""
                let p = slots.first(where: { $0.id == "ping" })?.value ?? ""
                pieces[idx].subText = [v, p].filter { !$0.isEmpty }.joined(separator: " · ")
            } else if slotId == "sub" {
                pieces[idx].subText = slots[sIdx].value
            } else if slotId.hasPrefix("sub_") {
                pieces[idx].subText = slots.filter { $0.id.hasPrefix("sub_") && !$0.value.isEmpty }.map(\.value).joined(separator: " · ")
            } else if slotId.hasPrefix("chip_") {
                pieces[idx].titleText = slots.filter { $0.id.hasPrefix("chip_") && !$0.value.isEmpty }.map(\.value).joined(separator: "|")
            }
        }
        scheduleSave()
    }

    @discardableResult
    func addCleanEmptyTextLine(pieceId: String) -> String? {
        guard let idx = pieces.firstIndex(where: { $0.id == pieceId }),
              pieces[idx].isCleanEmptyFrame else { return nil }
        recordUndoCheckpoint()
        StudioHaptics.selection()
        var current = pieces[idx].resolvedSmartSlots
        let newId = "clean_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 100...999))"
        current.append(StudioFrameTextSlot(id: newId, kind: .text, label: "", value: "Dòng mới", customTone: nil, defaultTone: .onColor, fontSize: 12.5, isBold: false))
        var stored = pieces[idx].textSlots
        stored.removeAll { $0.id.hasPrefix("clean_") }
        stored.append(contentsOf: current)
        pieces[idx].textSlots = stored
        save()
        return newId
    }

    func toggleFrameStatusDot(pieceId: String) {
        guard let idx = pieces.firstIndex(where: { $0.id == pieceId }) else { return }
        recordUndoCheckpoint()
        StudioHaptics.selection()
        pieces[idx].showStatusDot.toggle()
        let show = pieces[idx].showStatusDot
        if let dIdx = pieces[idx].textSlots.firstIndex(where: { $0.id == "dot" }) {
            pieces[idx].textSlots[dIdx].isHidden = !show
        }
        save()
    }

    func toggleFrameBulletSep(pieceId: String) {
        guard let idx = pieces.firstIndex(where: { $0.id == pieceId }) else { return }
        recordUndoCheckpoint()
        StudioHaptics.selection()
        pieces[idx].showBulletSep.toggle()
        save()
    }

    func resetFrameToCleanEmpty(pieceId: String) {
        guard let idx = pieces.firstIndex(where: { $0.id == pieceId }) else { return }
        recordUndoCheckpoint()
        StudioHaptics.medium()
        pieces[idx].isCleanEmptyFrame = true
        pieces[idx].textSlots.removeAll { $0.id.hasPrefix("clean_") }
        pieces[idx].titleText = ""
        pieces[idx].subText = ""
        save()
        showToast("Đã đưa khung về vỏ trống sạch")
    }

    func showAllHiddenTextSlots(pieceId: String) {
        guard let idx = pieces.firstIndex(where: { $0.id == pieceId }) else { return }
        recordUndoCheckpoint()
        StudioHaptics.light()
        pieces[idx].showStatusDot = true
        for i in pieces[idx].textSlots.indices {
            pieces[idx].textSlots[i].isHidden = false
        }
        save()
        showToast("Đã hiện lại tất cả mục chữ")
    }

    // MARK: - Live Controls & Expand Testing

    func toggleLiveControl(_ id: String) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        StudioHaptics.selection()
        withAnimation(.spring(response: 0.25, dampingFraction: 0.74)) {
            pieces[idx].isToggledOn.toggle()
        }
        save()
    }

    func toggleLiveExpanded(_ id: String) {
        StudioHaptics.light()
        let willCollapse = liveExpandedIds.contains(id)
        withAnimation(.spring(response: 0.30, dampingFraction: 0.86)) {
            if willCollapse {
                liveExpandedIds.remove(id)
                if let sel = selectedPiece, sel.parentId == id, sel.expandStateOnly {
                    selectedId = id
                }
            } else {
                liveExpandedIds.insert(id)
            }
        }
    }

    func setLiveExpanded(_ id: String, expanded: Bool) {
        if liveExpandedIds.contains(id) == expanded { return }
        toggleLiveExpanded(id)
    }

    func handleLiveTap(on piece: CanvasPiece) {
        if piece.tapFeedback != .none {
            fireTapFeedback(key: piece.id, feedback: piece.tapFeedback)
        }
        switch piece.touchMode {
        case .expand:
            toggleLiveExpanded(piece.id)
            return
        case .openPage:
            openInnerPage(for: piece)
            return
        case .morphMenu:
            openMorphMenu(for: piece, isEditing: false)
            return
        case .goBack:
            goBackInContainer(piece.parentId)
            return
        case .liquidGlass:
            return
        case .off:
            break
        }

        if piece.pieceType == .widget {
            toggleLiveControl(piece.id)
            return
        }
        if piece.pieceType == .frame {
            switch piece.frameKind {
            case .switchRow, .compactTwoTierRow:
                toggleLiveControl(piece.id)
            case .accordionRow:
                toggleLiveExpanded(piece.id)
            default:
                break
            }
        }
    }

    // MARK: - Frame Role (Khung thường ↔ Khung mẹ)

    func setFrameRole(id: String, role: StudioFrameRole) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        guard pieces[idx].pieceType == .frame else { return }
        let oldRole = pieces[idx].frameRole
        if oldRole == role { return }

        recordUndoCheckpoint()
        StudioHaptics.medium()

        if oldRole == .scrollParent {
            // Release root-face children cleanly; sub-pages attached to this container are pruned
            releaseRootChildren(of: id)
            containerNavStacks.removeValue(forKey: id)
            navContainerOrder.removeAll { $0 == id }
        }

        guard let freshIdx = pieces.firstIndex(where: { $0.id == id }) else { return }
        pieces[freshIdx].frameRole = role

        if role == .scrollParent {
            if pieces[freshIdx].parentId != nil {
                detachFromParent(id: id)
            }
            if let fIdx = pieces.firstIndex(where: { $0.id == id }) {
                pieces[fIdx].touchMode = .off
                pieces[fIdx].targetPageId = ""
            }
            let adopted = adoptOverlappingPieces(into: id, silent: true)
            showToast(adopted > 0 ? "✓ Khung mẹ · Đã gom \(adopted) mục bên trong" : "✓ Đã đặt làm Khung mẹ (cuộn & mở trang bên trong)")
        } else {
            showToast("Đã chuyển về Khung thường")
        }

        pruneOrphans()
        save()
    }

    private func adoptPiece(_ childId: String, into parentId: String) {
        guard let parent = piece(by: parentId),
              parent.frameRole == .scrollParent,
              let idx = pieces.firstIndex(where: { $0.id == childId }) else { return }
        let pLeft = parent.x - parent.width / 2.0
        let pTop = parent.y - parent.height / 2.0
        let cand = pieces[idx]
        let localX = max(cand.width / 2.0 + 4, min(parent.width - cand.width / 2.0 - 4, cand.x - pLeft))
        let localY = max(cand.height / 2.0 + 8, cand.y - pTop)
        pieces[idx].parentId = parentId
        pieces[idx].pageId = currentPageId(for: parentId)
        pieces[idx].x = (localX * 2.0).rounded() / 2.0
        pieces[idx].y = (localY * 2.0).rounded() / 2.0
    }

    @discardableResult
    func adoptOverlappingPieces(into parentId: String, silent: Bool = false) -> Int {
        guard let parent = piece(by: parentId), parent.frameRole == .scrollParent else { return 0 }
        let pRect = rectOf(parent)
        let curPage = currentPageId(for: parentId)
        let pLeft = parent.x - parent.width / 2.0
        let pTop = parent.y - parent.height / 2.0

        var count = 0
        for i in pieces.indices {
            let cand = pieces[i]
            if cand.id == parentId { continue }
            if cand.parentId != nil { continue }
            if cand.frameRole == .scrollParent { continue }
            if pRect.contains(CGPoint(x: cand.x, y: cand.y)) {
                let localX = max(cand.width / 2.0 + 4, min(parent.width - cand.width / 2.0 - 4, cand.x - pLeft))
                let localY = max(cand.height / 2.0 + 8, cand.y - pTop)
                pieces[i].parentId = parentId
                pieces[i].pageId = curPage
                pieces[i].x = (localX * 2.0).rounded() / 2.0
                pieces[i].y = (localY * 2.0).rounded() / 2.0
                count += 1
            }
        }
        if count > 0 { save() }
        if !silent {
            StudioHaptics.selection()
            showToast(count > 0 ? "✓ Đã gom \(count) mục vào Khung mẹ" : "Chưa có mục nào nằm đè lên Khung mẹ")
        }
        return count
    }

    func releaseRootChildren(of parentId: String) {
        guard let parent = piece(by: parentId) else { return }
        let pLeft = parent.x - parent.width / 2.0
        let pTop = parent.y - parent.height / 2.0
        for i in pieces.indices where pieces[i].parentId == parentId && pieces[i].pageId == nil {
            pieces[i].parentId = nil
            pieces[i].pageId = nil
            pieces[i].x = max(20, min(boundsW - 20, pLeft + pieces[i].x))
            pieces[i].y = max(20, min(boundsH - 20, pTop + pieces[i].y))
            if pieces[i].touchMode == .openPage {
                pieces[i].touchMode = .off
                pieces[i].targetPageId = ""
            }
        }
    }

    func releaseExpandChildren(of frameId: String) {
        guard let parent = piece(by: frameId) else { return }
        let rect = visualFrameRect(of: parent)
        for i in pieces.indices where pieces[i].parentId == frameId {
            pieces[i].parentId = parent.parentId
            pieces[i].pageId = parent.pageId
            pieces[i].expandStateOnly = true
            pieces[i].x = max(20, min(boundsW - 20, Double(rect.minX) + pieces[i].x))
            pieces[i].y = max(20, min(boundsH - 20, Double(rect.minY) + pieces[i].y))
        }
    }

    @discardableResult
    func adoptOverlappingIntoExpandFrame(_ frameId: String, silent: Bool = false) -> Int {
        guard let parent = piece(by: frameId), isExpandHost(parent) else { return 0 }
        let rect = visualFrameRect(of: parent)
        var count = 0
        for i in pieces.indices {
            let cand = pieces[i]
            if cand.id == frameId { continue }
            if cand.parentId != parent.parentId { continue }
            if cand.pageId != parent.pageId { continue }
            if cand.frameRole == .scrollParent || isExpandHost(cand) || (cand.pieceType == .frame && cand.frameKind == .liquidTabBar) { continue }
            if rect.contains(CGPoint(x: cand.x, y: cand.y)) {
                let hw = cand.width / 2.0
                let hh = cand.height / 2.0
                let localX = max(hw + 2, min(Double(rect.width) - hw - 2, cand.x - Double(rect.minX)))
                let localY = max(hh + 2, min(Double(rect.height) - hh - 2, cand.y - Double(rect.minY)))
                pieces[i].parentId = frameId
                pieces[i].pageId = parent.pageId
                pieces[i].expandStateOnly = true
                pieces[i].x = (localX * 2.0).rounded() / 2.0
                pieces[i].y = (localY * 2.0).rounded() / 2.0
                count += 1
            }
        }
        if count > 0 { save() }
        if !silent {
            StudioHaptics.selection()
            showToast(count > 0 ? "✓ Đã gom \(count) mục vào Trạng thái 2" : "Chưa có mục nào nằm đè lên khung đang bung")
        }
        return count
    }

    func detachFromParent(id: String) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }),
              let pid = pieces[idx].parentId,
              let parent = piece(by: pid) else { return }
        recordUndoCheckpoint()
        StudioHaptics.light()
        let wasExpand = isExpandHost(parent)
        let rect = visualFrameRect(of: parent)
        pieces[idx].parentId = wasExpand ? parent.parentId : nil
        pieces[idx].pageId = wasExpand ? parent.pageId : nil
        pieces[idx].expandStateOnly = true
        pieces[idx].x = max(24, min(boundsW - 24, Double(rect.minX) + pieces[idx].x))
        pieces[idx].y = max(24, min(boundsH - 24, Double(rect.minY) + pieces[idx].y))
        if pieces[idx].touchMode == .openPage {
            pieces[idx].touchMode = .off
            pieces[idx].targetPageId = ""
        }
        pruneOrphans()
        save()
        showToast(wasExpand ? "Đã tách ra khỏi Trạng thái 2" : "Đã tách ra khỏi Khung mẹ")
    }

    func extendScrollHeight(for parentId: String, delta: Double) {
        guard let idx = pieces.firstIndex(where: { $0.id == parentId }) else { return }
        recordUndoCheckpoint()
        StudioHaptics.light()
        let cur = Double(effectiveScrollContentHeight(for: pieces[idx]))
        pieces[idx].scrollContentHeight = max(pieces[idx].height + 64.0, cur + delta)
        save()
    }

    // MARK: - 100% Edge-to-Edge Snapping (Safe With Khung Mẹ!)

    func snapFullWidth(id: String) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        recordUndoCheckpoint()
        StudioHaptics.medium()
        withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) {
            if let pid = pieces[idx].parentId, let parent = piece(by: pid) {
                pieces[idx].width = parent.width
                pieces[idx].x = parent.width / 2.0
            } else {
                pieces[idx].width = boundsW
                pieces[idx].x = boundsW / 2.0
            }
        }
        save()
        showToast("↔ Tràn ngang 100% mép màn hình")
    }

    func snapDockTop(id: String) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        recordUndoCheckpoint()
        StudioHaptics.medium()
        if pieces[idx].parentId != nil { detachFromParent(id: id) }
        guard let freshIdx = pieces.firstIndex(where: { $0.id == id }) else { return }
        withAnimation(.spring(response: 0.30, dampingFraction: 0.84)) {
            let h = max(96.0, pieces[freshIdx].height)
            pieces[freshIdx].width = boundsW
            pieces[freshIdx].height = h
            pieces[freshIdx].x = boundsW / 2.0
            pieces[freshIdx].y = h / 2.0
            pieces[freshIdx].edgeDock = .top
            pieces[freshIdx].cornerRadius = max(20.0, pieces[freshIdx].cornerRadius)
        }
        save()
        showToast("⬆ Dính sát đỉnh phủ thanh giờ")
    }

    func snapDockBottom(id: String) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        recordUndoCheckpoint()
        StudioHaptics.medium()
        if pieces[idx].parentId != nil { detachFromParent(id: id) }
        guard let freshIdx = pieces.firstIndex(where: { $0.id == id }) else { return }
        withAnimation(.spring(response: 0.30, dampingFraction: 0.84)) {
            let h = max(86.0, pieces[freshIdx].height)
            pieces[freshIdx].width = boundsW
            pieces[freshIdx].height = h
            pieces[freshIdx].x = boundsW / 2.0
            pieces[freshIdx].y = boundsH - h / 2.0
            pieces[freshIdx].edgeDock = .bottom
            pieces[freshIdx].cornerRadius = max(22.0, pieces[freshIdx].cornerRadius)
        }
        save()
        showToast("⬇ Dính sát đáy tràn thanh Home")
    }

    func snapFullScreen(id: String) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        recordUndoCheckpoint()
        StudioHaptics.medium()
        if pieces[idx].parentId != nil { detachFromParent(id: id) }
        guard let freshIdx = pieces.firstIndex(where: { $0.id == id }) else { return }
        withAnimation(.spring(response: 0.30, dampingFraction: 0.84)) {
            pieces[freshIdx].width = boundsW
            pieces[freshIdx].height = boundsH
            pieces[freshIdx].x = boundsW / 2.0
            pieces[freshIdx].y = boundsH / 2.0
            pieces[freshIdx].edgeDock = .full
            pieces[freshIdx].cornerRadius = 0
            pieces[freshIdx].hideBorder = true
        }
        save()
        showToast("⛶ Tràn kín 4 cạnh toàn màn hình")
    }

    // MARK: - Undo

    func recordUndoCheckpoint() {
        let snap = StudioWorkspaceV5(pieces: pieces, innerPages: innerPages, screenConfig: screenConfig)
        if let last = undoStack.last, last == snap { return }
        undoStack.append(snap)
        if undoStack.count > 20 { undoStack.removeFirst(undoStack.count - 20) }
    }

    private func recordCoalescedUndoCheckpoint() {
        let now = Date().timeIntervalSinceReferenceDate
        if now - lastUndoCoalesceAt > 0.65 {
            recordUndoCheckpoint()
        }
        lastUndoCoalesceAt = now
    }

    func undo() {
        guard let prev = undoStack.popLast() else { return }
        StudioHaptics.medium()
        pieces = prev.pieces
        innerPages = prev.innerPages
        screenConfig = prev.screenConfig
        if let sid = selectedId, !pieces.contains(where: { $0.id == sid }) {
            selectedId = nil
        }
        pruneOrphans()
        save()
        showToast("↩ Đã hoàn tác")
    }

    func dismissKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    // MARK: - Spawners (Auto-Nest Into Selected OR Currently-Open Sub-Page Container!)

    private var boundsW: Double { max(320, Double(canvasSize.width)) }
    private var boundsH: Double { max(580, Double(canvasSize.height)) }

    private var activeTargetExpandParent: CanvasPiece? {
        if let sel = selectedPiece {
            if isExpandHost(sel) && liveExpandedIds.contains(sel.id) {
                return sel
            }
            if let pid = sel.parentId, let parent = piece(by: pid), isExpandHost(parent) && liveExpandedIds.contains(parent.id) {
                return parent
            }
        }
        return nil
    }

    private var activeTargetScrollParent: CanvasPiece? {
        if activeOverlay != nil { return nil }
        if let sel = selectedPiece {
            if sel.pieceType == .frame && sel.frameRole == .scrollParent && sel.pageId == activeTabPageId {
                return sel
            }
            if let pid = sel.parentId, let parent = piece(by: pid), parent.frameRole == .scrollParent && parent.pageId == activeTabPageId {
                return parent
            }
        }
        if let openCid = activeOpenContainerId, let parent = piece(by: openCid), parent.frameRole == .scrollParent && parent.pageId == activeTabPageId {
            return parent
        }
        return nil
    }

    private func activeSpawnContainerWidth(allowNesting: Bool = true) -> Double {
        if allowNesting, let expParent = activeTargetExpandParent {
            return Double(effectiveVisualSize(of: expParent).width)
        }
        if let ov = activeOverlay {
            return Double(overlayBoxSize(for: ov).width)
        }
        if allowNesting, let scrollParent = activeTargetScrollParent {
            return scrollParent.width
        }
        return boundsW
    }

    private func spawnOrigin(width: Double, height: Double, allowNesting: Bool = true) -> (parentId: String?, pageId: String?, x: Double, y: Double, inExpandState2: Bool) {
        if allowNesting, let expParent = activeTargetExpandParent {
            let visSize = effectiveVisualSize(of: expParent)
            let visW = Double(visSize.width)
            let visH = Double(visSize.height)
            let kids = expandChildren(of: expParent.id)
            let headerEndY: Double = (expParent.expandDirection == .up) ? 10.0 : min(visH - height - 10.0, expParent.height + 6.0)
            let lastBottom = kids.map { $0.y + $0.height / 2.0 }.max() ?? headerEndY
            let ny = min(visH - height / 2.0 - 8.0, max(height / 2.0 + 8.0, lastBottom + 8.0 + height / 2.0))
            let nx = max(width / 2.0 + 4.0, min(visW - width / 2.0 - 4.0, visW / 2.0))
            return (expParent.id, expParent.pageId, nx, ny, true)
        }
        if let ov = activeOverlay {
            let box = overlayBoxSize(for: ov)
            let existing = activeOverlayPieces
            let topPad: Double = (ov.kind == .morphMenu) ? 10.0 : 42.0
            let lastBottom = existing.map { $0.y + $0.height / 2.0 }.max() ?? topPad
            let ny = min(Double(box.height) - height / 2.0 - 10.0, max(height / 2.0 + topPad, lastBottom + 10.0 + height / 2.0))
            return (nil, ov.pageId, Double(box.width) / 2.0, ny, false)
        }
        if allowNesting, let parent = activeTargetScrollParent {
            let curPage = currentPageId(for: parent.id)
            let kids = visibleChildren(of: parent.id)
            let lastBottom = kids.map { $0.y + $0.height / 2.0 }.max() ?? 10.0
            let ny = lastBottom + 12.0 + height / 2.0
            let nx = parent.width / 2.0
            return (parent.id, curPage, nx, ny, false)
        }
        let existingMain = activeMainPagePieces
        let cx = boundsW / 2.0
        if screenConfig.scrollEnabled {
            let maxH = Double(effectiveMainScrollHeight)
            let lastBottom = existingMain.map { $0.y + $0.height / 2.0 }.max() ?? 92.0
            let ny = min(maxH - height / 2.0 - 96.0, max(height / 2.0 + 72.0, lastBottom + 12.0 + height / 2.0))
            return (nil, activeTabPageId, cx, ny, false)
        }
        let scopeCount = existingMain.count
        let step = Double(scopeCount % 6) * 14.0
        let cy = min(boundsH - height / 2 - 96, max(height / 2 + 64, boundsH * 0.34 + step))
        return (nil, activeTabPageId, cx, cy, false)
    }

    func addColorCategory(_ preset: StudioColorCategoryPreset) {
        recordUndoCheckpoint()
        StudioHaptics.medium()

        let kind = preset.frameKind
        let allowNest = (preset != .topExpand) || (activeTargetExpandParent != nil)
        let containerW = activeSpawnContainerWidth(allowNesting: allowNest)
        let targetW = min(Double(kind.defaultSize.width), max(96.0, containerW - 18.0))
        let targetH = Double(kind.defaultSize.height)

        let origin: (parentId: String?, pageId: String?, x: Double, y: Double, inExpandState2: Bool)
        if preset == .topExpand && activeOverlay == nil && activeTargetExpandParent == nil {
            origin = (nil, activeTabPageId, boundsW / 2.0, 114.0, false)
        } else {
            origin = spawnOrigin(width: targetW, height: targetH, allowNesting: allowNest)
        }

        let maxZ = pieces.map(\.zIndex).max() ?? 120
        let p = CanvasPiece(
            pieceType: .frame,
            frameKind: kind,
            x: origin.x,
            y: origin.y,
            width: targetW,
            height: targetH,
            zIndex: max(preset == .topExpand ? 45 : 130, maxZ + 1),
            cornerRadius: kind.defaultRadius,
            tone: preset.tone,
            isToggledOn: true,
            isCleanEmptyFrame: true,
            frameRole: .normal,
            parentId: origin.parentId,
            pageId: origin.pageId,
            touchMode: .off,
            expandStateOnly: true
        )
        pieces.append(p)
        selectedId = p.id
        save()
        showToast(origin.inExpandState2 ? "+ \(preset.title) → Trạng thái 2" : "+ \(preset.title)")
    }

    func addText(initialText: String = "Tiêu đề mới") {
        recordUndoCheckpoint()
        StudioHaptics.medium()
        let containerW = activeSpawnContainerWidth(allowNesting: true)
        let w = min(200.0, max(72.0, containerW - 24.0))
        let origin = spawnOrigin(width: w, height: 28.0)
        let p = CanvasPiece(
            pieceType: .text,
            x: origin.x,
            y: origin.y,
            width: w,
            height: 28.0,
            zIndex: max(350, (pieces.map(\.zIndex).max() ?? 340) + 1),
            titleText: initialText,
            tone: .onColor,
            fontSize: 15,
            isBoldText: true,
            textAlign: .leading,
            useMonoFont: true,
            parentId: origin.parentId,
            pageId: origin.pageId,
            expandStateOnly: true
        )
        pieces.append(p)
        selectedId = p.id
        save()
        showToast(origin.inExpandState2 ? "+ Text → Trạng thái 2" : "+ Text")
    }

    func addWidget(_ kind: StudioWidgetKind) {
        recordUndoCheckpoint()
        StudioHaptics.medium()
        let sz = kind.defaultSize
        let containerW = activeSpawnContainerWidth(allowNesting: true)
        let w = min(Double(sz.width), max(36.0, containerW - 18.0))
        let h = Double(sz.height)
        let origin = spawnOrigin(width: w, height: h)
        let p = CanvasPiece(
            pieceType: .widget,
            widgetKind: kind,
            x: origin.x,
            y: origin.y,
            width: w,
            height: h,
            zIndex: max(360, (pieces.map(\.zIndex).max() ?? 340) + 1),
            titleText: kind.defaultTitleText,
            tone: kind.defaultTone,
            isToggledOn: true,
            parentId: origin.parentId,
            pageId: origin.pageId,
            expandStateOnly: true
        )
        pieces.append(p)
        selectedId = p.id
        save()
        showToast(origin.inExpandState2 ? "+ \(kind.title) → Trạng thái 2" : "+ \(kind.title)")
    }

    func addFrame(_ kind: StudioFrameKind) {
        recordUndoCheckpoint()
        StudioHaptics.medium()
        let sz = kind.defaultSize
        let isLiquidBar = (kind == .liquidTabBar)
        let inExpandOrOverlay = (activeTargetExpandParent != nil) || (activeOverlay != nil)
        let allowNest = !isLiquidBar && (inExpandOrOverlay || (kind != .sectionContainer && kind != .statusStrip2Tier))
        let containerW = isLiquidBar ? boundsW : activeSpawnContainerWidth(allowNesting: allowNest)
        let w = min(Double(sz.width), max(80.0, containerW - 18.0))
        let h = min(Double(sz.height), boundsH - 28.0)
        let origin: (parentId: String?, pageId: String?, x: Double, y: Double, inExpandState2: Bool)
        if isLiquidBar {
            origin = (nil, nil, boundsW / 2.0, max(120.0, boundsH - 86.0), false)
        } else {
            origin = spawnOrigin(width: w, height: h, allowNesting: allowNest)
        }
        let zBase = kind.defaultZLayer
        let maxSame = pieces.filter { $0.zIndex >= zBase && $0.zIndex < zBase + 80 }.map(\.zIndex).max() ?? zBase
        let cleanShell = isLiquidBar ? false : spawnEmptyShellByDefault

        let p = CanvasPiece(
            pieceType: .frame,
            frameKind: kind,
            x: origin.x,
            y: origin.y,
            width: w,
            height: h,
            zIndex: maxSame + 1,
            cornerRadius: kind.defaultRadius,
            titleText: cleanShell ? "" : kind.defaultTitleText,
            subText: cleanShell ? "" : kind.defaultSubText,
            tone: kind.defaultTone,
            isToggledOn: true,
            isCleanEmptyFrame: cleanShell,
            motionEffect: (kind == .statusStrip2Tier || kind == .coloredBanner) ? .pulse : .none,
            parentId: origin.parentId,
            pageId: origin.pageId,
            touchMode: isLiquidBar ? .liquidGlass : .off,
            expandStateOnly: true
        )
        pieces.append(p)
        selectedId = p.id
        save()
        showToast(origin.inExpandState2 ? "+ \(kind.title) → Trạng thái 2" : "+ \(kind.title)")
    }

    func addIcon(_ preset: StudioIconPreset) {
        recordUndoCheckpoint()
        StudioHaptics.medium()
        let origin = spawnOrigin(width: 30, height: 30)
        let p = CanvasPiece(
            pieceType: .icon,
            x: origin.x,
            y: origin.y,
            width: 30,
            height: 30,
            zIndex: max(300, (pieces.map(\.zIndex).max() ?? 300) + 1),
            iconSymbol: preset.symbol,
            tone: preset.tone,
            motionEffect: preset.defaultMotion,
            parentId: origin.parentId,
            pageId: origin.pageId
        )
        pieces.append(p)
        selectedId = p.id
        save()
        showToast(origin.inExpandState2 ? "+ Icon → Trạng thái 2" : "+ Icon: \(preset.title)")
    }

    func addStaticBadge(_ preset: StudioBadgePreset) {
        recordUndoCheckpoint()
        StudioHaptics.medium()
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
        let origin = spawnOrigin(width: estW, height: estH)
        let p = CanvasPiece(
            pieceType: .badge,
            x: origin.x,
            y: origin.y,
            width: estW,
            height: estH,
            zIndex: max(320, (pieces.map(\.zIndex).max() ?? 320) + 1),
            titleText: preset.text,
            iconSymbol: preset.symbol,
            badgeStyle: preset.style,
            tone: preset.tone,
            motionEffect: preset.defaultMotion,
            parentId: origin.parentId,
            pageId: origin.pageId
        )
        pieces.append(p)
        selectedId = p.id
        save()
        showToast(origin.inExpandState2 ? "+ Nhãn → Trạng thái 2" : "+ Nhãn: \(preset.text)")
    }

    func addFxBadge(_ spec: ZeroBadgeSpec) {
        recordUndoCheckpoint()
        StudioHaptics.medium()
        let estW: Double = (spec.shape == .iconOnly) ? 34.0 : max(66.0, min(240.0, Double(spec.text.count) * 8.6 + (spec.icon.isEmpty ? 30.0 : 48.0)))
        let estH: Double = (spec.shape == .iconOnly) ? 34.0 : 28.0
        let origin = spawnOrigin(width: estW, height: estH)
        let p = CanvasPiece(
            pieceType: .badge,
            x: origin.x,
            y: origin.y,
            width: estW,
            height: estH,
            zIndex: max(340, (pieces.map(\.zIndex).max() ?? 340) + 1),
            titleText: spec.text.isEmpty ? spec.name : spec.text,
            iconSymbol: spec.icon,
            badgeStyle: .solidPill,
            tone: .cyan,
            fxBadge: spec,
            parentId: origin.parentId,
            pageId: origin.pageId
        )
        pieces.append(p)
        selectedId = p.id
        save()
        showToast(origin.inExpandState2 ? "+ Nhãn FX → Trạng thái 2" : "+ Nhãn FX: \(spec.text.isEmpty ? spec.name : spec.text)")
    }

    // MARK: - Custom Badges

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
        showToast("✓ Đã lưu nhãn riêng")
    }

    func deleteCustomBadge(_ id: String) {
        StudioHaptics.light()
        customBadges.removeAll { $0.id == id }
        if customBadges.isEmpty {
            UserDefaults.standard.removeObject(forKey: customBadgesKey)
        } else if let data = try? JSONEncoder().encode(customBadges) {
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

    func commitPosition(id: String, x: Double, y: Double) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        recordUndoCheckpoint()

        if let pid = pieces[idx].parentId, let parent = piece(by: pid) {
            let hw = pieces[idx].width / 2.0
            let hh = pieces[idx].height / 2.0
            if isExpandHost(parent) {
                let vis = effectiveVisualSize(of: parent)
                let visW = Double(vis.width)
                let visH = Double(vis.height)
                var nx = max(hw + 2, min(max(hw + 2, visW - hw - 2), (x * 2.0).rounded() / 2.0))
                let ny = max(hh + 2, min(max(hh + 2, visH - hh - 2), (y * 2.0).rounded() / 2.0))
                if abs(nx - visW / 2.0) <= 5.0 { nx = visW / 2.0 }
                pieces[idx].x = nx
                pieces[idx].y = ny
                save()
                return
            }
            let maxY = Double(effectiveScrollContentHeight(for: parent)) - hh - 4.0
            var nx = max(hw + 2, min(parent.width - hw - 2, (x * 2.0).rounded() / 2.0))
            let ny = max(hh + 4, min(max(maxY, hh + 20), (y * 2.0).rounded() / 2.0))
            if abs(nx - parent.width / 2.0) <= 5.0 { nx = parent.width / 2.0 }
            pieces[idx].x = nx
            pieces[idx].y = ny

            // Auto-adopt into an open Expanding Frame inside the same Khung mẹ!
            let movedInScroll = pieces[idx]
            if !isExpandHost(movedInScroll) && movedInScroll.frameRole != .scrollParent {
                if let expHost = pieces
                    .filter({
                        $0.id != movedInScroll.id &&
                        $0.parentId == pid &&
                        $0.pageId == movedInScroll.pageId &&
                        isExpandHost($0) &&
                        liveExpandedIds.contains($0.id) &&
                        visualFrameRect(of: $0).contains(CGPoint(x: nx, y: ny))
                    })
                    .sorted(by: { $0.zIndex > $1.zIndex })
                    .first {
                    let rect = visualFrameRect(of: expHost)
                    pieces[idx].parentId = expHost.id
                    pieces[idx].expandStateOnly = true
                    pieces[idx].x = max(hw + 2, min(max(hw + 2, Double(rect.width) - hw - 2), ((nx - Double(rect.minX)) * 2.0).rounded() / 2.0))
                    pieces[idx].y = max(hh + 2, min(max(hh + 2, Double(rect.height) - hh - 2), ((ny - Double(rect.minY)) * 2.0).rounded() / 2.0))
                    showToast("✓ Đã gắn vào Trạng thái 2")
                }
            }
            save()
            return
        }

        if let ov = activeOverlay, pieces[idx].parentId == nil, pieces[idx].pageId == ov.pageId {
            let box = overlayBoxSize(for: ov)
            let hw = pieces[idx].width / 2.0
            let hh = pieces[idx].height / 2.0
            let minTop: Double = (ov.kind == .morphMenu) ? 8.0 : 36.0
            var nx = max(hw + 4, min(Double(box.width) - hw - 4, (x * 2.0).rounded() / 2.0))
            let ny = max(hh + minTop, min(Double(box.height) - hh - 8, (y * 2.0).rounded() / 2.0))
            if abs(nx - Double(box.width) / 2.0) <= 5.0 { nx = Double(box.width) / 2.0 }
            pieces[idx].x = nx
            pieces[idx].y = ny

            let movedInOv = pieces[idx]
            if !isExpandHost(movedInOv) && movedInOv.frameRole != .scrollParent {
                if let expHost = pieces
                    .filter({
                        $0.id != movedInOv.id &&
                        $0.parentId == nil &&
                        $0.pageId == ov.pageId &&
                        isExpandHost($0) &&
                        liveExpandedIds.contains($0.id) &&
                        visualFrameRect(of: $0).contains(CGPoint(x: nx, y: ny))
                    })
                    .sorted(by: { $0.zIndex > $1.zIndex })
                    .first {
                    let rect = visualFrameRect(of: expHost)
                    pieces[idx].parentId = expHost.id
                    pieces[idx].expandStateOnly = true
                    pieces[idx].x = max(hw + 2, min(max(hw + 2, Double(rect.width) - hw - 2), ((nx - Double(rect.minX)) * 2.0).rounded() / 2.0))
                    pieces[idx].y = max(hh + 2, min(max(hh + 2, Double(rect.height) - hh - 2), ((ny - Double(rect.minY)) * 2.0).rounded() / 2.0))
                    showToast("✓ Đã gắn vào Trạng thái 2")
                }
            }
            save()
            return
        }

        let isPinnedBar = (pieces[idx].parentId == nil && pieces[idx].pageId == nil && pieces[idx].pieceType == .frame && pieces[idx].frameKind == .liquidTabBar)
        let maxCanvasH: Double = (!isPinnedBar && screenConfig.scrollEnabled) ? Double(effectiveMainScrollHeight) : boundsH
        let hw = pieces[idx].width / 2.0
        let hh = pieces[idx].height / 2.0
        var nx = max(hw, min(boundsW - hw, (x * 2.0).rounded() / 2.0))
        var ny = max(hh, min(maxCanvasH - hh, (y * 2.0).rounded() / 2.0))
        if abs(nx - boundsW / 2.0) <= 5.0 { nx = boundsW / 2.0 }
        if !screenConfig.scrollEnabled && abs(ny - boundsH / 2.0) <= 5.0 { ny = boundsH / 2.0 }
        if abs((nx - hw) - 0.0) <= 4.0 { nx = hw }
        if abs((nx + hw) - boundsW) <= 4.0 { nx = boundsW - hw }
        if abs((ny - hh) - 0.0) <= 4.0 { ny = hh }
        if abs((ny + hh) - maxCanvasH) <= 4.0 { ny = maxCanvasH - hh }
        pieces[idx].x = nx
        pieces[idx].y = ny

        let moved = pieces[idx]
        let isLiquidBar = (moved.pieceType == .frame && moved.frameKind == .liquidTabBar)

        // 1. Auto-adopt if dropped inside an OPEN Expanding Frame (Trạng thái 2)!
        if moved.frameRole != .scrollParent && !isExpandHost(moved) && !isLiquidBar {
            if let expHost = pieces
                .filter({
                    $0.id != moved.id &&
                    $0.parentId == nil &&
                    $0.pageId == moved.pageId &&
                    isExpandHost($0) &&
                    liveExpandedIds.contains($0.id) &&
                    visualFrameRect(of: $0).contains(CGPoint(x: nx, y: ny))
                })
                .sorted(by: { $0.zIndex > $1.zIndex })
                .first {
                let rect = visualFrameRect(of: expHost)
                let effW = min(moved.width, max(24.0, Double(rect.width) - 8.0))
                pieces[idx].width = effW
                let effHW = effW / 2.0
                pieces[idx].parentId = expHost.id
                pieces[idx].pageId = expHost.pageId
                pieces[idx].expandStateOnly = true
                pieces[idx].x = max(effHW + 2, min(max(effHW + 2, Double(rect.width) - effHW - 2), ((nx - Double(rect.minX)) * 2.0).rounded() / 2.0))
                pieces[idx].y = max(hh + 2, min(max(hh + 2, Double(rect.height) - hh - 2), ((ny - Double(rect.minY)) * 2.0).rounded() / 2.0))
                showToast("✓ Đã gắn vào Trạng thái 2")
                save()
                return
            }
        }

        // 2. Auto-adopt if dropped inside a live Khung mẹ (matching pageId)!
        if moved.frameRole != .scrollParent && !isLiquidBar {
            if let targetParent = pieces.first(where: {
                $0.id != moved.id &&
                $0.parentId == nil &&
                $0.pageId == moved.pageId &&
                $0.pieceType == .frame &&
                $0.frameRole == .scrollParent &&
                rectOf($0).contains(CGPoint(x: nx, y: ny))
            }) {
                let pLeft = targetParent.x - targetParent.width / 2.0
                let pTop = targetParent.y - targetParent.height / 2.0
                pieces[idx].parentId = targetParent.id
                pieces[idx].pageId = currentPageId(for: targetParent.id)
                pieces[idx].x = max(hw + 4, min(targetParent.width - hw - 4, ((nx - pLeft) * 2.0).rounded() / 2.0))
                pieces[idx].y = max(hh + 8, ((ny - pTop) * 2.0).rounded() / 2.0)
                showToast("✓ Đã gắn vào Khung mẹ")
            }
        }
        save()
    }

    func centerHorizontally(id: String) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        recordUndoCheckpoint()
        StudioHaptics.selection()
        let centerX: Double
        if let pid = pieces[idx].parentId, let parent = piece(by: pid) {
            centerX = Double(effectiveVisualSize(of: parent).width) / 2.0
        } else {
            centerX = boundsW / 2.0
        }
        withAnimation(.easeOut(duration: 0.14)) {
            pieces[idx].x = centerX
        }
        save()
    }

    func updatePiece(_ id: String, mutate: (inout CanvasPiece) -> Void) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        recordCoalescedUndoCheckpoint()
        mutate(&pieces[idx])
        scheduleSave()
    }

    func setSize(id: String, width: Double, height: Double) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        recordCoalescedUndoCheckpoint()
        let maxW: Double
        let maxH: Double
        if let pid = pieces[idx].parentId, let parent = piece(by: pid) {
            let vis = effectiveVisualSize(of: parent)
            maxW = Double(vis.width)
            maxH = isExpandHost(parent) ? Double(vis.height) : boundsH
        } else {
            maxW = boundsW
            maxH = boundsH
        }
        pieces[idx].width = max(Double(pieces[idx].minSize.width), min(maxW, width))
        pieces[idx].height = max(Double(pieces[idx].minSize.height), min(maxH, height))
        if pieces[idx].expandHeight > 0 && pieces[idx].expandHeight < pieces[idx].height + 40.0 {
            pieces[idx].expandHeight = pieces[idx].height + 40.0
        }
        if pieces[idx].parentId == nil {
            let hw = pieces[idx].width / 2.0
            let hh = pieces[idx].height / 2.0
            pieces[idx].x = max(hw, min(boundsW - hw, pieces[idx].x))
            pieces[idx].y = max(hh, min(boundsH - hh, pieces[idx].y))
        }
        scheduleSave()
    }

    func togglePieceLock(_ id: String) {
        StudioHaptics.medium()
        var nowLocked = false
        updatePiece(id) {
            $0.isLocked.toggle()
            nowLocked = $0.isLocked
        }
        showToast(nowLocked ? "🔒 Đã khóa di chuyển" : "🔓 Đã mở khóa di chuyển")
    }

    func bringToFront(_ id: String) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        recordUndoCheckpoint()
        StudioHaptics.light()
        let pid = pieces[idx].parentId
        let pg = pieces[idx].pageId
        let maxZ = pieces.filter { $0.parentId == pid && $0.pageId == pg }.map(\.zIndex).max() ?? 200
        pieces[idx].zIndex = maxZ + 1
        save()
        showToast("Đã đưa lên trên")
    }

    func sendToBack(_ id: String) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        recordUndoCheckpoint()
        StudioHaptics.light()
        let pid = pieces[idx].parentId
        let pg = pieces[idx].pageId
        let minZ = pieces.filter { $0.parentId == pid && $0.pageId == pg }.map(\.zIndex).min() ?? 10
        pieces[idx].zIndex = minZ - 1
        save()
        showToast("Đã đưa xuống dưới")
    }

    func duplicate(_ id: String) {
        guard let orig = pieces.first(where: { $0.id == id }) else { return }
        recordUndoCheckpoint()
        StudioHaptics.medium()
        var copy = orig
        copy.id = "pc_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))"
        copy.targetPageId = ""
        if copy.frameRole == .scrollParent {
            copy.frameRole = .normal
        }
        if let pid = orig.parentId, let parent = piece(by: pid) {
            copy.x = min(parent.width - copy.width / 2 - 4, orig.x)
            copy.y = orig.y + orig.height + 10
        } else {
            copy.x = min(boundsW - copy.width / 2 - 4, orig.x + 14)
            copy.y = min(boundsH - copy.height / 2 - 12, orig.y + 14)
        }
        copy.zIndex = (pieces.map(\.zIndex).max() ?? 200) + 1
        pieces.append(copy)
        if copy.touchMode == .openPage && copy.parentId != nil {
            _ = ensureInnerPage(for: copy.id)
        }
        selectedId = copy.id
        save()
        showToast("Đã nhân đôi")
    }

    func delete(_ id: String) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        recordUndoCheckpoint()
        StudioHaptics.light()
        if pieces[idx].frameRole == .scrollParent || isExpandHost(pieces[idx]) {
            pieces.removeAll { $0.id == id || $0.parentId == id }
            containerNavStacks.removeValue(forKey: id)
            navContainerOrder.removeAll { $0 == id }
            liveExpandedIds.remove(id)
        } else {
            pieces.remove(at: idx)
        }
        if selectedId == id { selectedId = nil }
        if activeOverlay?.ownerPieceId == id { activeOverlay = nil }
        pruneOrphans()
        save()
    }

    func clearCurrentScope() {
        recordUndoCheckpoint()
        StudioHaptics.medium()
        if let ov = activeOverlay {
            pieces.removeAll { $0.parentId == nil && $0.pageId == ov.pageId }
            selectedId = nil
            pruneOrphans()
            save()
            showToast("Đã xóa sạch nội dung \(ov.title)")
        } else if let openCid = activeOpenContainerId, let curPage = currentPageId(for: openCid) {
            pieces.removeAll { $0.parentId == openCid && $0.pageId == curPage }
            selectedId = nil
            pruneOrphans()
            save()
            showToast("Đã xóa sạch trang con hiện tại")
        } else if let tabPg = activeTabPageId {
            pieces.removeAll { $0.parentId == nil && $0.pageId == tabPg }
            selectedId = nil
            pruneOrphans()
            save()
            showToast("Đã xóa sạch trang \(activeTabPageTitle)")
        } else {
            pieces.removeAll()
            innerPages.removeAll()
            containerNavStacks.removeAll()
            navContainerOrder.removeAll()
            activeTabPageId = nil
            activeTabPageBarId = nil
            activeTabPageTitle = ""
            activeOverlay = nil
            liveHiddenPieceIds.removeAll()
            liveForceExpandedIds.removeAll()
            liveTabFeedbackSeq.removeAll()
            liveTabToggledKeys.removeAll()
            liveTabCounters.removeAll()
            selectedId = nil
            pruneOrphans()
            save()
            showToast("Đã xóa sạch toàn bộ màn hình")
        }
    }

    // MARK: - Strict Anti-Junk Garbage Collector

    func pruneOrphans() {
        // 1. Collect all valid pinned Liquid Tab Bars & pages owned by their tab actions
        let validLiquidBars = pieces.filter {
            $0.parentId == nil && $0.pageId == nil && $0.pieceType == .frame && $0.frameKind == .liquidTabBar
        }
        let validLiquidBarIds = Set(validLiquidBars.map(\.id))
        var reachableTabPages = Set<String>()
        for bar in validLiquidBars {
            let maxCount = bar.liquidTabItems.count
            for (idx, act) in bar.liquidTabActions.enumerated() where idx < maxCount {
                if act.type.ownsPage && !act.targetId.isEmpty {
                    reachableTabPages.insert(act.targetId)
                }
            }
        }

        // 2. Collect all valid scrollParent containers (on main canvas OR inside reachable tab pages)
        let validScrollParentIds = Set(
            pieces.filter {
                $0.parentId == nil &&
                $0.pieceType == .frame &&
                $0.frameRole == .scrollParent &&
                ($0.pageId == nil || reachableTabPages.contains($0.pageId!))
            }.map(\.id)
        )

        // 3. BFS from root faces (pageId == nil) of each valid scrollParent to find reachable inner pages
        var reachablePages = reachableTabPages
        var queue: [(containerId: String, pageId: String?)] = validScrollParentIds.map { ($0, nil) }
        var visitedKeys = Set<String>()

        while !queue.isEmpty {
            let cur = queue.removeFirst()
            let key = "\(cur.containerId)|\(cur.pageId ?? "__root__")"
            if visitedKeys.contains(key) { continue }
            visitedKeys.insert(key)

            for p in pieces where p.parentId == cur.containerId && p.pageId == cur.pageId {
                if p.touchMode == .openPage && !p.targetPageId.isEmpty {
                    reachablePages.insert(p.targetPageId)
                    queue.append((cur.containerId, p.targetPageId))
                }
            }
        }

        // 4. Preserve Expanding Frame hosts (Trạng thái 1 <-> 2) anywhere on canvas, tab pages, overlays, or Khung mẹ!
        let validExpandHostIds = Set(
            pieces.filter { p in
                guard isExpandHost(p) else { return false }
                let parentOk = (p.parentId == nil) || validScrollParentIds.contains(p.parentId!)
                let pageOk = (p.pageId == nil) || reachablePages.contains(p.pageId!)
                return parentOk && pageOk
            }.map(\.id)
        )
        let validParentIds = validScrollParentIds.union(validExpandHostIds)

        // Drop any child piece referencing a deleted parent container
        pieces.removeAll { p in
            if let pid = p.parentId, !validParentIds.contains(pid) { return true }
            return false
        }

        // 5. Preserve Morph Menu pages owned by ANY live piece (including inside Expanding Frame State 2!)
        var validMorphOwnerIds = Set<String>()
        var reachableOverlayPages = reachableTabPages
        for p in pieces where p.touchMode == .morphMenu && !p.targetPageId.isEmpty {
            let parentOk = (p.parentId == nil) || validParentIds.contains(p.parentId!)
            let pageOk = (p.pageId == nil) || reachablePages.contains(p.pageId!)
            if parentOk && pageOk {
                validMorphOwnerIds.insert(p.id)
                reachablePages.insert(p.targetPageId)
                reachableOverlayPages.insert(p.targetPageId)
            }
        }

        let validContainerIds = validScrollParentIds.union(validLiquidBarIds).union(validMorphOwnerIds)

        // Prune unreachable inner pages & pieces belonging to deleted sub-pages
        innerPages.removeAll { !validContainerIds.contains($0.containerId) || !reachablePages.contains($0.id) }
        pieces.removeAll { p in
            if let pg = p.pageId, !reachablePages.contains(pg) { return true }
            return false
        }

        if let tabPg = activeTabPageId, !reachableTabPages.contains(tabPg) {
            activeTabPageId = nil
            activeTabPageBarId = nil
            activeTabPageTitle = ""
        }
        if let ov = activeOverlay, !reachableOverlayPages.contains(ov.pageId) {
            activeOverlay = nil
        }

        // Prune navigation stacks
        for cid in Array(containerNavStacks.keys) {
            if !validContainerIds.contains(cid) {
                containerNavStacks.removeValue(forKey: cid)
            } else {
                let filtered = (containerNavStacks[cid] ?? []).filter { reachablePages.contains($0.pageId) }
                if filtered.isEmpty {
                    containerNavStacks.removeValue(forKey: cid)
                } else {
                    containerNavStacks[cid] = filtered
                }
            }
        }
        navContainerOrder.removeAll { containerNavStacks[$0] == nil }

        // Prune temporary UI runtime states
        let validPieceIds = Set(pieces.map(\.id))
        liveExpandedIds = liveExpandedIds.intersection(validPieceIds)
        liveChipIndex = liveChipIndex.filter { validPieceIds.contains($0.key) }
        liveLiquidPulseIds = liveLiquidPulseIds.intersection(validPieceIds)
        liveLiquidLensX = liveLiquidLensX.filter { validPieceIds.contains($0.key) }
        liveLiquidLensRadius = liveLiquidLensRadius.filter { validPieceIds.contains($0.key) }
        liveHiddenPieceIds = liveHiddenPieceIds.intersection(validPieceIds)
        liveForceExpandedIds = liveForceExpandedIds.intersection(validPieceIds)
        liveInputText = liveInputText.filter { validPieceIds.contains($0.key) }
    }

    func showToast(_ msg: String) {
        toastTask?.cancel()
        withAnimation(.easeOut(duration: 0.18)) { toastText = msg }
        toastTask = Task {
            try? await Task.sleep(nanoseconds: 1_900_000_000)
            if !Task.isCancelled {
                withAnimation(.easeOut(duration: 0.2)) { toastText = nil }
            }
        }
    }

    // MARK: - Persistence (Debounced + Zero Empty Junk + Auto-Clean Legacy Keys)

    private func scheduleSave() {
        saveTask?.cancel()
        saveTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 300_000_000)
            guard let self, !Task.isCancelled else { return }
            self.save()
        }
    }

    func flushSaveNow() {
        save()
    }

    private func save() {
        saveTask?.cancel()
        pruneOrphans()
        if pieces.isEmpty && !screenConfig.isAnyFeatureActive {
            UserDefaults.standard.removeObject(forKey: storageKey)
            return
        }
        let ws = StudioWorkspaceV5(pieces: pieces, innerPages: innerPages, screenConfig: screenConfig)
        if let data = try? JSONEncoder().encode(ws) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func load() {
        // Always scrub old legacy keys after migrating
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let ws = try? JSONDecoder().decode(StudioWorkspaceV5.self, from: data) {
            pieces = ws.pieces
            innerPages = ws.innerPages
            screenConfig = ws.screenConfig
            UserDefaults.standard.removeObject(forKey: legacyV41Key)
            UserDefaults.standard.removeObject(forKey: legacyV40Key)
            pruneOrphans()
            return
        }

        if let data = UserDefaults.standard.data(forKey: legacyV41Key),
           let oldWs = try? JSONDecoder().decode(MigratedWorkspaceV4.self, from: data),
           let rootTab = oldWs.tabs.first {
            pieces = rootTab.pieces
            innerPages = []
            UserDefaults.standard.removeObject(forKey: legacyV41Key)
            UserDefaults.standard.removeObject(forKey: legacyV40Key)
            pruneOrphans()
            save()
            return
        }

        if let legacyData = UserDefaults.standard.data(forKey: legacyV40Key),
           let legacyPieces = try? JSONDecoder().decode([CanvasPiece].self, from: legacyData) {
            pieces = legacyPieces
            innerPages = []
            UserDefaults.standard.removeObject(forKey: legacyV40Key)
            pruneOrphans()
            save()
        }
    }
}

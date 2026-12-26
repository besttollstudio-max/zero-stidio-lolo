import SwiftUI
import UIKit

struct LiveRenderItem: Identifiable {
    let id: String
    let piece: CanvasPiece
    let isShared: Bool
}

struct SelectionBarChip: Identifiable, Equatable {
    let id: String
    let label: String
    let isParent: Bool
    let isSelected: Bool
    let tone: StudioSemanticTone
}

@MainActor
final class CanvasStore: ObservableObject {
    @Published var tabs: [StudioTab] = [
        StudioTab(id: "tab_main", name: "Màn Chính", tone: .cyan, parentTabId: nil, pieces: [])
    ]
    @Published var activeTabId: String = "tab_main"
    @Published var navStack: [(tabId: String, effect: StudioOpenEffect)] = []
    @Published var activeTransitionEffect: StudioOpenEffect = .slideRight
    @Published var isNavigatingBack: Bool = false

    @Published var selectedId: String? = nil
    @Published var canvasSize: CGSize = CGSize(width: 390, height: 780)
    @Published var toastText: String? = nil
    @Published var customBadges: [ZeroBadgeSpec] = []
    @Published var spawnEmptyShellByDefault: Bool = true
    @Published var isFullscreenPreview: Bool = false
    @Published var workspaceStyle: StudioSurfaceStyle = .liquidGlass
    @Published var backdropTheme: StudioBackdropTheme = .auroraDark
    @Published var touchFXMode: StudioTouchFXMode = .liquidRipple

    // Live interactive runtime states (always alive right on the canvas!)
    @Published var liveExpandedIds: Set<String> = []
    @Published var liveChipIndex: [String: Int] = [:]
    @Published var liveInputText: [String: String] = [:]
    @Published var liveClockSeed: Date = Date()

    // Undo (20 steps of whole workspace)
    private var undoStack: [[StudioTab]] = []
    var canUndo: Bool { !undoStack.isEmpty }

    private let storageKey = "zero_studio_v4_1_workspace"
    private let legacyV4Key = "zero_studio_v4_minimal_canvas"
    private let customBadgesKey = "zero_studio_v3_custom_badges"
    private var toastTask: Task<Void, Never>? = nil

    init() {
        load()
        loadCustomBadges()
    }

    // MARK: - Active Tab Accessors

    var activeTabIndex: Int {
        tabs.firstIndex(where: { $0.id == activeTabId }) ?? 0
    }

    var activeTab: StudioTab {
        if let t = tabs.first(where: { $0.id == activeTabId }) { return t }
        return tabs[0]
    }

    var pieces: [CanvasPiece] {
        get { tabs[activeTabIndex].pieces }
        set { tabs[activeTabIndex].pieces = newValue }
    }

    var isInsideSubTab: Bool {
        activeTabId != "tab_main" && (!navStack.isEmpty || activeTab.parentTabId != nil)
    }

    var backBreadcrumbTitle: String {
        if let last = navStack.last, let parent = tabs.first(where: { $0.id == last.tabId }) {
            return parent.name
        }
        if let pid = activeTab.parentTabId, let parent = tabs.first(where: { $0.id == pid }) {
            return parent.name
        }
        return "Màn Chính"
    }

    var selectedPiece: CanvasPiece? {
        guard let sid = selectedId else { return nil }
        return pieces.first(where: { $0.id == sid })
    }

    func piece(by id: String) -> CanvasPiece? {
        pieces.first(where: { $0.id == id })
    }

    func tab(by id: String) -> StudioTab? {
        tabs.first(where: { $0.id == id })
    }

    func tabName(for id: String) -> String {
        tabs.first(where: { $0.id == id })?.name ?? "Tab con"
    }

    // Top-level pieces (not nested inside a scrollParent) with stable morph IDs for .fixed frames!
    var activeTopLevelRenderItems: [LiveRenderItem] {
        let top = pieces
            .filter { $0.parentId == nil }
            .sorted { $0.zIndex < $1.zIndex }
        return top.map { p in
            let isShared = (p.frameRole == .fixed || !p.morphKey.isEmpty)
            let renderId = isShared ? "shared_\(p.morphKey.isEmpty ? p.id : p.morphKey)" : "\(activeTabId)_\(p.id)"
            return LiveRenderItem(id: renderId, piece: p, isShared: isShared)
        }
    }

    func childrenOf(_ parentId: String) -> [CanvasPiece] {
        pieces
            .filter { $0.parentId == parentId }
            .sorted { $0.zIndex < $1.zIndex }
    }

    func effectiveScrollContentHeight(for parent: CanvasPiece) -> CGFloat {
        let kids = childrenOf(parent.id)
        let maxBottom = kids.map { $0.y + $0.height / 2.0 }.max() ?? 0
        let autoH = max(parent.height + 64.0, maxBottom + 56.0)
        return CGFloat(max(autoH, parent.scrollContentHeight))
    }

    func pieceDisplayName(_ piece: CanvasPiece) -> String {
        let raw = piece.titleText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !raw.isEmpty {
            let clean = raw.replacingOccurrences(of: "|", with: " / ").replacingOccurrences(of: "\n", with: " ")
            return clean.count > 14 ? String(clean.prefix(13)) + "…" : clean
        }
        if piece.openRole == .subTab && !piece.targetTabId.isEmpty {
            return tabName(for: piece.targetTabId)
        }
        if piece.openRole == .goBack {
            return "Trở về"
        }
        return piece.displayTitle
    }

    // MARK: - Child Picker Bar Under Toolbar (Aaa · bbb · Icon · Nhãn)

    func selectionBarChips(for selected: CanvasPiece) -> [SelectionBarChip] {
        // 1. If selected is nested inside a scrollParent, show [Parent] + all its children
        if let pid = selected.parentId, let parent = piece(by: pid) {
            let kids = childrenOf(pid)
            var out: [SelectionBarChip] = [
                SelectionBarChip(
                    id: parent.id,
                    label: "Khung mẹ",
                    isParent: true,
                    isSelected: false,
                    tone: parent.tone
                )
            ]
            out.append(contentsOf: kids.map { k in
                SelectionBarChip(
                    id: k.id,
                    label: pieceDisplayName(k),
                    isParent: false,
                    isSelected: k.id == selected.id,
                    tone: k.tone
                )
            })
            return out
        }

        // 2. If selected is a scrollParent, show [Khung mẹ] + its nested children
        if selected.pieceType == .frame && selected.frameRole == .scrollParent {
            let kids = childrenOf(selected.id)
            guard !kids.isEmpty else { return [] }
            var out: [SelectionBarChip] = [
                SelectionBarChip(
                    id: selected.id,
                    label: "Khung mẹ",
                    isParent: true,
                    isSelected: true,
                    tone: selected.tone
                )
            ]
            out.append(contentsOf: kids.map { k in
                SelectionBarChip(
                    id: k.id,
                    label: pieceDisplayName(k),
                    isParent: false,
                    isSelected: false,
                    tone: k.tone
                )
            })
            return out
        }

        // 3. Spatial detection for ANY frame (even normal/fixed frames with small Text/Icons/Badges inside!)
        if selected.pieceType == .frame {
            let contained = spatiallyContainedPieces(inside: selected)
            if !contained.isEmpty {
                var out: [SelectionBarChip] = [
                    SelectionBarChip(
                        id: selected.id,
                        label: "Khung",
                        isParent: true,
                        isSelected: true,
                        tone: selected.tone
                    )
                ]
                out.append(contentsOf: contained.map { k in
                    SelectionBarChip(
                        id: k.id,
                        label: pieceDisplayName(k),
                        isParent: false,
                        isSelected: false,
                        tone: k.tone
                    )
                })
                return out
            }
        }

        // 4. If selected is a small piece sitting visually inside a larger frame, offer quick jump back to [Khung] + siblings
        if let container = enclosingFrame(for: selected) {
            let siblings = spatiallyContainedPieces(inside: container)
            var out: [SelectionBarChip] = [
                SelectionBarChip(
                    id: container.id,
                    label: pieceDisplayName(container),
                    isParent: true,
                    isSelected: false,
                    tone: container.tone
                )
            ]
            out.append(contentsOf: siblings.map { k in
                SelectionBarChip(
                    id: k.id,
                    label: pieceDisplayName(k),
                    isParent: false,
                    isSelected: k.id == selected.id,
                    tone: k.tone
                )
            })
            return out
        }

        return []
    }

    private func rectOf(_ p: CanvasPiece) -> CGRect {
        CGRect(x: p.x - p.width / 2.0, y: p.y - p.height / 2.0, width: p.width, height: p.height)
    }

    private func spatiallyContainedPieces(inside frame: CanvasPiece) -> [CanvasPiece] {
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

    private func enclosingFrame(for item: CanvasPiece) -> CanvasPiece? {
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


    // MARK: - Style Warehouse & Apple Touch Physics

    func effectiveStyle(for piece: CanvasPiece) -> StudioSurfaceStyle {
        piece.surfaceStyle ?? workspaceStyle
    }

    func setWorkspaceStyle(_ style: StudioSurfaceStyle) {
        StudioHaptics.medium()
        withAnimation(.spring(response: 0.34, dampingFraction: 0.86)) {
            workspaceStyle = style
            backdropTheme = style.recommendedBackdrop
        }
        save()
        showToast("✦ Phong cách: \(style.title)")
    }

    func setBackdropTheme(_ theme: StudioBackdropTheme) {
        StudioHaptics.selection()
        withAnimation(.easeInOut(duration: 0.25)) {
            backdropTheme = theme
        }
        save()
        showToast("Nền: \(theme.title)")
    }

    func setTouchFXMode(_ mode: StudioTouchFXMode) {
        StudioHaptics.selection()
        touchFXMode = mode
        save()
        showToast("✦ Hiệu ứng chạm: \(mode.title)")
    }

    // MARK: - True 100% Edge-to-Edge Snapping (Tràn ngang · Dính đỉnh · Dính đáy · Tràn full)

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
        showToast("↔ Tràn ngang 100% mép kính")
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
            pieces[freshIdx].cornerRadius = max(24.0, pieces[freshIdx].cornerRadius)
            pieces[freshIdx].frameRole = .fixed
            if pieces[freshIdx].morphKey.isEmpty {
                pieces[freshIdx].morphKey = "topdock_\(pieces[freshIdx].id)"
            }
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
            pieces[freshIdx].cornerRadius = max(26.0, pieces[freshIdx].cornerRadius)
            pieces[freshIdx].frameRole = .fixed
            if pieces[freshIdx].morphKey.isEmpty {
                pieces[freshIdx].morphKey = "botdock_\(pieces[freshIdx].id)"
            }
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

    // MARK: - 6 Apple iPhone 18 Liquid Glass Accessories

    func addAppleAccessory(_ preset: StudioAppleAccessoryPreset) {
        recordUndoCheckpoint()
        StudioHaptics.medium()
        let maxZ = pieces.map(\.zIndex).max() ?? 160

        switch preset {
        case .dynamicIsland:
            let p = CanvasPiece(
                pieceType: .frame,
                frameKind: .coloredBanner,
                x: boundsW / 2.0,
                y: 34.0,
                width: 146.0,
                height: 36.0,
                zIndex: max(450, maxZ + 1),
                cornerRadius: 18.0,
                titleText: "",
                subText: "",
                tone: .green,
                isCleanEmptyFrame: true,
                frameRole: .fixed,
                surfaceStyle: .dynamicIsland
            )
            pieces.append(p)
            selectedId = p.id

        case .liquidDock:
            let h = 92.0
            let p = CanvasPiece(
                pieceType: .frame,
                frameKind: .sectionContainer,
                x: boundsW / 2.0,
                y: boundsH - h / 2.0,
                width: boundsW,
                height: h,
                zIndex: max(380, maxZ + 1),
                cornerRadius: 28.0,
                titleText: "",
                subText: "",
                tone: .cyan,
                isCleanEmptyFrame: true,
                frameRole: .fixed,
                edgeDock: .bottom,
                surfaceStyle: .liquidGlass
            )
            pieces.append(p)
            selectedId = p.id

        case .liquidHeader:
            let h = 114.0
            let p = CanvasPiece(
                pieceType: .frame,
                frameKind: .statusStrip2Tier,
                x: boundsW / 2.0,
                y: h / 2.0,
                width: boundsW,
                height: h,
                zIndex: max(380, maxZ + 1),
                cornerRadius: 26.0,
                titleText: "",
                subText: "",
                tone: .cyan,
                isCleanEmptyFrame: true,
                frameRole: .fixed,
                edgeDock: .top,
                surfaceStyle: .liquidGlass
            )
            pieces.append(p)
            selectedId = p.id

        case .controlTile:
            let p = CanvasPiece(
                pieceType: .frame,
                frameKind: .statMetricCard,
                x: boundsW / 2.0,
                y: boundsH * 0.42,
                width: 164.0,
                height: 152.0,
                zIndex: max(200, maxZ + 1),
                cornerRadius: 26.0,
                titleText: "",
                subText: "",
                tone: .cyan,
                isCleanEmptyFrame: true,
                surfaceStyle: .liquidGlass
            )
            pieces.append(p)
            selectedId = p.id

        case .spatialPill:
            let p = CanvasPiece(
                pieceType: .frame,
                frameKind: .accentBarRow,
                x: boundsW / 2.0,
                y: boundsH * 0.80,
                width: min(296.0, boundsW - 36.0),
                height: 58.0,
                zIndex: max(260, maxZ + 1),
                cornerRadius: 29.0,
                titleText: "",
                subText: "",
                tone: .green,
                isCleanEmptyFrame: true,
                surfaceStyle: .visionSpatial
            )
            pieces.append(p)
            selectedId = p.id

        case .aiGlowBar:
            let p = CanvasPiece(
                pieceType: .frame,
                frameKind: .searchBar,
                x: boundsW / 2.0,
                y: boundsH * 0.46,
                width: min(334.0, boundsW - 24.0),
                height: 52.0,
                zIndex: max(260, maxZ + 1),
                cornerRadius: 26.0,
                titleText: "Hỏi Apple Intelligence...",
                subText: "",
                tone: .purple,
                isCleanEmptyFrame: false,
                surfaceStyle: .prismGlass
            )
            pieces.append(p)
            selectedId = p.id
        }
        save()
        showToast("+ \(preset.title)")
    }

    // MARK: - Undo

    func recordUndoCheckpoint() {
        if let last = undoStack.last, last == tabs { return }
        undoStack.append(tabs)
        if undoStack.count > 20 { undoStack.removeFirst(undoStack.count - 20) }
    }

    func undo() {
        guard let prev = undoStack.popLast() else { return }
        StudioHaptics.medium()
        tabs = prev
        if !tabs.contains(where: { $0.id == activeTabId }) {
            activeTabId = tabs.first?.id ?? "tab_main"
            navStack = []
        }
        if let sid = selectedId, !pieces.contains(where: { $0.id == sid }) {
            selectedId = nil
        }
        save()
        showToast("↩ Đã hoàn tác")
    }

    // MARK: - Live Sub-Tab Navigation (8 Smooth Spring Effects!)

    @discardableResult
    func ensureSubTab(for pieceId: String, preferredName: String? = nil) -> String {
        guard let idx = pieces.firstIndex(where: { $0.id == pieceId }) else { return activeTabId }
        let p = pieces[idx]
        if !p.targetTabId.isEmpty, tabs.contains(where: { $0.id == p.targetTabId }) {
            return p.targetTabId
        }

        let newId = "tab_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))"
        let countNum = max(1, tabs.count)
        let title = preferredName ?? (!p.titleText.isEmpty ? p.titleText : "Tab \(countNum)")

        // Copy any .fixed frames from current tab with matching morphKey so they stay rock-solid or morph smoothly!
        var initialPieces: [CanvasPiece] = []
        for fi in pieces.indices where pieces[fi].frameRole == .fixed && pieces[fi].parentId == nil {
            if pieces[fi].morphKey.isEmpty {
                pieces[fi].morphKey = "fixed_\(pieces[fi].id)"
            }
            var cloned = pieces[fi]
            cloned.id = "pc_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))"
            // If expanding top bar with expandDown, stretch smoothly to 300pt on the detail tab!
            if pieces[fi].id == p.id && p.openEffect == .expandDown {
                let topEdge = cloned.y - cloned.height / 2.0
                cloned.height = max(290.0, cloned.height + 200.0)
                cloned.y = topEdge + cloned.height / 2.0
                cloned.openRole = .goBack
                cloned.targetTabId = ""
            }
            initialPieces.append(cloned)
        }

        // Always add a crisp, ready-to-use "< Trở về" button pill so live testing is effortless!
        let topOffset: Double = {
            if let fixedTop = initialPieces.first(where: { $0.y < 140 && $0.height < 120 }) {
                return fixedTop.y + fixedTop.height / 2.0 + 30.0
            }
            return 108.0
        }()
        let backBtn = CanvasPiece(
            pieceType: .badge,
            x: 68,
            y: topOffset,
            width: 96,
            height: 30,
            zIndex: 420,
            titleText: "Trở về",
            iconSymbol: "chevron.left",
            badgeStyle: .iconPill,
            tone: p.tone == .muted ? .cyan : p.tone,
            openRole: .goBack
        )
        initialPieces.append(backBtn)

        let newTab = StudioTab(
            id: newId,
            name: title,
            tone: p.tone,
            parentTabId: activeTabId,
            pieces: initialPieces
        )
        tabs.append(newTab)
        pieces[idx].targetTabId = newId
        save()
        return newId
    }

    func openSubTab(for piece: CanvasPiece) {
        let destId = ensureSubTab(for: piece.id)
        guard destId != activeTabId else { return }
        StudioHaptics.light()
        dismissKeyboard()
        selectedId = nil
        activeTransitionEffect = piece.openEffect
        isNavigatingBack = false
        withAnimation(.spring(response: 0.34, dampingFraction: 0.85)) {
            navStack.append((tabId: activeTabId, effect: piece.openEffect))
            activeTabId = destId
        }
    }

    func goBackTab() {
        StudioHaptics.light()
        dismissKeyboard()
        selectedId = nil
        if let last = navStack.popLast() {
            activeTransitionEffect = last.effect
            isNavigatingBack = true
            withAnimation(.spring(response: 0.34, dampingFraction: 0.85)) {
                activeTabId = last.tabId
            }
        } else if let pid = activeTab.parentTabId, tabs.contains(where: { $0.id == pid }) {
            activeTransitionEffect = .slideRight
            isNavigatingBack = true
            withAnimation(.spring(response: 0.34, dampingFraction: 0.85)) {
                activeTabId = pid
            }
        } else if activeTabId != "tab_main" {
            activeTransitionEffect = .slideRight
            isNavigatingBack = true
            withAnimation(.spring(response: 0.34, dampingFraction: 0.85)) {
                activeTabId = "tab_main"
            }
        }
    }

    func renameTab(_ tabId: String, to newName: String) {
        guard let idx = tabs.firstIndex(where: { $0.id == tabId }) else { return }
        tabs[idx].name = newName
        save()
    }

    func setOpenRole(id: String, role: StudioOpenRole) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        recordUndoCheckpoint()
        StudioHaptics.selection()
        pieces[idx].openRole = role
        if role == .subTab {
            _ = ensureSubTab(for: id)
            showToast("✓ Đã gắn Tab con (chạm viên màu để vào sửa)")
        } else if role == .goBack {
            showToast("✓ Đã gắn nút Trở về")
        }
        save()
    }

    // MARK: - Frame Role: Thường · Cố định · Khung mẹ (Always-Live Scroll Container!)

    func setFrameRole(id: String, role: StudioFrameRole) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        guard pieces[idx].pieceType == .frame else { return }
        let oldRole = pieces[idx].frameRole
        if oldRole == role { return }

        recordUndoCheckpoint()
        StudioHaptics.medium()

        // If previously scrollParent, release children back to top-level canvas coordinates so nothing is lost
        if oldRole == .scrollParent {
            releaseAllChildren(of: id)
        }

        guard let freshIdx = pieces.firstIndex(where: { $0.id == id }) else { return }
        pieces[freshIdx].frameRole = role

        if role == .fixed {
            if pieces[freshIdx].morphKey.isEmpty {
                pieces[freshIdx].morphKey = "fixed_\(pieces[freshIdx].id)"
            }
            showToast("📌 Đã đặt làm Khung cố định")
        } else if role == .scrollParent {
            // Ensure parent is top-level
            if pieces[freshIdx].parentId != nil {
                detachFromParent(id: id)
            }
            let adopted = adoptOverlappingPieces(into: id, silent: true)
            if adopted > 0 {
                showToast("✓ Khung mẹ sống · Đã gom \(adopted) mục con & cuộn mượt!")
            } else {
                showToast("✓ Khung mẹ sống · Thả mục con vào là cuộn luôn!")
            }
        } else {
            pieces[freshIdx].morphKey = ""
            showToast("Đã chuyển về Khung thường")
        }
        save()
    }

    @discardableResult
    func adoptOverlappingPieces(into parentId: String, silent: Bool = false) -> Int {
        guard let parent = piece(by: parentId), parent.frameRole == .scrollParent else { return 0 }
        let pLeft = parent.x - parent.width / 2.0
        let pTop = parent.y - parent.height / 2.0
        let pRect = CGRect(x: pLeft, y: pTop, width: parent.width, height: parent.height)

        var count = 0
        for i in pieces.indices {
            let cand = pieces[i]
            if cand.id == parentId { continue }
            if cand.parentId != nil { continue }
            if cand.frameRole == .scrollParent || cand.frameRole == .fixed { continue }
            if pRect.contains(CGPoint(x: cand.x, y: cand.y)) {
                let localX = max(cand.width / 2.0 + 4, min(parent.width - cand.width / 2.0 - 4, cand.x - pLeft))
                let localY = max(cand.height / 2.0 + 8, cand.y - pTop)
                pieces[i].parentId = parentId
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

    func releaseAllChildren(of parentId: String) {
        guard let parent = piece(by: parentId) else { return }
        let pLeft = parent.x - parent.width / 2.0
        let pTop = parent.y - parent.height / 2.0
        for i in pieces.indices where pieces[i].parentId == parentId {
            pieces[i].parentId = nil
            pieces[i].x = max(20, min(boundsW - 20, pLeft + pieces[i].x))
            pieces[i].y = max(20, min(boundsH - 20, pTop + pieces[i].y))
        }
        save()
    }

    func detachFromParent(id: String) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }),
              let pid = pieces[idx].parentId,
              let parent = piece(by: pid) else { return }
        recordUndoCheckpoint()
        StudioHaptics.light()
        let pLeft = parent.x - parent.width / 2.0
        let pTop = parent.y - parent.height / 2.0
        pieces[idx].parentId = nil
        pieces[idx].x = max(24, min(boundsW - 24, pLeft + pieces[idx].x))
        pieces[idx].y = max(24, min(boundsH - 24, pTop + pieces[idx].y))
        save()
        showToast("Đã tách ra khỏi Khung mẹ")
    }

    func extendScrollHeight(for parentId: String, delta: Double) {
        guard let idx = pieces.firstIndex(where: { $0.id == parentId }) else { return }
        StudioHaptics.light()
        let cur = Double(effectiveScrollContentHeight(for: pieces[idx]))
        pieces[idx].scrollContentHeight = max(pieces[idx].height + 64.0, cur + delta)
        save()
    }

    // MARK: - Live Controls Execution (Works Directly on Canvas!)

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
        withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
            if liveExpandedIds.contains(id) {
                liveExpandedIds.remove(id)
            } else {
                liveExpandedIds.insert(id)
            }
        }
    }

    func handleLiveTap(on piece: CanvasPiece) {
        if piece.openRole == .subTab {
            openSubTab(for: piece)
            return
        }
        if piece.openRole == .goBack {
            goBackTab()
            return
        }
        if piece.pieceType == .widget {
            toggleLiveControl(piece.id)
            return
        }
        if piece.pieceType == .frame {
            switch piece.frameKind {
            case .switchRow, .compactTwoTierRow:
                toggleLiveControl(piece.id)
            case .statusStrip2Tier, .accordionRow:
                toggleLiveExpanded(piece.id)
            default:
                break
            }
        }
    }

    func dismissKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    // MARK: - Spawn Helpers (Auto-Nests Inside Selected Khung Mẹ!)

    private var boundsW: Double { max(320, Double(canvasSize.width)) }
    private var boundsH: Double { max(580, Double(canvasSize.height)) }

    private var activeTargetScrollParent: CanvasPiece? {
        guard let sel = selectedPiece else { return nil }
        if sel.pieceType == .frame && sel.frameRole == .scrollParent {
            return sel
        }
        if let pid = sel.parentId, let parent = piece(by: pid), parent.frameRole == .scrollParent {
            return parent
        }
        return nil
    }

    private func spawnOrigin(width: Double, height: Double, allowNesting: Bool = true) -> (parentId: String?, x: Double, y: Double) {
        if allowNesting, let parent = activeTargetScrollParent {
            let kids = childrenOf(parent.id)
            let lastBottom = kids.map { $0.y + $0.height / 2.0 }.max() ?? 10.0
            let ny = lastBottom + 12.0 + height / 2.0
            let nx = parent.width / 2.0
            return (parent.id, nx, ny)
        }
        let step = Double(pieces.filter { $0.parentId == nil }.count % 6) * 14.0
        let cx = boundsW / 2.0
        let cy = min(boundsH - height / 2 - 20, max(height / 2 + 20, boundsH * 0.34 + step))
        return (nil, cx, cy)
    }

    // Separated Color-Coded Category Spawner (Each gets its own dedicated Sub-Tab!)
    func addColorCategory(_ preset: StudioColorCategoryPreset) {
        recordUndoCheckpoint()
        StudioHaptics.medium()

        let kind = preset.frameKind
        let allowNest = (preset != .topExpand)
        let parent = allowNest ? activeTargetScrollParent : nil
        let targetW = parent != nil ? max(120.0, parent!.width - 20.0) : min(Double(kind.defaultSize.width), boundsW - 18.0)
        let targetH = Double(kind.defaultSize.height)

        let origin: (parentId: String?, x: Double, y: Double)
        if preset == .topExpand {
            origin = (nil, boundsW / 2.0, 114.0)
        } else {
            origin = spawnOrigin(width: targetW, height: targetH, allowNesting: true)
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
            titleText: "",
            subText: "",
            tone: preset.tone,
            isToggledOn: true,
            isCleanEmptyFrame: true,
            motionEffect: preset == .topExpand ? .pulse : .none,
            frameRole: preset.defaultRole,
            parentId: origin.parentId,
            openRole: .subTab,
            openEffect: preset.defaultEffect,
            morphKey: preset == .topExpand ? "top_\(Int.random(in: 1000...9999))" : ""
        )
        pieces.append(p)
        _ = ensureSubTab(for: p.id, preferredName: preset.pillLabel)
        selectedId = p.id
        save()
        showToast("+ \(preset.title) (có sẵn Tab con)")
    }

    func addText(initialText: String = "Tiêu đề mới") {
        recordUndoCheckpoint()
        StudioHaptics.medium()
        let w = min(200.0, (activeTargetScrollParent?.width ?? boundsW) - 28.0)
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
            useMonoFont: !workspaceStyle.prefersRoundedFont,
            parentId: origin.parentId
        )
        pieces.append(p)
        selectedId = p.id
        save()
        showToast("+ Text")
    }

    func addWidget(_ kind: StudioWidgetKind) {
        recordUndoCheckpoint()
        StudioHaptics.medium()
        let sz = kind.defaultSize
        let maxContainerW = activeTargetScrollParent?.width ?? boundsW
        let w = min(Double(sz.width), maxContainerW - 20.0)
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
            parentId: origin.parentId
        )
        pieces.append(p)
        selectedId = p.id
        save()
        showToast("+ \(kind.title)")
    }

    func addFrame(_ kind: StudioFrameKind) {
        recordUndoCheckpoint()
        StudioHaptics.medium()
        let sz = kind.defaultSize
        let allowNest = (kind != .sectionContainer && kind != .statusStrip2Tier)
        let containerW = (allowNest ? activeTargetScrollParent?.width : nil) ?? boundsW
        let w = min(Double(sz.width), containerW - 18.0)
        let h = min(Double(sz.height), boundsH - 28.0)
        let origin = spawnOrigin(width: w, height: h, allowNesting: allowNest)
        let zBase = kind.defaultZLayer
        let maxSame = pieces.filter { $0.zIndex >= zBase && $0.zIndex < zBase + 80 }.map(\.zIndex).max() ?? zBase

        let p = CanvasPiece(
            pieceType: .frame,
            frameKind: kind,
            x: origin.x,
            y: origin.y,
            width: w,
            height: h,
            zIndex: maxSame + 1,
            cornerRadius: kind.defaultRadius,
            titleText: spawnEmptyShellByDefault ? "" : kind.defaultTitleText,
            subText: spawnEmptyShellByDefault ? "" : kind.defaultSubText,
            tone: kind.defaultTone,
            isToggledOn: true,
            isCleanEmptyFrame: spawnEmptyShellByDefault,
            motionEffect: (kind == .statusStrip2Tier || kind == .coloredBanner) ? .pulse : .none,
            parentId: origin.parentId
        )
        pieces.append(p)
        selectedId = p.id
        save()
        showToast("+ \(kind.title)")
    }

    func addIcon(_ preset: StudioIconPreset) {
        recordUndoCheckpoint()
        StudioHaptics.medium()
        let iconDim: Double = workspaceStyle.isGlassFamily ? 42.0 : 30.0
        let origin = spawnOrigin(width: iconDim, height: iconDim)
        let p = CanvasPiece(
            pieceType: .icon,
            x: origin.x,
            y: origin.y,
            width: iconDim,
            height: iconDim,
            zIndex: max(300, (pieces.map(\.zIndex).max() ?? 300) + 1),
            iconSymbol: preset.symbol,
            tone: preset.tone,
            motionEffect: preset.defaultMotion,
            parentId: origin.parentId,
            glassJewel: workspaceStyle.isGlassFamily
        )
        pieces.append(p)
        selectedId = p.id
        save()
        showToast("+ Icon: \(preset.title)")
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
            parentId: origin.parentId
        )
        pieces.append(p)
        selectedId = p.id
        save()
        showToast("+ Nhãn: \(preset.text)")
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
            parentId: origin.parentId
        )
        pieces.append(p)
        selectedId = p.id
        save()
        showToast("+ Nhãn FX: \(spec.text.isEmpty ? spec.name : spec.text)")
    }

    // MARK: - Custom Badges (Preserved)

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

    // MARK: - Piece Manipulation (With Auto-Nesting Into Khung Mẹ!)

    func commitPosition(id: String, x: Double, y: Double) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        recordUndoCheckpoint()

        if let pid = pieces[idx].parentId, let parent = piece(by: pid) {
            // Reposition inside scroll parent's local coordinate space
            let hw = pieces[idx].width / 2.0
            let hh = pieces[idx].height / 2.0
            let maxY = Double(effectiveScrollContentHeight(for: parent)) - hh - 4.0
            pieces[idx].x = max(hw + 2, min(parent.width - hw - 2, (x * 2.0).rounded() / 2.0))
            pieces[idx].y = max(hh + 4, min(max(maxY, hh + 20), (y * 2.0).rounded() / 2.0))
            save()
            return
        }

        let hw = pieces[idx].width / 2.0
        let hh = pieces[idx].height / 2.0
        var nx = max(hw, min(boundsW - hw, (x * 2.0).rounded() / 2.0))
        var ny = max(hh, min(boundsH - hh, (y * 2.0).rounded() / 2.0))
        // Magnetic Apple Center Snap (within 5pt)
        if abs(nx - boundsW / 2.0) <= 5.0 { nx = boundsW / 2.0 }
        if abs(ny - boundsH / 2.0) <= 5.0 { ny = boundsH / 2.0 }
        // Magnetic Edge Snap (within 4pt of glass bezels)
        if abs((nx - hw) - 0.0) <= 4.0 { nx = hw }
        if abs((nx + hw) - boundsW) <= 4.0 { nx = boundsW - hw }
        if abs((ny - hh) - 0.0) <= 4.0 { ny = hh }
        if abs((ny + hh) - boundsH) <= 4.0 { ny = boundsH - hh }
        pieces[idx].x = nx
        pieces[idx].y = ny

        // Auto-adopt if dropped inside a live .scrollParent frame!
        let moved = pieces[idx]
        if moved.frameRole != .scrollParent && moved.frameRole != .fixed {
            if let targetParent = pieces.first(where: {
                $0.id != moved.id &&
                $0.parentId == nil &&
                $0.pieceType == .frame &&
                $0.frameRole == .scrollParent &&
                rectOf($0).contains(CGPoint(x: nx, y: ny))
            }) {
                let pLeft = targetParent.x - targetParent.width / 2.0
                let pTop = targetParent.y - targetParent.height / 2.0
                pieces[idx].parentId = targetParent.id
                pieces[idx].x = max(hw + 4, min(targetParent.width - hw - 4, ((nx - pLeft) * 2.0).rounded() / 2.0))
                pieces[idx].y = max(hh + 8, ((ny - pTop) * 2.0).rounded() / 2.0)
                showToast("✓ Đã gắn vào Khung mẹ (cuộn sống)")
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
            centerX = parent.width / 2.0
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
        mutate(&pieces[idx])
        save()
    }

    func setSize(id: String, width: Double, height: Double) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        let maxW: Double
        let maxH: Double
        if let pid = pieces[idx].parentId, let parent = piece(by: pid) {
            maxW = parent.width
            maxH = boundsH
        } else {
            maxW = boundsW
            maxH = boundsH
        }
        pieces[idx].width = max(Double(pieces[idx].minSize.width), min(maxW, width))
        pieces[idx].height = max(Double(pieces[idx].minSize.height), min(maxH, height))
        if pieces[idx].parentId == nil {
            let hw = pieces[idx].width / 2.0
            let hh = pieces[idx].height / 2.0
            pieces[idx].x = max(hw, min(boundsW - hw, pieces[idx].x))
            pieces[idx].y = max(hh, min(boundsH - hh, pieces[idx].y))
        }
        save()
    }

    func togglePieceLock(_ id: String) {
        StudioHaptics.medium()
        var nowLocked = false
        updatePiece(id) {
            $0.isLocked.toggle()
            nowLocked = $0.isLocked
        }
        showToast(nowLocked ? "🔒 Đã khóa di chuyển (vẫn bấm dùng sống)" : "🔓 Đã mở khóa di chuyển")
    }

    func bringToFront(_ id: String) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        StudioHaptics.light()
        let pid = pieces[idx].parentId
        let maxZ = pieces.filter { $0.parentId == pid }.map(\.zIndex).max() ?? 200
        pieces[idx].zIndex = maxZ + 1
        save()
        showToast("Đã đưa lên trên")
    }

    func sendToBack(_ id: String) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        StudioHaptics.light()
        let pid = pieces[idx].parentId
        let minZ = pieces.filter { $0.parentId == pid }.map(\.zIndex).min() ?? 10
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
        copy.morphKey = ""
        copy.targetTabId = ""
        if let pid = orig.parentId, let parent = piece(by: pid) {
            copy.x = min(parent.width - copy.width / 2 - 4, orig.x)
            copy.y = orig.y + orig.height + 10
        } else {
            copy.x = min(boundsW - copy.width / 2 - 4, orig.x + 14)
            copy.y = min(boundsH - copy.height / 2 - 12, orig.y + 14)
        }
        copy.zIndex = (pieces.map(\.zIndex).max() ?? 200) + 1
        pieces.append(copy)
        if copy.openRole == .subTab {
            _ = ensureSubTab(for: copy.id)
        }
        selectedId = copy.id
        save()
        showToast("Đã nhân đôi")
    }

    func delete(_ id: String) {
        guard let idx = pieces.firstIndex(where: { $0.id == id }) else { return }
        recordUndoCheckpoint()
        StudioHaptics.light()
        // If deleting a scrollParent, release children first so they don't disappear unexpectedly (or remove cleanly)
        if pieces[idx].frameRole == .scrollParent {
            releaseAllChildren(of: id)
        }
        if let freshIdx = pieces.firstIndex(where: { $0.id == id }) {
            pieces.remove(at: freshIdx)
        }
        if selectedId == id { selectedId = nil }
        save()
    }

    func clearCurrentTab() {
        recordUndoCheckpoint()
        StudioHaptics.medium()
        pieces.removeAll()
        selectedId = nil
        save()
        showToast("Đã xóa sạch màn hiện tại")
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

    // MARK: - Persistence (with seamless v4.0 migration)

    private func save() {
        let ws = StudioWorkspaceV4(
            rootTabId: "tab_main",
            tabs: tabs,
            workspaceStyle: workspaceStyle,
            backdropTheme: backdropTheme,
            touchFXMode: touchFXMode
        )
        if let data = try? JSONEncoder().encode(ws) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let ws = try? JSONDecoder().decode(StudioWorkspaceV4.self, from: data),
           !ws.tabs.isEmpty {
            tabs = ws.tabs
            activeTabId = ws.tabs.first?.id ?? "tab_main"
            if let st = ws.workspaceStyle { workspaceStyle = st }
            if let bg = ws.backdropTheme { backdropTheme = bg }
            if let fx = ws.touchFXMode { touchFXMode = fx }
            return
        }
        // Migrate existing pieces from v4.0 if any
        if let legacyData = UserDefaults.standard.data(forKey: legacyV4Key),
           let legacyPieces = try? JSONDecoder().decode([CanvasPiece].self, from: legacyData) {
            tabs = [StudioTab(id: "tab_main", name: "Màn Chính", tone: .cyan, parentTabId: nil, pieces: legacyPieces)]
            activeTabId = "tab_main"
        }
    }
}

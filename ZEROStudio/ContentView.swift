import SwiftUI

// MARK: - 3D Card Flip Transition Modifier (For "Lật thẻ" Effect!)

private struct StudioFlipCardModifier: ViewModifier {
    let angle: Double
    let opacity: Double

    func body(content: Content) -> some View {
        content
            .rotation3DEffect(.degrees(angle), axis: (x: 0, y: 1, z: 0), perspective: 0.48)
            .opacity(opacity)
    }
}

// MARK: - Live Interactive Piece (Apple Liquid Touch · 3D Drag Lift · Full-Bleed!)

struct LiveCanvasPieceView: View {
    let piece: CanvasPiece
    let isSelected: Bool
    let isMovementLocked: Bool
    let isFullscreen: Bool
    @ObservedObject var store: CanvasStore
    let onSelect: () -> Void
    let onDragGuides: (Bool, Bool) -> Void
    let onCommitPosition: (Double, Double) -> Void

    @State private var dragDelta: CGSize = .zero
    @State private var isDragging: Bool = false
    @State private var touchFlashCount: Int = 0
    @State private var tapBounce: Bool = false

    private var activeStyle: StudioSurfaceStyle {
        store.effectiveStyle(for: piece)
    }

    private var isExpandedBox: Bool {
        store.liveExpandedIds.contains(piece.id)
    }

    private var expandedYOffset: CGFloat {
        guard isExpandedBox && piece.pieceType == .frame else { return 0 }
        let baseH = CGFloat(piece.height)
        switch piece.frameKind {
        case .statusStrip2Tier:
            let openH = max(baseH + 236, 326)
            return (openH - baseH) / 2.0
        case .accordionRow:
            let openH = max(baseH + 92, 146)
            return (openH - baseH) / 2.0
        default:
            return 0
        }
    }

    private var isControlLive: Bool {
        isFullscreen || isMovementLocked || piece.pieceType == .widget
    }

    private var tiltAngleY: Double {
        guard isDragging && store.touchFXMode != .minimal else { return 0 }
        return max(-7.5, min(7.5, Double(dragDelta.width) * 0.06))
    }

    private var tiltAngleX: Double {
        guard isDragging && store.touchFXMode != .minimal else { return 0 }
        return max(-5.0, min(5.0, Double(-dragDelta.height) * 0.04))
    }

    private func fireTouchFeedback() {
        touchFlashCount += 1
        guard store.touchFXMode != .minimal else { return }
        withAnimation(.spring(response: 0.16, dampingFraction: 0.55)) {
            tapBounce = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.13) {
            withAnimation(.spring(response: 0.28, dampingFraction: 0.68)) {
                tapBounce = false
            }
        }
    }

    var body: some View {
        let effectiveR = piece.edgeDock == .full ? CGFloat(0) : CGFloat(max(6, piece.cornerRadius))
        let selShape = StudioCornerRoundedShape(radius: effectiveR, corners: piece.edgeDock.uiRectCorners)

        ZStack(alignment: .topTrailing) {
            CanvasPieceBodyView(
                piece: piece,
                activeStyle: activeStyle,
                isPreviewMode: isControlLive,
                previewStartDate: store.liveClockSeed,
                isExpanded: isExpandedBox,
                selectedChip: store.liveChipIndex[piece.id] ?? 0,
                inputText: store.liveInputText[piece.id] ?? "",
                onToggleExpand: {
                    fireTouchFeedback()
                    if !isFullscreen { onSelect() }
                    store.toggleLiveExpanded(piece.id)
                },
                onToggleSwitch: {
                    fireTouchFeedback()
                    if !isFullscreen { onSelect() }
                    store.toggleLiveControl(piece.id)
                },
                onSelectChip: { idx in
                    fireTouchFeedback()
                    StudioHaptics.selection()
                    withAnimation(.easeOut(duration: 0.16)) {
                        store.liveChipIndex[piece.id] = idx
                    }
                },
                onChangeInput: { txt in
                    store.liveInputText[piece.id] = txt
                }
            )
            .allowsHitTesting(isControlLive && piece.openRole == .off)

            // Apple Liquid Glass Touch Ripple / Specular Shimmer Wave
            AppleTouchFlashOverlay(
                triggerCount: touchFlashCount,
                mode: store.touchFXMode,
                accent: piece.tone.color,
                radius: effectiveR,
                corners: piece.edgeDock.uiRectCorners
            )

            // Color-Matched Corner Pill (Tap Anytime To Open Sub-Tab Or Go Back!)
            if !isFullscreen && piece.openRole != .off {
                cornerOpenPill
            }

            // Subtle Lock / Fixed Pin Dot in Edit Mode
            if !isFullscreen && (piece.isLocked || piece.frameRole == .fixed) && piece.openRole == .off {
                HStack(spacing: 3) {
                    if piece.frameRole == .fixed {
                        Image(systemName: "pin.fill")
                            .font(.system(size: 7.5, weight: .bold))
                            .foregroundColor(ZeroTheme.amber)
                    }
                    if piece.isLocked {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 7.5, weight: .bold))
                            .foregroundColor(ZeroTheme.textMuted)
                    }
                }
                .padding(.horizontal, 5).padding(.vertical, 2.5)
                .background(.ultraThinMaterial)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(Color.white.opacity(0.24), lineWidth: 0.7))
                .offset(x: -5, y: 5)
                .allowsHitTesting(false)
            }
        }
        .scaleEffect(isDragging ? 1.03 : (tapBounce ? 0.962 : 1.0))
        .rotation3DEffect(.degrees(tiltAngleY), axis: (x: 0, y: 1, z: 0), perspective: 0.55)
        .rotation3DEffect(.degrees(tiltAngleX), axis: (x: 1, y: 0, z: 0), perspective: 0.55)
        .shadow(
            color: isDragging ? ZeroTheme.cyan.opacity(0.38) : ((isSelected && !isFullscreen) ? piece.tone.color.opacity(0.34) : .clear),
            radius: isDragging ? 16 : ((isSelected && !isFullscreen) ? 9 : 0),
            y: isDragging ? 8 : 0
        )
        .overlay(
            selShape
                .stroke((isSelected && !isFullscreen) ? ZeroTheme.cyan.opacity(0.88) : Color.clear, lineWidth: 1.4)
                .allowsHitTesting(false)
        )
        .contentShape(Rectangle())
        .position(
            x: CGFloat(piece.x) + dragDelta.width,
            y: CGFloat(piece.y) + dragDelta.height + expandedYOffset
        )
        .zIndex(Double(piece.zIndex) + (isDragging ? 1000 : 0) + (isExpandedBox ? 900 : 0))
        .animation(.spring(response: 0.30, dampingFraction: 0.82), value: isExpandedBox)
        .animation(.spring(response: 0.24, dampingFraction: 0.72), value: isDragging)
        .modifier(PieceInteractionModifier(
            isFullscreen: isFullscreen,
            isMovementLocked: isMovementLocked,
            hasOpenAction: piece.openRole != .off,
            isWidgetOrControl: piece.pieceType == .widget || piece.isLiveInteractiveControl,
            pieceCenter: CGPoint(x: piece.x, y: piece.y),
            canvasSize: store.canvasSize,
            isTopLevel: piece.parentId == nil,
            dragDelta: $dragDelta,
            isDragging: $isDragging,
            onSelect: {
                fireTouchFeedback()
                onSelect()
            },
            onLiveTap: {
                fireTouchFeedback()
                store.handleLiveTap(on: piece)
            },
            onDragGuides: onDragGuides,
            onCommit: { dx, dy in
                onDragGuides(false, false)
                onCommitPosition(piece.x + dx, piece.y + dy)
            }
        ))
    }

    private var cornerOpenPill: some View {
        let isBack = piece.openRole == .goBack
        let col = isBack ? ZeroTheme.cyan : (piece.tone == .muted ? ZeroTheme.green : piece.tone.color)
        let txtColor = isBack ? ZeroTheme.bgOuter : (piece.tone == .muted ? ZeroTheme.bgOuter : piece.tone.onSolidText)
        let title = isBack ? "← Trở về" : "→ \(store.tabName(for: piece.targetTabId))"

        return Button(action: {
            fireTouchFeedback()
            if isBack {
                store.goBackTab()
            } else {
                store.openSubTab(for: piece)
            }
        }) {
            Text(title)
                .font(.system(size: 8.8, weight: .bold, design: activeStyle.prefersRoundedFont ? .rounded : .monospaced))
                .foregroundColor(txtColor)
                .lineLimit(1)
                .padding(.horizontal, 8).padding(.vertical, 3.2)
                .background(col)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(Color.white.opacity(activeStyle.isGlassFamily ? 0.55 : 0.0), lineWidth: 0.8))
                .shadow(color: Color.black.opacity(0.45), radius: 5, y: 2)
        }
        .buttonStyle(ZeroScaleButtonStyle(scale: 0.90))
        .offset(x: -5, y: -11)
        .zIndex(40)
    }
}

// Clean Gesture Router: Zero Conflict With ScrollView When Locked + Magnetic Center Guides When Dragging!
private struct PieceInteractionModifier: ViewModifier {
    let isFullscreen: Bool
    let isMovementLocked: Bool
    let hasOpenAction: Bool
    let isWidgetOrControl: Bool
    let pieceCenter: CGPoint
    let canvasSize: CGSize
    let isTopLevel: Bool
    @Binding var dragDelta: CGSize
    @Binding var isDragging: Bool
    let onSelect: () -> Void
    let onLiveTap: () -> Void
    let onDragGuides: (Bool, Bool) -> Void
    let onCommit: (Double, Double) -> Void

    func body(content: Content) -> some View {
        if isFullscreen {
            if hasOpenAction {
                content.onTapGesture { onLiveTap() }
            } else {
                content
            }
        } else if isMovementLocked {
            if hasOpenAction {
                content
                    .onTapGesture { onLiveTap() }
                    .onLongPressGesture(minimumDuration: 0.35) {
                        StudioHaptics.medium()
                        onSelect()
                    }
            } else if isWidgetOrControl {
                content.onTapGesture { onSelect() }
            } else {
                content.onTapGesture { onSelect() }
            }
        } else {
            content.gesture(
                DragGesture(minimumDistance: 0, coordinateSpace: .global)
                    .onChanged { val in
                        let dist = hypot(val.translation.width, val.translation.height)
                        if !isDragging && dist > 3 {
                            StudioHaptics.soft()
                            isDragging = true
                            onSelect()
                        }
                        if isDragging {
                            dragDelta = val.translation
                            if isTopLevel {
                                let curX = pieceCenter.x + val.translation.width
                                let curY = pieceCenter.y + val.translation.height
                                onDragGuides(
                                    abs(curX - canvasSize.width / 2.0) <= 5.0,
                                    abs(curY - canvasSize.height / 2.0) <= 5.0
                                )
                            }
                        }
                    }
                    .onEnded { val in
                        let d = val.translation
                        let moved = isDragging && (abs(d.width) > 1.5 || abs(d.height) > 1.5)
                        dragDelta = .zero
                        isDragging = false
                        onDragGuides(false, false)
                        if moved {
                            onCommit(Double(d.width), Double(d.height))
                        } else {
                            onSelect()
                        }
                    }
            )
        }
    }
}

// MARK: - Always-Live Scroll Parent Container ("Khung mẹ" — Apple Liquid Glass + Always Live!)

struct ScrollParentContainerView: View {
    let parent: CanvasPiece
    let isSelected: Bool
    let isCanvasLocked: Bool
    let isFullscreen: Bool
    @ObservedObject var store: CanvasStore

    @State private var dragDelta: CGSize = .zero
    @State private var isDragging: Bool = false

    private var parentMovementLocked: Bool {
        isFullscreen || isCanvasLocked || parent.isLocked
    }

    private var activeStyle: StudioSurfaceStyle {
        store.effectiveStyle(for: parent)
    }

    var body: some View {
        let kids = store.childrenOf(parent.id)
        let contentH = store.effectiveScrollContentHeight(for: parent)
        let effectiveR = parent.edgeDock == .full ? CGFloat(0) : CGFloat(parent.cornerRadius)
        let clipShape = StudioCornerRoundedShape(radius: effectiveR, corners: parent.edgeDock.uiRectCorners)
        let accent = parent.tone.color

        ZStack(alignment: .topLeading) {
            // Apple Liquid Glass or ZERO Shell
            StudioSurfaceBackground(
                style: activeStyle,
                accent: accent,
                radius: effectiveR,
                edgeDock: parent.edgeDock,
                hideBorder: parent.hideBorder
            )
            .overlay(
                clipShape.stroke(
                    (isSelected && !isFullscreen) ? ZeroTheme.cyan.opacity(0.92) : Color.clear,
                    lineWidth: 1.5
                )
            )

            // ALWAYS-LIVE VERTICAL SCROLLVIEW (Native Apple Elastic Bounce!)
            ScrollView(.vertical, showsIndicators: false) {
                ZStack(alignment: .topLeading) {
                    Color.clear
                        .frame(width: CGFloat(parent.width), height: contentH)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if !isFullscreen {
                                StudioHaptics.soft()
                                store.selectedId = parent.id
                            }
                        }

                    if kids.isEmpty && !isFullscreen {
                        VStack(spacing: 4) {
                            Image(systemName: "arrow.up.and.down.circle")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(accent.opacity(0.75))
                            Text("Khung mẹ cuộn sống · Kéo hoặc + mục con vào đây")
                                .font(.system(size: 9.6, design: activeStyle.prefersRoundedFont ? .rounded : .monospaced))
                                .foregroundColor(ZeroTheme.textMuted)
                                .multilineTextAlignment(.center)
                        }
                        .frame(width: CGFloat(parent.width) - 24)
                        .position(x: CGFloat(parent.width) / 2.0, y: CGFloat(parent.height) / 2.0)
                        .allowsHitTesting(false)
                    }

                    ForEach(kids) { child in
                        LiveCanvasPieceView(
                            piece: child,
                            isSelected: store.selectedId == child.id,
                            isMovementLocked: isFullscreen || isCanvasLocked || child.isLocked,
                            isFullscreen: isFullscreen,
                            store: store,
                            onSelect: {
                                if store.selectedId != child.id {
                                    StudioHaptics.soft()
                                    store.selectedId = child.id
                                }
                            },
                            onDragGuides: { _, _ in },
                            onCommitPosition: { nx, ny in
                                store.commitPosition(id: child.id, x: nx, y: ny)
                            }
                        )
                    }
                }
                .frame(width: CGFloat(parent.width), height: contentH, alignment: .topLeading)
            }
            .frame(width: CGFloat(parent.width), height: CGFloat(parent.height))
            .clipShape(clipShape)

            // Subtle Top Handle Pill (Tap To Select Parent · Drag To Move Parent When Unlocked!)
            if !isFullscreen {
                HStack(spacing: 5) {
                    Image(systemName: parentMovementLocked ? "lock.fill" : "line.3.horizontal")
                        .font(.system(size: 8.2, weight: .bold))
                    Text("Khung mẹ · \(kids.count)")
                        .font(.system(size: 8.6, weight: .bold, design: activeStyle.prefersRoundedFont ? .rounded : .monospaced))
                }
                .foregroundColor(isSelected ? ZeroTheme.bgOuter : ZeroTheme.green)
                .padding(.horizontal, 8.5).padding(.vertical, 3.2)
                .background(isSelected ? ZeroTheme.cyan : ZeroTheme.badgeGreenBg.opacity(0.92))
                .clipShape(Capsule())
                .overlay(Capsule().stroke((isSelected ? ZeroTheme.cyan : ZeroTheme.green).opacity(0.68), lineWidth: 0.9))
                .offset(x: 10, y: -11)
                .contentShape(Rectangle())
                .onTapGesture {
                    StudioHaptics.soft()
                    store.selectedId = parent.id
                }
                .gesture(
                    DragGesture(minimumDistance: 4, coordinateSpace: .global)
                        .onChanged { val in
                            guard !parentMovementLocked else { return }
                            if !isDragging {
                                isDragging = true
                                store.selectedId = parent.id
                            }
                            dragDelta = val.translation
                        }
                        .onEnded { val in
                            guard !parentMovementLocked else { return }
                            let d = val.translation
                            dragDelta = .zero
                            isDragging = false
                            if abs(d.width) > 1 || abs(d.height) > 1 {
                                store.commitPosition(id: parent.id, x: parent.x + Double(d.width), y: parent.y + Double(d.height))
                            }
                        }
                )
                .zIndex(50)
            }
        }
        .frame(width: CGFloat(parent.width), height: CGFloat(parent.height))
        .scaleEffect(isDragging ? 1.015 : 1.0)
        .shadow(
            color: (isSelected && !isFullscreen) ? ZeroTheme.cyan.opacity(0.28) : .clear,
            radius: 12
        )
        .position(
            x: CGFloat(parent.x) + dragDelta.width,
            y: CGFloat(parent.y) + dragDelta.height
        )
        .zIndex(Double(parent.zIndex) + (isDragging ? 800 : 0))
    }
}

// MARK: - Main Workspace (v4.2 — 100% Edge-to-Edge · Floating Home Orb · Free-Drag Drawer · Apple Liquid Glass!)

struct ContentView: View {
    @StateObject private var store = CanvasStore()
    @State private var showAddSheet: Bool = false
    @State private var showStyleSheet: Bool = false
    @State private var showEditCompartment: Bool = false
    @State private var activeEditTab: StudioEditTab = .text
    @State private var isCanvasLocked: Bool = false
    @State private var showClearAlert: Bool = false

    // Floating AssistiveTouch-Style Home Orb & Freely Draggable Editing Drawer!
    @State private var isPanelOpen: Bool = false
    @State private var homeOrbPos: CGPoint? = nil
    @State private var homeOrbDragOffset: CGSize = .zero
    @State private var isDraggingHomeOrb: Bool = false

    @State private var drawerPos: CGPoint? = nil
    @State private var drawerDragOffset: CGSize = .zero
    @State private var isDraggingDrawer: Bool = false

    // Fullscreen Exit Orb & Magnetic Center Guides
    @State private var fullscreenOrbPos: CGPoint? = nil
    @State private var isDraggingFullscreenOrb: Bool = false
    @State private var showCenterGuideX: Bool = false
    @State private var showCenterGuideY: Bool = false

    // Native iOS Left-Edge Interactive Swipe-Back State
    @State private var edgeSwipeOffset: CGFloat = 0

    private var activeTabTransition: AnyTransition {
        let back = store.isNavigatingBack
        switch store.activeTransitionEffect {
        case .slideRight:
            return .asymmetric(
                insertion: .opacity.combined(with: .move(edge: back ? .leading : .trailing)),
                removal: .opacity
            )
        case .slideLeft:
            return .asymmetric(
                insertion: .opacity.combined(with: .move(edge: back ? .trailing : .leading)),
                removal: .opacity
            )
        case .expandDown:
            return .asymmetric(
                insertion: .opacity.combined(with: .move(edge: back ? .bottom : .top)),
                removal: .opacity
            )
        case .slideUp:
            return .asymmetric(
                insertion: .opacity.combined(with: .move(edge: back ? .top : .bottom)),
                removal: .opacity
            )
        case .slideDown:
            return .asymmetric(
                insertion: .opacity.combined(with: .move(edge: back ? .bottom : .top)),
                removal: .opacity
            )
        case .zoomSpring:
            return .asymmetric(
                insertion: .scale(scale: back ? 1.05 : 0.92).combined(with: .opacity),
                removal: .scale(scale: back ? 0.92 : 1.05).combined(with: .opacity)
            )
        case .fade:
            return .opacity
        case .flipCard:
            return .asymmetric(
                insertion: .modifier(
                    active: StudioFlipCardModifier(angle: back ? -75 : 75, opacity: 0),
                    identity: StudioFlipCardModifier(angle: 0, opacity: 1)
                ),
                removal: .modifier(
                    active: StudioFlipCardModifier(angle: back ? 75 : -75, opacity: 0),
                    identity: StudioFlipCardModifier(angle: 0, opacity: 1)
                )
            )
        }
    }

    var body: some View {
        ZStack {
            // 1. AMBIENT SPACE BACKDROP (SO LIQUID GLASS REFRACTS!)
            StudioBackdropView(theme: store.backdropTheme)

            // 2. TRUE 100% EDGE-TO-EDGE FULL-SCREEN CANVAS (IGNORES SAFE AREA!)
            GeometryReader { fullGeo in
                let renderItems = store.activeTopLevelRenderItems
                let nonSharedTransition = activeTabTransition

                ZStack(alignment: .topLeading) {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture {
                            store.dismissKeyboard()
                            if !store.isFullscreenPreview && store.selectedId != nil {
                                withAnimation(.spring(response: 0.24, dampingFraction: 0.86)) {
                                    store.selectedId = nil
                                    showEditCompartment = false
                                    isPanelOpen = false
                                }
                            } else if isPanelOpen {
                                withAnimation(.spring(response: 0.24, dampingFraction: 0.86)) {
                                    isPanelOpen = false
                                }
                            }
                        }

                    if store.pieces.isEmpty && !store.isFullscreenPreview {
                        blankPlusCenter
                    } else {
                        ForEach(renderItems) { item in
                            if item.piece.pieceType == .frame && item.piece.frameRole == .scrollParent {
                                ScrollParentContainerView(
                                    parent: item.piece,
                                    isSelected: store.selectedId == item.piece.id,
                                    isCanvasLocked: isCanvasLocked,
                                    isFullscreen: store.isFullscreenPreview,
                                    store: store
                                )
                                .transition(item.isShared ? .identity : nonSharedTransition)
                            } else {
                                LiveCanvasPieceView(
                                    piece: item.piece,
                                    isSelected: store.selectedId == item.piece.id,
                                    isMovementLocked: isCanvasLocked || item.piece.isLocked,
                                    isFullscreen: store.isFullscreenPreview,
                                    store: store,
                                    onSelect: {
                                        if store.selectedId != item.piece.id {
                                            StudioHaptics.soft()
                                            store.selectedId = item.piece.id
                                        }
                                        if !isPanelOpen {
                                            withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                                                isPanelOpen = true
                                            }
                                        }
                                    },
                                    onDragGuides: { gx, gy in
                                        if showCenterGuideX != gx || showCenterGuideY != gy {
                                            showCenterGuideX = gx
                                            showCenterGuideY = gy
                                            if gx || gy { StudioHaptics.selection() }
                                        }
                                    },
                                    onCommitPosition: { nx, ny in
                                        store.commitPosition(id: item.piece.id, x: nx, y: ny)
                                    }
                                )
                                .transition(item.isShared ? .identity : nonSharedTransition)
                            }
                        }
                    }

                    // Magnetic Apple Center Snap Hairlines
                    if showCenterGuideX && !store.isFullscreenPreview {
                        Rectangle()
                            .fill(ZeroTheme.cyan.opacity(0.65))
                            .frame(width: 1, height: fullGeo.size.height)
                            .position(x: fullGeo.size.width / 2.0, y: fullGeo.size.height / 2.0)
                            .allowsHitTesting(false)
                    }
                    if showCenterGuideY && !store.isFullscreenPreview {
                        Rectangle()
                            .fill(ZeroTheme.cyan.opacity(0.65))
                            .frame(width: fullGeo.size.width, height: 1)
                            .position(x: fullGeo.size.width / 2.0, y: fullGeo.size.height / 2.0)
                            .allowsHitTesting(false)
                    }

                    // Native iOS Left-Edge Swipe-Back Strip (Active Inside Any Sub-Tab!)
                    if store.isInsideSubTab {
                        Color.clear
                            .frame(width: 26, height: fullGeo.size.height)
                            .contentShape(Rectangle())
                            .gesture(
                                DragGesture(minimumDistance: 10, coordinateSpace: .global)
                                    .onChanged { val in
                                        if val.translation.width > 0 {
                                            edgeSwipeOffset = min(130, val.translation.width * 0.55)
                                        }
                                    }
                                    .onEnded { val in
                                        let shouldPop = val.translation.width > 72
                                        withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) {
                                            edgeSwipeOffset = 0
                                        }
                                        if shouldPop {
                                            store.goBackTab()
                                        }
                                    }
                            )
                            .zIndex(2100)
                    }

                    // 3. FLOATING ASSISTIVE HOME ORB & FREELY DRAGGABLE EDITING DRAWER!
                    if !store.isFullscreenPreview {
                        if isPanelOpen {
                            floatingDraggablePanel(in: fullGeo.size)
                                .transition(.scale(scale: 0.88).combined(with: .opacity))
                        } else {
                            floatingHomeOrb(in: fullGeo.size)
                                .transition(.scale(scale: 0.85).combined(with: .opacity))
                        }
                    } else {
                        fullscreenExitOrb(geo: fullGeo)
                    }
                }
                .frame(width: fullGeo.size.width, height: fullGeo.size.height)
                .offset(x: edgeSwipeOffset)
                .clipped()
                .coordinateSpace(name: "studio_main_canvas")
                .onAppear { store.canvasSize = fullGeo.size }
                .onChange(of: fullGeo.size) { newSize in store.canvasSize = newSize }
            }
            .ignoresSafeArea()

            // 4. FLOATING TOP BAR (NEVER PUSHES OR CROPS THE FULL-BLEED CANVAS!)
            if !store.isFullscreenPreview && (!store.pieces.isEmpty || store.isInsideSubTab) {
                VStack(spacing: 0) {
                    topBar
                    Spacer()
                }
            }

            // 5. CRISP LIQUID GLASS TOAST
            if let toast = store.toastText {
                VStack {
                    Text(toast)
                        .font(.system(size: 11, weight: .semibold, design: store.workspaceStyle.prefersRoundedFont ? .rounded : .monospaced))
                        .foregroundColor(.white)
                        .padding(.horizontal, 14).padding(.vertical, 7.5)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(Color.white.opacity(0.32), lineWidth: 0.9))
                        .shadow(color: Color.black.opacity(0.4), radius: 12, y: 5)
                        .padding(.top, store.isFullscreenPreview ? 12 : 54)
                    Spacer()
                }
                .allowsHitTesting(false)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showAddSheet) {
            AddPickerSheet(store: store)
        }
        .sheet(isPresented: $showStyleSheet) {
            StyleWarehouseSheet(store: store)
        }
        .confirmationDialog("Xóa toàn bộ phần tử trên màn hiện tại?", isPresented: $showClearAlert, titleVisibility: .visible) {
            Button("Xóa sạch màn này", role: .destructive) {
                showEditCompartment = false
                isPanelOpen = false
                store.clearCurrentTab()
            }
            Button("Hủy", role: .cancel) {}
        }
    }

    // MARK: - Floating Top Bar (Sleek Liquid Glass Pills)

    private var topBar: some View {
        HStack(spacing: 6) {
            if store.isInsideSubTab {
                Button(action: { store.goBackTab() }) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left").font(.system(size: 10, weight: .bold))
                        Text(store.backBreadcrumbTitle)
                            .font(.system(size: 10.5, weight: .bold, design: .rounded))
                            .lineLimit(1)
                    }
                    .foregroundColor(ZeroTheme.cyan)
                    .padding(.horizontal, 10).frame(height: 30)
                    .background(.ultraThinMaterial)
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(ZeroTheme.cyan.opacity(0.5), lineWidth: 1))
                }
                .buttonStyle(ZeroScaleButtonStyle())
            } else if store.canUndo {
                Button(action: { store.undo() }) {
                    Image(systemName: "arrow.uturn.backward")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 30, height: 30)
                        .background(.ultraThinMaterial)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Color.white.opacity(0.24), lineWidth: 0.9))
                }
                .buttonStyle(ZeroScaleButtonStyle())
            }

            if store.isInsideSubTab && store.canUndo {
                Button(action: { store.undo() }) {
                    Image(systemName: "arrow.uturn.backward")
                        .font(.system(size: 10.5, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 28, height: 28)
                        .background(.ultraThinMaterial)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Color.white.opacity(0.24), lineWidth: 0.9))
                }
                .buttonStyle(ZeroScaleButtonStyle())
            }

            Spacer(minLength: 4)

            // Style Warehouse Button (Kho Phong Cách Apple / iPhone 18!)
            Button(action: {
                StudioHaptics.light()
                showStyleSheet = true
            }) {
                Image(systemName: "sparkles")
                    .font(.system(size: 11.5, weight: .bold))
                    .foregroundColor(store.workspaceStyle.previewAccent)
                    .frame(width: 30, height: 30)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(store.workspaceStyle.previewAccent.opacity(0.55), lineWidth: 1))
            }
            .buttonStyle(ZeroScaleButtonStyle())

            Button(action: {
                StudioHaptics.medium()
                isCanvasLocked.toggle()
                store.showToast(isCanvasLocked ? "🔒 Khóa di chuyển · Bấm chạy sống trực tiếp!" : "🔓 Đã mở kéo thả")
            }) {
                Image(systemName: isCanvasLocked ? "lock.fill" : "lock.open")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(isCanvasLocked ? ZeroTheme.bgOuter : .white.opacity(0.85))
                    .frame(width: 30, height: 30)
                    .background(isCanvasLocked ? AnyShapeStyle(ZeroTheme.amber) : AnyShapeStyle(.ultraThinMaterial))
                    .clipShape(Circle())
                    .overlay(Circle().stroke(isCanvasLocked ? ZeroTheme.amber : Color.white.opacity(0.24), lineWidth: 0.9))
            }
            .buttonStyle(ZeroScaleButtonStyle())

            Button(action: {
                StudioHaptics.light()
                showClearAlert = true
            }) {
                Image(systemName: "trash")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.white.opacity(0.75))
                    .frame(width: 30, height: 30)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.white.opacity(0.22), lineWidth: 0.9))
            }
            .buttonStyle(ZeroScaleButtonStyle())

            Button(action: {
                StudioHaptics.medium()
                store.selectedId = nil
                showEditCompartment = false
                isPanelOpen = false
                store.dismissKeyboard()
                withAnimation(.easeInOut(duration: 0.2)) {
                    store.isFullscreenPreview = true
                }
            }) {
                HStack(spacing: 4) {
                    Image(systemName: "eye.fill").font(.system(size: 10.5, weight: .bold))
                    Text("Xem").font(.system(size: 11, weight: .bold, design: .rounded))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 10).frame(height: 30)
                .background(.ultraThinMaterial)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(Color.white.opacity(0.26), lineWidth: 0.9))
            }
            .buttonStyle(ZeroScaleButtonStyle())

            Button(action: {
                store.addText()
                activeEditTab = .text
                withAnimation(.spring(response: 0.26, dampingFraction: 0.84)) {
                    isPanelOpen = true
                    showEditCompartment = true
                }
            }) {
                Text("T")
                    .font(.system(size: 12.5, weight: .bold, design: .rounded))
                    .foregroundColor(ZeroTheme.green)
                    .frame(width: 30, height: 30)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(ZeroTheme.green.opacity(0.55), lineWidth: 1))
            }
            .buttonStyle(ZeroScaleButtonStyle())

            Button(action: {
                StudioHaptics.light()
                showAddSheet = true
            }) {
                Image(systemName: "plus")
                    .font(.system(size: 13.5, weight: .bold))
                    .foregroundColor(ZeroTheme.bgOuter)
                    .frame(width: 32, height: 30)
                    .background(ZeroTheme.cyan)
                    .clipShape(Capsule())
                    .shadow(color: ZeroTheme.cyan.opacity(0.35), radius: 6, y: 2)
            }
            .buttonStyle(ZeroScaleButtonStyle())
        }
        .padding(.horizontal, 12)
        .padding(.top, 4)
        .padding(.bottom, 4)
    }

    private var blankPlusCenter: some View {
        HStack(spacing: 14) {
            Button(action: {
                StudioHaptics.medium()
                showAddSheet = true
            }) {
                Image(systemName: "plus")
                    .font(.system(size: 25, weight: .bold))
                    .foregroundColor(ZeroTheme.cyan)
                    .frame(width: 60, height: 60)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(ZeroTheme.cyan.opacity(0.6), lineWidth: 1.2))
                    .shadow(color: ZeroTheme.cyan.opacity(0.22), radius: 14, y: 5)
            }
            .buttonStyle(ZeroScaleButtonStyle(scale: 0.92))

            Button(action: {
                store.addText()
                activeEditTab = .text
                withAnimation(.spring(response: 0.26, dampingFraction: 0.84)) {
                    isPanelOpen = true
                    showEditCompartment = true
                }
            }) {
                Text("T")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(ZeroTheme.green)
                    .frame(width: 60, height: 60)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(ZeroTheme.green.opacity(0.55), lineWidth: 1.2))
                    .shadow(color: ZeroTheme.green.opacity(0.18), radius: 14, y: 5)
            }
            .buttonStyle(ZeroScaleButtonStyle(scale: 0.92))

            Button(action: {
                StudioHaptics.medium()
                showStyleSheet = true
            }) {
                Image(systemName: "sparkles")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(store.workspaceStyle.previewAccent)
                    .frame(width: 60, height: 60)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(store.workspaceStyle.previewAccent.opacity(0.6), lineWidth: 1.2))
                    .shadow(color: store.workspaceStyle.previewAccent.opacity(0.22), radius: 14, y: 5)
            }
            .buttonStyle(ZeroScaleButtonStyle(scale: 0.92))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // =========================================================================
    // MARK: - FLOATING ASSISTIVETOUCH LIQUID GLASS HOME ORB (DRAG ANYWHERE!)
    // =========================================================================

    private func floatingHomeOrb(in size: CGSize) -> some View {
        let base = homeOrbPos ?? CGPoint(x: size.width - 34, y: size.height * 0.68)
        let curX = max(28, min(size.width - 28, base.x + homeOrbDragOffset.width))
        let curY = max(72, min(size.height - 46, base.y + homeOrbDragOffset.height))
        let hasSel = store.selectedPiece != nil
        let accent = hasSel ? ZeroTheme.cyan : store.workspaceStyle.previewAccent

        return ZStack {
            Circle()
                .fill(.ultraThinMaterial)
                .frame(width: 48, height: 48)
                .overlay(
                    Circle().fill(
                        RadialGradient(
                            colors: [Color.white.opacity(0.26), accent.opacity(0.14), .clear],
                            center: .topLeading,
                            startRadius: 2,
                            endRadius: 34
                        )
                    )
                )
                .overlay(
                    Circle().stroke(
                        LinearGradient(
                            colors: [Color.white.opacity(0.75), accent.opacity(0.55), Color.white.opacity(0.22)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.25
                    )
                )
            Circle()
                .fill(Color.white.opacity(hasSel ? 0.94 : 0.78))
                .frame(width: 24, height: 24)
                .overlay(
                    Image(systemName: hasSel ? "slider.horizontal.3" : "circle.grid.2x2.fill")
                        .font(.system(size: 10.5, weight: .bold))
                        .foregroundColor(ZeroTheme.bgOuter)
                )
        }
        .scaleEffect(isDraggingHomeOrb ? 1.08 : 1.0)
        .shadow(color: Color.black.opacity(0.45), radius: 12, y: 5)
        .shadow(color: accent.opacity(0.28), radius: 8)
        .position(x: curX, y: curY)
        .gesture(
            DragGesture(minimumDistance: 0, coordinateSpace: .named("studio_main_canvas"))
                .onChanged { val in
                    let dist = hypot(val.translation.width, val.translation.height)
                    if dist > 4 || isDraggingHomeOrb {
                        isDraggingHomeOrb = true
                        homeOrbDragOffset = val.translation
                    }
                }
                .onEnded { val in
                    if isDraggingHomeOrb {
                        let nx = max(28, min(size.width - 28, base.x + val.translation.width))
                        let ny = max(72, min(size.height - 46, base.y + val.translation.height))
                        withAnimation(.spring(response: 0.30, dampingFraction: 0.80)) {
                            homeOrbPos = CGPoint(x: nx, y: ny)
                            homeOrbDragOffset = .zero
                            isDraggingHomeOrb = false
                        }
                    } else {
                        StudioHaptics.medium()
                        // Spawn drawer near the orb's Y so thumb barely moves!
                        let safeY = max(165, min(size.height - 165, curY))
                        if drawerPos == nil {
                            drawerPos = CGPoint(x: size.width / 2.0, y: safeY)
                        }
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                            isPanelOpen = true
                        }
                    }
                }
        )
        .zIndex(2400)
    }

    // =========================================================================
    // MARK: - FREELY DRAGGABLE FLOATING EDITING PANEL (AUTO-SIZES & NEVER BLOCKS VIEW!)
    // =========================================================================

    private func floatingDraggablePanel(in size: CGSize) -> some View {
        let panelW = min(size.width - 18, 374.0)
        let base = drawerPos ?? CGPoint(x: size.width / 2.0, y: size.height - 185)
        let curX = max(panelW / 2.0 + 6, min(size.width - panelW / 2.0 - 6, base.x + drawerDragOffset.width))
        let curY = max(116, min(size.height - 96, base.y + drawerDragOffset.height))

        return Group {
            if let sel = store.selectedPiece {
                draggableEditingCard(for: sel, panelW: panelW, canvasSize: size, basePos: base)
            } else {
                draggableQuickActionDock(panelW: min(panelW, 336), canvasSize: size, basePos: base)
            }
        }
        .scaleEffect(isDraggingDrawer ? 1.015 : 1.0)
        .position(x: curX, y: curY)
        .zIndex(2500)
    }

    private func draggableQuickActionDock(panelW: CGFloat, canvasSize: CGSize, basePos: CGPoint) -> some View {
        VStack(spacing: 8) {
            // Drag Grip Header
            HStack(spacing: 6) {
                Capsule().fill(Color.white.opacity(0.32)).frame(width: 34, height: 4)
                Spacer()
                Text("ZERO HOME")
                    .font(.system(size: 9.5, weight: .bold, design: .rounded))
                    .foregroundColor(ZeroTheme.textMuted)
                Spacer()
                Button(action: {
                    StudioHaptics.light()
                    withAnimation(.spring(response: 0.26, dampingFraction: 0.84)) {
                        isPanelOpen = false
                    }
                }) {
                    Image(systemName: "minus.circle.fill")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.68))
                }
                .buttonStyle(.plain)
            }
            .contentShape(Rectangle())
            .gesture(panelDragGesture(canvasSize: canvasSize, basePos: basePos, panelW: panelW))

            HStack(spacing: 8) {
                quickHomeBtn("plus", "Thêm", ZeroTheme.cyan) {
                    isPanelOpen = false
                    showAddSheet = true
                }
                quickHomeBtn("textformat", "Chữ", ZeroTheme.green) {
                    store.addText()
                    activeEditTab = .text
                    showEditCompartment = true
                }
                quickHomeBtn("sparkles", "Phong cách", store.workspaceStyle.previewAccent) {
                    isPanelOpen = false
                    showStyleSheet = true
                }
                quickHomeBtn(isCanvasLocked ? "lock.fill" : "lock.open", isCanvasLocked ? "Mở khóa" : "Khóa", ZeroTheme.amber) {
                    StudioHaptics.medium()
                    isCanvasLocked.toggle()
                    store.showToast(isCanvasLocked ? "🔒 Khóa di chuyển · Chạy sống!" : "🔓 Đã mở kéo thả")
                }
                quickHomeBtn("eye.fill", "Xem", .white) {
                    isPanelOpen = false
                    store.isFullscreenPreview = true
                }
            }
        }
        .padding(11)
        .frame(width: panelW)
        .background(
            StudioSurfaceBackground(
                style: store.workspaceStyle == .zeroClassic ? .liquidGlass : store.workspaceStyle,
                accent: ZeroTheme.cyan,
                radius: 20,
                isEmphasized: true
            )
        )
        .shadow(color: Color.black.opacity(0.50), radius: 18, y: 8)
    }

    private func quickHomeBtn(_ icon: String, _ title: String, _ color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 13.5, weight: .bold))
                    .foregroundColor(color)
                    .frame(width: 34, height: 34)
                    .background(Color.white.opacity(0.10))
                    .clipShape(Circle())
                Text(title)
                    .font(.system(size: 8.8, weight: .semibold, design: .rounded))
                    .foregroundColor(.white.opacity(0.9))
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(ZeroScaleButtonStyle(scale: 0.92))
    }

    private func draggableEditingCard(for sel: CanvasPiece, panelW: CGFloat, canvasSize: CGSize, basePos: CGPoint) -> some View {
        let childChips = store.selectionBarChips(for: sel)

        return VStack(spacing: 8) {
            // 1. DRAGGABLE TOP TOOLBAR (Hold & Drag Anywhere On Screen To Clear View!)
            VStack(spacing: 5) {
                Capsule()
                    .fill(Color.white.opacity(isDraggingDrawer ? 0.65 : 0.30))
                    .frame(width: 38, height: 4)

                HStack(spacing: 5.5) {
                    Text(store.pieceDisplayName(sel))
                        .font(.system(size: 10.8, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .padding(.leading, 5)

                    Spacer(minLength: 2)

                    Button(action: {
                        StudioHaptics.selection()
                        withAnimation(.spring(response: 0.26, dampingFraction: 0.84)) {
                            showEditCompartment.toggle()
                        }
                    }) {
                        HStack(spacing: 3.5) {
                            Image(systemName: showEditCompartment ? "chevron.up" : "slider.horizontal.3")
                                .font(.system(size: 9.8, weight: .bold))
                            Text("Sửa").font(.system(size: 10.4, weight: .bold, design: .rounded))
                        }
                        .foregroundColor(showEditCompartment ? ZeroTheme.bgOuter : ZeroTheme.cyan)
                        .padding(.horizontal, 10).frame(height: 28)
                        .background(showEditCompartment ? ZeroTheme.cyan : Color.white.opacity(0.10))
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(ZeroTheme.cyan.opacity(0.55), lineWidth: 0.9))
                    }
                    .buttonStyle(.plain)

                    Button(action: { store.togglePieceLock(sel.id) }) {
                        Image(systemName: sel.isLocked ? "lock.fill" : "lock.open")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(sel.isLocked ? ZeroTheme.bgOuter : .white)
                            .frame(width: 27, height: 27)
                            .background(sel.isLocked ? ZeroTheme.amber : Color.white.opacity(0.10))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)

                    microBtn("square.3.layers.3d.top.filled") { store.bringToFront(sel.id) }
                    microBtn("plus.square.on.square") { store.duplicate(sel.id) }
                    microBtn("trash", tint: ZeroTheme.red) {
                        showEditCompartment = false
                        isPanelOpen = false
                        store.delete(sel.id)
                    }
                    microBtn("minus.circle.fill", tint: .white.opacity(0.75)) {
                        StudioHaptics.light()
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.84)) {
                            isPanelOpen = false
                        }
                    }
                }
                .padding(.horizontal, 6).padding(.vertical, 5)
                .background(Color.black.opacity(0.28))
                .clipShape(Capsule())
                .overlay(Capsule().stroke(Color.white.opacity(0.18), lineWidth: 0.8))
            }
            .contentShape(Rectangle())
            .gesture(panelDragGesture(canvasSize: canvasSize, basePos: basePos, panelW: panelW))

            // 2. CHILD PICKER STRIP RIGHT UNDER TOOLBAR (Aaa · bbb · Icon · Nhãn)
            if !childChips.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(childChips) { chip in
                            Button(action: {
                                StudioHaptics.selection()
                                store.selectedId = chip.id
                            }) {
                                HStack(spacing: 4) {
                                    if chip.isParent {
                                        Image(systemName: "square.dashed")
                                            .font(.system(size: 9, weight: .bold))
                                    } else {
                                        Circle()
                                            .fill(chip.tone.color)
                                            .frame(width: 6, height: 6)
                                    }
                                    Text(chip.label)
                                        .font(.system(size: 9.8, weight: chip.isSelected ? .bold : .semibold, design: .rounded))
                                        .lineLimit(1)
                                }
                                .foregroundColor(chip.isSelected ? ZeroTheme.bgOuter : (chip.isParent ? ZeroTheme.cyan : .white))
                                .padding(.horizontal, 9.5).frame(height: 26)
                                .background(
                                    chip.isSelected
                                        ? ZeroTheme.cyan
                                        : (chip.isParent ? ZeroTheme.badgeCyanBg.opacity(0.85) : Color.black.opacity(0.32))
                                )
                                .clipShape(Capsule())
                                .overlay(
                                    Capsule().stroke(
                                        chip.isSelected ? ZeroTheme.cyan : Color.white.opacity(0.16),
                                        lineWidth: 0.85
                                    )
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 2)
                }
            }

            // 3. EXPANDABLE 6 CAPSULE PILL TABS + AUTO-SIZING COMPARTMENT
            if showEditCompartment {
                VStack(spacing: 9) {
                    let row1: [StudioEditTab] = [.text, .size, .color]
                    let row2: [StudioEditTab] = [.shell, .frame, .open]

                    VStack(spacing: 6) {
                        pillTabRow(row1)
                        pillTabRow(row2)
                    }

                    Rectangle().fill(Color.white.opacity(0.12)).frame(height: 1)

                    activeTabCompartment(for: sel)
                }
                .padding(.top, 1)
                .transition(.opacity)
            }
        }
        .padding(10)
        .frame(width: panelW)
        .background(
            StudioSurfaceBackground(
                style: store.workspaceStyle == .zeroClassic ? .liquidGlass : store.workspaceStyle,
                accent: sel.tone.color,
                radius: 20,
                isEmphasized: true
            )
        )
        .shadow(color: Color.black.opacity(0.55), radius: 20, y: 8)
    }

    private func panelDragGesture(canvasSize: CGSize, basePos: CGPoint, panelW: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 3, coordinateSpace: .named("studio_main_canvas"))
            .onChanged { val in
                if !isDraggingDrawer {
                    StudioHaptics.soft()
                    isDraggingDrawer = true
                }
                drawerDragOffset = val.translation
            }
            .onEnded { val in
                let nx = max(panelW / 2.0 + 6, min(canvasSize.width - panelW / 2.0 - 6, basePos.x + val.translation.width))
                let ny = max(116, min(canvasSize.height - 96, basePos.y + val.translation.height))
                withAnimation(.spring(response: 0.30, dampingFraction: 0.82)) {
                    drawerPos = CGPoint(x: nx, y: ny)
                    drawerDragOffset = .zero
                    isDraggingDrawer = false
                }
            }
    }

    private func pillTabRow(_ tabs: [StudioEditTab]) -> some View {
        HStack(spacing: 6) {
            ForEach(tabs) { tab in
                let on = activeEditTab == tab
                Button(action: {
                    StudioHaptics.selection()
                    withAnimation(.easeOut(duration: 0.16)) {
                        activeEditTab = tab
                    }
                }) {
                    HStack(spacing: 4.5) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 10, weight: .bold))
                        Text(tab.rawValue)
                            .font(.system(size: 10.6, weight: on ? .bold : .semibold, design: .rounded))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .foregroundColor(on ? ZeroTheme.bgOuter : .white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 31)
                    .background(on ? ZeroTheme.green : Color.black.opacity(0.32))
                    .clipShape(Capsule())
                    .overlay(
                        Capsule().stroke(
                            on ? ZeroTheme.green : Color.white.opacity(0.16),
                            lineWidth: 1
                        )
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Focused Compartment Per Pill Tab

    @ViewBuilder
    private func activeTabCompartment(for sel: CanvasPiece) -> some View {
        switch activeEditTab {
        case .text:  textCompartment(sel)
        case .size:  sizeCompartment(sel)
        case .color: colorCompartment(sel)
        case .shell: shellCompartment(sel)
        case .frame: frameRoleCompartment(sel)
        case .open:  openEffectCompartment(sel)
        }
    }

    // 1. TEXT
    @ViewBuilder
    private func textCompartment(_ sel: CanvasPiece) -> some View {
        VStack(spacing: 8) {
            if sel.pieceType == .text {
                TextField("Gõ nội dung chữ...", text: Binding(
                    get: { sel.titleText },
                    set: { v in store.updatePiece(sel.id) { $0.titleText = v } }
                ), axis: .vertical)
                .lineLimit(1...3)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundColor(.white)
                .tint(ZeroTheme.cyan)
                .padding(.horizontal, 10).padding(.vertical, 8)
                .background(Color.black.opacity(0.35))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                sizeSliderRow("Cỡ chữ", value: sel.fontSize, range: 9...36, step: 1, tint: ZeroTheme.green) { fs in
                    store.updatePiece(sel.id) {
                        $0.fontSize = fs
                        let minH = max(20.0, fs * 1.45)
                        if $0.height < minH { $0.height = minH }
                    }
                }

                HStack(spacing: 6) {
                    toggleChip(sel.isBoldText ? "Đậm" : "Thường", active: sel.isBoldText, color: ZeroTheme.green) {
                        store.updatePiece(sel.id) { $0.isBoldText.toggle() }
                    }
                    toggleChip(sel.useMonoFont ? "Mono" : "Apple SF", active: !sel.useMonoFont, color: ZeroTheme.cyan) {
                        store.updatePiece(sel.id) { $0.useMonoFont.toggle() }
                    }
                    Spacer()
                    ForEach(StudioTextAlign.allCases) { al in
                        let on = sel.textAlign == al
                        Button(action: {
                            StudioHaptics.selection()
                            store.updatePiece(sel.id) { $0.textAlign = al }
                        }) {
                            Image(systemName: al.icon)
                                .font(.system(size: 10.5, weight: .bold))
                                .foregroundColor(on ? ZeroTheme.bgOuter : .white)
                                .frame(width: 28, height: 26)
                                .background(on ? ZeroTheme.green : Color.black.opacity(0.32))
                                .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
            } else if sel.pieceType == .badge {
                if let fx = sel.fxBadge {
                    TextField("Gõ chữ nhãn động...", text: Binding(
                        get: { fx.text },
                        set: { v in store.updatePiece(sel.id) { $0.titleText = v; $0.fxBadge?.text = v } }
                    ))
                    .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10).frame(height: 34)
                    .background(Color.black.opacity(0.35))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 5) {
                            ForEach(ZeroBadgeAnim.allCases) { an in
                                toggleChip(an.title, active: fx.anim == an, color: ZeroTheme.green) {
                                    store.updatePiece(sel.id) { $0.fxBadge?.anim = an }
                                }
                            }
                        }
                    }
                } else {
                    TextField("Gõ chữ nhãn...", text: Binding(
                        get: { sel.titleText },
                        set: { v in store.updatePiece(sel.id) { $0.titleText = v } }
                    ))
                    .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10).frame(height: 34)
                    .background(Color.black.opacity(0.35))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 5) {
                            ForEach(StudioBadgeStyle.allCases) { st in
                                toggleChip(st.title, active: sel.badgeStyle == st, color: ZeroTheme.green) {
                                    store.updatePiece(sel.id) {
                                        $0.badgeStyle = st
                                        if st == .counterDot && $0.width > 42 { $0.width = 24; $0.height = 20 }
                                    }
                                }
                            }
                        }
                    }
                }
            } else if sel.pieceType == .widget {
                if sel.widgetKind.supportsCustomText {
                    TextField("Gõ chữ hiển thị...", text: Binding(
                        get: { sel.titleText },
                        set: { v in store.updatePiece(sel.id) { $0.titleText = v } }
                    ))
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10).frame(height: 34)
                    .background(Color.black.opacity(0.35))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                } else {
                    Text("Linh kiện này không dùng chữ riêng. Dùng Phóng to hoặc Màu để chỉnh nhé.")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(ZeroTheme.textMuted)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            } else if sel.pieceType == .icon {
                Text("Icon dùng SF Symbol Apple — qua Phóng to, Màu hoặc Vỏ trống (Ốp kính) để chỉnh.")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(ZeroTheme.textMuted)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                HStack(spacing: 7) {
                    TextField("Chữ chính...", text: Binding(
                        get: { sel.titleText },
                        set: { v in
                            store.updatePiece(sel.id) {
                                $0.titleText = v
                                if !v.isEmpty { $0.isCleanEmptyFrame = false }
                            }
                        }
                    ))
                    .font(.system(size: 12, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 9).frame(height: 34)
                    .background(Color.black.opacity(0.35))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    TextField("Chữ phụ...", text: Binding(
                        get: { sel.subText },
                        set: { v in
                            store.updatePiece(sel.id) {
                                $0.subText = v
                                if !v.isEmpty { $0.isCleanEmptyFrame = false }
                            }
                        }
                    ))
                    .font(.system(size: 11.5, design: .rounded))
                    .foregroundColor(ZeroTheme.textPrimary)
                    .padding(.horizontal, 9).frame(width: 112, height: 34)
                    .background(Color.black.opacity(0.35))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
            }
        }
    }

    // 2. PHÓNG TO + 4 ONE-TAP TRUE 100% EDGE-TO-EDGE FULL-BLEED BUTTONS!
    private func sizeCompartment(_ sel: CanvasPiece) -> some View {
        let maxW: Double = {
            if let pid = sel.parentId, let parent = store.piece(by: pid) {
                return max(80, parent.width)
            }
            return Double(max(320, store.canvasSize.width))
        }()
        let maxFullH = Double(max(580, store.canvasSize.height))

        return VStack(spacing: 7) {
            if sel.pieceType == .icon {
                sizeSliderRow("Cỡ", value: sel.width, range: 14...110, step: 2, tint: ZeroTheme.green) {
                    store.setSize(id: sel.id, width: $0, height: $0)
                }
            } else {
                sizeSliderRow("Rộng", value: sel.width, range: Double(sel.minSize.width)...maxW, step: 2, tint: ZeroTheme.cyan) {
                    store.setSize(id: sel.id, width: $0, height: sel.height)
                }
                let maxH: Double = sel.pieceType == .badge ? 56 : (sel.pieceType == .widget ? 140 : maxFullH)
                sizeSliderRow("Cao", value: sel.height, range: Double(sel.minSize.height)...maxH, step: 2, tint: ZeroTheme.green) {
                    store.setSize(id: sel.id, width: sel.width, height: $0)
                }
                if sel.pieceType == .frame {
                    sizeSliderRow("Bo góc", value: sel.cornerRadius, range: 0...38, step: 1, tint: ZeroTheme.amber) { v in
                        store.updatePiece(sel.id) { $0.cornerRadius = v }
                    }
                }
            }

            // 4 ONE-TAP EDGE-TO-EDGE SNAP BUTTONS FOR FRAMES!
            if sel.pieceType == .frame {
                HStack(spacing: 5) {
                    edgeSnapBtn("Tràn ngang", active: abs(sel.width - maxW) < 2) {
                        store.snapFullWidth(id: sel.id)
                    }
                    edgeSnapBtn("Dính đỉnh", active: sel.edgeDock == .top) {
                        store.snapDockTop(id: sel.id)
                    }
                    edgeSnapBtn("Dính đáy", active: sel.edgeDock == .bottom) {
                        store.snapDockBottom(id: sel.id)
                    }
                    edgeSnapBtn("Tràn full", active: sel.edgeDock == .full) {
                        store.snapFullScreen(id: sel.id)
                    }
                }
            }

            HStack(spacing: 6) {
                toggleChip("Căn giữa", active: false, color: ZeroTheme.cyan) {
                    store.centerHorizontally(id: sel.id)
                }
                toggleChip("Xuống dưới", active: false, color: ZeroTheme.cyan) {
                    store.sendToBack(sel.id)
                }
                if sel.pieceType == .frame && sel.edgeDock != .none {
                    toggleChip("Gỡ dính mép", active: true, color: ZeroTheme.amber) {
                        store.updatePiece(sel.id) { $0.edgeDock = .none }
                    }
                }
                if sel.pieceType == .widget {
                    toggleChip("Cỡ gốc", active: false, color: ZeroTheme.green) {
                        let def = sel.widgetKind.defaultSize
                        store.setSize(id: sel.id, width: Double(def.width), height: Double(def.height))
                    }
                }
                Spacer()
            }
        }
    }

    private func edgeSnapBtn(_ title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 9.2, weight: active ? .bold : .semibold, design: .rounded))
                .lineLimit(1)
                .minimumScaleFactor(0.76)
                .foregroundColor(active ? ZeroTheme.bgOuter : .white)
                .frame(maxWidth: .infinity).frame(height: 27)
                .background(active ? ZeroTheme.green : Color.black.opacity(0.32))
                .clipShape(Capsule())
                .overlay(Capsule().stroke(active ? ZeroTheme.green : Color.white.opacity(0.18), lineWidth: 0.85))
        }
        .buttonStyle(.plain)
    }

    // 3. MÀU
    private func colorCompartment(_ sel: CanvasPiece) -> some View {
        VStack(spacing: 8) {
            tonePickerRow(selected: sel.tone) { t in
                store.updatePiece(sel.id) { $0.tone = t }
            }

            if sel.pieceType == .widget {
                let isLoader = sel.widgetKind.group == .loaders
                HStack(spacing: 6) {
                    toggleChip(
                        isLoader ? (sel.isToggledOn ? "Đang chạy: BẬT" : "Tạm dừng") : (sel.isToggledOn ? "Trạng thái: BẬT" : "Trạng thái: TẮT"),
                        active: sel.isToggledOn,
                        color: ZeroTheme.green
                    ) {
                        store.toggleLiveControl(sel.id)
                    }
                    Spacer()
                }
            }
        }
    }

    // 4. VỎ TRỐNG + ẨN VIỀN + ỐP KÍNH + CHẤT LIỆU RIÊNG!
    private func shellCompartment(_ sel: CanvasPiece) -> some View {
        VStack(spacing: 8) {
            HStack(spacing: 6) {
                if sel.pieceType == .frame {
                    toggleChip(sel.isCleanEmptyFrame ? "Vỏ trống: BẬT" : "Vỏ trống: TẮT", active: sel.isCleanEmptyFrame, color: ZeroTheme.green) {
                        store.updatePiece(sel.id) { $0.isCleanEmptyFrame.toggle() }
                    }
                    toggleChip(sel.hideBorder ? "Ẩn viền: BẬT" : "Ẩn viền", active: sel.hideBorder, color: ZeroTheme.cyan) {
                        store.updatePiece(sel.id) { $0.hideBorder.toggle() }
                    }
                }
                if sel.pieceType == .icon {
                    toggleChip(sel.glassJewel ? "Ốp kính: BẬT" : "Ốp kính Icon", active: sel.glassJewel, color: ZeroTheme.cyan) {
                        store.updatePiece(sel.id) { $0.glassJewel.toggle() }
                    }
                }
                toggleChip(sel.isDisabled ? "Đang mờ" : "Rõ nét", active: sel.isDisabled, color: ZeroTheme.red) {
                    store.updatePiece(sel.id) { $0.isDisabled.toggle() }
                }
                Spacer()
            }

            // Per-piece Material Style Override (Or Inherit From Style Warehouse!)
            if sel.pieceType == .frame || sel.pieceType == .icon {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 5) {
                        toggleChip("Theo Kho", active: sel.surfaceStyle == nil, color: ZeroTheme.green) {
                            store.updatePiece(sel.id) { $0.surfaceStyle = nil }
                        }
                        ForEach(StudioSurfaceStyle.allCases) { st in
                            toggleChip(st.title, active: sel.surfaceStyle == st, color: ZeroTheme.green) {
                                store.updatePiece(sel.id) { $0.surfaceStyle = st }
                            }
                        }
                    }
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 5) {
                    ForEach(StudioMotionEffect.allCases) { m in
                        toggleChip(m.title, active: sel.motionEffect == m, color: ZeroTheme.cyan) {
                            store.updatePiece(sel.id) { $0.motionEffect = m }
                        }
                    }
                }
            }
        }
    }

    // 5. KHUNG (Thường · Cố định · Khung mẹ Cuộn Sống!)
    private func frameRoleCompartment(_ sel: CanvasPiece) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if sel.pieceType == .frame {
                HStack(spacing: 6) {
                    ForEach(StudioFrameRole.allCases) { role in
                        let on = sel.frameRole == role
                        Button(action: {
                            store.setFrameRole(id: sel.id, role: role)
                        }) {
                            HStack(spacing: 4) {
                                Image(systemName: role.icon).font(.system(size: 10, weight: .bold))
                                Text(role.title)
                                    .font(.system(size: 10.2, weight: on ? .bold : .semibold, design: .rounded))
                                    .lineLimit(1)
                            }
                            .foregroundColor(on ? ZeroTheme.bgOuter : .white)
                            .frame(maxWidth: .infinity).frame(height: 30)
                            .background(on ? ZeroTheme.green : Color.black.opacity(0.32))
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(on ? ZeroTheme.green : Color.white.opacity(0.16), lineWidth: 0.9))
                        }
                        .buttonStyle(.plain)
                    }
                }

                Text(sel.frameRole.hint)
                    .font(.system(size: 9.6, design: .monospaced))
                    .foregroundColor(ZeroTheme.textMuted)

                if sel.frameRole == .scrollParent {
                    HStack(spacing: 6) {
                        toggleChip("Gom ô đè lên", active: false, color: ZeroTheme.cyan) {
                            store.adoptOverlappingPieces(into: sel.id)
                        }
                        toggleChip("+ Dài vùng cuộn", active: false, color: ZeroTheme.green) {
                            store.extendScrollHeight(for: sel.id, delta: 140)
                        }
                        Spacer()
                    }
                }
            } else {
                Text("Chọn 1 khung to → bấm \"Khung mẹ\" rồi thả mục con vào là cuộn dọc sống ngay.")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(ZeroTheme.textMuted)
            }

            if sel.parentId != nil {
                HStack(spacing: 6) {
                    toggleChip("Tách khỏi Khung mẹ", active: true, color: ZeroTheme.amber) {
                        store.detachFromParent(id: sel.id)
                    }
                    Spacer()
                }
            }
        }
    }

    // 6. MỞ (Tắt · Tab con · Trở về + 8 Smooth Spring Effects!)
    private func openEffectCompartment(_ sel: CanvasPiece) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                ForEach(StudioOpenRole.allCases) { role in
                    let on = sel.openRole == role
                    Button(action: {
                        store.setOpenRole(id: sel.id, role: role)
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: role.icon).font(.system(size: 10, weight: .bold))
                            Text(role.title)
                                .font(.system(size: 10.2, weight: on ? .bold : .semibold, design: .rounded))
                        }
                        .foregroundColor(on ? ZeroTheme.bgOuter : .white)
                        .frame(maxWidth: .infinity).frame(height: 30)
                        .background(on ? ZeroTheme.green : Color.black.opacity(0.32))
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(on ? ZeroTheme.green : Color.white.opacity(0.16), lineWidth: 0.9))
                    }
                    .buttonStyle(.plain)
                }
            }

            if sel.openRole == .subTab {
                HStack(spacing: 6) {
                    TextField("Tên Tab con...", text: Binding(
                        get: { store.tabName(for: sel.targetTabId) },
                        set: { v in store.renameTab(sel.targetTabId, to: v) }
                    ))
                    .font(.system(size: 11.2, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 9).frame(height: 30)
                    .background(Color.black.opacity(0.35))
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                    Button(action: {
                        store.openSubTab(for: sel)
                    }) {
                        HStack(spacing: 3.5) {
                            Text("Vào Tab")
                            Image(systemName: "arrow.right").font(.system(size: 9, weight: .bold))
                        }
                        .font(.system(size: 10.2, weight: .bold, design: .rounded))
                        .foregroundColor(sel.tone.onSolidText)
                        .padding(.horizontal, 10).frame(height: 30)
                        .background(sel.tone == .muted ? ZeroTheme.green : sel.tone.color)
                        .clipShape(Capsule())
                    }
                    .buttonStyle(ZeroScaleButtonStyle(scale: 0.94))
                }

                let effRow1: [StudioOpenEffect] = [.slideRight, .slideLeft, .expandDown, .slideUp]
                let effRow2: [StudioOpenEffect] = [.slideDown, .zoomSpring, .fade, .flipCard]

                VStack(spacing: 5) {
                    effectPillRow(effRow1, selected: sel.openEffect) { eff in
                        store.updatePiece(sel.id) { $0.openEffect = eff }
                    }
                    effectPillRow(effRow2, selected: sel.openEffect) { eff in
                        store.updatePiece(sel.id) { $0.openEffect = eff }
                    }
                }
            } else if sel.openRole == .goBack {
                Text("Bấm ô này khi khóa (hoặc vuốt từ cạnh trái màn hình kiểu iPhone) để trở về mượt.")
                    .font(.system(size: 9.6, design: .monospaced))
                    .foregroundColor(ZeroTheme.textMuted)
            }
        }
    }

    private func effectPillRow(_ effects: [StudioOpenEffect], selected: StudioOpenEffect, onPick: @escaping (StudioOpenEffect) -> Void) -> some View {
        HStack(spacing: 5) {
            ForEach(effects) { eff in
                let on = selected == eff
                Button(action: {
                    StudioHaptics.selection()
                    onPick(eff)
                }) {
                    Text(eff.title)
                        .font(.system(size: 9.4, weight: on ? .bold : .medium, design: .rounded))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                        .foregroundColor(on ? ZeroTheme.bgOuter : .white)
                        .frame(maxWidth: .infinity).frame(height: 27)
                        .background(on ? ZeroTheme.green : Color.black.opacity(0.32))
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(on ? ZeroTheme.green : Color.white.opacity(0.16), lineWidth: 0.8))
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Fullscreen Exit Orb

    private func fullscreenExitOrb(geo: GeometryProxy) -> some View {
        let curPos = fullscreenOrbPos ?? CGPoint(x: geo.size.width - 30, y: max(96, min(geo.size.height - 96, geo.size.height * 0.78)))
        return ZStack {
            Circle()
                .fill(.ultraThinMaterial)
                .frame(width: 44, height: 44)
                .overlay(Circle().stroke(Color.white.opacity(0.35), lineWidth: 1))
            Image(systemName: "pencil")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.white)
        }
        .position(curPos)
        .gesture(
            DragGesture(minimumDistance: 0, coordinateSpace: .named("studio_main_canvas"))
                .onChanged { val in
                    let dist = hypot(val.translation.width, val.translation.height)
                    if dist > 5 || isDraggingFullscreenOrb {
                        isDraggingFullscreenOrb = true
                        let nx = max(26, min(geo.size.width - 26, val.location.x))
                        let ny = max(72, min(geo.size.height - 72, val.location.y))
                        fullscreenOrbPos = CGPoint(x: nx, y: ny)
                    }
                }
                .onEnded { val in
                    if isDraggingFullscreenOrb {
                        let snapX: CGFloat = (val.location.x < geo.size.width / 2.0) ? 30 : (geo.size.width - 30)
                        let snapY = max(72, min(geo.size.height - 72, val.location.y))
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            fullscreenOrbPos = CGPoint(x: snapX, y: snapY)
                            isDraggingFullscreenOrb = false
                        }
                    } else {
                        StudioHaptics.light()
                        withAnimation(.easeInOut(duration: 0.18)) {
                            store.isFullscreenPreview = false
                        }
                    }
                }
        )
        .zIndex(3000)
    }

    // MARK: - Small UI Helpers

    private func microBtn(_ icon: String, tint: Color = .white, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(tint)
                .frame(width: 27, height: 27)
                .background(Color.white.opacity(0.10))
                .clipShape(Circle())
        }
        .buttonStyle(ZeroScaleButtonStyle())
    }

    private func toggleChip(_ title: String, active: Bool, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: {
            StudioHaptics.selection()
            action()
        }) {
            Text(title)
                .font(.system(size: 9.8, weight: active ? .bold : .semibold, design: .rounded))
                .foregroundColor(active ? ZeroTheme.bgOuter : .white)
                .padding(.horizontal, 10).frame(height: 27)
                .background(active ? color : Color.black.opacity(0.32))
                .clipShape(Capsule())
                .overlay(Capsule().stroke(active ? color : Color.white.opacity(0.16), lineWidth: 0.85))
        }
        .buttonStyle(.plain)
    }

    private func sizeSliderRow(_ label: String, value: Double, range: ClosedRange<Double>, step: Double = 2, tint: Color, onChange: @escaping (Double) -> Void) -> some View {
        HStack(spacing: 8) {
            Text(label)
                .font(.system(size: 10, weight: .semibold, design: .rounded))
                .foregroundColor(.white.opacity(0.75))
                .frame(width: 44, alignment: .leading)
            Slider(value: Binding(get: { value }, set: onChange), in: range, step: step).tint(tint)
            Text("\(Int(value))")
                .font(.system(size: 10, design: .monospaced))
                .monospacedDigit()
                .foregroundColor(tint)
                .frame(width: 30, alignment: .trailing)
        }
    }

    private func tonePickerRow(selected: StudioSemanticTone, onPick: @escaping (StudioSemanticTone) -> Void) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 5) {
                ForEach(StudioSemanticTone.allCases) { t in
                    let on = selected == t
                    Button(action: {
                        StudioHaptics.selection()
                        onPick(t)
                    }) {
                        HStack(spacing: 4) {
                            Circle().fill(t.color).frame(width: 8, height: 8)
                            Text(t.title)
                                .font(.system(size: 9.8, weight: on ? .bold : .medium, design: .rounded))
                                .foregroundColor(on ? ZeroTheme.bgOuter : .white)
                        }
                        .padding(.horizontal, 9).frame(height: 27)
                        .background(on ? ZeroTheme.green : Color.black.opacity(0.32))
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

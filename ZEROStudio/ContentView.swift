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

// MARK: - Live Interactive Piece (120Hz Global Drag When Unlocked · Live Execution When Locked!)

struct LiveCanvasPieceView: View {
    let piece: CanvasPiece
    let isSelected: Bool
    let isMovementLocked: Bool
    let isFullscreen: Bool
    @ObservedObject var store: CanvasStore
    let onSelect: () -> Void
    let onCommitPosition: (Double, Double) -> Void

    @State private var dragDelta: CGSize = .zero
    @State private var isDragging: Bool = false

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

    private var canLiveTapDirect: Bool {
        piece.openRole != .off || piece.pieceType == .widget || piece.isLiveInteractiveControl
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            CanvasPieceBodyView(
                piece: piece,
                isPreviewMode: isControlLive,
                previewStartDate: store.liveClockSeed,
                isExpanded: isExpandedBox,
                selectedChip: store.liveChipIndex[piece.id] ?? 0,
                inputText: store.liveInputText[piece.id] ?? "",
                onToggleExpand: {
                    if !isFullscreen { onSelect() }
                    store.toggleLiveExpanded(piece.id)
                },
                onToggleSwitch: {
                    if !isFullscreen { onSelect() }
                    store.toggleLiveControl(piece.id)
                },
                onSelectChip: { idx in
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
                .background(ZeroTheme.bgOuter.opacity(0.88))
                .clipShape(Capsule())
                .overlay(Capsule().stroke(ZeroTheme.hairline, lineWidth: 0.7))
                .offset(x: -4, y: -6)
                .allowsHitTesting(false)
            }
        }
        .scaleEffect(isDragging ? 1.02 : 1.0)
        .shadow(
            color: isDragging ? ZeroTheme.cyan.opacity(0.32) : ((isSelected && !isFullscreen) ? piece.tone.color.opacity(0.34) : .clear),
            radius: isDragging ? 12 : ((isSelected && !isFullscreen) ? 8 : 0)
        )
        .overlay(
            RoundedRectangle(cornerRadius: CGFloat(max(6, piece.cornerRadius)), style: .continuous)
                .stroke((isSelected && !isFullscreen) ? ZeroTheme.cyan.opacity(0.85) : Color.clear, lineWidth: 1.3)
                .allowsHitTesting(false)
        )
        .contentShape(Rectangle())
        .position(
            x: CGFloat(piece.x) + dragDelta.width,
            y: CGFloat(piece.y) + dragDelta.height + expandedYOffset
        )
        .zIndex(Double(piece.zIndex) + (isDragging ? 1000 : 0) + (isExpandedBox ? 900 : 0))
        .animation(.spring(response: 0.32, dampingFraction: 0.86), value: isExpandedBox)
        .modifier(PieceInteractionModifier(
            isFullscreen: isFullscreen,
            isMovementLocked: isMovementLocked,
            hasOpenAction: piece.openRole != .off,
            isWidgetOrControl: piece.pieceType == .widget || piece.isLiveInteractiveControl,
            dragDelta: $dragDelta,
            isDragging: $isDragging,
            onSelect: onSelect,
            onLiveTap: { store.handleLiveTap(on: piece) },
            onCommit: { dx, dy in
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
            if isBack {
                store.goBackTab()
            } else {
                store.openSubTab(for: piece)
            }
        }) {
            Text(title)
                .font(.system(size: 8.8, weight: .bold, design: .monospaced))
                .foregroundColor(txtColor)
                .lineLimit(1)
                .padding(.horizontal, 7.5).padding(.vertical, 3)
                .background(col)
                .clipShape(Capsule())
                .shadow(color: Color.black.opacity(0.45), radius: 4, y: 2)
        }
        .buttonStyle(ZeroScaleButtonStyle(scale: 0.92))
        .offset(x: -5, y: -11)
        .zIndex(40)
    }
}

// Clean Gesture Router: Zero Conflict With ScrollView When Locked!
private struct PieceInteractionModifier: ViewModifier {
    let isFullscreen: Bool
    let isMovementLocked: Bool
    let hasOpenAction: Bool
    let isWidgetOrControl: Bool
    @Binding var dragDelta: CGSize
    @Binding var isDragging: Bool
    let onSelect: () -> Void
    let onLiveTap: () -> Void
    let onCommit: (Double, Double) -> Void

    func body(content: Content) -> some View {
        if isFullscreen {
            if hasOpenAction {
                content.onTapGesture { onLiveTap() }
            } else {
                content
            }
        } else if isMovementLocked {
            // Movement locked ONLY: native ScrollView swipes pass straight through, taps run live!
            if hasOpenAction {
                content
                    .onTapGesture { onLiveTap() }
                    .onLongPressGesture(minimumDuration: 0.35) {
                        StudioHaptics.medium()
                        onSelect()
                    }
            } else if isWidgetOrControl {
                // Live widget/switch handles its own button tap; fallback tap also selects
                content.onTapGesture { onSelect() }
            } else {
                content.onTapGesture { onSelect() }
            }
        } else {
            // Unlocked: 120Hz smooth global drag + instant tap-to-select!
            content.gesture(
                DragGesture(minimumDistance: 0, coordinateSpace: .global)
                    .onChanged { val in
                        let dist = hypot(val.translation.width, val.translation.height)
                        if !isDragging && dist > 3 {
                            isDragging = true
                            onSelect()
                        }
                        if isDragging {
                            dragDelta = val.translation
                        }
                    }
                    .onEnded { val in
                        let d = val.translation
                        let moved = isDragging && (abs(d.width) > 1.5 || abs(d.height) > 1.5)
                        dragDelta = .zero
                        isDragging = false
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

// MARK: - Always-Live Scroll Parent Container ("Khung mẹ" — Scrollable Right On The Canvas!)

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

    var body: some View {
        let kids = store.childrenOf(parent.id)
        let contentH = store.effectiveScrollContentHeight(for: parent)
        let r = CGFloat(parent.cornerRadius)
        let accent = parent.tone.color

        ZStack(alignment: .topLeading) {
            // Outer Frame Shell (Clean Dark Surface)
            RoundedRectangle(cornerRadius: r, style: .continuous)
                .fill(ZeroTheme.bgInner)
                .overlay(
                    RoundedRectangle(cornerRadius: r, style: .continuous)
                        .stroke(
                            (isSelected && !isFullscreen)
                                ? ZeroTheme.cyan.opacity(0.90)
                                : ZeroTheme.borderOuter.opacity(0.82),
                            lineWidth: (isSelected && !isFullscreen) ? 1.5 : 1.0
                        )
                )

            // ALWAYS-LIVE VERTICAL SCROLLVIEW (Works Both Locked & Unlocked!)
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
                                .foregroundColor(accent.opacity(0.65))
                            Text("Khung mẹ cuộn sống · Kéo hoặc + mục con vào đây")
                                .font(.system(size: 9.6, design: .monospaced))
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
                            onCommitPosition: { nx, ny in
                                store.commitPosition(id: child.id, x: nx, y: ny)
                            }
                        )
                    }
                }
                .frame(width: CGFloat(parent.width), height: contentH, alignment: .topLeading)
            }
            .frame(width: CGFloat(parent.width), height: CGFloat(parent.height))
            .clipShape(RoundedRectangle(cornerRadius: r, style: .continuous))

            // Subtle Top Handle Pill (Tap To Select Parent · Drag To Move Parent When Unlocked!)
            if !isFullscreen {
                HStack(spacing: 5) {
                    Image(systemName: parentMovementLocked ? "lock.fill" : "line.3.horizontal")
                        .font(.system(size: 8.2, weight: .bold))
                    Text("Khung mẹ · \(kids.count)")
                        .font(.system(size: 8.6, weight: .bold, design: .monospaced))
                }
                .foregroundColor(isSelected ? ZeroTheme.bgOuter : ZeroTheme.green)
                .padding(.horizontal, 8).padding(.vertical, 3)
                .background(isSelected ? ZeroTheme.cyan : ZeroTheme.badgeGreenBg.opacity(0.95))
                .clipShape(Capsule())
                .overlay(Capsule().stroke((isSelected ? ZeroTheme.cyan : ZeroTheme.green).opacity(0.65), lineWidth: 0.9))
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
        .scaleEffect(isDragging ? 1.01 : 1.0)
        .shadow(
            color: (isSelected && !isFullscreen) ? ZeroTheme.cyan.opacity(0.24) : .clear,
            radius: 10
        )
        .position(
            x: CGFloat(parent.x) + dragDelta.width,
            y: CGFloat(parent.y) + dragDelta.height
        )
        .zIndex(Double(parent.zIndex) + (isDragging ? 800 : 0))
    }
}

// MARK: - Main Workspace (v4.1 — Live-Editing Studio!)

struct ContentView: View {
    @StateObject private var store = CanvasStore()
    @State private var showAddSheet: Bool = false
    @State private var showEditDrawer: Bool = false
    @State private var activeEditTab: StudioEditTab = .text
    @State private var isCanvasLocked: Bool = false
    @State private var showClearAlert: Bool = false
    @State private var assistivePos: CGPoint? = nil
    @State private var isDraggingAssistive: Bool = false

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
            ZeroTheme.bgOuter.ignoresSafeArea()

            VStack(spacing: 0) {
                if !store.isFullscreenPreview && (!store.pieces.isEmpty || store.isInsideSubTab) {
                    topBar
                }

                GeometryReader { geo in
                    let renderItems = store.activeTopLevelRenderItems
                    let nonSharedTransition = activeTabTransition

                    ZStack(alignment: .topLeading) {
                        ZeroTheme.bgOuter
                            .contentShape(Rectangle())
                            .onTapGesture {
                                store.dismissKeyboard()
                                if !store.isFullscreenPreview && store.selectedId != nil {
                                    withAnimation(.easeOut(duration: 0.14)) {
                                        store.selectedId = nil
                                        showEditDrawer = false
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
                                        },
                                        onCommitPosition: { nx, ny in
                                            store.commitPosition(id: item.piece.id, x: nx, y: ny)
                                        }
                                    )
                                    .transition(item.isShared ? .identity : nonSharedTransition)
                                }
                            }
                        }

                        // Draggable Exit Pencil Orb Only In Fullscreen Preview
                        if store.isFullscreenPreview {
                            fullscreenExitOrb(geo: geo)
                        }
                    }
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .coordinateSpace(name: "studio_main_canvas")
                    .onAppear { store.canvasSize = geo.size }
                    .onChange(of: geo.size) { newSize in store.canvasSize = newSize }
                }
            }

            // Thumb-Friendly Bottom Editing Drawer (Toolbar ON TOP + Child Picker Strip + 6 Pill Tabs!)
            if !store.isFullscreenPreview, let sel = store.selectedPiece {
                VStack(spacing: 0) {
                    Spacer()
                    editingDrawer(for: sel)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }

            // Crisp Floating Toast
            if let toast = store.toastText {
                VStack {
                    Text(toast)
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .foregroundColor(ZeroTheme.textWhite)
                        .padding(.horizontal, 13).padding(.vertical, 7)
                        .background(ZeroTheme.bgInner.opacity(0.95))
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(ZeroTheme.cyan.opacity(0.5), lineWidth: 0.9))
                        .shadow(color: Color.black.opacity(0.4), radius: 10, y: 4)
                        .padding(.top, store.isFullscreenPreview ? 12 : 52)
                    Spacer()
                }
                .allowsHitTesting(false)
                .transition(.opacity)
            }
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showAddSheet) {
            AddPickerSheet(store: store)
        }
        .confirmationDialog("Xóa toàn bộ phần tử trên màn hiện tại?", isPresented: $showClearAlert, titleVisibility: .visible) {
            Button("Xóa sạch màn này", role: .destructive) {
                showEditDrawer = false
                store.clearCurrentTab()
            }
            Button("Hủy", role: .cancel) {}
        }
    }

    // MARK: - Top Bar

    private var topBar: some View {
        HStack(spacing: 6) {
            if store.isInsideSubTab {
                Button(action: { store.goBackTab() }) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left").font(.system(size: 10, weight: .bold))
                        Text(store.backBreadcrumbTitle)
                            .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                            .lineLimit(1)
                    }
                    .foregroundColor(ZeroTheme.cyan)
                    .padding(.horizontal, 10).frame(height: 30)
                    .background(ZeroTheme.badgeCyanBg)
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(ZeroTheme.cyan.opacity(0.45), lineWidth: 1))
                }
                .buttonStyle(ZeroScaleButtonStyle())
            } else if store.canUndo {
                Button(action: { store.undo() }) {
                    Image(systemName: "arrow.uturn.backward")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(ZeroTheme.textPrimary)
                        .frame(width: 30, height: 30)
                        .background(ZeroTheme.bgInner)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(ZeroTheme.hairline, lineWidth: 1))
                }
                .buttonStyle(ZeroScaleButtonStyle())
            }

            if store.isInsideSubTab && store.canUndo {
                Button(action: { store.undo() }) {
                    Image(systemName: "arrow.uturn.backward")
                        .font(.system(size: 10.5, weight: .bold))
                        .foregroundColor(ZeroTheme.textPrimary)
                        .frame(width: 28, height: 28)
                        .background(ZeroTheme.bgInner)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(ZeroTheme.hairline, lineWidth: 1))
                }
                .buttonStyle(ZeroScaleButtonStyle())
            }

            Spacer(minLength: 4)

            Button(action: {
                StudioHaptics.medium()
                isCanvasLocked.toggle()
                store.showToast(isCanvasLocked ? "🔒 Khóa di chuyển · Bấm chạy sống trực tiếp!" : "🔓 Đã mở kéo thả")
            }) {
                Image(systemName: isCanvasLocked ? "lock.fill" : "lock.open")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(isCanvasLocked ? ZeroTheme.bgOuter : ZeroTheme.textMuted)
                    .frame(width: 30, height: 30)
                    .background(isCanvasLocked ? ZeroTheme.amber : ZeroTheme.bgInner)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(isCanvasLocked ? ZeroTheme.amber : ZeroTheme.hairline, lineWidth: 1))
            }
            .buttonStyle(ZeroScaleButtonStyle())

            Button(action: {
                StudioHaptics.light()
                showClearAlert = true
            }) {
                Image(systemName: "trash")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(ZeroTheme.textMuted)
                    .frame(width: 30, height: 30)
                    .background(ZeroTheme.bgInner)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(ZeroTheme.hairline, lineWidth: 1))
            }
            .buttonStyle(ZeroScaleButtonStyle())

            Button(action: {
                StudioHaptics.medium()
                store.selectedId = nil
                showEditDrawer = false
                store.dismissKeyboard()
                withAnimation(.easeInOut(duration: 0.2)) {
                    store.isFullscreenPreview = true
                }
            }) {
                HStack(spacing: 4) {
                    Image(systemName: "eye.fill").font(.system(size: 10.5, weight: .bold))
                    Text("Xem").font(.system(size: 11, weight: .bold, design: .monospaced))
                }
                .foregroundColor(ZeroTheme.textWhite)
                .padding(.horizontal, 10).frame(height: 30)
                .background(ZeroTheme.bgInner)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(ZeroTheme.hairline, lineWidth: 1))
            }
            .buttonStyle(ZeroScaleButtonStyle())

            Button(action: {
                store.addText()
                activeEditTab = .text
                withAnimation(.spring(response: 0.24, dampingFraction: 0.84)) {
                    showEditDrawer = true
                }
            }) {
                Text("T")
                    .font(.system(size: 12.5, weight: .bold, design: .monospaced))
                    .foregroundColor(ZeroTheme.green)
                    .frame(width: 30, height: 30)
                    .background(ZeroTheme.badgeGreenBg)
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(ZeroTheme.green.opacity(0.5), lineWidth: 1))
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
            }
            .buttonStyle(ZeroScaleButtonStyle())
        }
        .padding(.horizontal, 12)
        .padding(.top, 8)
        .padding(.bottom, 6)
    }

    private var blankPlusCenter: some View {
        HStack(spacing: 16) {
            Button(action: {
                StudioHaptics.medium()
                showAddSheet = true
            }) {
                Image(systemName: "plus")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundColor(ZeroTheme.cyan)
                    .frame(width: 62, height: 62)
                    .background(ZeroTheme.bgInner)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(ZeroTheme.cyan.opacity(0.55), lineWidth: 1.2))
                    .shadow(color: ZeroTheme.cyan.opacity(0.18), radius: 14, y: 4)
            }
            .buttonStyle(ZeroScaleButtonStyle(scale: 0.93))

            Button(action: {
                store.addText()
                activeEditTab = .text
                showEditDrawer = true
            }) {
                Text("T")
                    .font(.system(size: 23, weight: .bold, design: .monospaced))
                    .foregroundColor(ZeroTheme.green)
                    .frame(width: 62, height: 62)
                    .background(ZeroTheme.bgInner)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(ZeroTheme.green.opacity(0.5), lineWidth: 1.2))
                    .shadow(color: ZeroTheme.green.opacity(0.14), radius: 14, y: 4)
            }
            .buttonStyle(ZeroScaleButtonStyle(scale: 0.93))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func fullscreenExitOrb(geo: GeometryProxy) -> some View {
        let curPos = assistivePos ?? CGPoint(x: geo.size.width - 30, y: max(96, min(geo.size.height - 96, geo.size.height * 0.78)))
        return ZStack {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.black.opacity(isDraggingAssistive ? 0.82 : 0.56))
                .frame(width: 44, height: 44)
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.white.opacity(0.28), lineWidth: 1))
            Image(systemName: "pencil")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.white)
        }
        .position(curPos)
        .gesture(
            DragGesture(minimumDistance: 0, coordinateSpace: .named("studio_main_canvas"))
                .onChanged { val in
                    let dist = hypot(val.translation.width, val.translation.height)
                    if dist > 5 || isDraggingAssistive {
                        isDraggingAssistive = true
                        let nx = max(26, min(geo.size.width - 26, val.location.x))
                        let ny = max(72, min(geo.size.height - 72, val.location.y))
                        assistivePos = CGPoint(x: nx, y: ny)
                    }
                }
                .onEnded { val in
                    if isDraggingAssistive {
                        let snapX: CGFloat = (val.location.x < geo.size.width / 2.0) ? 30 : (geo.size.width - 30)
                        let snapY = max(72, min(geo.size.height - 72, val.location.y))
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            assistivePos = CGPoint(x: snapX, y: snapY)
                            isDraggingAssistive = false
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

    // =========================================================================
    // MARK: - REDESIGNED THUMB-FRIENDLY EDITING DRAWER (TOOLBAR ON TOP + CHILD STRIP + 6 PILLS!)
    // =========================================================================

    private func editingDrawer(for sel: CanvasPiece) -> some View {
        let childChips = store.selectionBarChips(for: sel)

        return VStack(spacing: 8) {
            // 1. TOP TOOLBAR (Always On Top Of The Drawer — Super Easy For Thumb!)
            HStack(spacing: 6) {
                Text(store.pieceDisplayName(sel))
                    .font(.system(size: 10.8, weight: .bold, design: .monospaced))
                    .foregroundColor(ZeroTheme.textWhite)
                    .lineLimit(1)
                    .padding(.leading, 6)

                Spacer(minLength: 2)

                Button(action: {
                    StudioHaptics.selection()
                    withAnimation(.spring(response: 0.24, dampingFraction: 0.84)) {
                        showEditDrawer.toggle()
                    }
                }) {
                    HStack(spacing: 3.5) {
                        Image(systemName: showEditDrawer ? "chevron.down" : "slider.horizontal.3")
                            .font(.system(size: 10, weight: .bold))
                        Text("Sửa").font(.system(size: 10.5, weight: .bold, design: .monospaced))
                    }
                    .foregroundColor(showEditDrawer ? ZeroTheme.bgOuter : ZeroTheme.cyan)
                    .padding(.horizontal, 10.5).frame(height: 29)
                    .background(showEditDrawer ? ZeroTheme.cyan : ZeroTheme.bgInput)
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(ZeroTheme.cyan.opacity(0.5), lineWidth: 0.9))
                }
                .buttonStyle(.plain)

                Button(action: { store.togglePieceLock(sel.id) }) {
                    Image(systemName: sel.isLocked ? "lock.fill" : "lock.open")
                        .font(.system(size: 10.5, weight: .bold))
                        .foregroundColor(sel.isLocked ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                        .frame(width: 28, height: 28)
                        .background(sel.isLocked ? ZeroTheme.amber : ZeroTheme.bgInput)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)

                microBtn("square.3.layers.3d.top.filled") { store.bringToFront(sel.id) }
                microBtn("plus.square.on.square") { store.duplicate(sel.id) }
                microBtn("trash", tint: ZeroTheme.red) {
                    showEditDrawer = false
                    store.delete(sel.id)
                }
            }
            .padding(.horizontal, 7).padding(.vertical, 6)
            .background(ZeroTheme.bgInput.opacity(0.95))
            .clipShape(Capsule())
            .overlay(Capsule().stroke(ZeroTheme.borderInner.opacity(0.7), lineWidth: 0.9))

            // 2. CHILD PICKER STRIP RIGHT UNDER TOOLBAR (Aaa · bbb · Icon · Nhãn — Zero Mis-Taps!)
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
                                        .font(.system(size: 9.8, weight: chip.isSelected ? .bold : .semibold, design: .monospaced))
                                        .lineLimit(1)
                                }
                                .foregroundColor(chip.isSelected ? ZeroTheme.bgOuter : (chip.isParent ? ZeroTheme.cyan : ZeroTheme.textPrimary))
                                .padding(.horizontal, 9.5).frame(height: 26)
                                .background(
                                    chip.isSelected
                                        ? ZeroTheme.cyan
                                        : (chip.isParent ? ZeroTheme.badgeCyanBg : ZeroTheme.bgOuter.opacity(0.9))
                                )
                                .clipShape(Capsule())
                                .overlay(
                                    Capsule().stroke(
                                        chip.isSelected ? ZeroTheme.cyan : ZeroTheme.hairline,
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

            // 3. EXPANDABLE 6 CAPSULE PILL TABS + FOCUSED COMPARTMENT
            if showEditDrawer {
                VStack(spacing: 10) {
                    // 2 Balanced Rows x 3 Capsule Pills (Active Pill Lights Up Vivid Green!)
                    let row1: [StudioEditTab] = [.text, .size, .color]
                    let row2: [StudioEditTab] = [.shell, .frame, .open]

                    VStack(spacing: 6) {
                        pillTabRow(row1)
                        pillTabRow(row2)
                    }

                    Rectangle().fill(ZeroTheme.hairline).frame(height: 1)

                    // Dedicated Compartment For ONLY The Selected Pill
                    activeTabCompartment(for: sel)
                }
                .padding(.top, 2)
                .transition(.opacity)
            }
        }
        .padding(10)
        .background(ZeroTheme.bgInner.opacity(0.97))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(ZeroTheme.borderInner.opacity(0.72), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.52), radius: 14, y: 4)
        .padding(.horizontal, 10)
        .padding(.bottom, 10)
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
                            .font(.system(size: 10.6, weight: on ? .bold : .semibold, design: .monospaced))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .foregroundColor(on ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 31)
                    .background(on ? ZeroTheme.green : ZeroTheme.bgOuter.opacity(0.92))
                    .clipShape(Capsule())
                    .overlay(
                        Capsule().stroke(
                            on ? ZeroTheme.green : ZeroTheme.hairline,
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
        case .text:
            textCompartment(sel)
        case .size:
            sizeCompartment(sel)
        case .color:
            colorCompartment(sel)
        case .shell:
            shellCompartment(sel)
        case .frame:
            frameRoleCompartment(sel)
        case .open:
            openEffectCompartment(sel)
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
                .font(.system(size: 13, weight: .semibold, design: .monospaced))
                .foregroundColor(ZeroTheme.textWhite)
                .tint(ZeroTheme.cyan)
                .padding(.horizontal, 10).padding(.vertical, 8)
                .background(ZeroTheme.bgInputActive)
                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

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
                    toggleChip(sel.useMonoFont ? "Mono" : "Chuẩn", active: sel.useMonoFont, color: ZeroTheme.cyan) {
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
                                .foregroundColor(on ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                                .frame(width: 28, height: 26)
                                .background(on ? ZeroTheme.green : ZeroTheme.bgInput)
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
                    .font(.system(size: 12.5, weight: .semibold, design: .monospaced))
                    .foregroundColor(ZeroTheme.textWhite)
                    .padding(.horizontal, 10).frame(height: 34)
                    .background(ZeroTheme.bgInputActive)
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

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
                    .font(.system(size: 12.5, weight: .semibold, design: .monospaced))
                    .foregroundColor(ZeroTheme.textWhite)
                    .padding(.horizontal, 10).frame(height: 34)
                    .background(ZeroTheme.bgInputActive)
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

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
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .foregroundColor(ZeroTheme.textWhite)
                    .padding(.horizontal, 10).frame(height: 34)
                    .background(ZeroTheme.bgInputActive)
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                } else {
                    Text("Linh kiện này không dùng chữ riêng. Dùng mục Phóng to hoặc Màu để chỉnh nhé.")
                        .font(.system(size: 10.2, design: .monospaced))
                        .foregroundColor(ZeroTheme.textMuted)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            } else if sel.pieceType == .icon {
                Text("Icon dùng hình ảnh SF Symbol — qua mục Phóng to hoặc Màu để chỉnh cỡ và màu sắc.")
                    .font(.system(size: 10.2, design: .monospaced))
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
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundColor(ZeroTheme.textWhite)
                    .padding(.horizontal, 9).frame(height: 34)
                    .background(ZeroTheme.bgInputActive)
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

                    TextField("Chữ phụ...", text: Binding(
                        get: { sel.subText },
                        set: { v in
                            store.updatePiece(sel.id) {
                                $0.subText = v
                                if !v.isEmpty { $0.isCleanEmptyFrame = false }
                            }
                        }
                    ))
                    .font(.system(size: 11.5, design: .monospaced))
                    .foregroundColor(ZeroTheme.textPrimary)
                    .padding(.horizontal, 9).frame(width: 114, height: 34)
                    .background(ZeroTheme.bgInputActive)
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                }
            }
        }
    }

    // 2. PHÓNG TO (Size + Corner Radius + Align)
    private func sizeCompartment(_ sel: CanvasPiece) -> some View {
        let maxW: Double = {
            if let pid = sel.parentId, let parent = store.piece(by: pid) {
                return max(80, parent.width - 6)
            }
            return Double(max(320, store.canvasSize.width) - 4)
        }()

        return VStack(spacing: 7) {
            if sel.pieceType == .icon {
                sizeSliderRow("Cỡ", value: sel.width, range: 14...96, step: 2, tint: ZeroTheme.green) {
                    store.setSize(id: sel.id, width: $0, height: $0)
                }
            } else {
                sizeSliderRow("Rộng", value: sel.width, range: Double(sel.minSize.width)...maxW, step: 2, tint: ZeroTheme.cyan) {
                    store.setSize(id: sel.id, width: $0, height: sel.height)
                }
                let maxH: Double = sel.pieceType == .badge ? 56 : (sel.pieceType == .widget ? 140 : 640)
                sizeSliderRow("Cao", value: sel.height, range: Double(sel.minSize.height)...maxH, step: 2, tint: ZeroTheme.green) {
                    store.setSize(id: sel.id, width: sel.width, height: $0)
                }
                if sel.pieceType == .frame {
                    sizeSliderRow("Bo góc", value: sel.cornerRadius, range: 0...28, step: 1, tint: ZeroTheme.amber) { v in
                        store.updatePiece(sel.id) { $0.cornerRadius = v }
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

    // 3. MÀU (Colors + Live Toggle State)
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

    // 4. VỎ TRỐNG (Clean Empty Shell + Opacity/Motion)
    private func shellCompartment(_ sel: CanvasPiece) -> some View {
        VStack(spacing: 8) {
            HStack(spacing: 6) {
                if sel.pieceType == .frame {
                    toggleChip(sel.isCleanEmptyFrame ? "Vỏ trống: BẬT" : "Vỏ trống: TẮT", active: sel.isCleanEmptyFrame, color: ZeroTheme.green) {
                        store.updatePiece(sel.id) { $0.isCleanEmptyFrame.toggle() }
                    }
                }
                toggleChip(sel.isDisabled ? "Đang mờ" : "Hiển thị rõ", active: sel.isDisabled, color: ZeroTheme.red) {
                    store.updatePiece(sel.id) { $0.isDisabled.toggle() }
                }
                Spacer()
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 5) {
                    ForEach(StudioMotionEffect.allCases) { m in
                        toggleChip(m.title, active: sel.motionEffect == m, color: ZeroTheme.green) {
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
                                    .font(.system(size: 10.2, weight: on ? .bold : .semibold, design: .monospaced))
                                    .lineLimit(1)
                            }
                            .foregroundColor(on ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                            .frame(maxWidth: .infinity).frame(height: 30)
                            .background(on ? ZeroTheme.green : ZeroTheme.bgInput)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(on ? ZeroTheme.green : ZeroTheme.hairline, lineWidth: 0.9))
                        }
                        .buttonStyle(.plain)
                    }
                }

                Text(sel.frameRole.hint)
                    .font(.system(size: 9.8, design: .monospaced))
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
                Text("Chỉ định Khung áp dụng cho vỏ khung. Chọn 1 khung to → chọn \"Khung mẹ\" rồi thả mục con vào là cuộn sống ngay.")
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
            // Row 1: Role selector
            HStack(spacing: 6) {
                ForEach(StudioOpenRole.allCases) { role in
                    let on = sel.openRole == role
                    Button(action: {
                        store.setOpenRole(id: sel.id, role: role)
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: role.icon).font(.system(size: 10, weight: .bold))
                            Text(role.title)
                                .font(.system(size: 10.2, weight: on ? .bold : .semibold, design: .monospaced))
                        }
                        .foregroundColor(on ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                        .frame(maxWidth: .infinity).frame(height: 30)
                        .background(on ? ZeroTheme.green : ZeroTheme.bgInput)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(on ? ZeroTheme.green : ZeroTheme.hairline, lineWidth: 0.9))
                    }
                    .buttonStyle(.plain)
                }
            }

            // Row 2: Sub-tab controls + 8 Spring Effects when Tab con is active
            if sel.openRole == .subTab {
                HStack(spacing: 6) {
                    TextField("Tên Tab con...", text: Binding(
                        get: { store.tabName(for: sel.targetTabId) },
                        set: { v in store.renameTab(sel.targetTabId, to: v) }
                    ))
                    .font(.system(size: 11.2, weight: .semibold, design: .monospaced))
                    .foregroundColor(ZeroTheme.textWhite)
                    .padding(.horizontal, 9).frame(height: 30)
                    .background(ZeroTheme.bgInputActive)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                    Button(action: {
                        store.openSubTab(for: sel)
                    }) {
                        HStack(spacing: 3.5) {
                            Text("Vào Tab")
                            Image(systemName: "arrow.right").font(.system(size: 9, weight: .bold))
                        }
                        .font(.system(size: 10.2, weight: .bold, design: .monospaced))
                        .foregroundColor(sel.tone.onSolidText)
                        .padding(.horizontal, 10).frame(height: 30)
                        .background(sel.tone == .muted ? ZeroTheme.green : sel.tone.color)
                        .clipShape(Capsule())
                    }
                    .buttonStyle(ZeroScaleButtonStyle(scale: 0.94))
                }

                // 8 Smooth Spring Effects (2 clean rows x 4 pills)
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
                Text("Khóa ô này (hoặc bấm viên ← Trở về) để quay lại màn trước kèm hiệu ứng lùi mượt.")
                    .font(.system(size: 9.8, design: .monospaced))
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
                        .font(.system(size: 9.4, weight: on ? .bold : .medium, design: .monospaced))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                        .foregroundColor(on ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                        .frame(maxWidth: .infinity).frame(height: 27)
                        .background(on ? ZeroTheme.green : ZeroTheme.bgInput)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(on ? ZeroTheme.green : ZeroTheme.hairline, lineWidth: 0.8))
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Small UI Helpers

    private func microBtn(_ icon: String, tint: Color = ZeroTheme.textPrimary, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 10.5, weight: .semibold))
                .foregroundColor(tint)
                .frame(width: 28, height: 28)
                .background(ZeroTheme.bgInput)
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
                .font(.system(size: 9.8, weight: active ? .bold : .semibold, design: .monospaced))
                .foregroundColor(active ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                .padding(.horizontal, 10).frame(height: 27)
                .background(active ? color : ZeroTheme.bgInput)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(active ? color : ZeroTheme.hairline, lineWidth: 0.8))
        }
        .buttonStyle(.plain)
    }

    private func sizeSliderRow(_ label: String, value: Double, range: ClosedRange<Double>, step: Double = 2, tint: Color, onChange: @escaping (Double) -> Void) -> some View {
        HStack(spacing: 8) {
            Text(label)
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .foregroundColor(ZeroTheme.textMuted)
                .frame(width: 44, alignment: .leading)
            Slider(value: Binding(get: { value }, set: onChange), in: range, step: step).tint(tint)
            Text("\(Int(value))")
                .font(.system(size: 10, design: .monospaced))
                .monospacedDigit()
                .foregroundColor(tint)
                .frame(width: 28, alignment: .trailing)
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
                                .font(.system(size: 9.8, weight: on ? .bold : .medium, design: .monospaced))
                                .foregroundColor(on ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                        }
                        .padding(.horizontal, 9).frame(height: 27)
                        .background(on ? ZeroTheme.green : ZeroTheme.bgInput)
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

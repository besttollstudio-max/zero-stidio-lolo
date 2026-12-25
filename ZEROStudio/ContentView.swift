import SwiftUI

// MARK: - Silky 120Hz Draggable Piece With 100% Precision Live Smart Snapping

struct DraggableCanvasPieceView: View {
    let piece: CanvasPiece
    let linkBadge: PieceLinkBadge?
    let showLinkTag: Bool
    let isSelected: Bool
    let isLocked: Bool
    let onSelect: () -> Void
    let onLiveSnap: (Double, Double) -> (x: Double, y: Double, guides: [SnapGuideLine])
    let onLiveGuides: ([SnapGuideLine], Double?, Double?) -> Void
    let onCommitExact: (Double, Double) -> Void

    @State private var livePos: CGPoint? = nil
    @State private var isDragging: Bool = false

    private var displayX: CGFloat {
        livePos?.x ?? CGFloat(piece.x)
    }

    private var displayY: CGFloat {
        livePos?.y ?? CGFloat(piece.y)
    }

    var body: some View {
        CanvasPieceBodyView(piece: piece, isPreviewMode: false)
            .opacity(piece.isHiddenByDefault ? 0.42 : 1.0)
            .overlay(alignment: .topTrailing) {
                if showLinkTag, let badge = linkBadge {
                    HStack(spacing: 3) {
                        Text(badge.text)
                            .font(.system(size: 8.8, weight: .bold, design: .monospaced))
                            .lineLimit(1)
                    }
                    .foregroundColor(badge.isBroken ? .white : ZeroTheme.bgOuter)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2.5)
                    .background(badge.color)
                    .clipShape(Capsule())
                    .shadow(color: Color.black.opacity(0.48), radius: 4, y: 1.5)
                    .offset(x: 4, y: -10)
                    .allowsHitTesting(false)
                }
            }
            .scaleEffect(isDragging ? 1.02 : 1.0)
            .shadow(
                color: isDragging ? ZeroTheme.cyan.opacity(0.32) : (isSelected ? ZeroTheme.cyan.opacity(0.24) : .clear),
                radius: isDragging ? 12 : (isSelected ? 7 : 0)
            )
            .contentShape(Rectangle())
            .position(x: displayX, y: displayY)
            .zIndex(Double(piece.zIndex) + (isDragging ? 1000 : 0))
            .gesture(
                DragGesture(minimumDistance: 0, coordinateSpace: .global)
                    .onChanged { val in
                        if !isDragging {
                            isDragging = true
                            onSelect()
                        }
                        if !isLocked {
                            let propX = piece.x + Double(val.translation.width)
                            let propY = piece.y + Double(val.translation.height)
                            let snap = onLiveSnap(propX, propY)
                            livePos = CGPoint(x: CGFloat(snap.x), y: CGFloat(snap.y))
                            onLiveGuides(snap.guides, snap.x, snap.y)
                        }
                    }
                    .onEnded { val in
                        let finalPos = livePos
                        livePos = nil
                        isDragging = false
                        onLiveGuides([], nil, nil)
                        if !isLocked && (abs(val.translation.width) > 0.5 || abs(val.translation.height) > 0.5) {
                            if let fp = finalPos {
                                onCommitExact(Double(fp.x), Double(fp.y))
                            } else {
                                onCommitExact(piece.x + Double(val.translation.width), piece.y + Double(val.translation.height))
                            }
                        }
                    }
            )
    }
}

// MARK: - Live Interactive Preview Piece (Zero Edit Badges — Pure Real App!)

struct InteractivePreviewPieceView: View {
    let resolvedPiece: CanvasPiece
    let rawPiece: CanvasPiece
    @ObservedObject var store: CanvasStore

    private var isExpandedBox: Bool {
        store.previewExpandedIds.contains(rawPiece.id)
    }

    private var expandedYOffset: CGFloat {
        guard isExpandedBox && rawPiece.pieceType == .frame else { return 0 }
        let baseH = CGFloat(resolvedPiece.height)
        switch rawPiece.frameKind {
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

    var body: some View {
        let isLiveFrame = rawPiece.isLiveControlFrame && rawPiece.tapAction == .none && !rawPiece.isDisabled
        let useButton = rawPiece.isInteractive && !isLiveFrame

        let pieceBody = CanvasPieceBodyView(
            piece: resolvedPiece,
            isPreviewMode: true,
            previewStartDate: store.previewEnteredAt,
            isExpanded: store.previewExpandedIds.contains(rawPiece.id),
            selectedChip: store.previewChipIndex[rawPiece.id] ?? 0,
            inputText: store.previewInputText[rawPiece.id] ?? "",
            onToggleExpand: { store.togglePreviewExpanded(rawPiece.id) },
            onToggleSwitch: { store.togglePreviewAlt(rawPiece.id) },
            onSelectChip: { idx in
                StudioHaptics.selection()
                withAnimation(.easeOut(duration: 0.16)) {
                    store.previewChipIndex[rawPiece.id] = idx
                }
            },
            onChangeInput: { txt in
                store.previewInputText[rawPiece.id] = txt
            }
        )

        Group {
            if useButton {
                Button(action: { store.handlePreviewTap(rawPiece) }) {
                    pieceBody.contentShape(Rectangle())
                }
                .buttonStyle(ZeroScaleButtonStyle(scale: 0.96))
            } else {
                pieceBody
            }
        }
        .position(
            x: CGFloat(resolvedPiece.x),
            y: CGFloat(resolvedPiece.y) + expandedYOffset
        )
        .zIndex(Double(resolvedPiece.zIndex) + (isExpandedBox ? 900 : 0))
        .animation(.spring(response: 0.32, dampingFraction: 0.86), value: isExpandedBox)
    }
}

private enum EditPopoverMode {
    case none
    case adjust
    case action
}

// MARK: - Main Blank Edge-to-Edge Canvas + Precision Guides + Floating MOBA Pad + Live Preview

struct ContentView: View {
    @StateObject private var store = CanvasStore()
    @State private var showAddSheet: Bool = false
    @State private var showPagesSheet: Bool = false
    @State private var popoverMode: EditPopoverMode = .none
    @State private var isCanvasLocked: Bool = false
    @State private var showClearAlert: Bool = false
    @State private var assistivePos: CGPoint? = nil
    @State private var isDraggingAssistive: Bool = false

    // Floating Draggable MOBA 4-Way Precision Pad & Standalone Floating "Bấm" Home Button
    @State private var nudgePadPos: CGPoint? = nil
    @State private var nudgePadCollapsed: Bool = false
    @State private var nudgeStepIndex: Int = 1 // 1 = 1px micro-step default
    @State private var actionBtnPos: CGPoint? = nil

    var body: some View {
        ZStack {
            ZeroTheme.bgOuter.ignoresSafeArea()

            if store.isPreviewMode {
                fullScreenPreviewView
                    .transition(.opacity)
            } else {
                editModeView
                    .transition(.opacity)
            }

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
                        .padding(.top, store.isPreviewMode ? 12 : 52)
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
        .sheet(isPresented: $showPagesSheet) {
            PagesSheet(store: store)
        }
        .confirmationDialog("Xóa các phần tử trên màn hình?", isPresented: $showClearAlert, titleVisibility: .visible) {
            Button("Xóa sạch trang hiện tại", role: .destructive) { store.clearCurrentPage() }
            if store.pages.count > 1 {
                Button("Xóa toàn bộ (\(store.pages.count) trang)", role: .destructive) { store.clearAllPages() }
            }
            Button("Hủy", role: .cancel) {}
        }
    }

    // =========================================================================
    // MARK: - EDIT MODE (BLANK CANVAS WITH "+" & "T" · 100% PRECISION SNAP · MOBA PAD)
    // =========================================================================

    private var isTotallyBlank: Bool {
        store.pieces.isEmpty && store.pages.count <= 1 && store.currentPage.kind == .screen
    }

    private var editModeView: some View {
        ZStack {
            VStack(spacing: 0) {
                if !isTotallyBlank {
                    minimalTopBar
                }

                GeometryReader { geo in
                    ZStack(alignment: store.currentPage.kind == .sheet ? .bottom : .topLeading) {
                        Color.clear
                            .contentShape(Rectangle())
                            .onTapGesture {
                                store.dismissKeyboard()
                                if store.selectedId != nil {
                                    withAnimation(.easeOut(duration: 0.14)) {
                                        store.selectedId = nil
                                        popoverMode = .none
                                    }
                                }
                            }

                        if store.currentPage.kind == .sheet {
                            let shH = min(geo.size.height - 20, CGFloat(store.currentPage.sheetHeight))
                            ZStack(alignment: .topLeading) {
                                StudioCornerRoundedShape(radius: 22, corners: [.topLeft, .topRight])
                                    .fill(ZeroTheme.bgInner.opacity(0.7))
                                    .overlay(
                                        StudioCornerRoundedShape(radius: 22, corners: [.topLeft, .topRight])
                                            .stroke(ZeroTheme.cyan.opacity(0.45), style: StrokeStyle(lineWidth: 1.1, dash: [6, 4]))
                                    )
                                HStack {
                                    Spacer()
                                    Capsule().fill(ZeroTheme.borderInner).frame(width: 36, height: 4).padding(.top, 9)
                                    Spacer()
                                }
                                .allowsHitTesting(false)

                                if store.pieces.isEmpty {
                                    blankPlusCenter
                                } else {
                                    ForEach(store.sortedPieces) { piece in
                                        draggableView(piece)
                                    }
                                }

                                snapGuidesOverlay(size: CGSize(width: geo.size.width, height: shH))
                            }
                            .frame(width: geo.size.width, height: shH)
                            .clipped()
                        } else if store.pieces.isEmpty {
                            blankPlusCenter
                        } else {
                            ForEach(store.sortedPieces) { piece in
                                draggableView(piece)
                            }
                            snapGuidesOverlay(size: geo.size)
                        }

                        // Live Drag Coordinate Pill (X / Y)
                        if let coord = store.dragCoordLabel {
                            HStack {
                                Spacer()
                                Text(coord)
                                    .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                                    .monospacedDigit()
                                    .foregroundColor(ZeroTheme.bgOuter)
                                    .padding(.horizontal, 10).padding(.vertical, 4)
                                    .background(ZeroTheme.cyan)
                                    .clipShape(Capsule())
                                    .padding(.top, 8)
                                Spacer()
                            }
                            .allowsHitTesting(false)
                            .zIndex(2400)
                        }

                        // Standalone Floating Draggable "Bấm" Button (AssistiveTouch Home-Pencil Style!) + MOBA 4-Way Pad
                        if let sel = store.selectedPiece {
                            FloatingActionHomeButton(
                                linkBadge: store.linkBadge(for: sel),
                                isOpen: popoverMode == .action,
                                canvasSize: geo.size,
                                position: $actionBtnPos
                            ) {
                                StudioHaptics.selection()
                                withAnimation(.spring(response: 0.24, dampingFraction: 0.82)) {
                                    popoverMode = (popoverMode == .action) ? .none : .action
                                }
                            }

                            FloatingMobaNudgePad(
                                piece: sel,
                                canvasSize: geo.size,
                                position: $nudgePadPos,
                                isCollapsed: $nudgePadCollapsed,
                                stepIndex: $nudgeStepIndex
                            ) { dx, dy, recordUndo in
                                store.nudgePiece(id: sel.id, dx: dx, dy: dy, recordUndo: recordUndo)
                            }
                        }
                    }
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .onAppear { store.canvasSize = geo.size }
                    .onChange(of: geo.size) { newSize in store.canvasSize = newSize }
                }
            }

            if let sel = store.selectedPiece {
                VStack(spacing: 8) {
                    Spacer()
                    if popoverMode == .adjust {
                        adjustPopover(sel)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    } else if popoverMode == .action {
                        actionPopover(sel)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    selectedMicroBar(sel)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
    }

    @ViewBuilder
    private func snapGuidesOverlay(size: CGSize) -> some View {
        if !store.activeGuides.isEmpty {
            ZStack(alignment: .topLeading) {
                ForEach(store.activeGuides) { guide in
                    let color = guide.isCenter ? ZeroTheme.amber : ZeroTheme.cyan
                    if guide.isVertical {
                        Rectangle()
                            .fill(color.opacity(0.88))
                            .frame(width: 1, height: size.height)
                            .position(x: guide.position, y: size.height / 2.0)
                    } else {
                        Rectangle()
                            .fill(color.opacity(0.88))
                            .frame(width: size.width, height: 1)
                            .position(x: size.width / 2.0, y: guide.position)
                    }
                }
            }
            .frame(width: size.width, height: size.height)
            .allowsHitTesting(false)
            .zIndex(2200)
        }
    }

    private var blankPlusCenter: some View {
        VStack(spacing: 18) {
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
                    _ = store.addText()
                    popoverMode = .adjust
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

            if store.currentPage.kind == .screen {
                Button(action: {
                    store.loadBlankZeroWireframe()
                }) {
                    HStack(spacing: 7) {
                        Image(systemName: "square.grid.2x2.fill")
                            .font(.system(size: 12, weight: .bold))
                        Text("Nạp Khung Trống (Đã Nối Hiệu Ứng)")
                            .font(.system(size: 11.2, weight: .bold, design: .monospaced))
                    }
                    .foregroundColor(ZeroTheme.amber)
                    .padding(.horizontal, 15).frame(height: 38)
                    .background(ZeroTheme.badgeAmberBg.opacity(0.85))
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(ZeroTheme.amber.opacity(0.55), lineWidth: 1))
                }
                .buttonStyle(ZeroScaleButtonStyle())
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func draggableView(_ piece: CanvasPiece) -> some View {
        DraggableCanvasPieceView(
            piece: piece,
            linkBadge: store.linkBadge(for: piece),
            showLinkTag: store.showLinkTagsInEdit,
            isSelected: store.selectedId == piece.id,
            isLocked: isCanvasLocked || piece.isLocked,
            onSelect: {
                if store.selectedId != piece.id {
                    StudioHaptics.soft()
                    store.selectedId = piece.id
                }
            },
            onLiveSnap: { px, py in
                store.computeSnappedPosition(pieceId: piece.id, proposedX: px, proposedY: py)
            },
            onLiveGuides: { guides, sx, sy in
                store.updateLiveGuides(guides, x: sx, y: sy)
            },
            onCommitExact: { fx, fy in
                store.commitExactPosition(id: piece.id, x: fx, y: fy)
            }
        )
    }

    private var minimalTopBar: some View {
        let incoming = store.incomingNavEdges(to: store.currentPage.id)
        let totalLinks = store.allNavigationEdges.count

        return HStack(spacing: 5) {
            Button(action: {
                StudioHaptics.light()
                showPagesSheet = true
            }) {
                HStack(spacing: 4.5) {
                    Circle()
                        .fill(store.currentPage.kind == .sheet ? ZeroTheme.green : ZeroTheme.cyan)
                        .frame(width: 6.5, height: 6.5)
                    Text(store.currentPage.name)
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundColor(ZeroTheme.textWhite)
                        .lineLimit(1)
                    if totalLinks > 0 {
                        Text("\(totalLinks)")
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .foregroundColor(ZeroTheme.green)
                            .padding(.horizontal, 4.5).padding(.vertical, 1)
                            .background(ZeroTheme.badgeGreenBg)
                            .clipShape(Capsule())
                    } else if store.pages.count > 1 {
                        Text("\(store.pages.count)")
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .foregroundColor(ZeroTheme.textMuted)
                            .padding(.horizontal, 4.5).padding(.vertical, 1)
                            .background(ZeroTheme.bgInput)
                            .clipShape(Capsule())
                    }
                    Image(systemName: "chevron.down")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundColor(ZeroTheme.textMuted)
                }
                .padding(.horizontal, 8.5).frame(height: 29)
                .background(ZeroTheme.bgInner)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(ZeroTheme.hairline, lineWidth: 1))
            }
            .buttonStyle(.plain)

            if let firstParent = incoming.first {
                Button(action: {
                    store.switchEditPage(firstParent.fromPage.id)
                }) {
                    HStack(spacing: 2.5) {
                        Image(systemName: "arrow.uturn.left")
                            .font(.system(size: 8.5, weight: .bold))
                        Text(firstParent.fromPage.name)
                            .font(.system(size: 9.5, weight: .semibold, design: .monospaced))
                            .lineLimit(1)
                    }
                    .foregroundColor(ZeroTheme.cyan)
                    .padding(.horizontal, 7).frame(height: 27)
                    .background(ZeroTheme.badgeCyanBg)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }

            Spacer(minLength: 2)

            if store.canUndo {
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

            if totalLinks > 0 {
                Button(action: {
                    StudioHaptics.selection()
                    withAnimation(.easeOut(duration: 0.16)) {
                        store.showLinkTagsInEdit.toggle()
                    }
                    store.showToast(store.showLinkTagsInEdit ? "Đang hiện thẻ nối" : "Đã ẩn thẻ nối")
                }) {
                    Image(systemName: "link")
                        .font(.system(size: 10.2, weight: .bold))
                        .foregroundColor(store.showLinkTagsInEdit ? ZeroTheme.green : ZeroTheme.textMuted)
                        .frame(width: 28, height: 28)
                        .background(store.showLinkTagsInEdit ? ZeroTheme.badgeGreenBg : ZeroTheme.bgInner)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(store.showLinkTagsInEdit ? ZeroTheme.green.opacity(0.45) : ZeroTheme.hairline, lineWidth: 1))
                }
                .buttonStyle(ZeroScaleButtonStyle())
            }

            Button(action: {
                StudioHaptics.medium()
                isCanvasLocked.toggle()
                store.showToast(isCanvasLocked ? "🔒 Đã khóa kéo thả" : "🔓 Đã mở kéo thả")
            }) {
                Image(systemName: isCanvasLocked ? "lock.fill" : "lock.open")
                    .font(.system(size: 10.2, weight: .bold))
                    .foregroundColor(isCanvasLocked ? ZeroTheme.bgOuter : ZeroTheme.textMuted)
                    .frame(width: 28, height: 28)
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
                    .font(.system(size: 10.2, weight: .semibold))
                    .foregroundColor(ZeroTheme.textMuted)
                    .frame(width: 28, height: 28)
                    .background(ZeroTheme.bgInner)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(ZeroTheme.hairline, lineWidth: 1))
            }
            .buttonStyle(ZeroScaleButtonStyle())

            Button(action: { store.enterPreview() }) {
                HStack(spacing: 3.5) {
                    Image(systemName: "eye.fill").font(.system(size: 9.8, weight: .bold))
                    Text("Xem").font(.system(size: 10.8, weight: .bold, design: .monospaced))
                }
                .foregroundColor(ZeroTheme.textWhite)
                .padding(.horizontal, 9).frame(height: 29)
                .background(ZeroTheme.bgInner)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(ZeroTheme.hairline, lineWidth: 1))
            }
            .buttonStyle(ZeroScaleButtonStyle())

            // Dedicated 1-Tap Text ("T") Button
            Button(action: {
                _ = store.addText()
                withAnimation(.spring(response: 0.24, dampingFraction: 0.84)) {
                    popoverMode = .adjust
                }
            }) {
                Text("T")
                    .font(.system(size: 12.5, weight: .bold, design: .monospaced))
                    .foregroundColor(ZeroTheme.green)
                    .frame(width: 29, height: 29)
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
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(ZeroTheme.bgOuter)
                    .frame(width: 30, height: 29)
                    .background(ZeroTheme.cyan)
                    .clipShape(Capsule())
            }
            .buttonStyle(ZeroScaleButtonStyle())
        }
        .padding(.horizontal, 10)
        .padding(.top, 8)
        .padding(.bottom, 6)
    }

    // =========================================================================
    // MARK: - FULL-SCREEN EDGE-TO-EDGE LIVE PREVIEW ("Xem")
    // =========================================================================


    private var activePageTransition: AnyTransition {
        let back = store.previewIsGoingBack
        switch store.previewTransition {
        case .slideRight:
            // Exact ZERO ADMIN ContentView.swift card slide: old content fades in place, new card glides smoothly from trailing (or leading on Back)!
            return .asymmetric(
                insertion: .opacity.combined(with: .move(edge: back ? .leading : .trailing)),
                removal: .opacity
            )
        case .curtainDown:
            // Exact ZERO ADMIN ServerStatusCard expand: shared card stretches smoothly while detail content drops from top!
            return .asymmetric(
                insertion: .opacity.combined(with: .move(edge: back ? .bottom : .top)),
                removal: .opacity
            )
        case .slideUp:
            return .asymmetric(
                insertion: .opacity.combined(with: .move(edge: back ? .top : .bottom)),
                removal: .opacity
            )
        case .zoomFade:
            return .asymmetric(
                insertion: .scale(scale: back ? 1.04 : 0.94).combined(with: .opacity),
                removal: .opacity
            )
        case .crossfade:
            return .opacity
        }
    }

    private var fullScreenPreviewView: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                let renderItems = store.activePreviewRenderItems
                let nonSharedTransition = activePageTransition

                ZStack(alignment: .topLeading) {
                    ZeroTheme.bgOuter
                        .contentShape(Rectangle())
                        .onTapGesture { store.dismissKeyboard() }

                    ForEach(renderItems) { item in
                        InteractivePreviewPieceView(
                            resolvedPiece: item.resolvedPiece,
                            rawPiece: item.rawPiece,
                            store: store
                        )
                        .transition(item.isShared ? .identity : nonSharedTransition)
                    }
                }
                .frame(width: geo.size.width, height: geo.size.height)
                .clipped()

                if let sheetPage = store.activePreviewSheet {
                    Color.black.opacity(0.55)
                        .ignoresSafeArea()
                        .onTapGesture { store.dismissTopPreviewSheet() }
                        .transition(.opacity)
                        .zIndex(2000)

                    let shH = min(geo.size.height - 56, CGFloat(sheetPage.sheetHeight))
                    ZStack(alignment: .topLeading) {
                        StudioCornerRoundedShape(radius: 22, corners: [.topLeft, .topRight])
                            .fill(ZeroTheme.bgInner)
                            .overlay(
                                StudioCornerRoundedShape(radius: 22, corners: [.topLeft, .topRight])
                                    .stroke(ZeroTheme.borderInner.opacity(0.65), lineWidth: 1)
                            )

                        HStack {
                            Spacer()
                            Capsule().fill(ZeroTheme.borderInner).frame(width: 36, height: 4).padding(.top, 9)
                            Spacer()
                        }
                        .allowsHitTesting(false)

                        ForEach(sheetPage.pieces.sorted { $0.zIndex < $1.zIndex }) { rawPiece in
                            if store.isPieceVisibleInPreview(rawPiece) {
                                let resolved = store.resolvedPieceForPreview(rawPiece)
                                InteractivePreviewPieceView(resolvedPiece: resolved, rawPiece: rawPiece, store: store)
                            }
                        }
                    }
                    .id(sheetPage.id)
                    .frame(width: geo.size.width, height: shH)
                    .clipped()
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(2001)
                }

                if let alert = store.previewAlert {
                    ZStack {
                        Color.black.opacity(0.58)
                            .ignoresSafeArea()
                            .onTapGesture { store.dismissPreviewAlert() }

                        VStack(spacing: 13) {
                            Image(systemName: "exclamationmark.circle.fill")
                                .font(.system(size: 28, weight: .semibold))
                                .foregroundColor(ZeroTheme.cyan)
                            Text(alert.title)
                                .font(.system(size: 14.5, weight: .bold, design: .monospaced))
                                .foregroundColor(ZeroTheme.textWhite)
                                .multilineTextAlignment(.center)
                            Text(alert.message)
                                .font(.system(size: 11.5, design: .monospaced))
                                .foregroundColor(ZeroTheme.textMuted)
                                .multilineTextAlignment(.center)

                            HStack(spacing: 9) {
                                Button(action: { store.dismissPreviewAlert() }) {
                                    Text("Hủy")
                                        .font(.system(size: 12, weight: .semibold, design: .monospaced))
                                        .foregroundColor(ZeroTheme.textPrimary)
                                        .frame(maxWidth: .infinity).frame(height: 38)
                                        .background(ZeroTheme.bgBtnMuted)
                                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                }
                                .buttonStyle(ZeroScaleButtonStyle())

                                Button(action: { store.confirmPreviewAlert() }) {
                                    Text("Xác nhận")
                                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                                        .foregroundColor(ZeroTheme.green)
                                        .frame(maxWidth: .infinity).frame(height: 38)
                                        .background(ZeroTheme.badgeGreenBg)
                                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(ZeroTheme.green.opacity(0.5), lineWidth: 1))
                                }
                                .buttonStyle(ZeroScaleButtonStyle())
                            }
                        }
                        .padding(16)
                        .frame(maxWidth: 300)
                        .background(ZeroTheme.bgInner)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(ZeroTheme.borderInner.opacity(0.65), lineWidth: 1))
                    }
                    .frame(width: geo.size.width, height: geo.size.height)
                    .transition(.opacity.combined(with: .scale(scale: 0.94)))
                    .zIndex(2500)
                }

                let curPos = assistivePos ?? CGPoint(x: geo.size.width - 30, y: max(96, min(geo.size.height - 96, geo.size.height * 0.78)))
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color.black.opacity(isDraggingAssistive ? 0.80 : 0.56))
                        .frame(width: 44, height: 44)
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.white.opacity(0.28), lineWidth: 1))
                    Image(systemName: "pencil")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                }
                .position(curPos)
                .gesture(
                    DragGesture(minimumDistance: 0, coordinateSpace: .named("studio_preview_canvas"))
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
                                store.exitPreview()
                            }
                        }
                )
                .zIndex(3000)
            }
            .coordinateSpace(name: "studio_preview_canvas")
            .onAppear { store.canvasSize = geo.size }
            .onChange(of: geo.size) { newSize in store.canvasSize = newSize }
        }
    }

    // =========================================================================
    // MARK: - SELECTED MICRO-BAR
    // =========================================================================

    private func selectedMicroBar(_ sel: CanvasPiece) -> some View {
        HStack(spacing: 6) {
            Text(store.pieceDisplayName(sel))
                .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                .foregroundColor(ZeroTheme.textWhite)
                .lineLimit(1)
                .padding(.leading, 6)

            Spacer(minLength: 2)

            Button(action: {
                StudioHaptics.selection()
                withAnimation(.spring(response: 0.24, dampingFraction: 0.82)) {
                    popoverMode = (popoverMode == .adjust) ? .none : .adjust
                }
            }) {
                HStack(spacing: 3.5) {
                    Image(systemName: sel.pieceType == .text ? "textformat" : (sel.pieceType == .widget ? "switch.2" : "slider.horizontal.3")).font(.system(size: 10, weight: .bold))
                    Text("Sửa").font(.system(size: 10.5, weight: .bold, design: .monospaced))
                }
                .foregroundColor(popoverMode == .adjust ? ZeroTheme.bgOuter : ZeroTheme.cyan)
                .padding(.horizontal, 10).frame(height: 29)
                .background(popoverMode == .adjust ? ZeroTheme.cyan : ZeroTheme.bgInput)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(ZeroTheme.cyan.opacity(0.45), lineWidth: 0.8))
            }
            .buttonStyle(.plain)

            Button(action: { store.togglePieceLock(sel.id) }) {
                Image(systemName: sel.isLocked ? "lock.fill" : "lock.open")
                    .font(.system(size: 10.5, weight: .bold))
                    .foregroundColor(sel.isLocked ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                    .frame(width: 26, height: 26)
                    .background(sel.isLocked ? ZeroTheme.amber : ZeroTheme.bgInput)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)

            microBtn("square.3.layers.3d.top.filled") { store.bringToFront(sel.id) }
            microBtn("plus.square.on.square") { store.duplicate(sel.id) }
            microBtn("trash", tint: ZeroTheme.red) {
                popoverMode = .none
                store.delete(sel.id)
            }
        }
        .padding(.horizontal, 7).padding(.vertical, 6)
        .background(ZeroTheme.bgInner.opacity(0.96))
        .clipShape(Capsule())
        .overlay(Capsule().stroke(ZeroTheme.borderInner.opacity(0.75), lineWidth: 1))
        .shadow(color: Color.black.opacity(0.45), radius: 12, y: 4)
        .padding(.horizontal, 10)
        .padding(.bottom, 10)
    }

    private func microBtn(_ icon: String, tint: Color = ZeroTheme.textPrimary, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 10.5, weight: .semibold))
                .foregroundColor(tint)
                .frame(width: 26, height: 26)
                .background(ZeroTheme.bgInput)
                .clipShape(Circle())
        }
        .buttonStyle(ZeroScaleButtonStyle())
    }

    // =========================================================================
    // MARK: - ADJUST POPOVER (FULL TEXT EDITOR + 100% PRECISION QUICK ALIGNMENT!)
    // =========================================================================

    private func adjustPopover(_ sel: CanvasPiece) -> some View {
        let maxW = Double(max(320, store.canvasSize.width) - 4)

        return VStack(spacing: 9) {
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
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(ZeroTheme.cyan.opacity(0.45), lineWidth: 0.9))

                sizeSliderRow("Cỡ", value: sel.fontSize, range: 9...36, step: 1, tint: ZeroTheme.cyan) { fs in
                    store.updatePiece(sel.id) {
                        $0.fontSize = fs
                        let minH = max(20.0, fs * 1.45)
                        if $0.height < minH { $0.height = minH }
                    }
                }
                sizeSliderRow("Rộng", value: sel.width, range: 36...maxW, step: 2, tint: ZeroTheme.green) {
                    store.setSize(id: sel.id, width: $0, height: sel.height)
                }
                sizeSliderRow("Cao", value: sel.height, range: 18...240, step: 2, tint: ZeroTheme.amber) {
                    store.setSize(id: sel.id, width: sel.width, height: $0)
                }

                HStack(spacing: 5) {
                    Button(action: {
                        StudioHaptics.selection()
                        store.updatePiece(sel.id) { $0.isBoldText.toggle() }
                    }) {
                        Text(sel.isBoldText ? "Đậm" : "Thường")
                            .font(.system(size: 9.8, weight: sel.isBoldText ? .bold : .medium, design: .monospaced))
                            .foregroundColor(sel.isBoldText ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                            .padding(.horizontal, 9).frame(height: 26)
                            .background(sel.isBoldText ? ZeroTheme.cyan : ZeroTheme.bgInput)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)

                    Button(action: {
                        StudioHaptics.selection()
                        store.updatePiece(sel.id) { $0.useMonoFont.toggle() }
                    }) {
                        Text(sel.useMonoFont ? "Mono" : "Chuẩn")
                            .font(.system(size: 9.8, weight: .bold, design: sel.useMonoFont ? .monospaced : .default))
                            .foregroundColor(sel.useMonoFont ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                            .padding(.horizontal, 9).frame(height: 26)
                            .background(sel.useMonoFont ? ZeroTheme.green : ZeroTheme.bgInput)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)

                    Spacer(minLength: 2)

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
                                .background(on ? ZeroTheme.cyan : ZeroTheme.bgInput)
                                .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }

                tonePickerRow(selected: sel.tone) { t in store.updatePiece(sel.id) { $0.tone = t } }
                precisionAlignRow(for: sel, includeFullWidth: true)
                motionPickerRow(for: sel, options: [.none, .pulse])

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
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 5) {
                            ForEach(ZeroBadgeAnim.allCases) { an in
                                let on = fx.anim == an
                                Button(an.title) {
                                    StudioHaptics.selection()
                                    store.updatePiece(sel.id) { $0.fxBadge?.anim = an }
                                }
                                .font(.system(size: 9.8, weight: on ? .bold : .medium, design: .monospaced))
                                .foregroundColor(on ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                                .padding(.horizontal, 9).frame(height: 25)
                                .background(on ? ZeroTheme.green : ZeroTheme.bgInput)
                                .clipShape(Capsule())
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
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 5) {
                            ForEach(StudioBadgeStyle.allCases) { st in
                                let on = sel.badgeStyle == st
                                Button(st.title) {
                                    StudioHaptics.selection()
                                    store.updatePiece(sel.id) {
                                        $0.badgeStyle = st
                                        if st == .counterDot && $0.width > 42 { $0.width = 24; $0.height = 20 }
                                    }
                                }
                                .font(.system(size: 9.8, weight: on ? .bold : .medium, design: .monospaced))
                                .foregroundColor(on ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                                .padding(.horizontal, 9).frame(height: 25)
                                .background(on ? ZeroTheme.cyan : ZeroTheme.bgInput)
                                .clipShape(Capsule())
                            }
                        }
                    }

                    tonePickerRow(selected: sel.tone) { t in store.updatePiece(sel.id) { $0.tone = t } }
                    motionPickerRow(for: sel, options: [.none, .pulse, .spin])
                }

                sizeSliderRow("Rộng", value: sel.width, range: Double(sel.minSize.width)...280, step: 2, tint: ZeroTheme.cyan) {
                    store.setSize(id: sel.id, width: $0, height: sel.height)
                }
                sizeSliderRow("Cao", value: sel.height, range: Double(sel.minSize.height)...52, step: 1, tint: ZeroTheme.green) {
                    store.setSize(id: sel.id, width: sel.width, height: $0)
                }
                precisionAlignRow(for: sel, includeFullWidth: false)

            } else if sel.pieceType == .widget {
                if sel.widgetKind.supportsCustomText {
                    TextField("Gõ chữ hiển thị...", text: Binding(
                        get: { sel.titleText },
                        set: { v in store.updatePiece(sel.id) { $0.titleText = v } }
                    ))
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .foregroundColor(ZeroTheme.textWhite)
                    .padding(.horizontal, 10).frame(height: 33)
                    .background(ZeroTheme.bgInputActive)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }

                HStack(spacing: 7) {
                    let isLoader = sel.widgetKind.group == .loaders
                    Button(action: {
                        StudioHaptics.selection()
                        store.updatePiece(sel.id) { $0.isToggledOn.toggle() }
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: sel.isToggledOn ? "checkmark.circle.fill" : "pause.circle.fill")
                                .font(.system(size: 10.5, weight: .bold))
                            Text(isLoader ? (sel.isToggledOn ? "Chạy động: BẬT" : "Tạm dừng") : (sel.isToggledOn ? "Mặc định: BẬT" : "Mặc định: TẮT"))
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                        }
                        .foregroundColor(sel.isToggledOn ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                        .padding(.horizontal, 10).frame(height: 28)
                        .background(sel.isToggledOn ? ZeroTheme.green : ZeroTheme.bgInput)
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    Button(action: {
                        StudioHaptics.light()
                        let def = sel.widgetKind.defaultSize
                        store.setSize(id: sel.id, width: Double(def.width), height: Double(def.height))
                    }) {
                        Text("Cỡ gốc")
                            .font(.system(size: 9.8, weight: .semibold, design: .monospaced))
                            .foregroundColor(ZeroTheme.cyan)
                            .padding(.horizontal, 9).frame(height: 27)
                            .background(ZeroTheme.badgeCyanBg)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }

                sizeSliderRow("Rộng", value: sel.width, range: Double(sel.minSize.width)...maxW, step: 2, tint: ZeroTheme.cyan) {
                    store.setSize(id: sel.id, width: $0, height: sel.height)
                }
                sizeSliderRow("Cao", value: sel.height, range: Double(sel.minSize.height)...140, step: 1, tint: ZeroTheme.green) {
                    store.setSize(id: sel.id, width: sel.width, height: $0)
                }

                tonePickerRow(selected: sel.tone) { t in store.updatePiece(sel.id) { $0.tone = t } }
                precisionAlignRow(for: sel, includeFullWidth: sel.widgetKind.group == .loaders)

            } else if sel.pieceType == .icon {
                sizeSliderRow("Cỡ", value: sel.width, range: 14...96, step: 2, tint: ZeroTheme.cyan) {
                    store.setSize(id: sel.id, width: $0, height: $0)
                }
                tonePickerRow(selected: sel.tone) { t in store.updatePiece(sel.id) { $0.tone = t } }
                precisionAlignRow(for: sel, includeFullWidth: false)
                motionPickerRow(for: sel, options: [.none, .spin, .pulse])

            } else {
                if sel.frameKind != .dividerLine {
                    HStack(spacing: 7) {
                        TextField(sel.frameKind == .chipFilterRow ? "Chip 1|Chip 2|Chip 3" : "Chữ chính trên khung...", text: Binding(
                            get: { sel.titleText },
                            set: { v in store.updatePiece(sel.id) { $0.titleText = v } }
                        ))
                        .font(.system(size: 11.8, design: .monospaced))
                        .foregroundColor(ZeroTheme.textWhite)
                        .padding(.horizontal, 9).frame(height: 32)
                        .background(ZeroTheme.bgInputActive)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                        TextField("Chữ phụ...", text: Binding(
                            get: { sel.subText },
                            set: { v in store.updatePiece(sel.id) { $0.subText = v } }
                        ))
                        .font(.system(size: 11.5, design: .monospaced))
                        .foregroundColor(ZeroTheme.textPrimary)
                        .padding(.horizontal, 9).frame(width: 112, height: 32)
                        .background(ZeroTheme.bgInputActive)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                }

                sizeSliderRow("Rộng", value: sel.width, range: Double(sel.minSize.width)...maxW, step: 2, tint: ZeroTheme.cyan) {
                    store.setSize(id: sel.id, width: $0, height: sel.height)
                }
                sizeSliderRow("Cao", value: sel.height, range: Double(sel.minSize.height)...620, step: 2, tint: ZeroTheme.green) {
                    store.setSize(id: sel.id, width: sel.width, height: $0)
                }
                sizeSliderRow("Bo", value: sel.cornerRadius, range: 0...28, step: 1, tint: ZeroTheme.amber) { v in
                    store.updatePiece(sel.id) { $0.cornerRadius = v }
                }

                tonePickerRow(selected: sel.tone) { t in store.updatePiece(sel.id) { $0.tone = t } }
                precisionAlignRow(for: sel, includeFullWidth: true)

                HStack(spacing: 6) {
                    Button(action: {
                        StudioHaptics.selection()
                        store.updatePiece(sel.id) { $0.isCleanEmptyFrame.toggle() }
                    }) {
                        Text(sel.isCleanEmptyFrame ? "Vỏ trống: BẬT" : "Vỏ trống: TẮT")
                            .font(.system(size: 9.8, weight: .bold, design: .monospaced))
                            .foregroundColor(sel.isCleanEmptyFrame ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                            .padding(.horizontal, 9).frame(height: 26)
                            .background(sel.isCleanEmptyFrame ? ZeroTheme.cyan : ZeroTheme.bgInput)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)

                    Button(action: { store.sendToBack(sel.id) }) {
                        Text("Xuống dưới")
                            .font(.system(size: 9.8, weight: .semibold, design: .monospaced))
                            .foregroundColor(ZeroTheme.textPrimary)
                            .padding(.horizontal, 9).frame(height: 26)
                            .background(ZeroTheme.bgInput)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)

                    disabledPill(sel)
                    Spacer()

                    Button("Đóng") {
                        withAnimation(.easeOut(duration: 0.16)) { popoverMode = .none }
                    }
                    .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                    .foregroundColor(ZeroTheme.textMuted)
                }
            }

            if sel.pieceType != .frame {
                HStack {
                    disabledPill(sel)
                    Spacer()
                    Button("Đóng") {
                        withAnimation(.easeOut(duration: 0.16)) { popoverMode = .none }
                    }
                    .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                    .foregroundColor(ZeroTheme.textMuted)
                }
            }
        }
        .padding(11)
        .background(ZeroTheme.bgInner.opacity(0.97))
        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(ZeroTheme.borderInner.opacity(0.7), lineWidth: 1))
        .padding(.horizontal, 10)
    }

    private func precisionAlignRow(for sel: CanvasPiece, includeFullWidth: Bool) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 5) {
                Text("Căn")
                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                    .foregroundColor(ZeroTheme.textMuted)

                alignBtn("Trái", icon: "align.horizontal.left.fill") { store.alignPiece(id: sel.id, axis: .left) }
                alignBtn("Giữa", icon: "align.horizontal.center.fill") { store.alignPiece(id: sel.id, axis: .centerX) }
                alignBtn("Phải", icon: "align.horizontal.right.fill") { store.alignPiece(id: sel.id, axis: .right) }
                alignBtn("Đỉnh", icon: "align.vertical.top.fill") { store.alignPiece(id: sel.id, axis: .top) }
                alignBtn("Tâm", icon: "align.vertical.center.fill") { store.alignPiece(id: sel.id, axis: .centerY) }
                alignBtn("Đáy", icon: "align.vertical.bottom.fill") { store.alignPiece(id: sel.id, axis: .bottom) }

                if includeFullWidth {
                    Button(action: { store.matchCanvasWidth(id: sel.id) }) {
                        HStack(spacing: 3) {
                            Image(systemName: "arrow.left.and.right").font(.system(size: 9, weight: .bold))
                            Text("Full").font(.system(size: 9.5, weight: .bold, design: .monospaced))
                        }
                        .foregroundColor(ZeroTheme.cyan)
                        .padding(.horizontal, 8).frame(height: 25)
                        .background(ZeroTheme.badgeCyanBg)
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func alignBtn(_ title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 3) {
                Image(systemName: icon).font(.system(size: 9, weight: .bold))
                Text(title).font(.system(size: 9.4, weight: .semibold, design: .monospaced))
            }
            .foregroundColor(ZeroTheme.textPrimary)
            .padding(.horizontal, 8).frame(height: 25)
            .background(ZeroTheme.bgInput)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    // =========================================================================
    // MARK: - CLEAN & SIMPLE ACTION POPOVER (RESTORED v3.0 FLOW + VISUAL LINK TAG)
    // =========================================================================

    private func actionPopover(_ sel: CanvasPiece) -> some View {
        let link = store.linkBadge(for: sel)
        let linkedDest = (sel.tapAction == .navigatePage || sel.tapAction == .openSheet) ? store.page(by: sel.targetPageId) : nil

        return VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 6) {
                Text("KHI BẤM Ở CHẾ ĐỘ XEM")
                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                    .foregroundColor(ZeroTheme.green)

                if let l = link {
                    Text(l.text)
                        .font(.system(size: 9.2, weight: .bold, design: .monospaced))
                        .foregroundColor(l.isBroken ? .white : ZeroTheme.bgOuter)
                        .padding(.horizontal, 6.5).padding(.vertical, 2)
                        .background(l.color)
                        .clipShape(Capsule())
                        .lineLimit(1)
                }

                Spacer(minLength: 4)

                if let dest = linkedDest {
                    Button(action: {
                        popoverMode = .none
                        store.switchEditPage(dest.id)
                    }) {
                        HStack(spacing: 2.5) {
                            Text("Qua sửa")
                            Image(systemName: "arrow.up.right").font(.system(size: 8.5, weight: .bold))
                        }
                        .font(.system(size: 9.6, weight: .bold, design: .monospaced))
                        .foregroundColor(ZeroTheme.cyan)
                        .padding(.horizontal, 7.5).frame(height: 23)
                        .background(ZeroTheme.badgeCyanBg)
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }

                Button("Đóng") {
                    withAnimation(.easeOut(duration: 0.16)) { popoverMode = .none }
                }
                .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                .foregroundColor(ZeroTheme.textMuted)
            }

            // Single simple row of all actions (exact v3.0 style!)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 5) {
                    ForEach(StudioTapActionType.allCases) { act in
                        let on = sel.tapAction == act
                        Button(action: {
                            StudioHaptics.selection()
                            store.recordUndoCheckpoint()
                            store.updatePiece(sel.id) {
                                $0.tapAction = act
                                if act == .none {
                                    $0.targetPageId = ""
                                    $0.targetPieceId = ""
                                } else if act == .toggleState && $0.pieceType == .icon && $0.altSymbol.isEmpty {
                                    $0.altSymbol = StudioIconCatalog.oppositeSymbol(for: $0.iconSymbol)
                                }
                            }
                        }) {
                            HStack(spacing: 4) {
                                Image(systemName: act.icon).font(.system(size: 9.5, weight: .bold))
                                Text(act.title).font(.system(size: 9.8, weight: on ? .bold : .medium, design: .monospaced))
                            }
                            .foregroundColor(on ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                            .padding(.horizontal, 9).frame(height: 29)
                            .background(on ? ZeroTheme.green : ZeroTheme.bgInput)
                            .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            if sel.tapAction == .navigatePage || sel.tapAction == .openSheet {
                let wantSheet = (sel.tapAction == .openSheet)
                let list = wantSheet ? store.sheetPages : store.screenPages
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(list) { pg in
                            let on = sel.targetPageId == pg.id
                            Button(action: {
                                StudioHaptics.selection()
                                store.recordUndoCheckpoint()
                                store.updatePiece(sel.id) { $0.targetPageId = pg.id }
                                store.showToast("✓ Đã nối → \(pg.name)")
                            }) {
                                HStack(spacing: 3.5) {
                                    if on {
                                        Image(systemName: "checkmark").font(.system(size: 8.8, weight: .bold))
                                    }
                                    Text(pg.name)
                                }
                                .font(.system(size: 10.2, weight: on ? .bold : .medium, design: .monospaced))
                                .foregroundColor(on ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                                .padding(.horizontal, 10).frame(height: 28)
                                .background(on ? ZeroTheme.cyan : ZeroTheme.bgInput)
                                .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                        Button(action: {
                            let newPg = store.addPage(kind: wantSheet ? .sheet : .screen, switchToIt: false)
                            store.updatePiece(sel.id) { $0.targetPageId = newPg.id }
                            store.showToast("✓ Đã tạo & nối → \(newPg.name)")
                        }) {
                            Text(wantSheet ? "+ Tạo bảng" : "+ Tạo trang")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundColor(ZeroTheme.cyan)
                                .padding(.horizontal, 10).frame(height: 28)
                                .background(ZeroTheme.badgeCyanBg)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }

                if sel.tapAction == .navigatePage {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 5) {
                            Text("Hiệu ứng:")
                                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                .foregroundColor(ZeroTheme.textMuted)
                            ForEach(StudioPageTransition.allCases) { tr in
                                let on = sel.transitionStyle == tr
                                Button(action: {
                                    StudioHaptics.selection()
                                    store.updatePiece(sel.id) { $0.transitionStyle = tr }
                                }) {
                                    HStack(spacing: 3.5) {
                                        Image(systemName: tr.icon).font(.system(size: 9, weight: .bold))
                                        Text(tr.title).font(.system(size: 9.6, weight: on ? .bold : .medium, design: .monospaced))
                                    }
                                    .foregroundColor(on ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                                    .padding(.horizontal, 8.5).frame(height: 26)
                                    .background(on ? ZeroTheme.amber : ZeroTheme.bgInput)
                                    .clipShape(Capsule())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }

            if sel.tapAction == .toggleVisibility {
                let others = store.pieces.filter { $0.id != sel.id }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(others) { other in
                            let on = sel.targetPieceId == other.id
                            Button(store.pieceDisplayName(other)) {
                                StudioHaptics.selection()
                                store.updatePiece(sel.id) { $0.targetPieceId = other.id }
                            }
                            .font(.system(size: 10, weight: on ? .bold : .medium, design: .monospaced))
                            .foregroundColor(on ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                            .padding(.horizontal, 10).frame(height: 27)
                            .background(on ? ZeroTheme.cyan : ZeroTheme.bgInput)
                            .clipShape(Capsule())
                        }
                    }
                }
            }

            if sel.tapAction == .toggleState {
                if sel.pieceType == .icon {
                    let suggested = StudioIconCatalog.oppositeSymbol(for: sel.iconSymbol)
                    let symList = [suggested] + StudioIconCatalog.quickAltSymbols.filter { $0 != suggested }
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 5) {
                            ForEach(symList, id: \.self) { sym in
                                let on = sel.altSymbol == sym
                                Button(action: {
                                    StudioHaptics.selection()
                                    store.updatePiece(sel.id) { $0.altSymbol = sym }
                                }) {
                                    Image(systemName: sym)
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(on ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                                        .frame(width: 30, height: 30)
                                        .background(on ? ZeroTheme.cyan : ZeroTheme.bgInput)
                                        .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    tonePickerRow(selected: sel.altTone ?? sel.tone) { t in store.updatePiece(sel.id) { $0.altTone = t } }
                } else {
                    TextField("Chữ khi đổi trạng thái...", text: Binding(
                        get: { sel.altText },
                        set: { v in store.updatePiece(sel.id) { $0.altText = v } }
                    ))
                    .font(.system(size: 11.5, design: .monospaced))
                    .foregroundColor(ZeroTheme.textWhite)
                    .padding(.horizontal, 9).frame(height: 32)
                    .background(ZeroTheme.bgInputActive)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    tonePickerRow(selected: sel.altTone ?? sel.tone) { t in store.updatePiece(sel.id) { $0.altTone = t } }
                }
            }

            if sel.tapAction == .openAlert {
                TextField("Tiêu đề hộp thoại...", text: Binding(
                    get: { sel.altText },
                    set: { v in store.updatePiece(sel.id) { $0.altText = v } }
                ))
                .font(.system(size: 11.5, weight: .semibold, design: .monospaced))
                .foregroundColor(ZeroTheme.textWhite)
                .padding(.horizontal, 9).frame(height: 32)
                .background(ZeroTheme.bgInputActive)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }

            if sel.tapAction != .none {
                TextField(sel.tapAction == .openAlert ? "Nội dung hộp thoại..." : "Thông báo khi bấm (tùy chọn)...", text: Binding(
                    get: { sel.actionToast },
                    set: { v in store.updatePiece(sel.id) { $0.actionToast = v } }
                ))
                .font(.system(size: 11.5, design: .monospaced))
                .foregroundColor(ZeroTheme.textWhite)
                .padding(.horizontal, 9).frame(height: 32)
                .background(ZeroTheme.bgInputActive)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }

            HStack(spacing: 6) {
                Button(action: {
                    StudioHaptics.selection()
                    store.updatePiece(sel.id) { $0.isHiddenByDefault.toggle() }
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: sel.isHiddenByDefault ? "eye.slash.fill" : "eye.fill").font(.system(size: 9.5))
                        Text(sel.isHiddenByDefault ? "Ẩn lúc đầu" : "Hiện sẵn").font(.system(size: 9.8, weight: .semibold, design: .monospaced))
                    }
                    .foregroundColor(sel.isHiddenByDefault ? ZeroTheme.bgOuter : ZeroTheme.textMuted)
                    .padding(.horizontal, 9).frame(height: 26)
                    .background(sel.isHiddenByDefault ? ZeroTheme.cyan : ZeroTheme.bgInput)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                Spacer()
            }
        }
        .padding(11)
        .background(ZeroTheme.bgInner.opacity(0.97))
        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(ZeroTheme.green.opacity(0.45), lineWidth: 1))
        .padding(.horizontal, 10)
    }

    // MARK: - Small UI Helpers

    private func sizeSliderRow(_ label: String, value: Double, range: ClosedRange<Double>, step: Double = 2, tint: Color, onChange: @escaping (Double) -> Void) -> some View {
        HStack(spacing: 8) {
            Text(label)
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .foregroundColor(ZeroTheme.textMuted)
                .frame(width: 32, alignment: .leading)
            Slider(value: Binding(get: { value }, set: onChange), in: range, step: step).tint(tint)
            Text("\(Int(value))")
                .font(.system(size: 10, design: .monospaced))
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
                                .font(.system(size: 9.6, weight: on ? .bold : .medium, design: .monospaced))
                                .foregroundColor(on ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                        }
                        .padding(.horizontal, 8.5).frame(height: 25)
                        .background(on ? ZeroTheme.cyan : ZeroTheme.bgInput)
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func motionPickerRow(for sel: CanvasPiece, options: [StudioMotionEffect]) -> some View {
        HStack(spacing: 5) {
            Text("Động").font(.system(size: 9.8, weight: .semibold, design: .monospaced)).foregroundColor(ZeroTheme.textMuted)
            ForEach(options) { eff in
                let on = sel.motionEffect == eff
                Button(action: {
                    StudioHaptics.selection()
                    store.updatePiece(sel.id) { $0.motionEffect = eff }
                }) {
                    HStack(spacing: 3.5) {
                        Image(systemName: eff.icon).font(.system(size: 9.2, weight: .bold))
                        Text(eff.title).font(.system(size: 9.6, weight: on ? .bold : .medium, design: .monospaced))
                    }
                    .foregroundColor(on ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                    .padding(.horizontal, 8.5).frame(height: 25)
                    .background(on ? ZeroTheme.green : ZeroTheme.bgInput)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
            Spacer(minLength: 0)
        }
    }

    private func disabledPill(_ sel: CanvasPiece) -> some View {
        HStack(spacing: 5) {
            Button(action: {
                StudioHaptics.selection()
                store.updatePiece(sel.id) {
                    $0.isPinnedShared.toggle()
                    if $0.isPinnedShared && $0.morphKey.isEmpty {
                        $0.morphKey = $0.id
                    }
                }
                store.showToast(sel.isPinnedShared ? "Đã tắt Ghim cố định" : "📌 Đã ghim đứng yên / co dãn mượt khi chuyển trang")
            }) {
                HStack(spacing: 3) {
                    Image(systemName: sel.isPinnedShared ? "pin.fill" : "pin")
                        .font(.system(size: 9, weight: .bold))
                    Text(sel.isPinnedShared ? "Đang ghim" : "Ghim")
                        .font(.system(size: 9.6, weight: .semibold, design: .monospaced))
                }
                .foregroundColor(sel.isPinnedShared ? ZeroTheme.bgOuter : ZeroTheme.textMuted)
                .padding(.horizontal, 8.5).frame(height: 26)
                .background(sel.isPinnedShared ? ZeroTheme.amber : ZeroTheme.bgInput)
                .clipShape(Capsule())
            }
            .buttonStyle(.plain)

            Button(action: {
                StudioHaptics.selection()
                store.updatePiece(sel.id) { $0.isDisabled.toggle() }
            }) {
                Text(sel.isDisabled ? "Đã mờ" : "Bình thường")
                    .font(.system(size: 9.6, weight: .semibold, design: .monospaced))
                    .foregroundColor(sel.isDisabled ? .white : ZeroTheme.textMuted)
                    .padding(.horizontal, 8.5).frame(height: 26)
                    .background(sel.isDisabled ? ZeroTheme.red : ZeroTheme.bgInput)
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
    }
}

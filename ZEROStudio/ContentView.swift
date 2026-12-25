import SwiftUI

// MARK: - Silky 120Hz Draggable Piece (Edit Mode — Zero Outer Box!)

struct DraggableCanvasPieceView: View {
    let piece: CanvasPiece
    let isSelected: Bool
    let isLocked: Bool
    let onSelect: () -> Void
    let onCommitDrag: (CGSize) -> Void

    @State private var dragDelta: CGSize = .zero
    @State private var isDragging: Bool = false

    var body: some View {
        CanvasPieceBodyView(piece: piece, isPreviewMode: false)
            .opacity(piece.isHiddenByDefault ? 0.42 : 1.0)
            .scaleEffect(isDragging ? 1.03 : 1.0)
            .shadow(
                color: isDragging ? ZeroTheme.cyan.opacity(0.32) : (isSelected ? ZeroTheme.cyan.opacity(0.24) : .clear),
                radius: isDragging ? 12 : (isSelected ? 7 : 0)
            )
            .contentShape(Rectangle())
            .position(
                x: CGFloat(piece.x) + dragDelta.width,
                y: CGFloat(piece.y) + dragDelta.height
            )
            .zIndex(Double(piece.zIndex) + (isDragging ? 1000 : 0))
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { val in
                        if !isDragging {
                            isDragging = true
                            onSelect()
                        }
                        if !isLocked {
                            dragDelta = val.translation
                        }
                    }
                    .onEnded { val in
                        let finalDelta = val.translation
                        dragDelta = .zero
                        isDragging = false
                        if !isLocked && (abs(finalDelta.width) > 0.5 || abs(finalDelta.height) > 0.5) {
                            onCommitDrag(finalDelta)
                        }
                    }
            )
    }
}

// MARK: - Live Interactive Preview Piece

struct InteractivePreviewPieceView: View {
    let resolvedPiece: CanvasPiece
    let rawPiece: CanvasPiece
    @ObservedObject var store: CanvasStore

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
        .position(x: CGFloat(resolvedPiece.x), y: CGFloat(resolvedPiece.y))
        .zIndex(Double(resolvedPiece.zIndex))
    }
}

private enum EditPopoverMode {
    case none
    case adjust
    case action
}

// MARK: - Main Blank Edge-to-Edge Canvas + Full-Screen Live Preview

struct ContentView: View {
    @StateObject private var store = CanvasStore()
    @State private var showAddSheet: Bool = false
    @State private var showPagesSheet: Bool = false
    @State private var popoverMode: EditPopoverMode = .none
    @State private var isCanvasLocked: Bool = false
    @State private var showClearAlert: Bool = false
    @State private var assistivePos: CGPoint? = nil
    @State private var isDraggingAssistive: Bool = false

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
    // MARK: - EDIT MODE (100% BLANK ON LAUNCH WITH ONLY "+" BUTTON!)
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
                            }
                            .frame(width: geo.size.width, height: shH)
                            .clipped()
                        } else if store.pieces.isEmpty {
                            blankPlusCenter
                        } else {
                            ForEach(store.sortedPieces) { piece in
                                draggableView(piece)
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

    private var blankPlusCenter: some View {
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
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func draggableView(_ piece: CanvasPiece) -> some View {
        DraggableCanvasPieceView(
            piece: piece,
            isSelected: store.selectedId == piece.id,
            isLocked: isCanvasLocked || piece.isLocked,
            onSelect: {
                if store.selectedId != piece.id {
                    StudioHaptics.soft()
                    store.selectedId = piece.id
                }
            },
            onCommitDrag: { delta in
                store.commitPosition(id: piece.id, dx: Double(delta.width), dy: Double(delta.height))
            }
        )
    }

    private var minimalTopBar: some View {
        HStack(spacing: 7) {
            Button(action: {
                StudioHaptics.light()
                showPagesSheet = true
            }) {
                HStack(spacing: 5) {
                    Circle()
                        .fill(store.currentPage.kind == .sheet ? ZeroTheme.green : ZeroTheme.cyan)
                        .frame(width: 7, height: 7)
                    Text(store.currentPage.name)
                        .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                        .foregroundColor(ZeroTheme.textWhite)
                        .lineLimit(1)
                    if store.pages.count > 1 {
                        Text("\(store.pages.count)")
                            .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                            .foregroundColor(ZeroTheme.textMuted)
                            .padding(.horizontal, 5).padding(.vertical, 1.5)
                            .background(ZeroTheme.bgInner)
                            .clipShape(Capsule())
                    }
                    Image(systemName: "chevron.down")
                        .font(.system(size: 8.5, weight: .bold))
                        .foregroundColor(ZeroTheme.textMuted)
                }
                .padding(.horizontal, 10).frame(height: 30)
                .background(ZeroTheme.bgInner)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(ZeroTheme.hairline, lineWidth: 1))
            }
            .buttonStyle(.plain)

            Spacer()

            Button(action: {
                StudioHaptics.medium()
                isCanvasLocked.toggle()
                store.showToast(isCanvasLocked ? "🔒 Đã khóa kéo thả" : "🔓 Đã mở kéo thả")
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

            Button(action: { store.enterPreview() }) {
                HStack(spacing: 4) {
                    Image(systemName: "eye.fill").font(.system(size: 10.5, weight: .bold))
                    Text("Xem").font(.system(size: 11.5, weight: .bold, design: .monospaced))
                }
                .foregroundColor(ZeroTheme.textWhite)
                .padding(.horizontal, 11).frame(height: 30)
                .background(ZeroTheme.bgInner)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(ZeroTheme.hairline, lineWidth: 1))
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

    // =========================================================================
    // MARK: - FULL-SCREEN EDGE-TO-EDGE LIVE PREVIEW ("Xem")
    // =========================================================================

    private var fullScreenPreviewView: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                let activePage = store.activePreviewPage
                ZStack(alignment: .topLeading) {
                    ZeroTheme.bgOuter
                        .contentShape(Rectangle())
                        .onTapGesture { store.dismissKeyboard() }

                    ForEach(activePage.pieces.sorted { $0.zIndex < $1.zIndex }) { rawPiece in
                        if store.isPieceVisibleInPreview(rawPiece) {
                            let resolved = store.resolvedPieceForPreview(rawPiece)
                            InteractivePreviewPieceView(resolvedPiece: resolved, rawPiece: rawPiece, store: store)
                                .transition(.opacity.combined(with: .scale(scale: 0.96)))
                        }
                    }
                }
                .id(activePage.id)
                .frame(width: geo.size.width, height: geo.size.height)
                .clipped()

                // Interactive Bottom Sheet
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

                // Centered iOS Alert Popup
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

                // Floating Draggable Assistive Exit Button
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
                .onTapGesture { store.exitPreview() }
                .gesture(
                    DragGesture(minimumDistance: 6)
                        .onChanged { val in
                            isDraggingAssistive = true
                            let nx = max(26, min(geo.size.width - 26, val.location.x))
                            let ny = max(72, min(geo.size.height - 72, val.location.y))
                            assistivePos = CGPoint(x: nx, y: ny)
                        }
                        .onEnded { val in
                            let snapX: CGFloat = (val.location.x < geo.size.width / 2.0) ? 30 : (geo.size.width - 30)
                            let snapY = max(72, min(geo.size.height - 72, val.location.y))
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                assistivePos = CGPoint(x: snapX, y: snapY)
                                isDraggingAssistive = false
                            }
                        }
                )
                .zIndex(3000)
            }
            .onAppear { store.canvasSize = geo.size }
            .onChange(of: geo.size) { newSize in store.canvasSize = newSize }
        }
    }

    // =========================================================================
    // MARK: - SELECTED MICRO-BAR & INLINE EDIT POPOVERS
    // =========================================================================

    private func selectedMicroBar(_ sel: CanvasPiece) -> some View {
        let hasAction = sel.tapAction != .none

        return HStack(spacing: 5) {
            Text(sel.displayTitle)
                .font(.system(size: 10.2, weight: .semibold, design: .monospaced))
                .foregroundColor(ZeroTheme.textWhite)
                .lineLimit(1)
                .padding(.leading, 5)

            Spacer(minLength: 2)

            Button(action: {
                StudioHaptics.selection()
                withAnimation(.spring(response: 0.24, dampingFraction: 0.82)) {
                    popoverMode = (popoverMode == .adjust) ? .none : .adjust
                }
            }) {
                HStack(spacing: 3) {
                    Image(systemName: "slider.horizontal.3").font(.system(size: 9.5, weight: .bold))
                    Text("Sửa").font(.system(size: 10, weight: .bold, design: .monospaced))
                }
                .foregroundColor(popoverMode == .adjust ? ZeroTheme.bgOuter : ZeroTheme.cyan)
                .padding(.horizontal, 8.5).frame(height: 28)
                .background(popoverMode == .adjust ? ZeroTheme.cyan : ZeroTheme.bgInput)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(ZeroTheme.cyan.opacity(0.45), lineWidth: 0.8))
            }
            .buttonStyle(.plain)

            Button(action: {
                StudioHaptics.selection()
                withAnimation(.spring(response: 0.24, dampingFraction: 0.82)) {
                    popoverMode = (popoverMode == .action) ? .none : .action
                }
            }) {
                HStack(spacing: 3) {
                    Image(systemName: "bolt.fill").font(.system(size: 9.5, weight: .bold))
                    Text("Bấm").font(.system(size: 10, weight: .bold, design: .monospaced))
                }
                .foregroundColor((popoverMode == .action || hasAction) ? ZeroTheme.bgOuter : ZeroTheme.textMuted)
                .padding(.horizontal, 8.5).frame(height: 28)
                .background((popoverMode == .action || hasAction) ? ZeroTheme.green : ZeroTheme.bgInput)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(ZeroTheme.green.opacity(0.45), lineWidth: 0.8))
            }
            .buttonStyle(.plain)

            Button(action: { store.togglePieceLock(sel.id) }) {
                Image(systemName: sel.isLocked ? "lock.fill" : "lock.open")
                    .font(.system(size: 10.5, weight: .bold))
                    .foregroundColor(sel.isLocked ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                    .frame(width: 27, height: 27)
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
                .font(.system(size: 10.8, weight: .semibold))
                .foregroundColor(tint)
                .frame(width: 27, height: 27)
                .background(ZeroTheme.bgInput)
                .clipShape(Circle())
        }
        .buttonStyle(ZeroScaleButtonStyle())
    }

    // MARK: - Adjust Popover (Text, Size, Radius, Tone, Motion, Empty Shell, Lock/Disable)

    private func adjustPopover(_ sel: CanvasPiece) -> some View {
        let maxW = Double(max(320, store.canvasSize.width) - 4)

        return VStack(spacing: 9) {
            if sel.pieceType == .badge {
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

                sizeSliderRow("Rộng", value: sel.width, range: Double(sel.minSize.width)...280, tint: ZeroTheme.cyan) {
                    store.setSize(id: sel.id, width: $0, height: sel.height)
                }
                sizeSliderRow("Cao", value: sel.height, range: Double(sel.minSize.height)...52, tint: ZeroTheme.green) {
                    store.setSize(id: sel.id, width: sel.width, height: $0)
                }

            } else if sel.pieceType == .icon {
                sizeSliderRow("Cỡ", value: sel.width, range: 14...96, tint: ZeroTheme.cyan) {
                    store.setSize(id: sel.id, width: $0, height: $0)
                }
                tonePickerRow(selected: sel.tone) { t in store.updatePiece(sel.id) { $0.tone = t } }
                motionPickerRow(for: sel, options: [.none, .spin, .pulse])

            } else {
                // Frame Editing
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

                sizeSliderRow("Rộng", value: sel.width, range: Double(sel.minSize.width)...maxW, tint: ZeroTheme.cyan) {
                    store.setSize(id: sel.id, width: $0, height: sel.height)
                }
                sizeSliderRow("Cao", value: sel.height, range: Double(sel.minSize.height)...620, tint: ZeroTheme.green) {
                    store.setSize(id: sel.id, width: sel.width, height: $0)
                }
                sizeSliderRow("Bo", value: sel.cornerRadius, range: 0...28, tint: ZeroTheme.amber) { v in
                    store.updatePiece(sel.id) { $0.cornerRadius = v }
                }

                tonePickerRow(selected: sel.tone) { t in store.updatePiece(sel.id) { $0.tone = t } }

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

    // MARK: - Action Popover ("⚡ Bấm")

    private func actionPopover(_ sel: CanvasPiece) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                Text("KHI BẤM Ở CHẾ ĐỘ XEM")
                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                    .foregroundColor(ZeroTheme.green)
                Spacer()
                Button("Đóng") {
                    withAnimation(.easeOut(duration: 0.16)) { popoverMode = .none }
                }
                .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                .foregroundColor(ZeroTheme.textMuted)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 5) {
                    ForEach(StudioTapActionType.allCases) { act in
                        let on = sel.tapAction == act
                        Button(action: {
                            StudioHaptics.selection()
                            store.updatePiece(sel.id) {
                                $0.tapAction = act
                                if act == .toggleState && $0.pieceType == .icon && $0.altSymbol.isEmpty {
                                    $0.altSymbol = StudioIconCatalog.oppositeSymbol(for: $0.iconSymbol)
                                }
                            }
                        }) {
                            HStack(spacing: 4) {
                                Image(systemName: act.icon).font(.system(size: 9.5, weight: .bold))
                                Text(act.title).font(.system(size: 9.8, weight: on ? .bold : .medium, design: .monospaced))
                            }
                            .foregroundColor(on ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                            .padding(.horizontal, 9).frame(height: 27)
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
                            Button(pg.name) {
                                StudioHaptics.selection()
                                store.updatePiece(sel.id) { $0.targetPageId = pg.id }
                            }
                            .font(.system(size: 10.2, weight: on ? .bold : .medium, design: .monospaced))
                            .foregroundColor(on ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                            .padding(.horizontal, 10).frame(height: 27)
                            .background(on ? ZeroTheme.cyan : ZeroTheme.bgInput)
                            .clipShape(Capsule())
                        }
                        Button(action: {
                            let newPg = store.addPage(kind: wantSheet ? .sheet : .screen, switchToIt: false)
                            store.updatePiece(sel.id) { $0.targetPageId = newPg.id }
                        }) {
                            Text(wantSheet ? "+ Tạo bảng" : "+ Tạo trang")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundColor(ZeroTheme.cyan)
                                .padding(.horizontal, 10).frame(height: 27)
                                .background(ZeroTheme.badgeCyanBg)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            if sel.tapAction == .toggleVisibility {
                let others = store.pieces.filter { $0.id != sel.id }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(others) { other in
                            let on = sel.targetPieceId == other.id
                            Button(other.displayTitle) {
                                StudioHaptics.selection()
                                store.updatePiece(sel.id) { $0.targetPieceId = other.id }
                            }
                            .font(.system(size: 10, weight: on ? .bold : .medium, design: .monospaced))
                            .foregroundColor(on ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                            .padding(.horizontal, 10).frame(height: 26)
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

    private func sizeSliderRow(_ label: String, value: Double, range: ClosedRange<Double>, tint: Color, onChange: @escaping (Double) -> Void) -> some View {
        HStack(spacing: 8) {
            Text(label)
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .foregroundColor(ZeroTheme.textMuted)
                .frame(width: 32, alignment: .leading)
            Slider(value: Binding(get: { value }, set: onChange), in: range, step: 2).tint(tint)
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
        Button(action: {
            StudioHaptics.selection()
            store.updatePiece(sel.id) { $0.isDisabled.toggle() }
        }) {
            Text(sel.isDisabled ? "Đã mờ" : "Bình thường")
                .font(.system(size: 9.8, weight: .semibold, design: .monospaced))
                .foregroundColor(sel.isDisabled ? .white : ZeroTheme.textMuted)
                .padding(.horizontal, 9).frame(height: 26)
                .background(sel.isDisabled ? ZeroTheme.red : ZeroTheme.bgInput)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

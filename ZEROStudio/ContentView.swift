import SwiftUI

// MARK: - Silky 120Hz Draggable Piece (Global CoordinateSpace — Zero Jitter!)

struct DraggableCanvasPieceView: View {
    let piece: CanvasPiece
    let isSelected: Bool
    let isLocked: Bool
    let onSelect: () -> Void
    let onCommitPosition: (Double, Double) -> Void

    @State private var dragDelta: CGSize = .zero
    @State private var isDragging: Bool = false

    var body: some View {
        CanvasPieceBodyView(piece: piece, isPreviewMode: false)
            .scaleEffect(isDragging ? 1.02 : 1.0)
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
                DragGesture(minimumDistance: 0, coordinateSpace: .global)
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
                        let d = val.translation
                        dragDelta = .zero
                        isDragging = false
                        if !isLocked && (abs(d.width) > 0.5 || abs(d.height) > 0.5) {
                            onCommitPosition(piece.x + Double(d.width), piece.y + Double(d.height))
                        }
                    }
            )
    }
}

// MARK: - Live Preview Piece (Switches, Loaders, Status Dots, Inputs & Accordions Work Live!)

struct PreviewPieceView: View {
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
        CanvasPieceBodyView(
            piece: resolvedPiece,
            isPreviewMode: true,
            previewStartDate: store.previewEnteredAt,
            isExpanded: isExpandedBox,
            selectedChip: store.previewChipIndex[rawPiece.id] ?? 0,
            inputText: store.previewInputText[rawPiece.id] ?? "",
            onToggleExpand: { store.togglePreviewExpanded(rawPiece.id) },
            onToggleSwitch: { store.togglePreviewItem(rawPiece.id) },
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
        .position(
            x: CGFloat(resolvedPiece.x),
            y: CGFloat(resolvedPiece.y) + expandedYOffset
        )
        .zIndex(Double(resolvedPiece.zIndex) + (isExpandedBox ? 900 : 0))
        .animation(.spring(response: 0.30, dampingFraction: 0.85), value: isExpandedBox)
    }
}

// MARK: - Ultra-Clean Blank Canvas (v4.0 — Pure Stickers, Switches, Icons, Text & 15 Frames!)

struct ContentView: View {
    @StateObject private var store = CanvasStore()
    @State private var showAddSheet: Bool = false
    @State private var showAdjustPopover: Bool = false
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
        .confirmationDialog("Xóa toàn bộ phần tử trên màn hình?", isPresented: $showClearAlert, titleVisibility: .visible) {
            Button("Xóa sạch màn hình", role: .destructive) { store.clearAll() }
            Button("Hủy", role: .cancel) {}
        }
    }

    // MARK: - Edit Mode

    private var editModeView: some View {
        ZStack {
            VStack(spacing: 0) {
                if !store.pieces.isEmpty {
                    minimalTopBar
                }

                GeometryReader { geo in
                    ZStack(alignment: .topLeading) {
                        Color.clear
                            .contentShape(Rectangle())
                            .onTapGesture {
                                store.dismissKeyboard()
                                if store.selectedId != nil {
                                    withAnimation(.easeOut(duration: 0.14)) {
                                        store.selectedId = nil
                                        showAdjustPopover = false
                                    }
                                }
                            }

                        if store.pieces.isEmpty {
                            blankPlusCenter
                        } else {
                            ForEach(store.sortedPieces) { piece in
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
                                    onCommitPosition: { nx, ny in
                                        store.commitPosition(id: piece.id, x: nx, y: ny)
                                    }
                                )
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
                    if showAdjustPopover {
                        adjustPopover(sel)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    selectedMicroBar(sel)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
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
                showAdjustPopover = true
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

    private var minimalTopBar: some View {
        HStack(spacing: 6) {
            if store.canUndo {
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
                    Text("Xem").font(.system(size: 11.2, weight: .bold, design: .monospaced))
                }
                .foregroundColor(ZeroTheme.textWhite)
                .padding(.horizontal, 11).frame(height: 30)
                .background(ZeroTheme.bgInner)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(ZeroTheme.hairline, lineWidth: 1))
            }
            .buttonStyle(ZeroScaleButtonStyle())

            Button(action: {
                store.addText()
                withAnimation(.spring(response: 0.24, dampingFraction: 0.84)) {
                    showAdjustPopover = true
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

    // MARK: - Full-Screen Live Preview

    private var fullScreenPreviewView: some View {
        GeometryReader { geo in
            ZStack(alignment: .topLeading) {
                ZeroTheme.bgOuter
                    .contentShape(Rectangle())
                    .onTapGesture { store.dismissKeyboard() }

                ForEach(store.sortedPieces) { rawPiece in
                    PreviewPieceView(
                        resolvedPiece: store.resolvedPieceForPreview(rawPiece),
                        rawPiece: rawPiece,
                        store: store
                    )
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
            .frame(width: geo.size.width, height: geo.size.height)
            .clipped()
            .coordinateSpace(name: "studio_preview_canvas")
            .onAppear { store.canvasSize = geo.size }
            .onChange(of: geo.size) { newSize in store.canvasSize = newSize }
        }
    }

    // MARK: - Clean Bottom Bar & Adjust Popover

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
                    showAdjustPopover.toggle()
                }
            }) {
                HStack(spacing: 3.5) {
                    Image(systemName: sel.pieceType == .text ? "textformat" : (sel.pieceType == .widget ? "switch.2" : "slider.horizontal.3"))
                        .font(.system(size: 10, weight: .bold))
                    Text("Sửa").font(.system(size: 10.5, weight: .bold, design: .monospaced))
                }
                .foregroundColor(showAdjustPopover ? ZeroTheme.bgOuter : ZeroTheme.cyan)
                .padding(.horizontal, 10).frame(height: 29)
                .background(showAdjustPopover ? ZeroTheme.cyan : ZeroTheme.bgInput)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(ZeroTheme.cyan.opacity(0.45), lineWidth: 0.8))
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
                showAdjustPopover = false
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
                .frame(width: 27, height: 27)
                .background(ZeroTheme.bgInput)
                .clipShape(Circle())
        }
        .buttonStyle(ZeroScaleButtonStyle())
    }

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
                }

                sizeSliderRow("Rộng", value: sel.width, range: Double(sel.minSize.width)...280, step: 2, tint: ZeroTheme.cyan) {
                    store.setSize(id: sel.id, width: $0, height: sel.height)
                }
                sizeSliderRow("Cao", value: sel.height, range: Double(sel.minSize.height)...52, step: 1, tint: ZeroTheme.green) {
                    store.setSize(id: sel.id, width: sel.width, height: $0)
                }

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
                        Text(isLoader ? (sel.isToggledOn ? "Chạy động: BẬT" : "Tạm dừng") : (sel.isToggledOn ? "Mặc định: BẬT" : "Mặc định: TẮT"))
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundColor(sel.isToggledOn ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                            .padding(.horizontal, 10).frame(height: 27)
                            .background(sel.isToggledOn ? ZeroTheme.green : ZeroTheme.bgInput)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    Button("Cỡ gốc") {
                        StudioHaptics.light()
                        let def = sel.widgetKind.defaultSize
                        store.setSize(id: sel.id, width: Double(def.width), height: Double(def.height))
                    }
                    .font(.system(size: 9.8, weight: .semibold, design: .monospaced))
                    .foregroundColor(ZeroTheme.cyan)
                    .padding(.horizontal, 9).frame(height: 26)
                    .background(ZeroTheme.badgeCyanBg)
                    .clipShape(Capsule())
                }

                sizeSliderRow("Rộng", value: sel.width, range: Double(sel.minSize.width)...maxW, step: 2, tint: ZeroTheme.cyan) {
                    store.setSize(id: sel.id, width: $0, height: sel.height)
                }
                sizeSliderRow("Cao", value: sel.height, range: Double(sel.minSize.height)...140, step: 1, tint: ZeroTheme.green) {
                    store.setSize(id: sel.id, width: sel.width, height: $0)
                }

                tonePickerRow(selected: sel.tone) { t in store.updatePiece(sel.id) { $0.tone = t } }

            } else if sel.pieceType == .icon {
                sizeSliderRow("Cỡ", value: sel.width, range: 14...96, step: 2, tint: ZeroTheme.cyan) {
                    store.setSize(id: sel.id, width: $0, height: $0)
                }
                tonePickerRow(selected: sel.tone) { t in store.updatePiece(sel.id) { $0.tone = t } }

            } else {
                if sel.frameKind != .dividerLine {
                    HStack(spacing: 7) {
                        TextField("Chữ chính...", text: Binding(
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
            }

            // Clean Footer Row: Center X · Send Back · Empty Shell (for frames) · Close
            HStack(spacing: 6) {
                Button("Căn giữa") { store.centerHorizontally(id: sel.id) }
                    .font(.system(size: 9.8, weight: .semibold, design: .monospaced))
                    .foregroundColor(ZeroTheme.cyan)
                    .padding(.horizontal, 9).frame(height: 26)
                    .background(ZeroTheme.badgeCyanBg)
                    .clipShape(Capsule())

                Button("Xuống dưới") { store.sendToBack(sel.id) }
                    .font(.system(size: 9.8, weight: .semibold, design: .monospaced))
                    .foregroundColor(ZeroTheme.textPrimary)
                    .padding(.horizontal, 9).frame(height: 26)
                    .background(ZeroTheme.bgInput)
                    .clipShape(Capsule())

                if sel.pieceType == .frame {
                    Button(sel.isCleanEmptyFrame ? "Vỏ trống: BẬT" : "Vỏ trống: TẮT") {
                        StudioHaptics.selection()
                        store.updatePiece(sel.id) { $0.isCleanEmptyFrame.toggle() }
                    }
                    .font(.system(size: 9.8, weight: .bold, design: .monospaced))
                    .foregroundColor(sel.isCleanEmptyFrame ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                    .padding(.horizontal, 9).frame(height: 26)
                    .background(sel.isCleanEmptyFrame ? ZeroTheme.green : ZeroTheme.bgInput)
                    .clipShape(Capsule())
                }

                Spacer()

                Button("Đóng") {
                    withAnimation(.easeOut(duration: 0.16)) { showAdjustPopover = false }
                }
                .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                .foregroundColor(ZeroTheme.textMuted)
            }
        }
        .padding(11)
        .background(ZeroTheme.bgInner.opacity(0.97))
        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(ZeroTheme.borderInner.opacity(0.7), lineWidth: 1))
        .padding(.horizontal, 10)
    }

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
}

import SwiftUI

// MARK: - Silky 120Hz Zero-Lag Draggable Piece (ZERO Outer Wrapper Box!)

struct DraggableCanvasPieceView: View {
    let piece: CanvasPiece
    let theme: StudioThemePack
    let globalRadius: Double
    let globalBorder: StudioBorderStyle
    let globalSurface: StudioSurfaceStyle
    let isSelected: Bool
    let onSelect: () -> Void
    let onCommitDrag: (CGSize) -> Void

    @State private var dragDelta: CGSize = .zero
    @State private var isDragging: Bool = false

    var body: some View {
        PurePieceView(
            kind: piece.kind,
            theme: theme,
            width: CGFloat(piece.width),
            height: CGFloat(piece.height),
            radius: piece.effectiveRadius(global: globalRadius),
            border: piece.effectiveBorder(global: globalBorder),
            surface: piece.effectiveSurface(global: globalSurface),
            accentOn: piece.accentOn,
            isToggledOn: piece.isToggledOn
        )
        .scaleEffect(isDragging ? 1.02 : 1.0)
        .shadow(
            color: isDragging ? theme.accent.opacity(0.28) : (isSelected ? theme.accent.opacity(0.18) : .clear),
            radius: isDragging ? 14 : (isSelected ? 8 : 0)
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
                    dragDelta = val.translation
                }
                .onEnded { val in
                    let finalDelta = val.translation
                    dragDelta = .zero
                    isDragging = false
                    if abs(finalDelta.width) > 0.5 || abs(finalDelta.height) > 0.5 {
                        onCommitDrag(finalDelta)
                    }
                }
        )
    }
}

// MARK: - Main Minimalist Canvas Screen

struct ContentView: View {
    @StateObject private var store = CanvasStore()
    @State private var showVault: Bool = false
    @State private var showSizeAdjust: Bool = false
    @State private var showClearAlert: Bool = false

    var body: some View {
        ZStack {
            store.theme.bg.ignoresSafeArea()

            VStack(spacing: 0) {
                topBar

                // Pure Blank Free-Form Canvas
                GeometryReader { geo in
                    ZStack(alignment: .topLeading) {
                        Color.clear
                            .contentShape(Rectangle())
                            .onTapGesture {
                                if store.selectedId != nil {
                                    withAnimation(.easeOut(duration: 0.14)) {
                                        store.selectedId = nil
                                        showSizeAdjust = false
                                    }
                                }
                            }

                        if store.pieces.isEmpty {
                            emptyHint
                        } else {
                            ForEach(store.sortedPieces) { piece in
                                DraggableCanvasPieceView(
                                    piece: piece,
                                    theme: store.theme,
                                    globalRadius: store.globalRadius,
                                    globalBorder: store.globalBorder,
                                    globalSurface: store.globalSurface,
                                    isSelected: store.selectedId == piece.id,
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
                        }
                    }
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .onAppear { store.canvasSize = geo.size }
                    .onChange(of: geo.size) { newSize in store.canvasSize = newSize }
                }
            }

            // Ultra-Slim Floating Micro-Bar ONLY When a Piece is Selected (Zero Outer Box on the Piece!)
            if let sel = store.selectedPiece {
                VStack(spacing: 8) {
                    Spacer()
                    if showSizeAdjust {
                        compactSizePopover(sel)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    selectedMicroBar(sel)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }

            // Crisp Minimal Toast
            if let toast = store.toastText {
                VStack {
                    Text(toast)
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .foregroundColor(store.theme.primaryText)
                        .padding(.horizontal, 13).padding(.vertical, 7)
                        .background(store.theme.elevated.opacity(0.95))
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(store.theme.border, lineWidth: 0.9))
                        .padding(.top, 54)
                    Spacer()
                }
                .allowsHitTesting(false)
                .transition(.opacity)
            }
        }
        .preferredColorScheme(store.theme.isLight ? .light : .dark)
        .sheet(isPresented: $showVault) {
            VaultSheet(store: store)
        }
        .confirmationDialog("Xóa toàn bộ khung trên màn hình?", isPresented: $showClearAlert, titleVisibility: .visible) {
            Button("Xóa sạch", role: .destructive) { store.clearAll() }
            Button("Hủy", role: .cancel) {}
        }
    }

    // MARK: - Minimal Top Bar (ONLY Brand + "Kho" Button)

    private var topBar: some View {
        HStack(spacing: 8) {
            HStack(spacing: 7) {
                Circle()
                    .fill(store.theme.accent)
                    .frame(width: 7.5, height: 7.5)
                Text("ZERO STUDIO")
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundColor(store.theme.primaryText)
            }

            Spacer()

            if !store.pieces.isEmpty {
                Button(action: {
                    StudioHaptics.light()
                    showClearAlert = true
                }) {
                    Image(systemName: "trash")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(store.theme.mutedText)
                        .frame(width: 32, height: 32)
                        .background(store.theme.card)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(store.theme.border, lineWidth: 0.9))
                }
                .buttonStyle(StudioTapScaleStyle())
            }

            Button(action: {
                StudioHaptics.light()
                showVault = true
            }) {
                HStack(spacing: 5) {
                    Image(systemName: "square.grid.2x2.fill")
                        .font(.system(size: 11, weight: .bold))
                    Text("Kho")
                        .font(.system(size: 12.5, weight: .bold))
                }
                .foregroundColor(store.theme.accentText)
                .padding(.horizontal, 14).frame(height: 32)
                .background(store.theme.accent)
                .clipShape(Capsule())
            }
            .buttonStyle(StudioTapScaleStyle())
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 8)
    }

    // MARK: - Clean Minimal Empty Hint (1 Tap -> Opens Kho)

    private var emptyHint: some View {
        VStack(spacing: 14) {
            Button(action: {
                StudioHaptics.medium()
                showVault = true
            }) {
                HStack(spacing: 8) {
                    Image(systemName: "plus")
                        .font(.system(size: 14, weight: .bold))
                    Text("Mở Kho Khung")
                        .font(.system(size: 14.5, weight: .bold))
                }
                .foregroundColor(store.theme.accentText)
                .padding(.horizontal, 22).frame(height: 46)
                .background(store.theme.accent)
                .clipShape(Capsule())
            }
            .buttonStyle(StudioTapScaleStyle())

            Text("Chạm chọn khung rồi kéo tự do đi bất kỳ đâu")
                .font(.system(size: 12))
                .foregroundColor(store.theme.mutedText)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Ultra-Slim Bottom Pill (Only Visible When Tapping a Frame)

    private func selectedMicroBar(_ sel: CanvasPiece) -> some View {
        HStack(spacing: 6) {
            Text(sel.kind.title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(store.theme.primaryText)
                .lineLimit(1)
                .padding(.leading, 6)

            Spacer(minLength: 4)

            Button(action: {
                StudioHaptics.selection()
                withAnimation(.spring(response: 0.24, dampingFraction: 0.82)) {
                    showSizeAdjust.toggle()
                }
            }) {
                HStack(spacing: 4) {
                    Image(systemName: "arrow.up.left.and.arrow.down.right").font(.system(size: 10, weight: .bold))
                    Text("\(Int(sel.width))×\(Int(sel.height))")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                }
                .foregroundColor(showSizeAdjust ? store.theme.accentText : store.theme.accent)
                .padding(.horizontal, 9).frame(height: 28)
                .background(showSizeAdjust ? store.theme.accent : store.theme.sunken)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(store.theme.accent.opacity(0.45), lineWidth: 0.8))
            }
            .buttonStyle(.plain)

            microIconBtn("square.3.layers.3d.top.filled") { store.bringToFront(sel.id) }
            microIconBtn("square.3.layers.3d.bottom.filled") { store.sendToBack(sel.id) }
            microIconBtn("plus.square.on.square") { store.duplicate(sel.id) }
            microIconBtn("trash", tint: Color(studioHex: "#F8525E")) {
                showSizeAdjust = false
                store.delete(sel.id)
            }
        }
        .padding(.horizontal, 8).padding(.vertical, 6)
        .background(store.theme.card.opacity(0.95))
        .clipShape(Capsule())
        .overlay(Capsule().stroke(store.theme.border, lineWidth: 1))
        .shadow(color: Color.black.opacity(store.theme.isLight ? 0.12 : 0.45), radius: 12, y: 4)
        .padding(.horizontal, 14)
        .padding(.bottom, 10)
    }

    private func microIconBtn(_ icon: String, tint: Color? = nil, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 11.5, weight: .semibold))
                .foregroundColor(tint ?? store.theme.primaryText)
                .frame(width: 28, height: 28)
                .background(store.theme.sunken)
                .clipShape(Circle())
        }
        .buttonStyle(StudioTapScaleStyle())
    }

    // MARK: - Compact Size & Style Sliders (Zero Full-Screen Modal!)

    private func compactSizePopover(_ sel: CanvasPiece) -> some View {
        let maxW = Double(max(320, store.canvasSize.width) - 8)

        return VStack(spacing: 10) {
            HStack(spacing: 10) {
                Text("Rộng").font(.system(size: 10.5, weight: .semibold, design: .monospaced)).foregroundColor(store.theme.mutedText).frame(width: 34, alignment: .leading)
                Slider(
                    value: Binding(
                        get: { sel.width },
                        set: { store.setSize(id: sel.id, width: $0, height: sel.height) }
                    ),
                    in: Double(sel.kind.minSize.width)...maxW, step: 2
                ).tint(store.theme.accent)
                Text("\(Int(sel.width))").font(.system(size: 10, design: .monospaced)).foregroundColor(store.theme.accent).frame(width: 30, alignment: .trailing)
            }

            HStack(spacing: 10) {
                Text("Cao").font(.system(size: 10.5, weight: .semibold, design: .monospaced)).foregroundColor(store.theme.mutedText).frame(width: 34, alignment: .leading)
                Slider(
                    value: Binding(
                        get: { sel.height },
                        set: { store.setSize(id: sel.id, width: sel.width, height: $0) }
                    ),
                    in: Double(sel.kind.minSize.height)...420, step: 2
                ).tint(store.theme.second)
                Text("\(Int(sel.height))").font(.system(size: 10, design: .monospaced)).foregroundColor(store.theme.second).frame(width: 30, alignment: .trailing)
            }

            HStack(spacing: 10) {
                Text("Bo").font(.system(size: 10.5, weight: .semibold, design: .monospaced)).foregroundColor(store.theme.mutedText).frame(width: 34, alignment: .leading)
                Slider(
                    value: Binding(
                        get: { Double(sel.effectiveRadius(global: store.globalRadius)) },
                        set: { v in store.updatePiece(sel.id) { $0.customRadius = v } }
                    ),
                    in: 0...32, step: 1
                ).tint(store.theme.accent)
                Text("\(Int(sel.effectiveRadius(global: store.globalRadius)))").font(.system(size: 10, design: .monospaced)).foregroundColor(store.theme.primaryText).frame(width: 30, alignment: .trailing)
            }

            HStack(spacing: 6) {
                Button(action: {
                    StudioHaptics.selection()
                    store.updatePiece(sel.id) { $0.accentOn.toggle() }
                }) {
                    Text(sel.accentOn ? "Màu Nhấn: BẬT" : "Màu Nhấn: TẮT")
                        .font(.system(size: 10.5, weight: .bold))
                        .foregroundColor(sel.accentOn ? store.theme.accentText : store.theme.primaryText)
                        .padding(.horizontal, 10).frame(height: 28)
                        .background(sel.accentOn ? store.theme.accent : store.theme.sunken)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)

                if sel.kind == .switchToggle {
                    Button(action: {
                        StudioHaptics.selection()
                        store.updatePiece(sel.id) { $0.isToggledOn.toggle() }
                    }) {
                        Text(sel.isToggledOn ? "Gạt: BẬT" : "Gạt: TẮT")
                            .font(.system(size: 10.5, weight: .bold))
                            .foregroundColor(store.theme.secondText)
                            .padding(.horizontal, 10).frame(height: 28)
                            .background(store.theme.second)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }

                Spacer()

                Button("Đóng") {
                    withAnimation(.easeOut(duration: 0.16)) { showSizeAdjust = false }
                }
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(store.theme.mutedText)
            }
        }
        .padding(12)
        .background(store.theme.card.opacity(0.96))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(store.theme.border, lineWidth: 1))
        .padding(.horizontal, 14)
    }
}

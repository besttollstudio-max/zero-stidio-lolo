import SwiftUI

enum StudioActiveSheet: Identifiable {
    case vault(tab: StudioVaultTab)
    case globalStyle
    case inspector(String)
    case textEditor(String)

    var id: String {
        switch self {
        case .vault(let t):       return "vault_\(t.rawValue)"
        case .globalStyle:        return "globalStyle"
        case .inspector(let id):  return "insp_\(id)"
        case .textEditor(let id): return "txt_\(id)"
        }
    }
}

struct ContentView: View {
    @StateObject private var store = StudioWorkspaceStore()
    @State private var activeSheet: StudioActiveSheet? = nil
    @State private var showClearConfirm: Bool = false
    @State private var showPresetMenu: Bool = false

    // Live Drag & Resize Transient State (60fps smooth!)
    @State private var activeDragId: String? = nil
    @State private var dragStartCenter: CGPoint? = nil
    @State private var activeResizeId: String? = nil
    @State private var resizeStartSize: CGSize? = nil
    @State private var resizeAnchorTL: CGPoint? = nil
    @State private var snapGuideX: CGFloat? = nil
    @State private var snapGuideY: CGFloat? = nil

    var body: some View {
        ZStack {
            store.theme.bg.ignoresSafeArea()

            VStack(spacing: 0) {
                topBar

                if store.items.isEmpty {
                    emptyCanvasView
                } else {
                    freeFormCanvas
                }
            }

            // Contextual Quick Action Bar + Floating Bottom Dock
            if !store.isCleanPreview {
                VStack(spacing: 8) {
                    Spacer()
                    if let sel = store.selectedItem {
                        selectedQuickBar(sel)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    floatingBottomDock
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            // Crisp Top Toast
            if let toast = store.toastMessage {
                VStack {
                    Text(toast)
                        .font(.system(size: 11.2, weight: .semibold, design: .monospaced))
                        .foregroundColor(store.theme.primaryText)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(store.theme.elevated.opacity(0.96))
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(store.theme.accent.opacity(0.55), lineWidth: 1))
                        .shadow(color: Color.black.opacity(store.theme.isLight ? 0.14 : 0.45), radius: 12, y: 6)
                        .padding(.top, 56)
                    Spacer()
                }
                .allowsHitTesting(false)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .preferredColorScheme(store.theme.isLight ? .light : .dark)
        .sheet(item: $activeSheet) { route in
            switch route {
            case .vault(let tab):
                StudioVaultSheet(store: store, initialTab: tab)
            case .globalStyle:
                StudioGlobalStyleSheet(store: store)
            case .inspector(let id):
                StudioItemInspectorSheet(store: store, itemId: id) {
                    activeSheet = .textEditor(id)
                }
            case .textEditor(let id):
                StudioTextEditorSheet(store: store, itemId: id)
            }
        }
        .confirmationDialog("Làm trống toàn bộ màn hình?", isPresented: $showClearConfirm, titleVisibility: .visible) {
            Button("Xóa sạch tất cả khung & ô nhỏ", role: .destructive) { store.clearAll() }
            Button("Hủy", role: .cancel) {}
        }
        .confirmationDialog("Nạp nhanh mẫu (mọi ô đều kéo tự do)", isPresented: $showPresetMenu, titleVisibility: .visible) {
            Button("Mẫu 1: Hub 2×2 + Ô Nhỏ Tự Do") { store.loadStarterPreset(0) }
            Button("Mẫu 2: Admin Bento Tự Do") { store.loadStarterPreset(1) }
            Button("Mẫu 3: Cổng Đăng Nhập Tự Do") { store.loadStarterPreset(2) }
            Button("Hủy", role: .cancel) {}
        }
    }

    // MARK: - Top Bar

    private var topBar: some View {
        HStack(spacing: 8) {
            HStack(spacing: 7) {
                Circle()
                    .fill(store.theme.accent)
                    .frame(width: 8, height: 8)
                    .shadow(color: store.theme.accent.opacity(0.75), radius: 5)
                Text("ZERO STUDIO")
                    .font(.system(size: 12.2, weight: .bold, design: .monospaced))
                    .foregroundColor(store.theme.primaryText)
            }

            Spacer()

            if !store.items.isEmpty && !store.isCleanPreview {
                Button(action: { store.toggleSnap() }) {
                    Image(systemName: "magnet")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(store.snapEnabled ? store.theme.second : store.theme.mutedText.opacity(0.5))
                        .frame(width: 32, height: 32)
                        .background(store.snapEnabled ? store.theme.second.opacity(0.14) : store.theme.card)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(store.snapEnabled ? store.theme.second.opacity(0.55) : store.theme.border, lineWidth: 1))
                }
                .buttonStyle(StudioTapScaleStyle())
            }

            if !store.items.isEmpty {
                Button(action: {
                    StudioHaptics.selection()
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                        store.isCleanPreview.toggle()
                        if store.isCleanPreview { store.selectedItemId = nil }
                    }
                }) {
                    HStack(spacing: 5) {
                        Image(systemName: store.isCleanPreview ? "pencil" : "eye")
                            .font(.system(size: 11, weight: .semibold))
                        Text(store.isCleanPreview ? "Sửa" : "Xem Gọn")
                            .font(.system(size: 11.2, weight: .semibold))
                    }
                    .foregroundColor(store.isCleanPreview ? store.theme.secondText : store.theme.mutedText)
                    .padding(.horizontal, 11).frame(height: 32)
                    .background(store.isCleanPreview ? store.theme.second : store.theme.card)
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(store.isCleanPreview ? store.theme.second : store.theme.border, lineWidth: 1))
                }
                .buttonStyle(StudioTapScaleStyle())
            }

            if !store.isCleanPreview {
                Button(action: {
                    StudioHaptics.light()
                    activeSheet = .vault(tab: store.selectedItem?.itemType == .frame ? .atoms : .frames)
                }) {
                    HStack(spacing: 5) {
                        Image(systemName: "square.grid.2x2.fill").font(.system(size: 11, weight: .bold))
                        Text("Kho").font(.system(size: 12, weight: .bold))
                    }
                    .foregroundColor(store.theme.accentText)
                    .padding(.horizontal, 13).frame(height: 32)
                    .background(store.theme.accent)
                    .clipShape(Capsule())
                }
                .buttonStyle(StudioTapScaleStyle())
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 10)
    }

    // MARK: - 360° Free-Drag & Corner-Resize Canvas

    private var freeFormCanvas: some View {
        GeometryReader { geo in
            ZStack(alignment: .topLeading) {
                // Tap empty background to deselect cleanly
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture {
                        if store.selectedItemId != nil {
                            withAnimation(.easeOut(duration: 0.16)) {
                                store.selectedItemId = nil
                            }
                        }
                    }

                // Subtle architectural dot grid in Edit Mode
                if !store.isCleanPreview {
                    Canvas { ctx, size in
                        let step: CGFloat = 24
                        let dotColor = store.theme.isLight ? Color.black.opacity(0.08) : Color.white.opacity(0.05)
                        var x: CGFloat = step
                        while x < size.width {
                            var y: CGFloat = step
                            while y < size.height {
                                ctx.fill(Path(ellipseIn: CGRect(x: x - 0.8, y: y - 0.8, width: 1.6, height: 1.6)), with: .color(dotColor))
                                y += step
                            }
                            x += step
                        }
                    }
                    .allowsHitTesting(false)
                }

                // Render All Items Sorted by zIndex (Large Frames behind, Small Boxes on top!)
                ForEach(store.sortedItems) { item in
                    canvasInteractiveItem(item)
                }

                // Magnetic Cyan Snap Guides (Flash While Dragging!)
                if let gx = snapGuideX {
                    Rectangle()
                        .fill(store.theme.accent.opacity(0.82))
                        .frame(width: 1, height: geo.size.height)
                        .position(x: gx, y: geo.size.height / 2)
                        .allowsHitTesting(false)
                }
                if let gy = snapGuideY {
                    Rectangle()
                        .fill(store.theme.accent.opacity(0.82))
                        .frame(width: geo.size.width, height: 1)
                        .position(x: geo.size.width / 2, y: gy)
                        .allowsHitTesting(false)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .coordinateSpace(name: "zero_canvas_space")
            .clipped()
            .onAppear {
                store.canvasSize = geo.size
            }
            .onChange(of: geo.size) { newSize in
                store.canvasSize = newSize
            }
        }
    }

    @ViewBuilder
    private func canvasInteractiveItem(_ item: StudioCanvasItem) -> some View {
        let isSelected = !store.isCleanPreview && store.selectedItemId == item.id
        let isDraggingOrResizing = (activeDragId == item.id || activeResizeId == item.id)
        let w = CGFloat(item.width)
        let h = CGFloat(item.height)
        let rad = item.effectiveRadius(global: store.globalRadius)

        ZStack {
            // Actual Frame / Atom Visual
            StudioCanvasItemBodyView(
                item: item,
                theme: store.theme,
                globalRadius: store.globalRadius,
                globalBorder: store.globalBorder,
                globalSurface: store.globalSurface
            )
            .contentShape(Rectangle())
            .onTapGesture(count: 2) {
                guard !store.isCleanPreview else { return }
                StudioHaptics.medium()
                store.selectedItemId = item.id
                activeSheet = .textEditor(item.id)
            }
            .onTapGesture(count: 1) {
                if store.isCleanPreview {
                    if item.itemType == .atom && item.atomKind == .switchToggle {
                        store.toggleSwitch(item.id)
                    }
                    return
                }
                StudioHaptics.selection()
                withAnimation(.easeOut(duration: 0.14)) {
                    store.selectedItemId = item.id
                }
            }
            .highPriorityGesture(
                DragGesture(minimumDistance: 3, coordinateSpace: .named("zero_canvas_space"))
                    .onChanged { value in
                        guard !store.isCleanPreview else { return }
                        if store.selectedItemId != item.id {
                            store.selectedItemId = item.id
                        }
                        guard !item.isLocked else { return }

                        if activeDragId != item.id {
                            activeDragId = item.id
                            dragStartCenter = CGPoint(x: item.x, y: item.y)
                            StudioHaptics.soft()
                        }
                        let base = dragStartCenter ?? CGPoint(x: item.x, y: item.y)
                        let proposed = CGPoint(
                            x: base.x + value.translation.width,
                            y: base.y + value.translation.height
                        )
                        let snapped = store.computeSnap(for: item, proposed: proposed)
                        snapGuideX = snapped.guideX
                        snapGuideY = snapped.guideY
                        store.setItemPosition(item.id, point: snapped.point, persist: false)
                    }
                    .onEnded { _ in
                        guard activeDragId == item.id else { return }
                        store.setItemPosition(item.id, point: CGPoint(x: item.x, y: item.y), persist: true)
                        activeDragId = nil
                        dragStartCenter = nil
                        snapGuideX = nil
                        snapGuideY = nil
                    }
            )

            // Crisp Selection Outline + Interactive Bottom-Right Resize Handle!
            if isSelected {
                let outlineShape = RoundedRectangle(cornerRadius: rad + 2, style: .continuous)
                outlineShape
                    .stroke(item.isLocked ? Color(studioHex: "#F8C040") : store.theme.accent, lineWidth: 1.5)
                    .frame(width: w + 4, height: h + 4)
                    .allowsHitTesting(false)

                // Live Size Pill while dragging or resizing
                if isDraggingOrResizing {
                    Text("\(Int(item.width)) × \(Int(item.height))")
                        .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                        .foregroundColor(store.theme.accentText)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(store.theme.accent)
                        .clipShape(Capsule())
                        .offset(y: -(h / 2) - 18)
                        .allowsHitTesting(false)
                }

                // Bottom-Right 1-Finger Corner Resize Knob!
                if !item.isLocked {
                    ZStack {
                        Circle()
                            .fill(store.theme.accent)
                            .frame(width: 20, height: 20)
                            .shadow(color: Color.black.opacity(0.45), radius: 4)
                        Image(systemName: "arrow.up.left.and.arrow.down.right")
                            .font(.system(size: 8.5, weight: .black))
                            .foregroundColor(store.theme.accentText)
                    }
                    .frame(width: 34, height: 34)
                    .contentShape(Circle())
                    .offset(x: w / 2 + 2, y: h / 2 + 2)
                    .highPriorityGesture(
                        DragGesture(minimumDistance: 1, coordinateSpace: .named("zero_canvas_space"))
                            .onChanged { val in
                                if activeResizeId != item.id {
                                    activeResizeId = item.id
                                    resizeStartSize = CGSize(width: item.width, height: item.height)
                                    resizeAnchorTL = CGPoint(x: item.x - item.width / 2, y: item.y - item.height / 2)
                                    StudioHaptics.soft()
                                }
                                let startS = resizeStartSize ?? CGSize(width: item.width, height: item.height)
                                let newSize = CGSize(
                                    width: startS.width + val.translation.width,
                                    height: startS.height + val.translation.height
                                )
                                store.setItemSize(item.id, size: newSize, anchorTopLeft: resizeAnchorTL, persist: false)
                            }
                            .onEnded { _ in
                                store.setItemSize(item.id, size: CGSize(width: item.width, height: item.height), anchorTopLeft: resizeAnchorTL, persist: true)
                                activeResizeId = nil
                                resizeStartSize = nil
                                resizeAnchorTL = nil
                            }
                    )
                }
            }
        }
        .position(x: CGFloat(item.x), y: CGFloat(item.y))
        .zIndex(Double(item.zIndex) + (isDraggingOrResizing ? 500 : 0))
    }

    // MARK: - Minimalist Empty Screen

    private var emptyCanvasView: some View {
        GeometryReader { geo in
            VStack(spacing: 0) {
                Spacer()

                VStack(alignment: .leading, spacing: 18) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(store.theme.card)
                            .frame(width: 54, height: 54)
                            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(store.theme.border, lineWidth: 1))
                        Image(systemName: "hand.draw.fill")
                            .font(.system(size: 22, weight: .medium))
                            .foregroundColor(store.theme.accent)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Kéo & Xếp Tự Do")
                            .font(.system(size: 23, weight: .bold))
                            .foregroundColor(store.theme.primaryText)
                        Text("Thêm Khung Lớn, 38 Ô Nhỏ hoặc Chữ Tự Do rồi kéo đi bất kỳ đâu — chạm đúp vào bất kỳ khung nào để gõ & chỉnh chữ ngay.")
                            .font(.system(size: 14))
                            .foregroundColor(store.theme.mutedText)
                            .lineSpacing(3)
                    }

                    VStack(spacing: 10) {
                        HStack(spacing: 10) {
                            Button(action: {
                                StudioHaptics.medium()
                                activeSheet = .vault(tab: .frames)
                            }) {
                                HStack(spacing: 6) {
                                    Image(systemName: "square.grid.2x2.fill").font(.system(size: 13.5, weight: .bold))
                                    Text("24 Khung Lớn").font(.system(size: 13.5, weight: .bold))
                                }
                                .foregroundColor(store.theme.accentText)
                                .frame(maxWidth: .infinity).frame(height: 48)
                                .background(store.theme.accent)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }
                            .buttonStyle(StudioTapScaleStyle())

                            Button(action: {
                                StudioHaptics.medium()
                                activeSheet = .vault(tab: .atoms)
                            }) {
                                HStack(spacing: 6) {
                                    Image(systemName: "cube.fill").font(.system(size: 13.5, weight: .bold))
                                    Text("38 Ô Nhỏ").font(.system(size: 13.5, weight: .bold))
                                }
                                .foregroundColor(store.theme.primaryText)
                                .frame(maxWidth: .infinity).frame(height: 48)
                                .background(store.theme.card)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(store.theme.accent.opacity(0.65), lineWidth: 1.2))
                            }
                            .buttonStyle(StudioTapScaleStyle())
                        }

                        Button(action: {
                            StudioHaptics.light()
                            showPresetMenu = true
                        }) {
                            Text("Hoặc nạp 1 mẫu sẵn để kéo thử ngay")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(store.theme.mutedText)
                                .frame(maxWidth: .infinity).frame(height: 42)
                                .background(store.theme.card.opacity(0.7))
                                .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous).stroke(store.theme.border, lineWidth: 1))
                        }
                        .buttonStyle(StudioTapScaleStyle())
                    }
                    .padding(.top, 4)
                }
                .padding(.horizontal, 24)

                Spacer()

                Text("\(store.theme.name.uppercased()) · CHẠM ĐÚP SỬA CHỮ · KÉO TỰ DO")
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .foregroundColor(store.theme.mutedText.opacity(0.65))
                    .padding(.bottom, 92)
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .onAppear { store.canvasSize = geo.size }
            .onChange(of: geo.size) { newSize in store.canvasSize = newSize }
        }
    }

    // MARK: - Selected Item Contextual Pill Bar (Sits Neatly Above Dock!)

    private func selectedQuickBar(_ sel: StudioCanvasItem) -> some View {
        HStack(spacing: 6) {
            VStack(alignment: .leading, spacing: 1) {
                Text(sel.displayTitle)
                    .font(.system(size: 10.5, weight: .bold))
                    .foregroundColor(store.theme.primaryText)
                    .lineLimit(1)
                Text("\(Int(sel.width))×\(Int(sel.height))")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundColor(store.theme.accent)
            }
            .padding(.leading, 6)

            Spacer(minLength: 4)

            Button(action: {
                StudioHaptics.light()
                activeSheet = .textEditor(sel.id)
            }) {
                HStack(spacing: 4) {
                    Image(systemName: "pencil").font(.system(size: 10.5, weight: .bold))
                    Text("Chữ").font(.system(size: 11, weight: .bold))
                }
                .foregroundColor(store.theme.accentText)
                .padding(.horizontal, 10).frame(height: 30)
                .background(store.theme.accent)
                .clipShape(Capsule())
            }
            .buttonStyle(StudioTapScaleStyle())

            if sel.itemType == .frame {
                Button(action: {
                    let newId = store.addFreeText(label: "", isBigNumber: false, intoFrameId: sel.id)
                    activeSheet = .textEditor(newId)
                }) {
                    HStack(spacing: 3) {
                        Image(systemName: "text.badge.plus").font(.system(size: 10.5, weight: .bold))
                    }
                    .foregroundColor(store.theme.secondText)
                    .frame(width: 32, height: 30)
                    .background(store.theme.second)
                    .clipShape(Circle())
                }
                .buttonStyle(StudioTapScaleStyle())
            }

            quickIconBtn("slider.horizontal.3") { activeSheet = .inspector(sel.id) }
            quickIconBtn("square.3.layers.3d.top.filled") { store.bringToFront(sel.id) }
            quickIconBtn("plus.square.on.square") { store.duplicateItem(sel.id) }
            quickIconBtn("trash", tint: Color(studioHex: "#F8525E")) { store.deleteItem(sel.id) }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(store.theme.elevated.opacity(0.96))
        .clipShape(Capsule())
        .overlay(Capsule().stroke(store.theme.accent.opacity(0.45), lineWidth: 1))
        .shadow(color: Color.black.opacity(store.theme.isLight ? 0.12 : 0.45), radius: 12, y: 4)
        .padding(.horizontal, 16)
    }

    private func quickIconBtn(_ icon: String, tint: Color? = nil, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(tint ?? store.theme.primaryText)
                .frame(width: 30, height: 30)
                .background(store.theme.sunken)
                .clipShape(Circle())
                .overlay(Circle().stroke(store.theme.border, lineWidth: 0.8))
        }
        .buttonStyle(StudioTapScaleStyle())
    }

    // MARK: - Floating Bottom Dock

    private var floatingBottomDock: some View {
        HStack(spacing: 7) {
            Button(action: {
                StudioHaptics.light()
                activeSheet = .vault(tab: .frames)
            }) {
                HStack(spacing: 5) {
                    Image(systemName: "square.grid.2x2.fill").font(.system(size: 11.5, weight: .bold))
                    Text("Khung").font(.system(size: 11.5, weight: .bold))
                }
                .foregroundColor(store.theme.accentText)
                .padding(.horizontal, 11).frame(height: 38)
                .background(store.theme.accent)
                .clipShape(Capsule())
            }
            .buttonStyle(StudioTapScaleStyle())

            Button(action: {
                StudioHaptics.light()
                activeSheet = .vault(tab: .atoms)
            }) {
                HStack(spacing: 4) {
                    Image(systemName: "cube.fill").font(.system(size: 11.5, weight: .bold))
                    Text("Ô Nhỏ").font(.system(size: 11.5, weight: .bold))
                }
                .foregroundColor(store.theme.secondText)
                .padding(.horizontal, 11).frame(height: 38)
                .background(store.theme.second)
                .clipShape(Capsule())
            }
            .buttonStyle(StudioTapScaleStyle())

            Button(action: {
                let targetId = store.selectedItem?.itemType == .frame ? store.selectedItem?.id : nil
                let newId = store.addFreeText(label: "", isBigNumber: false, intoFrameId: targetId)
                activeSheet = .textEditor(newId)
            }) {
                HStack(spacing: 4) {
                    Image(systemName: "text.badge.plus").font(.system(size: 12, weight: .bold))
                    Text("Chữ").font(.system(size: 11.5, weight: .bold))
                }
                .foregroundColor(store.theme.primaryText)
                .padding(.horizontal, 11).frame(height: 38)
                .background(store.theme.sunken)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(store.theme.accent.opacity(0.55), lineWidth: 1))
            }
            .buttonStyle(StudioTapScaleStyle())

            Button(action: {
                StudioHaptics.light()
                activeSheet = .globalStyle
            }) {
                HStack(spacing: 5) {
                    Circle().fill(store.theme.accent).frame(width: 7, height: 7)
                    Text(store.theme.name)
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundColor(store.theme.primaryText)
                        .lineLimit(1)
                }
                .padding(.horizontal, 11).frame(height: 38)
                .background(store.theme.sunken)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(store.theme.border, lineWidth: 1))
            }
            .buttonStyle(StudioTapScaleStyle())

            Button(action: {
                StudioHaptics.light()
                showPresetMenu = true
            }) {
                Image(systemName: "wand.and.stars")
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundColor(store.theme.mutedText)
                    .frame(width: 38, height: 38)
                    .background(store.theme.sunken)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(store.theme.border, lineWidth: 1))
            }
            .buttonStyle(StudioTapScaleStyle())

            if !store.items.isEmpty {
                Button(action: {
                    StudioHaptics.light()
                    showClearConfirm = true
                }) {
                    Image(systemName: "trash")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color(studioHex: "#F8525E"))
                        .frame(width: 38, height: 38)
                        .background(store.theme.sunken)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(store.theme.border, lineWidth: 1))
                }
                .buttonStyle(StudioTapScaleStyle())
            }
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 7)
        .background(store.theme.card.opacity(0.95))
        .clipShape(Capsule())
        .overlay(Capsule().stroke(store.theme.border, lineWidth: 1))
        .shadow(color: Color.black.opacity(store.theme.isLight ? 0.14 : 0.5), radius: 18, y: 8)
        .padding(.bottom, 12)
    }
}

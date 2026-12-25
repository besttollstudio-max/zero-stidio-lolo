import SwiftUI

enum StudioActiveSheet: Identifiable {
    case vault(tab: StudioVaultTab, targetFrameId: String?)
    case globalStyle
    case frameInspector(String)
    case atomInspector(frameId: String, atomId: String)

    var id: String {
        switch self {
        case .vault(let t, let fid):           return "vault_\(t.rawValue)_\(fid ?? "root")"
        case .globalStyle:                     return "globalStyle"
        case .frameInspector(let fid):         return "finsp_\(fid)"
        case .atomInspector(let fid, let aid): return "ainsp_\(fid)_\(aid)"
        }
    }
}

struct ContentView: View {
    @StateObject private var store = StudioWorkspaceStore()
    @State private var activeSheet: StudioActiveSheet? = nil
    @State private var showClearConfirm: Bool = false
    @State private var showPresetMenu: Bool = false

    private var currentContainerTargetId: String? {
        guard let sel = store.selectedFrame, sel.kind.canContainAtoms else { return nil }
        return sel.id
    }

    var body: some View {
        ZStack {
            store.theme.bg.ignoresSafeArea()

            VStack(spacing: 0) {
                topBar

                if store.frames.isEmpty {
                    emptyCanvasView
                } else {
                    activeCanvasScroll
                }
            }

            if !store.isCleanPreview {
                VStack {
                    Spacer()
                    floatingBottomDock
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            if let toast = store.toastMessage {
                VStack {
                    Text(toast)
                        .font(.system(size: 11.5, weight: .semibold, design: .monospaced))
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(store.theme.elevated.opacity(0.96))
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(store.theme.accent.opacity(0.55), lineWidth: 1))
                        .shadow(color: Color.black.opacity(0.45), radius: 12, y: 6)
                        .padding(.top, 58)
                    Spacer()
                }
                .allowsHitTesting(false)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .sheet(item: $activeSheet) { route in
            switch route {
            case .vault(let tab, let tfid):
                StudioVaultSheet(store: store, initialTab: tab, targetFrameId: tfid)
            case .globalStyle:
                StudioGlobalStyleSheet(store: store)
            case .frameInspector(let fid):
                StudioFrameInspectorSheet(
                    store: store,
                    frameId: fid,
                    onOpenAtomVault: {
                        activeSheet = .vault(tab: .atoms, targetFrameId: fid)
                    },
                    onEditAtom: { aid in
                        activeSheet = .atomInspector(frameId: fid, atomId: aid)
                    }
                )
            case .atomInspector(let fid, let aid):
                StudioAtomInspectorSheet(store: store, frameId: fid, atomId: aid)
            }
        }
        .confirmationDialog("Làm trống toàn bộ màn hình?", isPresented: $showClearConfirm, titleVisibility: .visible) {
            Button("Xóa sạch tất cả khung", role: .destructive) {
                store.clearAllFrames()
            }
            Button("Hủy", role: .cancel) {}
        }
        .confirmationDialog("Nạp nhanh bố cục mẫu sẵn", isPresented: $showPresetMenu, titleVisibility: .visible) {
            Button("Mẫu 1: Khung Đại lồng Ô Nhỏ + Lưới 2×2") { store.loadStarterPreset(0) }
            Button("Mẫu 2: Admin Bento lồng Linh Kiện") { store.loadStarterPreset(1) }
            Button("Mẫu 3: Cổng Đăng Nhập lồng Ô Nhỏ") { store.loadStarterPreset(2) }
            Button("Hủy", role: .cancel) {}
        }
    }

    // MARK: - Top Bar

    private var topBar: some View {
        HStack(spacing: 10) {
            HStack(spacing: 8) {
                Circle()
                    .fill(store.theme.accent)
                    .frame(width: 8, height: 8)
                    .shadow(color: store.theme.accent.opacity(0.75), radius: 5)
                Text("ZERO STUDIO")
                    .font(.system(size: 12.5, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
            }

            Spacer()

            if !store.frames.isEmpty {
                Button(action: {
                    StudioHaptics.selection()
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                        store.isCleanPreview.toggle()
                        if store.isCleanPreview { store.selectedFrameId = nil }
                    }
                }) {
                    HStack(spacing: 5) {
                        Image(systemName: store.isCleanPreview ? "pencil" : "eye")
                            .font(.system(size: 11, weight: .semibold))
                        Text(store.isCleanPreview ? "Sửa" : "Xem Gọn")
                            .font(.system(size: 11.5, weight: .semibold))
                    }
                    .foregroundColor(store.isCleanPreview ? .black : store.theme.mutedText)
                    .padding(.horizontal, 12)
                    .frame(height: 32)
                    .background(store.isCleanPreview ? store.theme.second : store.theme.card)
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(store.isCleanPreview ? store.theme.second : store.theme.border, lineWidth: 1))
                }
                .buttonStyle(StudioTapScaleStyle())
            }

            if !store.isCleanPreview {
                Button(action: {
                    StudioHaptics.light()
                    activeSheet = .vault(tab: currentContainerTargetId != nil ? .atoms : .frames, targetFrameId: currentContainerTargetId)
                }) {
                    HStack(spacing: 5) {
                        Image(systemName: "square.grid.2x2.fill")
                            .font(.system(size: 11, weight: .bold))
                        Text("Kho")
                            .font(.system(size: 12, weight: .bold))
                    }
                    .foregroundColor(.black)
                    .padding(.horizontal, 14)
                    .frame(height: 32)
                    .background(store.theme.accent)
                    .clipShape(Capsule())
                }
                .buttonStyle(StudioTapScaleStyle())
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 10)
        .padding(.bottom, 12)
    }

    // MARK: - Minimalist Opening Screen

    private var emptyCanvasView: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(alignment: .leading, spacing: 18) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(store.theme.card)
                        .frame(width: 54, height: 54)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(store.theme.border, lineWidth: 1)
                        )
                    Image(systemName: "square.grid.2x2")
                        .font(.system(size: 22, weight: .medium))
                        .foregroundColor(store.theme.accent)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Bắt Đầu Thiết Kế")
                        .font(.system(size: 23, weight: .bold))
                        .foregroundColor(.white)
                    Text("Chọn Khung Lớn làm vỏ chứa rồi thả từng Ô Nhỏ linh kiện con vào bên trong — tất cả đồng bộ màu sắc và bo góc.")
                        .font(.system(size: 14))
                        .foregroundColor(store.theme.mutedText)
                        .lineSpacing(3)
                }

                VStack(spacing: 10) {
                    HStack(spacing: 10) {
                        Button(action: {
                            StudioHaptics.medium()
                            activeSheet = .vault(tab: .frames, targetFrameId: nil)
                        }) {
                            HStack(spacing: 6) {
                                Image(systemName: "square.grid.2x2.fill").font(.system(size: 13.5, weight: .bold))
                                Text("24 Khung Lớn").font(.system(size: 13.5, weight: .bold))
                            }
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity).frame(height: 48)
                            .background(store.theme.accent)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .buttonStyle(StudioTapScaleStyle())

                        Button(action: {
                            StudioHaptics.medium()
                            activeSheet = .vault(tab: .atoms, targetFrameId: nil)
                        }) {
                            HStack(spacing: 6) {
                                Image(systemName: "cube.fill").font(.system(size: 13.5, weight: .bold))
                                Text("36 Ô Nhỏ").font(.system(size: 13.5, weight: .bold))
                            }
                            .foregroundColor(.white)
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
                        Text("Hoặc thử 1 mẫu ghép sẵn Khung + Ô Nhỏ")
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

            Text("\(store.theme.name.uppercased()) · 24 KHUNG LỚN · 36 Ô NHỎ")
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .foregroundColor(store.theme.mutedText.opacity(0.65))
                .padding(.bottom, 92)
        }
    }

    // MARK: - Active Bento Canvas With Nested Small Atoms!

    private var activeCanvasScroll: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(spacing: store.gapStyle.spacing) {
                ForEach(store.frames) { item in
                    let isSelected = !store.isCleanPreview && store.selectedFrameId == item.id

                    VStack(alignment: .leading, spacing: 6) {
                        // Crisp Context Header Bar ONLY for the Currently Selected Frame
                        if isSelected {
                            selectedFrameHeaderBar(item)
                                .transition(.opacity.combined(with: .move(edge: .top)))
                        }

                        StudioInteractiveCanvasFrameView(
                            frame: item,
                            theme: store.theme,
                            globalRadius: store.globalRadius,
                            globalBorder: store.globalBorder,
                            globalSurface: store.globalSurface,
                            isSelected: isSelected,
                            isCleanPreview: store.isCleanPreview,
                            onTapAtom: { atom in
                                if store.isCleanPreview {
                                    if atom.kind == .switchToggle {
                                        store.toggleAtomSwitch(frameId: item.id, atomId: atom.id)
                                    }
                                    return
                                }
                                StudioHaptics.selection()
                                store.selectedFrameId = item.id
                                activeSheet = .atomInspector(frameId: item.id, atomId: atom.id)
                            },
                            onTapDropAdd: {
                                StudioHaptics.light()
                                activeSheet = .vault(tab: .atoms, targetFrameId: item.id)
                            }
                        )
                        .contentShape(Rectangle())
                        .onTapGesture {
                            guard !store.isCleanPreview else { return }
                            StudioHaptics.selection()
                            if store.selectedFrameId == item.id {
                                // Second tap on an already-selected non-container opens its inspector directly
                                if !item.kind.canContainAtoms {
                                    activeSheet = .frameInspector(item.id)
                                }
                            } else {
                                withAnimation(.spring(response: 0.25, dampingFraction: 0.82)) {
                                    store.selectedFrameId = item.id
                                }
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, store.isCleanPreview ? 34 : 108)
        }
    }

    private func selectedFrameHeaderBar(_ item: StudioCanvasFrame) -> some View {
        HStack(spacing: 6) {
            Text(item.kind.title.uppercased())
                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                .foregroundColor(store.theme.accent)
                .lineLimit(1)

            if item.kind.canContainAtoms && !item.children.isEmpty {
                Text("· \(item.children.count) ô nhỏ")
                    .font(.system(size: 9.5, design: .monospaced))
                    .foregroundColor(store.theme.second)
            }

            Spacer()

            if item.kind.canContainAtoms {
                Button(action: {
                    StudioHaptics.light()
                    activeSheet = .vault(tab: .atoms, targetFrameId: item.id)
                }) {
                    HStack(spacing: 3) {
                        Image(systemName: "plus").font(.system(size: 9.5, weight: .bold))
                        Text("Ô Nhỏ").font(.system(size: 10.5, weight: .bold))
                    }
                    .foregroundColor(.black)
                    .padding(.horizontal, 9).frame(height: 24)
                    .background(store.theme.second)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }

            Button(action: {
                StudioHaptics.light()
                activeSheet = .frameInspector(item.id)
            }) {
                HStack(spacing: 3) {
                    Image(systemName: "slider.horizontal.3").font(.system(size: 9.5, weight: .semibold))
                    Text("Chỉnh").font(.system(size: 10.5, weight: .semibold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 9).frame(height: 24)
                .background(store.theme.card)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(store.theme.border, lineWidth: 0.9))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 4)
    }

    // MARK: - Floating Bottom Dock (+ Khung · + Ô Nhỏ · Theme · Mẫu · Xóa)

    private var floatingBottomDock: some View {
        HStack(spacing: 7) {
            Button(action: {
                StudioHaptics.light()
                activeSheet = .vault(tab: .frames, targetFrameId: nil)
            }) {
                HStack(spacing: 5) {
                    Image(systemName: "square.grid.2x2.fill").font(.system(size: 12, weight: .bold))
                    Text("Khung").font(.system(size: 12, weight: .bold))
                }
                .foregroundColor(.black)
                .padding(.horizontal, 13).frame(height: 38)
                .background(store.theme.accent)
                .clipShape(Capsule())
            }
            .buttonStyle(StudioTapScaleStyle())

            Button(action: {
                StudioHaptics.light()
                activeSheet = .vault(tab: .atoms, targetFrameId: currentContainerTargetId)
            }) {
                HStack(spacing: 5) {
                    Image(systemName: "cube.fill").font(.system(size: 12, weight: .bold))
                    Text("Ô Nhỏ").font(.system(size: 12, weight: .bold))
                }
                .foregroundColor(currentContainerTargetId != nil ? .black : .white)
                .padding(.horizontal, 13).frame(height: 38)
                .background(currentContainerTargetId != nil ? store.theme.second : store.theme.sunken)
                .clipShape(Capsule())
                .overlay(
                    Capsule().stroke(currentContainerTargetId != nil ? store.theme.second : store.theme.accent.opacity(0.55), lineWidth: 1)
                )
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
                        .foregroundColor(.white)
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

            if !store.frames.isEmpty {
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
        .shadow(color: Color.black.opacity(0.5), radius: 18, y: 8)
        .padding(.bottom, 12)
    }
}

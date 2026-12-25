import SwiftUI

enum StudioVaultTab: String, CaseIterable, Identifiable {
    case atoms  = "atoms"
    case frames = "frames"

    var id: String { rawValue }
}

struct StudioVaultSheet: View {
    @ObservedObject var store: StudioWorkspaceStore
    let initialTab: StudioVaultTab
    let initialTargetFrameId: String?
    @Environment(\.dismiss) private var dismiss

    @State private var activeTab: StudioVaultTab
    @State private var targetFrameId: String?
    @State private var selectedFrameCat: StudioFrameCategory? = nil
    @State private var selectedAtomCat: StudioAtomCategory? = nil
    @State private var showStyleDrawer: Bool = false

    init(store: StudioWorkspaceStore, initialTab: StudioVaultTab = .atoms, targetFrameId: String? = nil) {
        self.store = store
        self.initialTab = initialTab
        self.initialTargetFrameId = targetFrameId
        _activeTab = State(initialValue: initialTab)
        _targetFrameId = State(initialValue: targetFrameId)
    }

    private var filteredFrameKinds: [StudioFrameKind] {
        if let cat = selectedFrameCat {
            return StudioFrameKind.vaultCases.filter { $0.category == cat }
        }
        return StudioFrameKind.vaultCases
    }

    private var filteredAtomKinds: [StudioAtomKind] {
        if let cat = selectedAtomCat {
            return StudioAtomKind.allCases.filter { $0.category == cat }
        }
        return StudioAtomKind.allCases
    }

    private var activeTargetFrame: StudioCanvasFrame? {
        guard let tid = targetFrameId else { return nil }
        return store.frames.first(where: { $0.id == tid && $0.kind.canContainAtoms })
    }

    var body: some View {
        NavigationView {
            ZStack {
                store.theme.bg.ignoresSafeArea()

                VStack(spacing: 0) {
                    vaultHeader
                    Divider().background(store.theme.border.opacity(0.6))

                    if activeTab == .atoms {
                        atomsGridView
                    } else {
                        framesListView
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    HStack(spacing: 6) {
                        Circle().fill(store.theme.accent).frame(width: 7, height: 7)
                        Text(activeTab == .atoms ? "KHO 36 Ô NHỎ" : "KHO 24 KHUNG LỚN")
                            .font(.system(size: 11.2, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        StudioHaptics.light()
                        dismiss()
                    }) {
                        HStack(spacing: 5) {
                            Text("Xong")
                                .font(.system(size: 12.5, weight: .semibold))
                            if !store.frames.isEmpty {
                                Text("\(store.frames.count)")
                                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                                    .foregroundColor(.black)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(store.theme.accent)
                                    .clipShape(Capsule())
                            }
                        }
                        .foregroundColor(store.theme.accent)
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Top Vault Controls (2-Tab Switcher + Theme + Quick Radius + Filters)

    private var vaultHeader: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Segmented Switcher: 36 Ô Nhỏ vs 24 Khung Lớn
            HStack(spacing: 4) {
                tabPill(.atoms, title: "36 Ô Nhỏ / Linh Kiện", icon: "cube.fill")
                tabPill(.frames, title: "24 Khung Lớn", icon: "square.grid.2x2.fill")
            }
            .padding(4)
            .background(store.theme.sunken)
            .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous).stroke(store.theme.border, lineWidth: 1))
            .padding(.horizontal, 16)

            // Target Destination Picker when browsing 36 Ô Nhỏ!
            if activeTab == .atoms {
                targetDestinationBar
            }

            // 5 Synchronized Theme Packs
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 7) {
                    ForEach(StudioThemeCatalog.all) { pack in
                        let isOn = store.themeId == pack.id
                        Button(action: { store.selectTheme(pack) }) {
                            HStack(spacing: 5) {
                                Circle().fill(pack.accent).frame(width: 7, height: 7)
                                Text(pack.name)
                                    .font(.system(size: 11, weight: isOn ? .bold : .medium))
                                    .foregroundColor(isOn ? .black : .white)
                            }
                            .padding(.horizontal, 11)
                            .frame(height: 29)
                            .background(isOn ? pack.accent : store.theme.card)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(isOn ? pack.accent : store.theme.border, lineWidth: 0.9))
                        }
                        .buttonStyle(StudioTapScaleStyle())
                    }

                    Button(action: {
                        StudioHaptics.selection()
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                            showStyleDrawer.toggle()
                        }
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "slider.horizontal.3")
                                .font(.system(size: 10, weight: .semibold))
                            Text("Bo \(Int(store.globalRadius))pt")
                                .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                        }
                        .foregroundColor(showStyleDrawer ? .black : store.theme.accent)
                        .padding(.horizontal, 10)
                        .frame(height: 29)
                        .background(showStyleDrawer ? store.theme.accent : store.theme.card)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(store.theme.accent.opacity(0.45), lineWidth: 0.9))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 16)
            }

            if showStyleDrawer {
                quickStyleDrawer
            }

            // Category Filter Pills
            if activeTab == .atoms {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        atomCatChip(nil, title: "Tất cả (36)", icon: "sparkles")
                        ForEach(StudioAtomCategory.allCases) { cat in
                            atomCatChip(cat, title: cat.shortTitle, icon: cat.icon)
                        }
                    }
                    .padding(.horizontal, 16)
                }
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        frameCatChip(nil, title: "Tất cả (24)", icon: "square.grid.2x2")
                        ForEach(StudioFrameCategory.allCases) { cat in
                            let cnt = StudioFrameKind.vaultCases.filter { $0.category == cat }.count
                            frameCatChip(cat, title: "\(cat.title) (\(cnt))", icon: cat.icon)
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
        }
        .padding(.vertical, 10)
        .background(store.theme.bg)
    }

    private func tabPill(_ tab: StudioVaultTab, title: String, icon: String) -> some View {
        let on = activeTab == tab
        return Button(action: {
            StudioHaptics.selection()
            withAnimation(.easeInOut(duration: 0.18)) { activeTab = tab }
        }) {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 10.5, weight: .bold))
                Text(title)
                    .font(.system(size: 11.5, weight: on ? .bold : .medium))
                    .lineLimit(1)
            }
            .foregroundColor(on ? .black : store.theme.mutedText)
            .frame(maxWidth: .infinity)
            .frame(height: 32)
            .background(on ? store.theme.accent : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 9.5, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var targetDestinationBar: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: activeTargetFrame != nil ? "arrow.down.right.square.fill" : "iphone")
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundColor(activeTargetFrame != nil ? store.theme.second : store.theme.accent)

                if let tf = activeTargetFrame {
                    Text("Thả vào: \(tf.kind.title) (\(tf.children.count) ô)")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                } else {
                    Text("Thả trực tiếp ra màn hình chính")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                }

                Spacer()

                if activeTargetFrame != nil {
                    Button("Ra màn chính") {
                        StudioHaptics.selection()
                        targetFrameId = nil
                    }
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(store.theme.accent)
                    .padding(.horizontal, 8)
                    .frame(height: 22)
                    .background(store.theme.accent.opacity(0.14))
                    .clipShape(Capsule())
                }
            }

            if !store.containerFrames.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        targetChip(nil, title: "Màn chính")
                        ForEach(Array(store.containerFrames.enumerated()), id: \.element.id) { idx, cf in
                            targetChip(cf.id, title: "#\(idx + 1) \(cf.kind.title)")
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(store.theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(activeTargetFrame != nil ? store.theme.second.opacity(0.45) : store.theme.border, lineWidth: 1)
        )
        .padding(.horizontal, 16)
    }

    private func targetChip(_ id: String?, title: String) -> some View {
        let on = targetFrameId == id
        return Button(action: {
            StudioHaptics.selection()
            targetFrameId = id
        }) {
            Text(title)
                .font(.system(size: 10, weight: on ? .bold : .medium, design: .monospaced))
                .foregroundColor(on ? .black : store.theme.mutedText)
                .padding(.horizontal, 9)
                .frame(height: 24)
                .background(on ? store.theme.second : store.theme.sunken)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(on ? store.theme.second : store.theme.border, lineWidth: 0.8))
        }
        .buttonStyle(.plain)
    }

    private var quickStyleDrawer: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 6) {
                radiusQuickChip("Vuông", val: 0)
                radiusQuickChip("Bo Nhẹ", val: 8)
                radiusQuickChip("Chuẩn", val: 18)
                radiusQuickChip("Mềm", val: 26)
            }
            Slider(
                value: Binding(get: { store.globalRadius }, set: { store.setGlobalRadius($0) }),
                in: 0...32,
                step: 1
            )
            .tint(store.theme.accent)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(StudioBorderStyle.allCases) { b in
                        let on = store.globalBorder == b
                        Button(b.title) { store.setGlobalBorder(b) }
                            .font(.system(size: 10, weight: on ? .bold : .medium))
                            .foregroundColor(on ? .black : .white)
                            .padding(.horizontal, 9)
                            .frame(height: 26)
                            .background(on ? store.theme.accent : store.theme.sunken)
                            .clipShape(Capsule())
                    }
                }
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(StudioSurfaceStyle.allCases) { s in
                        let on = store.globalSurface == s
                        Button(s.title) { store.setGlobalSurface(s) }
                            .font(.system(size: 10, weight: on ? .bold : .medium))
                            .foregroundColor(on ? .black : .white)
                            .padding(.horizontal, 9)
                            .frame(height: 26)
                            .background(on ? store.theme.second : store.theme.sunken)
                            .clipShape(Capsule())
                    }
                }
            }
        }
        .padding(11)
        .background(store.theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(store.theme.border, lineWidth: 1))
        .padding(.horizontal, 16)
        .transition(.opacity.combined(with: .move(edge: .top)))
    }

    private func radiusQuickChip(_ title: String, val: Double) -> some View {
        let on = abs(store.globalRadius - val) < 1.5
        return Button(action: {
            StudioHaptics.selection()
            withAnimation(.easeInOut(duration: 0.16)) { store.setGlobalRadius(val) }
        }) {
            Text(title)
                .font(.system(size: 10, weight: on ? .bold : .medium))
                .foregroundColor(on ? .black : store.theme.mutedText)
                .frame(maxWidth: .infinity)
                .frame(height: 26)
                .background(on ? Color.white : store.theme.sunken)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private func atomCatChip(_ cat: StudioAtomCategory?, title: String, icon: String) -> some View {
        let on = selectedAtomCat == cat
        return Button(action: {
            StudioHaptics.selection()
            selectedAtomCat = cat
        }) {
            HStack(spacing: 4) {
                Image(systemName: icon).font(.system(size: 9.5, weight: .semibold))
                Text(title).font(.system(size: 10.5, weight: on ? .bold : .medium))
            }
            .foregroundColor(on ? store.theme.accent : store.theme.mutedText)
            .padding(.horizontal, 10)
            .frame(height: 28)
            .background(on ? store.theme.accent.opacity(0.14) : store.theme.card)
            .clipShape(Capsule())
            .overlay(Capsule().stroke(on ? store.theme.accent.opacity(0.55) : store.theme.border, lineWidth: 0.9))
        }
        .buttonStyle(.plain)
    }

    private func frameCatChip(_ cat: StudioFrameCategory?, title: String, icon: String) -> some View {
        let on = selectedFrameCat == cat
        return Button(action: {
            StudioHaptics.selection()
            selectedFrameCat = cat
        }) {
            HStack(spacing: 4) {
                Image(systemName: icon).font(.system(size: 9.5, weight: .semibold))
                Text(title).font(.system(size: 10.5, weight: on ? .bold : .medium))
            }
            .foregroundColor(on ? store.theme.accent : store.theme.mutedText)
            .padding(.horizontal, 10)
            .frame(height: 28)
            .background(on ? store.theme.accent.opacity(0.14) : store.theme.card)
            .clipShape(Capsule())
            .overlay(Capsule().stroke(on ? store.theme.accent.opacity(0.55) : store.theme.border, lineWidth: 0.9))
        }
        .buttonStyle(.plain)
    }

    // MARK: - TAB 1: 36 Separated Small Frames / Sub-Components Grid

    private var atomsGridView: some View {
        ScrollView(showsIndicators: false) {
            LazyVGrid(
                columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)],
                spacing: 10
            ) {
                ForEach(filteredAtomKinds) { kind in
                    atomVaultTile(kind)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 32)
        }
    }

    private func atomVaultTile(_ kind: StudioAtomKind) -> some View {
        let sample = StudioChildAtom(kind: kind)
        let countInTarget: Int = {
            if let tf = activeTargetFrame {
                return tf.children.filter { $0.kind == kind }.count
            }
            return store.frames.flatMap { $0.children }.filter { $0.kind == kind }.count
        }()

        return Button(action: {
            store.addAtom(kind, toFrameId: targetFrameId)
        }) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 4) {
                    Text(kind.numberCode)
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundColor(store.theme.accent)
                    Text(kind.title)
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    Spacer(minLength: 2)
                    if countInTarget > 0 {
                        Text("×\(countInTarget)")
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .foregroundColor(.black)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1.5)
                            .background(store.theme.second)
                            .clipShape(Capsule())
                    } else {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 14))
                            .foregroundColor(store.theme.accent.opacity(0.85))
                    }
                }

                // Live Preview of This Single Separated Small Component
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(store.theme.sunken.opacity(0.82))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(store.theme.border.opacity(0.5), lineWidth: 0.7)
                        )

                    StudioAtomView(
                        atom: sample,
                        theme: store.theme,
                        globalRadius: store.globalRadius,
                        globalBorder: store.globalBorder,
                        globalSurface: store.globalSurface,
                        isPreviewCard: true
                    )
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 76)
                .clipped()

                HStack {
                    Text(kind.defaultWidthMode == .full ? "Tràn ngang" : (kind.defaultWidthMode == .half ? "1/2 khung" : "Tự co gọn"))
                        .font(.system(size: 9.2, design: .monospaced))
                        .foregroundColor(store.theme.mutedText)
                    Spacer()
                    Text(kind.category.title)
                        .font(.system(size: 9, design: .monospaced))
                        .foregroundColor(store.theme.mutedText.opacity(0.75))
                        .lineLimit(1)
                }
            }
            .padding(10)
            .background(store.theme.card.opacity(0.65))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(countInTarget > 0 ? store.theme.second.opacity(0.5) : store.theme.border.opacity(0.8), lineWidth: 1)
            )
        }
        .buttonStyle(StudioTapScaleStyle(scale: 0.95))
    }

    // MARK: - TAB 2: 24 Large Architectural Blank Frames

    private var framesListView: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(spacing: 14) {
                ForEach(filteredFrameKinds) { kind in
                    frameVaultCard(kind)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 32)
        }
    }

    private func frameVaultCard(_ kind: StudioFrameKind) -> some View {
        let addedCount = store.frames.filter { $0.kind == kind }.count

        return VStack(alignment: .leading, spacing: 11) {
            HStack(alignment: .center, spacing: 10) {
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(kind.numberCode)
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundColor(store.theme.accent)
                        Text(kind.title)
                            .font(.system(size: 13.5, weight: .semibold))
                            .foregroundColor(.white)
                        if kind.canContainAtoms {
                            Text("CHỨA Ô NHỎ")
                                .font(.system(size: 8.2, weight: .bold, design: .monospaced))
                                .foregroundColor(store.theme.second)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 2)
                                .background(store.theme.second.opacity(0.14))
                                .clipShape(Capsule())
                        }
                        if addedCount > 0 {
                            Text("×\(addedCount)")
                                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                .foregroundColor(.black)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 1.5)
                                .background(store.theme.accent)
                                .clipShape(Capsule())
                        }
                    }
                    Text(kind.subtitle)
                        .font(.system(size: 11))
                        .foregroundColor(store.theme.mutedText)
                        .lineLimit(2)
                }

                Spacer(minLength: 6)

                Button(action: {
                    store.addFrame(kind)
                    if kind.canContainAtoms {
                        targetFrameId = store.selectedFrameId
                    }
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "plus").font(.system(size: 11, weight: .bold))
                        Text("Thêm").font(.system(size: 11.5, weight: .semibold))
                    }
                    .foregroundColor(.black)
                    .padding(.horizontal, 12)
                    .frame(height: 30)
                    .background(store.theme.accent)
                    .clipShape(Capsule())
                }
                .buttonStyle(StudioTapScaleStyle())
            }

            StudioBlankFrameView(
                kind: kind,
                theme: store.theme,
                radius: CGFloat(store.globalRadius),
                border: store.globalBorder,
                surface: store.globalSurface,
                height: min(kind.baseHeight, 140)
            )
            .padding(12)
            .background(store.theme.sunken.opacity(0.75))
            .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(store.theme.border.opacity(0.55), lineWidth: 0.8))
        }
        .padding(13)
        .background(store.theme.card.opacity(0.55))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(store.theme.border.opacity(0.75), lineWidth: 1))
    }
}

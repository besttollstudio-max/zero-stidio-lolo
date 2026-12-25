import SwiftUI

enum VaultFilter: String, CaseIterable, Identifiable {
    case all    = "all"
    case large  = "large"
    case medium = "medium"
    case small  = "small"
    case sets   = "sets"

    var id: String { rawValue }
    var title: String {
        switch self {
        case .all:    return "Tất cả"
        case .large:  return "Khung Lớn (10)"
        case .medium: return "Khung Vừa (14)"
        case .small:  return "Ô Nhỏ (20)"
        case .sets:   return "Cụm Rời (6)"
        }
    }
}

struct VaultSheet: View {
    @ObservedObject var store: CanvasStore
    @Environment(\.dismiss) private var dismiss

    @State private var filter: VaultFilter = .all
    @State private var showStyleTools: Bool = false
    @State private var showThemePicker: Bool = false

    private var visibleKinds: [StudioPieceKind] {
        switch filter {
        case .all:    return StudioPieceKind.allCases
        case .large:  return StudioPieceKind.allCases.filter { $0.category == .large }
        case .medium: return StudioPieceKind.allCases.filter { $0.category == .medium }
        case .small:  return StudioPieceKind.allCases.filter { $0.category == .small }
        case .sets:   return []
        }
    }

    var body: some View {
        NavigationView {
            ZStack {
                store.theme.bg.ignoresSafeArea()

                VStack(spacing: 0) {
                    headerControls
                    Divider().background(store.theme.border.opacity(0.6))

                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 14) {
                            if filter == .all || filter == .sets {
                                if filter == .sets {
                                    setsGrid
                                }
                            }

                            if !visibleKinds.isEmpty {
                                LazyVGrid(
                                    columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)],
                                    spacing: 10
                                ) {
                                    ForEach(visibleKinds) { kind in
                                        pieceTile(kind)
                                    }
                                }
                            }

                            if filter == .all {
                                Text("CỤM XẾP SẴN (TÁCH TỪNG Ô RỜI · KHÔNG VIỀN BỌC)")
                                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                    .foregroundColor(store.theme.mutedText)
                                    .padding(.top, 8)
                                setsGrid
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.top, 12)
                        .padding(.bottom, 30)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    HStack(spacing: 6) {
                        Circle().fill(store.theme.accent).frame(width: 7, height: 7)
                        Text("KHO KHUNG (\(StudioPieceKind.allCases.count + StudioSeparateSet.allCases.count))")
                            .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                            .foregroundColor(store.theme.primaryText)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        StudioHaptics.light()
                        dismiss()
                    }) {
                        HStack(spacing: 5) {
                            Text("Xong").font(.system(size: 13, weight: .bold))
                            if !store.pieces.isEmpty {
                                Text("\(store.pieces.count)")
                                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                                    .foregroundColor(store.theme.accentText)
                                    .padding(.horizontal, 6).padding(.vertical, 2)
                                    .background(store.theme.accent)
                                    .clipShape(Capsule())
                            }
                        }
                        .foregroundColor(store.theme.accent)
                    }
                }
            }
        }
        .preferredColorScheme(store.theme.isLight ? .light : .dark)
        .sheet(isPresented: $showThemePicker) {
            ThemePickerSheet(store: store)
        }
    }

    // MARK: - Header Controls (15 Theme Packs + Corner Radius/Border + Category Filter)

    private var headerControls: some View {
        VStack(alignment: .leading, spacing: 9) {
            // Compact 1-Tap Style Selector (Opens 2-Column 100-Style Grid — No Long Swiping!)
            HStack(spacing: 8) {
                Button(action: {
                    StudioHaptics.light()
                    showThemePicker = true
                }) {
                    HStack(spacing: 8) {
                        HStack(spacing: 3) {
                            Circle().fill(store.theme.accent).frame(width: 8.5, height: 8.5)
                            Circle().fill(store.theme.second).frame(width: 8.5, height: 8.5)
                        }
                        Text(store.theme.name)
                            .font(.system(size: 12.2, weight: .bold))
                            .foregroundColor(store.theme.primaryText)
                            .lineLimit(1)
                        Text(store.theme.badge)
                            .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                            .foregroundColor(store.theme.accentText)
                            .padding(.horizontal, 5).padding(.vertical, 2)
                            .background(store.theme.accent)
                            .clipShape(Capsule())
                        Spacer(minLength: 2)
                        Text("100 kiểu")
                            .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                            .foregroundColor(store.theme.accent)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 10.5, weight: .bold))
                            .foregroundColor(store.theme.accent)
                    }
                    .padding(.horizontal, 12)
                    .frame(maxWidth: .infinity)
                    .frame(height: 36)
                    .background(store.theme.card)
                    .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 11, style: .continuous)
                            .stroke(store.theme.accent.opacity(0.5), lineWidth: 1)
                    )
                }
                .buttonStyle(StudioTapScaleStyle())
            }
            .padding(.horizontal, 14)

            // Quick Corner Radius + Viền Drawer Button
            HStack(spacing: 6) {
                radiusChip("Vuông", 0)
                radiusChip("Bo Nhẹ", 8)
                radiusChip("Chuẩn", 16)
                radiusChip("Mềm", 26)
                Spacer(minLength: 2)
                Button(action: {
                    StudioHaptics.selection()
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.82)) {
                        showStyleTools.toggle()
                    }
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "slider.horizontal.3").font(.system(size: 10, weight: .bold))
                        Text("Viền").font(.system(size: 10.5, weight: .bold))
                    }
                    .foregroundColor(showStyleTools ? store.theme.accentText : store.theme.accent)
                    .padding(.horizontal, 10).frame(height: 27)
                    .background(showStyleTools ? store.theme.accent : store.theme.card)
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(store.theme.accent.opacity(0.45), lineWidth: 0.9))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 14)

            if showStyleTools {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("GÓC BO CHUNG").font(.system(size: 9.5, weight: .bold, design: .monospaced)).foregroundColor(store.theme.mutedText)
                        Spacer()
                        Text("\(Int(store.globalRadius)) pt").font(.system(size: 10, weight: .bold, design: .monospaced)).foregroundColor(store.theme.accent)
                    }
                    Slider(
                        value: Binding(get: { store.globalRadius }, set: { store.setGlobalRadius($0) }),
                        in: 0...32, step: 1
                    ).tint(store.theme.accent)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(StudioBorderStyle.allCases) { b in
                                let on = store.globalBorder == b
                                Button(b.title) { store.setGlobalBorder(b) }
                                    .font(.system(size: 10, weight: on ? .bold : .medium))
                                    .foregroundColor(on ? store.theme.accentText : store.theme.primaryText)
                                    .padding(.horizontal, 9).frame(height: 26)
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
                                    .foregroundColor(on ? store.theme.secondText : store.theme.primaryText)
                                    .padding(.horizontal, 9).frame(height: 26)
                                    .background(on ? store.theme.second : store.theme.sunken)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }
                .padding(11)
                .background(store.theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous).stroke(store.theme.border, lineWidth: 1))
                .padding(.horizontal, 14)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }

            // Category Filter Tabs
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(VaultFilter.allCases) { f in
                        let on = filter == f
                        Button(action: {
                            StudioHaptics.selection()
                            filter = f
                        }) {
                            Text(f.title)
                                .font(.system(size: 10.5, weight: on ? .bold : .medium))
                                .foregroundColor(on ? store.theme.accent : store.theme.mutedText)
                                .padding(.horizontal, 11).frame(height: 28)
                                .background(on ? store.theme.accent.opacity(0.14) : store.theme.card)
                                .clipShape(Capsule())
                                .overlay(Capsule().stroke(on ? store.theme.accent.opacity(0.55) : store.theme.border, lineWidth: 0.9))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 14)
            }
        }
        .padding(.vertical, 10)
    }

    private func radiusChip(_ title: String, _ val: Double) -> some View {
        let on = abs(store.globalRadius - val) < 1.5
        return Button(action: {
            StudioHaptics.selection()
            withAnimation(.easeInOut(duration: 0.16)) { store.setGlobalRadius(val) }
        }) {
            Text(title)
                .font(.system(size: 10, weight: on ? .bold : .medium))
                .foregroundColor(on ? store.theme.bg : store.theme.mutedText)
                .padding(.horizontal, 9).frame(height: 27)
                .background(on ? store.theme.primaryText : store.theme.card)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(on ? store.theme.primaryText : store.theme.border, lineWidth: 0.8))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Individual Frame Tile

    private func pieceTile(_ kind: StudioPieceKind) -> some View {
        let sz = kind.defaultSize
        let scale = min(1.0, min(124.0 / sz.width, 58.0 / sz.height))
        let pw = max(20, sz.width * scale)
        let ph = max(10, sz.height * scale)
        let count = store.pieces.filter { $0.kind == kind }.count

        return Button(action: {
            store.addPiece(kind)
        }) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 4) {
                    Text(kind.code)
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundColor(store.theme.accent)
                    Text(kind.title)
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundColor(store.theme.primaryText)
                        .lineLimit(1)
                    Spacer(minLength: 2)
                    if count > 0 {
                        Text("×\(count)")
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .foregroundColor(store.theme.secondText)
                            .padding(.horizontal, 5).padding(.vertical, 1.5)
                            .background(store.theme.second)
                            .clipShape(Capsule())
                    } else {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 13.5))
                            .foregroundColor(store.theme.accent.opacity(0.85))
                    }
                }

                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(store.theme.bg.opacity(0.75))
                    PurePieceView(
                        kind: kind,
                        theme: store.theme,
                        width: pw,
                        height: ph,
                        radius: CGFloat(kind.category == .small ? min(store.globalRadius, 14) : store.globalRadius) * max(0.55, scale),
                        border: store.globalBorder,
                        surface: store.globalSurface,
                        accentOn: kind.defaultAccent,
                        isToggledOn: true
                    )
                }
                .frame(maxWidth: .infinity)
                .frame(height: 76)
            }
            .padding(10)
            .background(store.theme.card.opacity(0.70))
            .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .stroke(count > 0 ? store.theme.second.opacity(0.55) : store.theme.border.opacity(0.85), lineWidth: 1)
            )
        }
        .buttonStyle(StudioTapScaleStyle(scale: 0.95))
    }

    // MARK: - 6 Separate-Piece Combo Sets (No Outer Box!)

    private var setsGrid: some View {
        LazyVGrid(
            columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)],
            spacing: 10
        ) {
            ForEach(StudioSeparateSet.allCases) { set in
                Button(action: {
                    store.addSeparateSet(set)
                }) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(set.title)
                                .font(.system(size: 11.2, weight: .semibold))
                                .foregroundColor(store.theme.primaryText)
                                .lineLimit(1)
                            Spacer(minLength: 2)
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 13.5))
                                .foregroundColor(store.theme.second)
                        }
                        setMiniIcon(set)
                            .frame(maxWidth: .infinity)
                            .frame(height: 62)
                            .padding(8)
                            .background(store.theme.bg.opacity(0.75))
                            .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                    }
                    .padding(10)
                    .background(store.theme.card.opacity(0.70))
                    .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(store.theme.border.opacity(0.85), lineWidth: 1))
                }
                .buttonStyle(StudioTapScaleStyle(scale: 0.95))
            }
        }
    }

    @ViewBuilder
    private func setMiniIcon(_ set: StudioSeparateSet) -> some View {
        let cell = RoundedRectangle(cornerRadius: 5, style: .continuous)
        switch set {
        case .grid2x2:
            VStack(spacing: 4) {
                HStack(spacing: 4) { miniBox(cell); miniBox(cell) }
                HStack(spacing: 4) { miniBox(cell); miniBox(cell) }
            }
        case .pair1x2:
            HStack(spacing: 4) { miniBox(cell); miniBox(cell) }
        case .cols1x3:
            HStack(spacing: 4) { miniBox(cell); miniBox(cell); miniBox(cell) }
        case .shortcuts1x4:
            HStack(spacing: 4) { miniBox(cell); miniBox(cell); miniBox(cell); miniBox(cell) }
        case .bentoAsym:
            HStack(spacing: 4) {
                miniBox(cell)
                VStack(spacing: 4) { miniBox(cell); miniBox(cell) }
            }
        case .dualButtons:
            HStack(spacing: 5) {
                RoundedRectangle(cornerRadius: 6, style: .continuous).fill(store.theme.accent).frame(height: 22)
                miniBox(cell).frame(width: 44, height: 22)
            }
        }
    }

    private func miniBox(_ shape: RoundedRectangle) -> some View {
        shape
            .fill(store.theme.card)
            .overlay(shape.stroke(store.theme.border, lineWidth: 0.9))
    }
}

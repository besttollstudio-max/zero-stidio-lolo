import SwiftUI

// MARK: - Unified Blank Surface Helper (Matches Active Theme + Radius + Border + Surface)

struct StudioSurfaceShell<Content: View>: View {
    let theme: StudioThemePack
    let radius: CGFloat
    let border: StudioBorderStyle
    let surface: StudioSurfaceStyle
    var isAccentFilled: Bool = false
    var isSunkenField: Bool = false
    var isPill: Bool = false
    var isCircle: Bool = false
    @ViewBuilder let content: () -> Content

    private var effectiveRadius: CGFloat {
        isPill ? 999 : radius
    }

    private var fillColor: Color {
        if isAccentFilled { return theme.accent }
        if isSunkenField {
            return surface == .outline ? .clear : theme.sunken
        }
        switch surface {
        case .flat:    return theme.card
        case .glass:   return theme.card.opacity(0.76)
        case .sunken:  return theme.sunken
        case .outline: return .clear
        case .shadow:  return theme.elevated
        }
    }

    private var strokeColor: Color {
        if isAccentFilled { return theme.accent.opacity(0.6) }
        switch border {
        case .thin:   return theme.border
        case .bold:   return theme.accent.opacity(0.62)
        case .dashed: return theme.accent.opacity(0.50)
        case .glow:   return theme.accent.opacity(0.85)
        case .none:   return .clear
        }
    }

    private var strokeWidth: CGFloat {
        switch border {
        case .thin:   return 1.0
        case .bold:   return 2.0
        case .dashed: return 1.2
        case .glow:   return 1.4
        case .none:   return 0.0
        }
    }

    var body: some View {
        if isCircle {
            Circle()
                .fill(fillColor)
                .overlay(glassSheenCircle)
                .overlay(content())
                .overlay(borderOverlayCircle)
                .shadow(color: shadowColor, radius: shadowRadius, x: 0, y: shadowY)
        } else {
            let shape = RoundedRectangle(cornerRadius: effectiveRadius, style: .continuous)
            shape
                .fill(fillColor)
                .overlay(glassSheenRect(shape: shape))
                .overlay(content())
                .clipShape(shape)
                .overlay(borderOverlayRect(shape: shape))
                .shadow(color: shadowColor, radius: shadowRadius, x: 0, y: shadowY)
        }
    }

    @ViewBuilder
    private func glassSheenRect(shape: RoundedRectangle) -> some View {
        if surface == .glass && !isAccentFilled {
            LinearGradient(
                colors: [Color.white.opacity(0.11), Color.white.opacity(0.02), .clear],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .clipShape(shape)
        }
    }

    @ViewBuilder
    private var glassSheenCircle: some View {
        if surface == .glass && !isAccentFilled {
            Circle().fill(
                LinearGradient(
                    colors: [Color.white.opacity(0.12), .clear],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        }
    }

    @ViewBuilder
    private func borderOverlayRect(shape: RoundedRectangle) -> some View {
        if border == .dashed {
            shape.stroke(strokeColor, style: StrokeStyle(lineWidth: strokeWidth, dash: [6, 4]))
        } else if border != .none {
            shape.stroke(strokeColor, lineWidth: strokeWidth)
        }
    }

    @ViewBuilder
    private var borderOverlayCircle: some View {
        if border == .dashed {
            Circle().stroke(strokeColor, style: StrokeStyle(lineWidth: strokeWidth, dash: [6, 4]))
        } else if border != .none {
            Circle().stroke(strokeColor, lineWidth: strokeWidth)
        }
    }

    private var shadowColor: Color {
        if border == .glow { return theme.accent.opacity(0.32) }
        if surface == .shadow { return Color.black.opacity(0.55) }
        if isAccentFilled { return theme.accent.opacity(0.24) }
        return .clear
    }

    private var shadowRadius: CGFloat {
        if border == .glow { return 10 }
        if surface == .shadow { return 14 }
        if isAccentFilled { return 8 }
        return 0
    }

    private var shadowY: CGFloat {
        surface == .shadow ? 7 : 0
    }
}

// MARK: - Container Interior That Renders Nested Small Atoms + Dashed Drop Zone

struct StudioContainerAtomsCanvas: View {
    let frame: StudioCanvasFrame
    let theme: StudioThemePack
    let globalRadius: Double
    let globalBorder: StudioBorderStyle
    let globalSurface: StudioSurfaceStyle
    let isSelected: Bool
    let isCleanPreview: Bool
    let onTapAtom: (StudioChildAtom) -> Void
    let onTapDropAdd: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: CGFloat(frame.innerSpacing)) {
            if frame.kind == .sheetCard {
                HStack {
                    Spacer()
                    Capsule()
                        .fill(theme.mutedText.opacity(0.45))
                        .frame(width: 40, height: 4.5)
                    Spacer()
                }
                .padding(.bottom, 2)
            }

            if !frame.children.isEmpty {
                innerAtomsArranged
            }

            if isSelected && !isCleanPreview {
                Button(action: onTapDropAdd) {
                    HStack(spacing: 6) {
                        Image(systemName: "plus")
                            .font(.system(size: 11, weight: .bold))
                        Text(frame.children.isEmpty ? "Thả ô nhỏ vào khung này" : "Thả thêm ô nhỏ vào đây")
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .foregroundColor(theme.accent)
                    .frame(maxWidth: .infinity)
                    .frame(height: 36)
                    .background(theme.accent.opacity(0.06))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(theme.accent.opacity(0.42), style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
                    )
                }
                .buttonStyle(StudioTapScaleStyle())
                .padding(.top, frame.children.isEmpty ? 0 : 2)
            }
        }
        .padding(CGFloat(frame.innerPadding))
    }

    @ViewBuilder
    private var innerAtomsArranged: some View {
        let sp = CGFloat(frame.innerSpacing)
        switch frame.innerLayout {
        case .wrap:
            StudioWrapFlowLayout(spacing: sp) {
                ForEach(frame.children) { atom in
                    atomInteractiveTile(atom)
                        .layoutValue(key: StudioAtomSpanKey.self, value: atom.widthMode)
                }
            }
        case .vertical:
            VStack(alignment: .leading, spacing: sp) {
                ForEach(frame.children) { atom in
                    atomInteractiveTile(atom)
                }
            }
        case .grid2:
            LazyVGrid(
                columns: [GridItem(.flexible(), spacing: sp), GridItem(.flexible(), spacing: sp)],
                alignment: .leading,
                spacing: sp
            ) {
                ForEach(frame.children) { atom in
                    atomInteractiveTile(atom)
                }
            }
        }
    }

    private func atomInteractiveTile(_ atom: StudioChildAtom) -> some View {
        StudioAtomView(
            atom: atom,
            theme: theme,
            globalRadius: globalRadius,
            globalBorder: globalBorder,
            globalSurface: globalSurface
        )
        .contentShape(Rectangle())
        .onTapGesture {
            onTapAtom(atom)
        }
    }
}

// MARK: - Interactive Canvas Frame View (Supports Both Blank & Populated Container Frames!)

struct StudioInteractiveCanvasFrameView: View {
    let frame: StudioCanvasFrame
    let theme: StudioThemePack
    let globalRadius: Double
    let globalBorder: StudioBorderStyle
    let globalSurface: StudioSurfaceStyle
    let isSelected: Bool
    let isCleanPreview: Bool
    let onTapAtom: (StudioChildAtom) -> Void
    let onTapDropAdd: () -> Void

    private var rad: CGFloat { frame.effectiveRadius(global: globalRadius) }
    private var brd: StudioBorderStyle { frame.effectiveBorder(global: globalBorder) }
    private var srf: StudioSurfaceStyle { frame.effectiveSurface(global: globalSurface) }

    var body: some View {
        if frame.kind == .freeTray {
            // Transparent Free Tray for standalone small atoms sitting directly on screen!
            StudioContainerAtomsCanvas(
                frame: frame,
                theme: theme,
                globalRadius: globalRadius,
                globalBorder: globalBorder,
                globalSurface: globalSurface,
                isSelected: isSelected,
                isCleanPreview: isCleanPreview,
                onTapAtom: onTapAtom,
                onTapDropAdd: onTapDropAdd
            )
            .background(
                Group {
                    if isSelected && !isCleanPreview {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(theme.accent.opacity(0.04))
                    }
                }
            )
            .overlay(
                Group {
                    if isSelected && !isCleanPreview {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(theme.accent.opacity(0.65), style: StrokeStyle(lineWidth: 1.2, dash: [5, 4]))
                    }
                }
            )
        } else if frame.kind.canContainAtoms && (!frame.children.isEmpty || (isSelected && !isCleanPreview)) {
            // Dynamic-Height Container Shell wrapping nested small atoms cleanly!
            let effectiveRad = frame.kind == .floatingDock ? min(28, max(rad, 18)) : (frame.kind == .sheetCard ? max(rad, 18) : rad)
            let isSunken = (frame.kind == .media16x9)
            let shape = RoundedRectangle(cornerRadius: effectiveRad, style: .continuous)

            StudioContainerAtomsCanvas(
                frame: frame,
                theme: theme,
                globalRadius: globalRadius,
                globalBorder: globalBorder,
                globalSurface: globalSurface,
                isSelected: isSelected,
                isCleanPreview: isCleanPreview,
                onTapAtom: onTapAtom,
                onTapDropAdd: onTapDropAdd
            )
            .frame(maxWidth: .infinity, minHeight: frame.effectiveHeight, alignment: .topLeading)
            .background(
                StudioSurfaceShell(
                    theme: theme,
                    radius: effectiveRad,
                    border: brd,
                    surface: srf,
                    isSunkenField: isSunken
                ) {
                    EmptyView()
                }
            )
            .clipShape(shape)
            .overlay(
                Group {
                    if isSelected && !isCleanPreview {
                        RoundedRectangle(cornerRadius: effectiveRad + 2, style: .continuous)
                            .stroke(theme.accent, lineWidth: 1.6)
                            .padding(-3)
                    }
                }
            )
        } else {
            // Pure Blank Frame (No nested children yet, or Multi-Cell Bento / Input / Bar)
            StudioBlankFrameView(
                kind: frame.kind,
                theme: theme,
                radius: rad,
                border: brd,
                surface: srf,
                height: frame.effectiveHeight
            )
            .overlay(
                Group {
                    if isSelected && !isCleanPreview {
                        RoundedRectangle(cornerRadius: rad + 2, style: .continuous)
                            .stroke(theme.accent, lineWidth: 1.6)
                            .padding(-3)
                    }
                }
            )
        }
    }
}

// MARK: - 24 Pure Blank Architectural Frame Renderer (Used in Vault & Empty Frames)

struct StudioBlankFrameView: View {
    let kind: StudioFrameKind
    let theme: StudioThemePack
    let radius: CGFloat
    let border: StudioBorderStyle
    let surface: StudioSurfaceStyle
    let height: CGFloat

    private var innerR: CGFloat { max(0, radius * 0.62) }
    private var subGap: CGFloat { 8 }

    var body: some View {
        Group {
            switch kind {
            // 1. KHUNG TO (4)
            case .heroCard:
                StudioSurfaceShell(theme: theme, radius: radius, border: border, surface: surface) { EmptyView() }
                    .frame(maxWidth: .infinity).frame(height: height)

            case .mediumBanner:
                StudioSurfaceShell(theme: theme, radius: radius, border: border, surface: surface) { EmptyView() }
                    .frame(maxWidth: .infinity).frame(height: height)

            case .containerBox:
                StudioSurfaceShell(theme: theme, radius: radius, border: border, surface: surface) {
                    RoundedRectangle(cornerRadius: max(0, radius - 6), style: .continuous)
                        .stroke(theme.border.opacity(0.45), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                        .padding(12)
                }
                .frame(maxWidth: .infinity).frame(height: height)

            case .media16x9:
                StudioSurfaceShell(theme: theme, radius: radius, border: border, surface: surface, isSunkenField: true) {
                    Image(systemName: "photo")
                        .font(.system(size: 20, weight: .light))
                        .foregroundColor(theme.mutedText.opacity(0.30))
                }
                .frame(maxWidth: .infinity).frame(height: height)

            // 2. LƯỚI BENTO (7)
            case .grid2x2:
                VStack(spacing: subGap) {
                    HStack(spacing: subGap) { blankCell(); blankCell() }
                    HStack(spacing: subGap) { blankCell(); blankCell() }
                }
                .frame(maxWidth: .infinity).frame(height: height)

            case .split1x2:
                HStack(spacing: subGap) { blankCell(); blankCell() }
                    .frame(maxWidth: .infinity).frame(height: height)

            case .cols1x3:
                HStack(spacing: subGap) { blankCell(); blankCell(); blankCell() }
                    .frame(maxWidth: .infinity).frame(height: height)

            case .shortcuts1x4:
                HStack(spacing: subGap) { blankCell(r: innerR); blankCell(r: innerR); blankCell(r: innerR); blankCell(r: innerR) }
                    .frame(maxWidth: .infinity).frame(height: height)

            case .bentoAsym:
                HStack(spacing: subGap) {
                    blankCell()
                    VStack(spacing: subGap) { blankCell(r: innerR); blankCell(r: innerR) }
                }
                .frame(maxWidth: .infinity).frame(height: height)

            case .topPlusTwo:
                VStack(spacing: subGap) {
                    blankCell().frame(height: height * 0.44)
                    HStack(spacing: subGap) { blankCell(r: innerR); blankCell(r: innerR) }
                }
                .frame(maxWidth: .infinity).frame(height: height)

            case .carouselRow:
                HStack(spacing: subGap) {
                    blankCell().frame(width: 116)
                    blankCell().frame(width: 116)
                    blankCell().frame(maxWidth: .infinity).opacity(0.55)
                }
                .frame(maxWidth: .infinity).frame(height: height)

            // 3. THANH & Ô NHẬP (7)
            case .singleRow:
                StudioSurfaceShell(theme: theme, radius: innerR, border: border, surface: surface) { EmptyView() }
                    .frame(maxWidth: .infinity).frame(height: height)

            case .richRow:
                StudioSurfaceShell(theme: theme, radius: radius, border: border, surface: surface) {
                    HStack(spacing: 12) {
                        RoundedRectangle(cornerRadius: max(4, innerR * 0.65), style: .continuous)
                            .fill(theme.sunken)
                            .overlay(
                                RoundedRectangle(cornerRadius: max(4, innerR * 0.65), style: .continuous)
                                    .stroke(theme.border.opacity(0.6), lineWidth: 0.8)
                            )
                            .frame(width: 38, height: 38)
                        Spacer()
                    }
                    .padding(.horizontal, 14)
                }
                .frame(maxWidth: .infinity).frame(height: height)

            case .inputField:
                StudioSurfaceShell(theme: theme, radius: innerR, border: border, surface: surface, isSunkenField: true) { EmptyView() }
                    .frame(maxWidth: .infinity).frame(height: height)

            case .textArea:
                StudioSurfaceShell(theme: theme, radius: radius, border: border, surface: surface, isSunkenField: true) { EmptyView() }
                    .frame(maxWidth: .infinity).frame(height: height)

            case .segmentedBar:
                StudioSurfaceShell(theme: theme, radius: innerR, border: border, surface: surface, isSunkenField: true) {
                    HStack(spacing: 4) {
                        RoundedRectangle(cornerRadius: max(0, innerR - 4), style: .continuous)
                            .fill(theme.accent.opacity(0.22))
                            .overlay(
                                RoundedRectangle(cornerRadius: max(0, innerR - 4), style: .continuous)
                                    .stroke(theme.accent.opacity(0.55), lineWidth: 0.9)
                            )
                        RoundedRectangle(cornerRadius: max(0, innerR - 4), style: .continuous).fill(Color.clear)
                        RoundedRectangle(cornerRadius: max(0, innerR - 4), style: .continuous).fill(Color.clear)
                    }
                    .padding(4)
                }
                .frame(maxWidth: .infinity).frame(height: height)

            case .dualButtons:
                GeometryReader { g in
                    let primaryW = max(80, (g.size.width - subGap) * 0.64)
                    HStack(spacing: subGap) {
                        StudioSurfaceShell(theme: theme, radius: innerR, border: border, surface: surface, isAccentFilled: true) { EmptyView() }
                            .frame(width: primaryW)
                        StudioSurfaceShell(theme: theme, radius: innerR, border: border, surface: surface) { EmptyView() }
                            .frame(maxWidth: .infinity)
                    }
                }
                .frame(maxWidth: .infinity).frame(height: height)

            case .progressBar:
                StudioSurfaceShell(theme: theme, radius: radius, border: border, surface: surface) {
                    GeometryReader { g in
                        let trackW = max(20, g.size.width - 28)
                        ZStack(alignment: .leading) {
                            Capsule().fill(theme.sunken).frame(width: trackW, height: 8)
                            Capsule()
                                .fill(LinearGradient(colors: [theme.accent, theme.second], startPoint: .leading, endPoint: .trailing))
                                .frame(width: trackW * 0.62, height: 8)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
                .frame(maxWidth: .infinity).frame(height: height)

            // 4. KHUNG NHỎ (3)
            case .pillRow:
                HStack(spacing: 8) {
                    StudioSurfaceShell(theme: theme, radius: 999, border: border, surface: surface, isPill: true) { EmptyView() }
                        .overlay(Capsule().stroke(theme.accent.opacity(0.55), lineWidth: 1))
                        .frame(width: 82, height: height)
                    StudioSurfaceShell(theme: theme, radius: 999, border: border, surface: surface, isPill: true) { EmptyView() }
                        .frame(width: 72, height: height)
                    StudioSurfaceShell(theme: theme, radius: 999, border: border, surface: surface, isPill: true) { EmptyView() }
                        .frame(width: 64, height: height)
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity).frame(height: height)

            case .iconBoxRow:
                HStack(spacing: 10) {
                    ForEach(0..<4, id: \.self) { idx in
                        StudioSurfaceShell(theme: theme, radius: max(4, innerR * 0.85), border: border, surface: surface) {
                            Circle()
                                .fill(idx == 0 ? theme.accent.opacity(0.65) : theme.mutedText.opacity(0.28))
                                .frame(width: 10, height: 10)
                        }
                        .frame(width: height, height: height)
                    }
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity).frame(height: height)

            case .circleFrame:
                HStack {
                    StudioSurfaceShell(theme: theme, radius: 999, border: border, surface: surface, isCircle: true) {
                        Circle().stroke(theme.accent.opacity(0.35), lineWidth: 1).padding(8)
                    }
                    .frame(width: height, height: height)
                    Spacer()
                }
                .frame(maxWidth: .infinity).frame(height: height)

            // 5. ĐIỀU HƯỚNG & KHUNG NỔI (3)
            case .topBar:
                StudioSurfaceShell(theme: theme, radius: innerR, border: border, surface: surface) {
                    HStack {
                        Circle().fill(theme.second).frame(width: 8, height: 8)
                        Spacer()
                        Capsule()
                            .fill(theme.accent.opacity(0.22))
                            .overlay(Capsule().stroke(theme.accent.opacity(0.5), lineWidth: 0.8))
                            .frame(width: 54, height: 22)
                    }
                    .padding(.horizontal, 14)
                }
                .frame(maxWidth: .infinity).frame(height: height)

            case .floatingDock:
                StudioSurfaceShell(theme: theme, radius: min(28, max(radius, 18)), border: border, surface: surface) {
                    HStack(spacing: 12) {
                        ForEach(0..<4, id: \.self) { idx in
                            RoundedRectangle(cornerRadius: max(6, innerR * 0.7), style: .continuous)
                                .fill(idx == 0 ? theme.accent.opacity(0.24) : theme.sunken.opacity(0.8))
                                .overlay(
                                    RoundedRectangle(cornerRadius: max(6, innerR * 0.7), style: .continuous)
                                        .stroke(idx == 0 ? theme.accent.opacity(0.6) : .clear, lineWidth: 0.9)
                                )
                                .frame(height: max(28, height - 18))
                        }
                    }
                    .padding(.horizontal, 10)
                }
                .frame(maxWidth: .infinity).frame(height: height)

            case .sheetCard:
                StudioSurfaceShell(theme: theme, radius: max(radius, 18), border: border, surface: surface) {
                    VStack {
                        Capsule().fill(theme.mutedText.opacity(0.45)).frame(width: 40, height: 4.5).padding(.top, 10)
                        Spacer()
                    }
                }
                .frame(maxWidth: .infinity).frame(height: height)

            case .freeTray:
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(theme.border, style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
                    .frame(maxWidth: .infinity).frame(height: height)
            }
        }
    }

    private func blankCell(r: CGFloat? = nil) -> some View {
        StudioSurfaceShell(theme: theme, radius: r ?? radius, border: border, surface: surface) { EmptyView() }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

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
        if isAccentFilled { return theme.isLight ? theme.border.opacity(0.45) : theme.accent.opacity(0.6) }
        switch border {
        case .thin:   return theme.border
        case .bold:   return theme.id == "brutal" ? theme.border : theme.accent.opacity(0.68)
        case .dashed: return theme.accent.opacity(0.55)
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
                colors: [Color.white.opacity(theme.isLight ? 0.55 : 0.11), Color.white.opacity(theme.isLight ? 0.12 : 0.02), .clear],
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
                    colors: [Color.white.opacity(theme.isLight ? 0.55 : 0.12), .clear],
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
        if surface == .shadow { return Color.black.opacity(theme.isLight ? 0.09 : 0.55) }
        if isAccentFilled { return theme.accent.opacity(theme.isLight ? 0.18 : 0.24) }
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

// MARK: - 24 Architectural Frames (Clean Blank by Default · Full Editable Text Inside Every Frame & Cell!)

struct StudioBlankFrameView: View {
    let kind: StudioFrameKind
    let theme: StudioThemePack
    let radius: CGFloat
    let border: StudioBorderStyle
    let surface: StudioSurfaceStyle
    let height: CGFloat
    var title: String = ""
    var subtitle: String = ""
    var cellLabels: [String] = []
    var textConfig: StudioTextConfig = StudioTextConfig()

    private var innerR: CGFloat { max(0, radius * 0.62) }
    private var subGap: CGFloat { 8 }
    private var tMain: String { textConfig.formatted(title) }
    private var tSub: String { subtitle.trimmingCharacters(in: .whitespacesAndNewlines) }

    private func cellText(_ index: Int) -> String {
        guard index >= 0 && index < cellLabels.count else { return "" }
        return textConfig.formatted(cellLabels[index])
    }

    private func titleBlock(defaultSize: CGFloat = 16, vAlign: Alignment = .topLeading, pad: CGFloat = 16) -> some View {
        Group {
            if !tMain.isEmpty || !tSub.isEmpty {
                let effectiveAlign: Alignment = {
                    if vAlign == .center {
                        return textConfig.alignment.frameAlignment
                    }
                    switch textConfig.alignment {
                    case .leading:  return .topLeading
                    case .center:   return .top
                    case .trailing: return .topTrailing
                    }
                }()
                VStack(alignment: textConfig.alignment.horizontalAlignment, spacing: 4) {
                    if !tMain.isEmpty {
                        Text(tMain)
                            .font(textConfig.resolvedFont(defaultSize: defaultSize, defaultWeight: .bold))
                            .tracking(CGFloat(textConfig.letterSpacing))
                            .foregroundColor(textConfig.resolvedColor(theme: theme, fallback: theme.primaryText))
                            .multilineTextAlignment(textConfig.alignment.multilineAlignment)
                    }
                    if !tSub.isEmpty {
                        Text(tSub)
                            .font(textConfig.resolvedSubFont(defaultSize: defaultSize))
                            .foregroundColor(theme.mutedText)
                            .multilineTextAlignment(textConfig.alignment.multilineAlignment)
                    }
                }
                .padding(pad)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: effectiveAlign)
            }
        }
    }

    var body: some View {
        Group {
            switch kind {
            // 1. KHUNG TO (4)
            case .heroCard:
                StudioSurfaceShell(theme: theme, radius: radius, border: border, surface: surface) {
                    titleBlock(defaultSize: 18, vAlign: .topLeading, pad: 16)
                }
                .frame(maxWidth: .infinity).frame(height: height)

            case .mediumBanner:
                StudioSurfaceShell(theme: theme, radius: radius, border: border, surface: surface) {
                    titleBlock(defaultSize: 15, vAlign: .center, pad: 14)
                }
                .frame(maxWidth: .infinity).frame(height: height)

            case .containerBox:
                StudioSurfaceShell(theme: theme, radius: radius, border: border, surface: surface) {
                    ZStack(alignment: .topLeading) {
                        RoundedRectangle(cornerRadius: max(0, radius - 6), style: .continuous)
                            .stroke(theme.border.opacity(0.38), style: StrokeStyle(lineWidth: 0.9, dash: [4, 4]))
                            .padding(10)
                        titleBlock(defaultSize: 14, vAlign: .topLeading, pad: 18)
                    }
                }
                .frame(maxWidth: .infinity).frame(height: height)

            case .media16x9:
                StudioSurfaceShell(theme: theme, radius: radius, border: border, surface: surface, isSunkenField: true) {
                    if !tMain.isEmpty || !tSub.isEmpty {
                        titleBlock(defaultSize: 15, vAlign: .center, pad: 14)
                    } else {
                        Image(systemName: "photo")
                            .font(.system(size: 20, weight: .light))
                            .foregroundColor(theme.mutedText.opacity(0.28))
                    }
                }
                .frame(maxWidth: .infinity).frame(height: height)

            // 2. LƯỚI BENTO (7) — Every single cell supports its own text!
            case .grid2x2:
                VStack(spacing: subGap) {
                    HStack(spacing: subGap) {
                        bentoCell(text: cellText(0), bottomAlign: true)
                        bentoCell(text: cellText(1), bottomAlign: true)
                    }
                    HStack(spacing: subGap) {
                        bentoCell(text: cellText(2), bottomAlign: true)
                        bentoCell(text: cellText(3), bottomAlign: true)
                    }
                }
                .frame(maxWidth: .infinity).frame(height: height)

            case .split1x2:
                HStack(spacing: subGap) {
                    bentoCell(text: cellText(0))
                    bentoCell(text: cellText(1))
                }
                .frame(maxWidth: .infinity).frame(height: height)

            case .cols1x3:
                HStack(spacing: subGap) {
                    bentoCell(text: cellText(0), centered: true, size: 12.5)
                    bentoCell(text: cellText(1), centered: true, size: 12.5)
                    bentoCell(text: cellText(2), centered: true, size: 12.5)
                }
                .frame(maxWidth: .infinity).frame(height: height)

            case .shortcuts1x4:
                HStack(spacing: subGap) {
                    bentoCell(r: innerR, text: cellText(0), centered: true, size: 11)
                    bentoCell(r: innerR, text: cellText(1), centered: true, size: 11)
                    bentoCell(r: innerR, text: cellText(2), centered: true, size: 11)
                    bentoCell(r: innerR, text: cellText(3), centered: true, size: 11)
                }
                .frame(maxWidth: .infinity).frame(height: height)

            case .bentoAsym:
                HStack(spacing: subGap) {
                    bentoCell(text: cellText(0))
                    VStack(spacing: subGap) {
                        bentoCell(r: innerR, text: cellText(1))
                        bentoCell(r: innerR, text: cellText(2))
                    }
                }
                .frame(maxWidth: .infinity).frame(height: height)

            case .topPlusTwo:
                VStack(spacing: subGap) {
                    bentoCell(text: cellText(0))
                        .frame(height: height * 0.44)
                    HStack(spacing: subGap) {
                        bentoCell(r: innerR, text: cellText(1), bottomAlign: true)
                        bentoCell(r: innerR, text: cellText(2), bottomAlign: true)
                    }
                }
                .frame(maxWidth: .infinity).frame(height: height)

            case .carouselRow:
                HStack(spacing: subGap) {
                    bentoCell(text: cellText(0)).frame(width: 112)
                    bentoCell(text: cellText(1)).frame(width: 112)
                    bentoCell(text: cellText(2)).frame(maxWidth: .infinity).opacity(0.65)
                }
                .frame(maxWidth: .infinity).frame(height: height)

            // 3. THANH & Ô NHẬP (7)
            case .singleRow:
                StudioSurfaceShell(theme: theme, radius: innerR, border: border, surface: surface) {
                    titleBlock(defaultSize: 13.5, vAlign: .center, pad: 14)
                }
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
                        if !tMain.isEmpty || !tSub.isEmpty {
                            VStack(alignment: textConfig.alignment.horizontalAlignment, spacing: 2) {
                                if !tMain.isEmpty {
                                    Text(tMain)
                                        .font(textConfig.resolvedFont(defaultSize: 13.5, defaultWeight: .semibold))
                                        .foregroundColor(textConfig.resolvedColor(theme: theme, fallback: theme.primaryText))
                                        .lineLimit(1)
                                }
                                if !tSub.isEmpty {
                                    Text(tSub)
                                        .font(textConfig.resolvedSubFont(defaultSize: 12))
                                        .foregroundColor(theme.mutedText)
                                        .lineLimit(1)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: textConfig.alignment.frameAlignment)
                        } else {
                            Spacer()
                        }
                    }
                    .padding(.horizontal, 14)
                }
                .frame(maxWidth: .infinity).frame(height: height)

            case .inputField:
                StudioSurfaceShell(theme: theme, radius: innerR, border: border, surface: surface, isSunkenField: true) {
                    if !tMain.isEmpty {
                        Text(tMain)
                            .font(textConfig.resolvedFont(defaultSize: 13, defaultWeight: .regular))
                            .foregroundColor(textConfig.resolvedColor(theme: theme, fallback: theme.mutedText))
                            .lineLimit(1)
                            .padding(.horizontal, 14)
                            .frame(maxWidth: .infinity, alignment: textConfig.alignment.frameAlignment)
                    }
                }
                .frame(maxWidth: .infinity).frame(height: height)

            case .textArea:
                StudioSurfaceShell(theme: theme, radius: radius, border: border, surface: surface, isSunkenField: true) {
                    if !tMain.isEmpty {
                        Text(tMain)
                            .font(textConfig.resolvedFont(defaultSize: 13, defaultWeight: .regular))
                            .foregroundColor(textConfig.resolvedColor(theme: theme, fallback: theme.mutedText))
                            .multilineTextAlignment(textConfig.alignment.multilineAlignment)
                            .padding(14)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    }
                }
                .frame(maxWidth: .infinity).frame(height: height)

            case .segmentedBar:
                StudioSurfaceShell(theme: theme, radius: innerR, border: border, surface: surface, isSunkenField: true) {
                    HStack(spacing: 4) {
                        ForEach(0..<3, id: \.self) { idx in
                            let on = idx == 0
                            let txt = cellText(idx)
                            ZStack {
                                RoundedRectangle(cornerRadius: max(0, innerR - 4), style: .continuous)
                                    .fill(on ? theme.accent.opacity(0.22) : Color.clear)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: max(0, innerR - 4), style: .continuous)
                                            .stroke(on ? theme.accent.opacity(0.55) : Color.clear, lineWidth: 0.9)
                                    )
                                if !txt.isEmpty {
                                    Text(txt)
                                        .font(textConfig.resolvedFont(defaultSize: 11.5, defaultWeight: on ? .bold : .medium))
                                        .foregroundColor(on ? textConfig.resolvedColor(theme: theme, fallback: theme.accent) : theme.mutedText)
                                        .lineLimit(1)
                                        .padding(.horizontal, 4)
                                }
                            }
                        }
                    }
                    .padding(4)
                }
                .frame(maxWidth: .infinity).frame(height: height)

            case .dualButtons:
                GeometryReader { g in
                    let primaryW = max(60, (g.size.width - subGap) * 0.64)
                    HStack(spacing: subGap) {
                        StudioSurfaceShell(theme: theme, radius: innerR, border: border, surface: surface, isAccentFilled: true) {
                            let c0 = cellText(0)
                            if !c0.isEmpty {
                                Text(c0)
                                    .font(textConfig.resolvedFont(defaultSize: 13.5, defaultWeight: .bold))
                                    .foregroundColor(textConfig.resolvedColor(theme: theme, fallback: theme.accentText))
                                    .lineLimit(1)
                                    .padding(.horizontal, 8)
                            }
                        }
                        .frame(width: primaryW)

                        StudioSurfaceShell(theme: theme, radius: innerR, border: border, surface: surface) {
                            let c1 = cellText(1)
                            if !c1.isEmpty {
                                Text(c1)
                                    .font(textConfig.resolvedFont(defaultSize: 13, defaultWeight: .semibold))
                                    .foregroundColor(textConfig.resolvedColor(theme: theme, fallback: theme.primaryText))
                                    .lineLimit(1)
                                    .padding(.horizontal, 8)
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .frame(maxWidth: .infinity).frame(height: height)

            case .progressBar:
                StudioSurfaceShell(theme: theme, radius: radius, border: border, surface: surface) {
                    GeometryReader { g in
                        let trackW = max(20, g.size.width - 28)
                        VStack(alignment: .leading, spacing: 6) {
                            if !tMain.isEmpty || !tSub.isEmpty {
                                HStack {
                                    if !tMain.isEmpty {
                                        Text(tMain)
                                            .font(textConfig.resolvedFont(defaultSize: 11.5, defaultWeight: .semibold))
                                            .foregroundColor(textConfig.resolvedColor(theme: theme, fallback: theme.primaryText))
                                            .lineLimit(1)
                                    }
                                    Spacer()
                                    if !tSub.isEmpty {
                                        Text(tSub)
                                            .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                                            .foregroundColor(theme.accent)
                                    }
                                }
                            }
                            ZStack(alignment: .leading) {
                                Capsule().fill(theme.sunken).frame(width: trackW, height: 8)
                                Capsule()
                                    .fill(LinearGradient(colors: [theme.accent, theme.second], startPoint: .leading, endPoint: .trailing))
                                    .frame(width: trackW * 0.62, height: 8)
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .padding(.horizontal, 14)
                    }
                }
                .frame(maxWidth: .infinity).frame(height: height)

            // 4. KHUNG NHỎ (3)
            case .pillRow:
                HStack(spacing: 8) {
                    ForEach(0..<3, id: \.self) { idx in
                        let c = cellText(idx)
                        StudioSurfaceShell(theme: theme, radius: 999, border: border, surface: surface, isPill: true) {
                            if !c.isEmpty {
                                Text(c)
                                    .font(textConfig.resolvedFont(defaultSize: 11, defaultWeight: idx == 0 ? .bold : .medium))
                                    .foregroundColor(idx == 0 ? textConfig.resolvedColor(theme: theme, fallback: theme.accent) : theme.primaryText)
                                    .lineLimit(1)
                                    .padding(.horizontal, 8)
                            }
                        }
                        .overlay(Capsule().stroke(idx == 0 ? theme.accent.opacity(0.55) : Color.clear, lineWidth: 1))
                        .frame(maxWidth: .infinity).frame(height: height)
                    }
                }
                .frame(maxWidth: .infinity).frame(height: height)

            case .iconBoxRow:
                HStack(spacing: 10) {
                    ForEach(0..<4, id: \.self) { idx in
                        StudioSurfaceShell(theme: theme, radius: max(4, innerR * 0.85), border: border, surface: surface) {
                            Circle()
                                .fill(idx == 0 ? theme.accent.opacity(0.65) : theme.mutedText.opacity(0.28))
                                .frame(width: 9, height: 9)
                        }
                        .frame(width: height, height: height)
                    }
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity).frame(height: height)

            case .circleFrame:
                StudioSurfaceShell(theme: theme, radius: 999, border: border, surface: surface, isCircle: true) {
                    if !tMain.isEmpty {
                        Text(tMain)
                            .font(textConfig.resolvedFont(defaultSize: 13, defaultWeight: .bold))
                            .foregroundColor(textConfig.resolvedColor(theme: theme, fallback: theme.primaryText))
                            .lineLimit(1)
                            .padding(.horizontal, 6)
                    } else {
                        Circle().stroke(theme.accent.opacity(0.35), lineWidth: 1).padding(8)
                    }
                }
                .frame(width: height, height: height)

            // 5. ĐIỀU HƯỚNG & KHUNG NỔI (3)
            case .topBar:
                StudioSurfaceShell(theme: theme, radius: innerR, border: border, surface: surface) {
                    HStack(spacing: 8) {
                        Circle().fill(theme.second).frame(width: 8, height: 8)
                        if !tMain.isEmpty {
                            Text(tMain)
                                .font(textConfig.resolvedFont(defaultSize: 13, defaultWeight: .bold, defaultDesign: .monospaced))
                                .foregroundColor(textConfig.resolvedColor(theme: theme, fallback: theme.primaryText))
                                .lineLimit(1)
                        }
                        Spacer()
                        Capsule()
                            .fill(theme.accent.opacity(0.22))
                            .overlay(Capsule().stroke(theme.accent.opacity(0.5), lineWidth: 0.8))
                            .overlay(
                                Group {
                                    if !tSub.isEmpty {
                                        Text(tSub)
                                            .font(.system(size: 10, weight: .bold))
                                            .foregroundColor(theme.accent)
                                            .lineLimit(1)
                                            .padding(.horizontal, 6)
                                    }
                                }
                            )
                            .frame(minWidth: 54, maxWidth: 96)
                            .frame(height: 22)
                    }
                    .padding(.horizontal, 14)
                }
                .frame(maxWidth: .infinity).frame(height: height)

            case .floatingDock:
                StudioSurfaceShell(theme: theme, radius: min(28, max(radius, 18)), border: border, surface: surface) {
                    HStack(spacing: 8) {
                        ForEach(0..<4, id: \.self) { idx in
                            let on = idx == 0
                            let txt = cellText(idx)
                            RoundedRectangle(cornerRadius: max(6, innerR * 0.7), style: .continuous)
                                .fill(on ? theme.accent.opacity(0.24) : theme.sunken.opacity(0.8))
                                .overlay(
                                    RoundedRectangle(cornerRadius: max(6, innerR * 0.7), style: .continuous)
                                        .stroke(on ? theme.accent.opacity(0.6) : .clear, lineWidth: 0.9)
                                )
                                .overlay(
                                    Group {
                                        if !txt.isEmpty {
                                            Text(txt)
                                                .font(textConfig.resolvedFont(defaultSize: 10.5, defaultWeight: on ? .bold : .medium))
                                                .foregroundColor(on ? textConfig.resolvedColor(theme: theme, fallback: theme.accent) : theme.mutedText)
                                                .lineLimit(1)
                                                .padding(.horizontal, 4)
                                        }
                                    }
                                )
                                .frame(height: max(26, height - 18))
                        }
                    }
                    .padding(.horizontal, 10)
                }
                .frame(maxWidth: .infinity).frame(height: height)

            case .sheetCard:
                StudioSurfaceShell(theme: theme, radius: max(radius, 18), border: border, surface: surface) {
                    VStack(spacing: 4) {
                        Capsule().fill(theme.mutedText.opacity(0.45)).frame(width: 40, height: 4.5).padding(.top, 10)
                        if !tMain.isEmpty || !tSub.isEmpty {
                            titleBlock(defaultSize: 15, vAlign: .topLeading, pad: 14)
                        } else {
                            Spacer()
                        }
                    }
                }
                .frame(maxWidth: .infinity).frame(height: height)
            }
        }
    }

    private func bentoCell(r: CGFloat? = nil, text: String = "", bottomAlign: Bool = false, centered: Bool = false, size: CGFloat = 13) -> some View {
        let align: Alignment = centered ? .center : (bottomAlign ? .bottomLeading : textConfig.alignment.frameAlignment)
        return StudioSurfaceShell(theme: theme, radius: r ?? radius, border: border, surface: surface) {
            if !text.isEmpty {
                Text(text)
                    .font(textConfig.resolvedFont(defaultSize: size, defaultWeight: .semibold))
                    .tracking(CGFloat(textConfig.letterSpacing))
                    .foregroundColor(textConfig.resolvedColor(theme: theme, fallback: theme.primaryText))
                    .multilineTextAlignment(centered ? .center : textConfig.alignment.multilineAlignment)
                    .lineLimit(2)
                    .minimumScaleFactor(0.75)
                    .padding(12)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: align)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Unified Canvas Item Renderer (Dispatches Large Frame or Small Atom at Exact W x H)

struct StudioCanvasItemBodyView: View {
    let item: StudioCanvasItem
    let theme: StudioThemePack
    let globalRadius: Double
    let globalBorder: StudioBorderStyle
    let globalSurface: StudioSurfaceStyle

    var body: some View {
        let rad = item.effectiveRadius(global: globalRadius)
        let brd = item.effectiveBorder(global: globalBorder)
        let srf = item.effectiveSurface(global: globalSurface)

        if item.itemType == .atom, let ak = item.atomKind {
            StudioAtomView(
                kind: ak,
                theme: theme,
                width: CGFloat(item.width),
                height: CGFloat(item.height),
                radius: rad,
                border: brd,
                surface: srf,
                accentOn: item.accentHighlight,
                isToggledOn: item.isToggledOn,
                customLabel: item.customLabel,
                customSubtitle: item.customSubtitle,
                customIcon: item.customIcon,
                textConfig: item.textConfig
            )
        } else if let fk = item.frameKind {
            StudioBlankFrameView(
                kind: fk,
                theme: theme,
                radius: rad,
                border: brd,
                surface: srf,
                height: CGFloat(item.height),
                title: item.customLabel,
                subtitle: item.customSubtitle,
                cellLabels: item.cellLabels,
                textConfig: item.textConfig
            )
            .frame(width: CGFloat(item.width), height: CGFloat(item.height))
        }
    }
}

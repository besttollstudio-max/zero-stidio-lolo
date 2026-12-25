import SwiftUI

struct PureSurface<Content: View>: View {
    let theme: StudioThemePack
    let radius: CGFloat
    let border: StudioBorderStyle
    let surface: StudioSurfaceStyle
    var isAccent: Bool = false
    var isSunken: Bool = false
    var isPill: Bool = false
    var isCircle: Bool = false
    @ViewBuilder let content: () -> Content

    private var r: CGFloat { isPill ? 999 : radius }

    private var fillColor: Color {
        if isAccent { return theme.accent }
        if isSunken { return surface == .outline ? .clear : theme.sunken }
        switch surface {
        case .flat:    return theme.card
        case .glass:   return theme.card.opacity(0.76)
        case .sunken:  return theme.sunken
        case .outline: return .clear
        case .shadow:  return theme.elevated
        }
    }

    private var strokeColor: Color {
        if isAccent { return theme.isLight ? theme.border.opacity(0.45) : theme.accent.opacity(0.55) }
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

    private var shadowColor: Color {
        if border == .glow { return theme.accent.opacity(0.32) }
        if surface == .shadow { return Color.black.opacity(theme.isLight ? 0.09 : 0.52) }
        if isAccent { return theme.accent.opacity(theme.isLight ? 0.16 : 0.22) }
        return .clear
    }

    private var shadowRadius: CGFloat {
        if border == .glow { return 10 }
        if surface == .shadow { return 14 }
        if isAccent { return 8 }
        return 0
    }

    var body: some View {
        if isCircle {
            Circle()
                .fill(fillColor)
                .overlay(glassCircle)
                .overlay(content())
                .overlay(borderCircle)
                .shadow(color: shadowColor, radius: shadowRadius, x: 0, y: surface == .shadow ? 6 : 0)
        } else {
            let shape = RoundedRectangle(cornerRadius: r, style: .continuous)
            shape
                .fill(fillColor)
                .overlay(glassRect(shape: shape))
                .overlay(content())
                .clipShape(shape)
                .overlay(borderRect(shape: shape))
                .shadow(color: shadowColor, radius: shadowRadius, x: 0, y: surface == .shadow ? 6 : 0)
        }
    }

    @ViewBuilder
    private func glassRect(shape: RoundedRectangle) -> some View {
        if surface == .glass && !isAccent {
            LinearGradient(
                colors: [Color.white.opacity(theme.isLight ? 0.55 : 0.11), Color.white.opacity(theme.isLight ? 0.12 : 0.02), .clear],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .clipShape(shape)
        }
    }

    @ViewBuilder
    private var glassCircle: some View {
        if surface == .glass && !isAccent {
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
    private func borderRect(shape: RoundedRectangle) -> some View {
        if border == .dashed {
            shape.stroke(strokeColor, style: StrokeStyle(lineWidth: strokeWidth, dash: [6, 4]))
        } else if border != .none {
            shape.stroke(strokeColor, lineWidth: strokeWidth)
        }
    }

    @ViewBuilder
    private var borderCircle: some View {
        if border == .dashed {
            Circle().stroke(strokeColor, style: StrokeStyle(lineWidth: strokeWidth, dash: [6, 4]))
        } else if border != .none {
            Circle().stroke(strokeColor, lineWidth: strokeWidth)
        }
    }
}

struct PurePieceView: View {
    let kind: StudioPieceKind
    let theme: StudioThemePack
    let width: CGFloat
    let height: CGFloat
    let radius: CGFloat
    let border: StudioBorderStyle
    let surface: StudioSurfaceStyle
    let accentOn: Bool
    let isToggledOn: Bool

    private var innerR: CGFloat { max(0, min(radius, height * 0.36)) }

    var body: some View {
        Group {
            switch kind {
            // ===== 1. KHUNG LỚN (10) =====
            case .heroCard, .mediumBanner, .tallContainer, .largeSquare:
                PureSurface(theme: theme, radius: radius, border: border, surface: surface, isAccent: accentOn) {
                    EmptyView()
                }

            case .sunkenPanel:
                PureSurface(theme: theme, radius: radius, border: border, surface: surface, isSunken: true) {
                    EmptyView()
                }

            case .media16x9:
                PureSurface(theme: theme, radius: radius, border: border, surface: surface, isSunken: true) {
                    Image(systemName: "photo")
                        .font(.system(size: max(16, min(width, height) * 0.18), weight: .light))
                        .foregroundColor(theme.mutedText.opacity(0.28))
                }

            case .sheetCard:
                PureSurface(theme: theme, radius: max(radius, 18), border: border, surface: surface) {
                    VStack {
                        Capsule()
                            .fill(theme.mutedText.opacity(0.42))
                            .frame(width: 38, height: 4.5)
                            .padding(.top, 9)
                        Spacer()
                    }
                }

            case .topBar:
                PureSurface(theme: theme, radius: innerR, border: border, surface: surface) {
                    HStack {
                        Circle().fill(theme.second).frame(width: 8, height: 8)
                        Spacer()
                        Capsule()
                            .fill(theme.accent.opacity(0.22))
                            .overlay(Capsule().stroke(theme.accent.opacity(0.5), lineWidth: 0.8))
                            .frame(width: 52, height: 22)
                    }
                    .padding(.horizontal, 14)
                }

            case .floatingDock:
                PureSurface(theme: theme, radius: min(28, max(radius, 18)), border: border, surface: surface) {
                    HStack(spacing: 10) {
                        ForEach(0..<4, id: \.self) { idx in
                            RoundedRectangle(cornerRadius: max(6, innerR * 0.65), style: .continuous)
                                .fill(idx == 0 ? theme.accent.opacity(0.24) : theme.sunken.opacity(0.8))
                                .overlay(
                                    RoundedRectangle(cornerRadius: max(6, innerR * 0.65), style: .continuous)
                                        .stroke(idx == 0 ? theme.accent.opacity(0.55) : .clear, lineWidth: 0.9)
                                )
                                .frame(height: max(22, height - 18))
                        }
                    }
                    .padding(.horizontal, 10)
                }

            case .progressCard:
                PureSurface(theme: theme, radius: radius, border: border, surface: surface) {
                    let barW = max(24, width - 28)
                    ZStack(alignment: .leading) {
                        Capsule().fill(theme.sunken).frame(width: barW, height: 8)
                        Capsule()
                            .fill(LinearGradient(colors: [theme.accent, theme.second], startPoint: .leading, endPoint: .trailing))
                            .frame(width: barW * 0.62, height: 8)
                    }
                }

            // ===== 2. KHUNG VỪA & THANH (14) =====
            case .bentoSquare, .bentoTall, .bentoWide, .kpiThirdTile, .shortcutTile, .singleRow:
                PureSurface(theme: theme, radius: radius, border: border, surface: surface, isAccent: accentOn) {
                    EmptyView()
                }

            case .richRow:
                PureSurface(theme: theme, radius: radius, border: border, surface: surface) {
                    HStack {
                        RoundedRectangle(cornerRadius: max(5, innerR * 0.55), style: .continuous)
                            .fill(theme.sunken)
                            .overlay(
                                RoundedRectangle(cornerRadius: max(5, innerR * 0.55), style: .continuous)
                                    .stroke(theme.border.opacity(0.6), lineWidth: 0.8)
                            )
                            .frame(width: max(24, height - 28), height: max(24, height - 28))
                        Spacer()
                    }
                    .padding(.horizontal, 12)
                }

            case .inputField, .textArea:
                PureSurface(theme: theme, radius: innerR, border: border, surface: surface, isSunken: true) {
                    EmptyView()
                }

            case .segmentedBar:
                PureSurface(theme: theme, radius: innerR, border: border, surface: surface, isSunken: true) {
                    HStack(spacing: 4) {
                        RoundedRectangle(cornerRadius: max(0, innerR - 4), style: .continuous)
                            .fill(theme.accent.opacity(0.24))
                            .overlay(
                                RoundedRectangle(cornerRadius: max(0, innerR - 4), style: .continuous)
                                    .stroke(theme.accent.opacity(0.55), lineWidth: 0.9)
                            )
                        Color.clear
                        Color.clear
                    }
                    .padding(4)
                }

            case .primaryBtnWide:
                PureSurface(theme: theme, radius: innerR, border: border, surface: surface, isAccent: true) {
                    EmptyView()
                }

            case .outlineBtnWide:
                PureSurface(theme: theme, radius: innerR, border: border, surface: .outline) {
                    EmptyView()
                }
                .overlay(
                    RoundedRectangle(cornerRadius: innerR, style: .continuous)
                        .stroke(accentOn ? theme.accent : theme.border, lineWidth: 1.2)
                )

            case .searchBar:
                PureSurface(theme: theme, radius: 999, border: border, surface: surface, isSunken: true, isPill: true) {
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: min(14, height * 0.36), weight: .semibold))
                            .foregroundColor(theme.mutedText)
                        Spacer()
                    }
                    .padding(.horizontal, 14)
                }

            case .alertStrip:
                PureSurface(theme: theme, radius: innerR, border: border, surface: surface, isSunken: true) {
                    HStack {
                        Capsule()
                            .fill(accentOn ? theme.accent : theme.second)
                            .frame(width: 3.5, height: max(14, height * 0.56))
                        Spacer()
                    }
                    .padding(.horizontal, 10)
                }

            // ===== 3. Ô NHỎ & LINH KIỆN LẺ (20) =====
            case .pillSingle:
                PureSurface(theme: theme, radius: 999, border: border, surface: surface, isAccent: accentOn, isPill: true) {
                    EmptyView()
                }

            case .statusPill:
                PureSurface(theme: theme, radius: 999, border: border, surface: surface, isSunken: true, isPill: true) {
                    HStack {
                        Circle()
                            .fill(accentOn ? theme.accent : theme.second)
                            .frame(width: max(6, min(10, height * 0.28)), height: max(6, min(10, height * 0.28)))
                            .shadow(color: (accentOn ? theme.accent : theme.second).opacity(0.75), radius: 4)
                        Spacer()
                    }
                    .padding(.horizontal, 10)
                }

            case .vipBadge:
                let rv = max(6, min(radius, height * 0.36))
                PureSurface(theme: theme, radius: rv, border: border, surface: surface, isSunken: true) {
                    Image(systemName: "crown.fill")
                        .font(.system(size: min(13, max(9, height * 0.40)), weight: .bold))
                        .foregroundColor(theme.accent)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: rv, style: .continuous)
                        .stroke(theme.accent.opacity(0.65), lineWidth: 1)
                )

            case .compactTag:
                PureSurface(theme: theme, radius: max(5, min(radius, height * 0.34)), border: border, surface: surface, isSunken: true) {
                    EmptyView()
                }

            case .countBubble:
                PureSurface(theme: theme, radius: 999, border: border, surface: surface, isAccent: accentOn, isPill: true) {
                    EmptyView()
                }

            case .pulseDot:
                PureSurface(theme: theme, radius: 999, border: border, surface: surface, isSunken: true, isCircle: true) {
                    let d = max(7, min(width, height) * 0.35)
                    Circle()
                        .fill(accentOn ? theme.accent : theme.second)
                        .frame(width: d, height: d)
                        .shadow(color: (accentOn ? theme.accent : theme.second).opacity(0.85), radius: 5)
                }

            case .iconBoxSmall, .iconBoxLarge:
                PureSurface(theme: theme, radius: max(6, min(radius, min(width, height) * 0.32)), border: border, surface: surface, isAccent: accentOn, isSunken: !accentOn) {
                    EmptyView()
                }

            case .circleIcon, .avatarSmall, .avatarLarge:
                PureSurface(theme: theme, radius: 999, border: border, surface: surface, isAccent: accentOn, isSunken: !accentOn, isCircle: true) {
                    EmptyView()
                }

            case .qrMiniBox:
                PureSurface(theme: theme, radius: max(8, min(radius, min(width, height) * 0.25)), border: border, surface: surface, isSunken: true) {
                    Image(systemName: "qrcode")
                        .font(.system(size: max(16, min(width, height) * 0.42), weight: .light))
                        .foregroundColor(theme.mutedText.opacity(0.45))
                }

            case .miniBtnPrimary:
                PureSurface(theme: theme, radius: innerR, border: border, surface: surface, isAccent: true) {
                    EmptyView()
                }

            case .miniBtnSub:
                PureSurface(theme: theme, radius: innerR, border: border, surface: surface, isSunken: true) {
                    EmptyView()
                }

            case .switchToggle:
                let knob = max(14, height - 6)
                ZStack(alignment: isToggledOn ? .trailing : .leading) {
                    Capsule()
                        .fill(isToggledOn ? (accentOn ? theme.accent : theme.second) : theme.sunken)
                        .overlay(Capsule().stroke(isToggledOn ? Color.clear : theme.border, lineWidth: 1))
                    Circle()
                        .fill(isToggledOn ? (accentOn ? theme.accentText : theme.secondText) : theme.mutedText)
                        .frame(width: knob, height: knob)
                        .padding(3)
                }

            case .stepperBox:
                PureSurface(theme: theme, radius: innerR, border: border, surface: surface, isSunken: true) {
                    HStack(spacing: 0) {
                        Image(systemName: "minus")
                            .font(.system(size: max(9, height * 0.30), weight: .bold))
                            .foregroundColor(theme.mutedText)
                            .frame(maxWidth: .infinity)
                        Rectangle().fill(theme.border).frame(width: 1, height: height * 0.46)
                        Image(systemName: "plus")
                            .font(.system(size: max(9, height * 0.30), weight: .bold))
                            .foregroundColor(theme.accent)
                            .frame(maxWidth: .infinity)
                    }
                }

            case .progressThin:
                let bh = max(6, min(12, height * 0.45))
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(theme.sunken)
                        .overlay(Capsule().stroke(theme.border.opacity(0.6), lineWidth: 0.7))
                        .frame(height: bh)
                    Capsule()
                        .fill(LinearGradient(colors: [theme.accent, theme.second], startPoint: .leading, endPoint: .trailing))
                        .frame(width: max(18, width * 0.62), height: bh)
                }

            case .sliderThin:
                let knob = max(14, min(22, height * 0.62))
                ZStack(alignment: .leading) {
                    Capsule().fill(theme.sunken).frame(height: 5)
                    Capsule().fill(theme.accent).frame(width: max(16, width * 0.54), height: 5)
                    Circle()
                        .fill(theme.isLight ? theme.primaryText : Color.white)
                        .frame(width: knob, height: knob)
                        .shadow(color: theme.accent.opacity(0.55), radius: 4)
                        .offset(x: max(0, width * 0.54 - knob / 2))
                }

            case .dividerLine:
                Rectangle()
                    .fill(accentOn ? theme.accent.opacity(0.65) : theme.border)
                    .frame(height: 1.2)

            case .dashedBox:
                RoundedRectangle(cornerRadius: max(6, min(radius, 16)), style: .continuous)
                    .stroke(accentOn ? theme.accent.opacity(0.75) : theme.border, style: StrokeStyle(lineWidth: 1.2, dash: [5, 4]))
            }
        }
        .frame(width: width, height: height)
    }
}


// MARK: - Standalone Icon Piece Renderer (Zero Unwanted Outer Box!)

struct PureIconPieceView: View {
    let symbol: String
    let theme: StudioThemePack
    let width: CGFloat
    let height: CGFloat
    let tone: StudioSemanticTone

    var body: some View {
        let iconSize = max(12, min(width, height) * 0.86)
        Image(systemName: symbol.isEmpty ? "sparkles" : symbol)
            .font(.system(size: iconSize, weight: .semibold))
            .foregroundColor(tone.color(theme: theme))
            .frame(width: width, height: height)
    }
}

// MARK: - Standalone Badge / Label Piece Renderer (6 Styles: Soft Pill, Dot, Solid, Icon, Outline, Plain Text!)

struct PureBadgePieceView: View {
    let text: String
    let style: StudioBadgeStyle
    let symbol: String
    let tone: StudioSemanticTone
    let theme: StudioThemePack
    let width: CGFloat
    let height: CGFloat

    private var tint: Color { tone.color(theme: theme) }
    private var fontSize: CGFloat { max(9.5, min(16, height * 0.44)) }

    var body: some View {
        let display = text.isEmpty ? "Nhãn" : text

        Group {
            switch style {
            case .softPill:
                Text(display)
                    .font(.system(size: fontSize, weight: .bold, design: .monospaced))
                    .foregroundColor(tint)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.horizontal, 10)
                    .frame(width: width, height: height)
                    .background(tint.opacity(theme.isLight ? 0.14 : 0.16))
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(tint.opacity(0.45), lineWidth: 0.9))

            case .dotPill:
                HStack(spacing: 5) {
                    Circle()
                        .fill(tint)
                        .frame(width: max(6, height * 0.26), height: max(6, height * 0.26))
                        .shadow(color: tint.opacity(0.7), radius: 3)
                    Text(display)
                        .font(.system(size: fontSize, weight: .bold, design: .monospaced))
                        .foregroundColor(tint)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .padding(.horizontal, 9)
                .frame(width: width, height: height)
                .background(tint.opacity(theme.isLight ? 0.12 : 0.14))
                .clipShape(Capsule())
                .overlay(Capsule().stroke(tint.opacity(0.42), lineWidth: 0.9))

            case .solidPill:
                Text(display)
                    .font(.system(size: fontSize, weight: .bold))
                    .foregroundColor(tone.onSolidColor(theme: theme))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.horizontal, 10)
                    .frame(width: width, height: height)
                    .background(tint)
                    .clipShape(Capsule())

            case .iconPill:
                HStack(spacing: 5) {
                    Image(systemName: symbol.isEmpty ? "checkmark.circle.fill" : symbol)
                        .font(.system(size: max(9.5, height * 0.44), weight: .bold))
                        .foregroundColor(tint)
                    Text(display)
                        .font(.system(size: fontSize, weight: .semibold))
                        .foregroundColor(tint)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .padding(.horizontal, 9)
                .frame(width: width, height: height)
                .background(tint.opacity(theme.isLight ? 0.13 : 0.15))
                .clipShape(Capsule())
                .overlay(Capsule().stroke(tint.opacity(0.45), lineWidth: 0.9))

            case .outlinePill:
                Text(display)
                    .font(.system(size: fontSize, weight: .bold, design: .monospaced))
                    .foregroundColor(tint)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.horizontal, 10)
                    .frame(width: width, height: height)
                    .background(theme.card.opacity(0.55))
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(tint.opacity(0.70), lineWidth: 1.0))

            case .plainText:
                Text(display)
                    .font(.system(size: max(10, min(18, height * 0.54)), weight: .bold))
                    .foregroundColor(tone == .neutral ? theme.primaryText : tint)
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                    .frame(width: width, height: height)
            }
        }
    }
}

// MARK: - Unified Canvas Piece Dispatcher (Frame / Icon / Badge)

struct CanvasPieceBodyView: View {
    let piece: CanvasPiece
    let theme: StudioThemePack
    let globalRadius: Double
    let globalBorder: StudioBorderStyle
    let globalSurface: StudioSurfaceStyle

    var body: some View {
        switch piece.pieceType {
        case .frame:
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
        case .icon:
            PureIconPieceView(
                symbol: piece.iconSymbol,
                theme: theme,
                width: CGFloat(piece.width),
                height: CGFloat(piece.height),
                tone: piece.semanticTone
            )
        case .badge:
            PureBadgePieceView(
                text: piece.badgeText,
                style: piece.badgeStyle,
                symbol: piece.iconSymbol,
                tone: piece.semanticTone,
                theme: theme,
                width: CGFloat(piece.width),
                height: CGFloat(piece.height)
            )
        }
    }
}

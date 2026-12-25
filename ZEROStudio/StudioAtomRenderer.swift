import SwiftUI

// MARK: - iOS 16+ Native Flow-Wrap Layout Supporting Auto / Third / Half / Full Width Spans

struct StudioAtomSpanKey: LayoutValueKey {
    static let defaultValue: StudioAtomWidthMode = .auto
}

struct StudioWrapFlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxW = max(120, proposal.width ?? 300)
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowH: CGFloat = 0

        for sub in subviews {
            let span = sub[StudioAtomSpanKey.self]
            let subSize = measuredSize(for: sub, span: span, maxW: maxW)

            if span == .full {
                if x > 0 {
                    y += rowH + spacing
                    x = 0
                    rowH = 0
                }
                y += subSize.height + spacing
                continue
            }

            if x > 0 && x + subSize.width > maxW + 0.5 {
                y += rowH + spacing
                x = 0
                rowH = 0
            }
            x += subSize.width + spacing
            rowH = max(rowH, subSize.height)
        }

        let totalH = x > 0 ? (y + rowH) : max(0, y - spacing)
        return CGSize(width: maxW, height: totalH)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let maxW = max(120, bounds.width)
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowH: CGFloat = 0

        for sub in subviews {
            let span = sub[StudioAtomSpanKey.self]
            let subSize = measuredSize(for: sub, span: span, maxW: maxW)

            if span == .full {
                if x > 0 {
                    y += rowH + spacing
                    x = 0
                    rowH = 0
                }
                sub.place(
                    at: CGPoint(x: bounds.minX, y: bounds.minY + y),
                    anchor: .topLeading,
                    proposal: ProposedViewSize(width: maxW, height: subSize.height)
                )
                y += subSize.height + spacing
                continue
            }

            if x > 0 && x + subSize.width > maxW + 0.5 {
                y += rowH + spacing
                x = 0
                rowH = 0
            }

            sub.place(
                at: CGPoint(x: bounds.minX + x, y: bounds.minY + y),
                anchor: .topLeading,
                proposal: ProposedViewSize(width: subSize.width, height: subSize.height)
            )
            x += subSize.width + spacing
            rowH = max(rowH, subSize.height)
        }
    }

    private func measuredSize(for sub: LayoutSubview, span: StudioAtomWidthMode, maxW: CGFloat) -> CGSize {
        switch span {
        case .full:
            let s = sub.sizeThatFits(ProposedViewSize(width: maxW, height: nil))
            return CGSize(width: maxW, height: s.height)
        case .half:
            let w = max(44, (maxW - spacing) / 2.0)
            let s = sub.sizeThatFits(ProposedViewSize(width: w, height: nil))
            return CGSize(width: w, height: s.height)
        case .third:
            let w = max(36, (maxW - spacing * 2.0) / 3.0)
            let s = sub.sizeThatFits(ProposedViewSize(width: w, height: nil))
            return CGSize(width: w, height: s.height)
        case .auto:
            let s = sub.sizeThatFits(ProposedViewSize(width: maxW, height: nil))
            return CGSize(width: min(maxW, s.width), height: s.height)
        }
    }
}

// MARK: - Renderer for All 36 Individual Small Sub-Components

struct StudioAtomView: View {
    let atom: StudioChildAtom
    let theme: StudioThemePack
    let globalRadius: Double
    let globalBorder: StudioBorderStyle
    let globalSurface: StudioSurfaceStyle
    var isPreviewCard: Bool = false

    private var r: CGFloat { CGFloat(atom.customRadius ?? min(globalRadius, 14)) }
    private var b: StudioBorderStyle { atom.customBorder ?? globalBorder }
    private var s: StudioSurfaceStyle { atom.customSurface ?? globalSurface }
    private var f: CGFloat { atom.sizeScale.factor }
    private var expandsH: Bool { !isPreviewCard && atom.widthMode != .auto }

    private var accentOn: Bool { atom.accentHighlight }
    private var lbl: String { atom.customLabel.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var ico: String { atom.customIcon.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        Group {
            switch atom.kind {

            // ===== 1. NHÃN & TRẠNG THÁI (6) =====
            case .pillSingle:
                StudioSurfaceShell(theme: theme, radius: 999, border: b, surface: s, isAccentFilled: accentOn, isPill: true) {
                    if !lbl.isEmpty {
                        Text(lbl)
                            .font(.system(size: 11 * f, weight: .semibold))
                            .foregroundColor(accentOn ? .black : .white)
                            .lineLimit(1)
                            .padding(.horizontal, 12)
                    } else {
                        Capsule()
                            .fill((accentOn ? Color.black : theme.mutedText).opacity(0.28))
                            .frame(width: 44 * f, height: 5)
                            .padding(.horizontal, 12)
                    }
                }
                .frame(minWidth: 74 * f, maxWidth: expandsH ? .infinity : nil)
                .frame(height: 28 * f)

            case .statusDotPill:
                StudioSurfaceShell(theme: theme, radius: 999, border: b, surface: s, isSunkenField: true, isPill: true) {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(accentOn ? theme.accent : theme.second)
                            .frame(width: 7 * f, height: 7 * f)
                            .shadow(color: (accentOn ? theme.accent : theme.second).opacity(0.75), radius: 4)
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(.system(size: 10.5 * f, weight: .bold, design: .monospaced))
                                .foregroundColor(.white)
                                .lineLimit(1)
                        } else {
                            Capsule()
                                .fill(theme.second.opacity(0.45))
                                .frame(width: 46 * f, height: 5)
                        }
                    }
                    .padding(.horizontal, 10)
                }
                .frame(minWidth: 82 * f, maxWidth: expandsH ? .infinity : nil)
                .frame(height: 28 * f)

            case .vipBadge:
                StudioSurfaceShell(theme: theme, radius: max(6, r * 0.55), border: b, surface: s, isSunkenField: true) {
                    HStack(spacing: 5) {
                        Image(systemName: ico.isEmpty ? "crown.fill" : ico)
                            .font(.system(size: 10 * f, weight: .bold))
                            .foregroundColor(theme.accent)
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(.system(size: 10.5 * f, weight: .bold, design: .monospaced))
                                .foregroundColor(theme.accent)
                                .lineLimit(1)
                        } else {
                            Capsule()
                                .fill(theme.accent.opacity(0.55))
                                .frame(width: 34 * f, height: 5)
                        }
                    }
                    .padding(.horizontal, 9)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: max(6, r * 0.55), style: .continuous)
                        .stroke(theme.accent.opacity(0.65), lineWidth: 1)
                )
                .frame(minWidth: 74 * f, maxWidth: expandsH ? .infinity : nil)
                .frame(height: 28 * f)

            case .tagCompact:
                StudioSurfaceShell(theme: theme, radius: max(6, r * 0.5), border: b, surface: s, isSunkenField: true) {
                    HStack(spacing: 5) {
                        if !ico.isEmpty {
                            Image(systemName: ico)
                                .font(.system(size: 9.5 * f, weight: .semibold))
                                .foregroundColor(theme.accent)
                        }
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(.system(size: 10 * f, weight: .medium, design: .monospaced))
                                .foregroundColor(theme.mutedText)
                                .lineLimit(1)
                        } else {
                            Capsule()
                                .fill(theme.mutedText.opacity(0.35))
                                .frame(width: 40 * f, height: 4.5)
                        }
                    }
                    .padding(.horizontal, 9)
                }
                .frame(minWidth: 66 * f, maxWidth: expandsH ? .infinity : nil)
                .frame(height: 26 * f)

            case .countBubble:
                StudioSurfaceShell(theme: theme, radius: 999, border: b, surface: s, isAccentFilled: accentOn, isPill: true) {
                    Text(lbl.isEmpty ? "0" : lbl)
                        .font(.system(size: 11 * f, weight: .bold, design: .monospaced))
                        .foregroundColor(accentOn ? .black : theme.accent)
                        .padding(.horizontal, 9)
                }
                .frame(minWidth: 34 * f, maxWidth: expandsH ? .infinity : nil)
                .frame(height: 26 * f)

            case .livePulseDot:
                StudioSurfaceShell(theme: theme, radius: 999, border: b, surface: s, isSunkenField: true, isCircle: true) {
                    Circle()
                        .fill(accentOn ? theme.accent : theme.second)
                        .frame(width: 9 * f, height: 9 * f)
                        .shadow(color: (accentOn ? theme.accent : theme.second).opacity(0.85), radius: 5)
                }
                .frame(width: 28 * f, height: 28 * f)

            // ===== 2. ICON & HÌNH KHỐI (6) =====
            case .iconBoxSmall:
                StudioSurfaceShell(theme: theme, radius: max(6, r * 0.72), border: b, surface: s, isAccentFilled: accentOn, isSunkenField: !accentOn) {
                    Image(systemName: ico.isEmpty ? "bolt.fill" : ico)
                        .font(.system(size: 14 * f, weight: .semibold))
                        .foregroundColor(accentOn ? .black : theme.accent)
                }
                .frame(width: expandsH ? nil : 38 * f, height: 38 * f)
                .frame(maxWidth: expandsH ? .infinity : nil)

            case .iconBoxLarge:
                StudioSurfaceShell(theme: theme, radius: max(8, r * 0.88), border: b, surface: s, isAccentFilled: accentOn, isSunkenField: !accentOn) {
                    Image(systemName: ico.isEmpty ? "sparkles" : ico)
                        .font(.system(size: 20 * f, weight: .semibold))
                        .foregroundColor(accentOn ? .black : theme.accent)
                }
                .frame(width: expandsH ? nil : 52 * f, height: 52 * f)
                .frame(maxWidth: expandsH ? .infinity : nil)

            case .iconCircle:
                StudioSurfaceShell(theme: theme, radius: 999, border: b, surface: s, isAccentFilled: accentOn, isCircle: true) {
                    Image(systemName: ico.isEmpty ? "gearshape.fill" : ico)
                        .font(.system(size: 14 * f, weight: .semibold))
                        .foregroundColor(accentOn ? .black : theme.mutedText)
                }
                .frame(width: 40 * f, height: 40 * f)

            case .avatarSmall:
                StudioSurfaceShell(theme: theme, radius: 999, border: b, surface: s, isSunkenField: true, isCircle: true) {
                    Circle()
                        .stroke(theme.accent.opacity(0.40), lineWidth: 1)
                        .padding(4)
                }
                .frame(width: 36 * f, height: 36 * f)

            case .avatarLarge:
                StudioSurfaceShell(theme: theme, radius: 999, border: b, surface: s, isSunkenField: true, isCircle: true) {
                    Circle()
                        .stroke(theme.accent.opacity(0.45), lineWidth: 1.2)
                        .padding(6)
                }
                .frame(width: 54 * f, height: 54 * f)

            case .qrMiniBox:
                StudioSurfaceShell(theme: theme, radius: max(8, r * 0.8), border: b, surface: s, isSunkenField: true) {
                    Image(systemName: ico.isEmpty ? "qrcode" : ico)
                        .font(.system(size: 26 * f, weight: .light))
                        .foregroundColor(theme.mutedText.opacity(0.45))
                }
                .frame(width: expandsH ? nil : 66 * f, height: 66 * f)
                .frame(maxWidth: expandsH ? .infinity : nil)

            // ===== 3. NÚT & CÔNG TẮC (6) =====
            case .btnPrimaryMini:
                StudioSurfaceShell(theme: theme, radius: max(8, r * 0.78), border: b, surface: s, isAccentFilled: true) {
                    HStack(spacing: 5) {
                        if !ico.isEmpty {
                            Image(systemName: ico)
                                .font(.system(size: 11 * f, weight: .bold))
                                .foregroundColor(.black)
                        }
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(.system(size: 12 * f, weight: .bold))
                                .foregroundColor(.black)
                                .lineLimit(1)
                        } else {
                            Capsule()
                                .fill(Color.black.opacity(0.32))
                                .frame(width: 48 * f, height: 6)
                        }
                    }
                    .padding(.horizontal, 14)
                }
                .frame(minWidth: 94 * f, maxWidth: expandsH ? .infinity : nil)
                .frame(height: 36 * f)

            case .btnSecondaryMini:
                StudioSurfaceShell(theme: theme, radius: max(8, r * 0.78), border: b, surface: s, isSunkenField: true) {
                    HStack(spacing: 5) {
                        if !ico.isEmpty {
                            Image(systemName: ico)
                                .font(.system(size: 11 * f, weight: .semibold))
                                .foregroundColor(.white)
                        }
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(.system(size: 12 * f, weight: .semibold))
                                .foregroundColor(.white)
                                .lineLimit(1)
                        } else {
                            Capsule()
                                .fill(theme.mutedText.opacity(0.38))
                                .frame(width: 42 * f, height: 5.5)
                        }
                    }
                    .padding(.horizontal, 14)
                }
                .frame(minWidth: 84 * f, maxWidth: expandsH ? .infinity : nil)
                .frame(height: 36 * f)

            case .btnWidePrimary:
                StudioSurfaceShell(theme: theme, radius: max(10, r * 0.85), border: b, surface: s, isAccentFilled: true) {
                    HStack(spacing: 6) {
                        if !ico.isEmpty {
                            Image(systemName: ico)
                                .font(.system(size: 12.5 * f, weight: .bold))
                                .foregroundColor(.black)
                        }
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(.system(size: 13 * f, weight: .bold))
                                .foregroundColor(.black)
                                .lineLimit(1)
                        } else {
                            Capsule()
                                .fill(Color.black.opacity(0.32))
                                .frame(width: 72 * f, height: 6)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 42 * f)

            case .btnWideOutline:
                StudioSurfaceShell(theme: theme, radius: max(10, r * 0.85), border: b, surface: .outline) {
                    HStack(spacing: 6) {
                        if !ico.isEmpty {
                            Image(systemName: ico)
                                .font(.system(size: 12 * f, weight: .semibold))
                                .foregroundColor(theme.accent)
                        }
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(.system(size: 12.5 * f, weight: .semibold))
                                .foregroundColor(.white)
                                .lineLimit(1)
                        } else {
                            Capsule()
                                .fill(theme.mutedText.opacity(0.35))
                                .frame(width: 66 * f, height: 5.5)
                        }
                    }
                }
                .overlay(
                    RoundedRectangle(cornerRadius: max(10, r * 0.85), style: .continuous)
                        .stroke(accentOn ? theme.accent : theme.border, lineWidth: 1.1)
                )
                .frame(maxWidth: .infinity)
                .frame(height: 40 * f)

            case .switchToggle:
                let on = atom.isToggledOn
                ZStack(alignment: on ? .trailing : .leading) {
                    Capsule()
                        .fill(on ? (accentOn ? theme.accent : theme.second) : theme.sunken)
                        .overlay(Capsule().stroke(on ? Color.clear : theme.border, lineWidth: 1))
                        .frame(width: 48 * f, height: 28 * f)
                    Circle()
                        .fill(on ? Color.black : theme.mutedText)
                        .frame(width: 22 * f, height: 22 * f)
                        .padding(3)
                }
                .frame(maxWidth: expandsH ? .infinity : nil, alignment: .trailing)

            case .stepperCounter:
                StudioSurfaceShell(theme: theme, radius: max(8, r * 0.7), border: b, surface: s, isSunkenField: true) {
                    HStack(spacing: 10) {
                        Image(systemName: "minus")
                            .font(.system(size: 10 * f, weight: .bold))
                            .foregroundColor(theme.mutedText)
                        Rectangle()
                            .fill(theme.border)
                            .frame(width: 1, height: 14 * f)
                        Image(systemName: "plus")
                            .font(.system(size: 10 * f, weight: .bold))
                            .foregroundColor(theme.accent)
                    }
                    .padding(.horizontal, 12)
                }
                .frame(minWidth: 78 * f, maxWidth: expandsH ? .infinity : nil)
                .frame(height: 32 * f)

            // ===== 4. CHỈ SỐ & CHỮ (6) =====
            case .metricHeroSlot:
                StudioSurfaceShell(theme: theme, radius: max(8, r * 0.75), border: b, surface: s, isSunkenField: true) {
                    VStack(alignment: .leading, spacing: 6) {
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(.system(size: 20 * f, weight: .bold, design: .monospaced))
                                .foregroundColor(accentOn ? theme.accent : .white)
                                .lineLimit(1)
                        } else {
                            Capsule()
                                .fill(theme.mutedText.opacity(0.28))
                                .frame(width: 72 * f, height: 6)
                            Capsule()
                                .fill((accentOn ? theme.accent : Color.white).opacity(0.75))
                                .frame(width: 146 * f, height: 14 * f)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 12)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 54 * f)

            case .metricTile:
                StudioSurfaceShell(theme: theme, radius: max(8, r * 0.8), border: b, surface: s, isSunkenField: true) {
                    VStack(alignment: .leading, spacing: 7) {
                        Capsule()
                            .fill(theme.mutedText.opacity(0.32))
                            .frame(width: 42 * f, height: 5)
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(.system(size: 15 * f, weight: .bold, design: .monospaced))
                                .foregroundColor(accentOn ? theme.accent : .white)
                                .lineLimit(1)
                        } else {
                            Capsule()
                                .fill((accentOn ? theme.accent : Color.white).opacity(0.70))
                                .frame(width: 64 * f, height: 10 * f)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(10)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 58 * f)

            case .titleBarSlot:
                Group {
                    if !lbl.isEmpty {
                        Text(lbl)
                            .font(.system(size: 15 * f, weight: .bold))
                            .foregroundColor(accentOn ? theme.accent : .white)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    } else {
                        HStack {
                            Capsule()
                                .fill((accentOn ? theme.accent : Color.white).opacity(0.65))
                                .frame(width: 118 * f, height: 9 * f)
                            Spacer()
                        }
                    }
                }
                .frame(height: 22 * f)

            case .subtitleSlot:
                VStack(alignment: .leading, spacing: 5) {
                    if !lbl.isEmpty {
                        Text(lbl)
                            .font(.system(size: 12 * f))
                            .foregroundColor(theme.mutedText)
                            .lineLimit(2)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    } else {
                        Capsule().fill(theme.mutedText.opacity(0.32)).frame(width: 150 * f, height: 5.5)
                        Capsule().fill(theme.mutedText.opacity(0.20)).frame(width: 104 * f, height: 5.5)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .frame(minHeight: 22 * f)

            case .kvRowSlot:
                StudioSurfaceShell(theme: theme, radius: max(6, r * 0.65), border: b, surface: s, isSunkenField: true) {
                    HStack {
                        Capsule()
                            .fill(theme.mutedText.opacity(0.35))
                            .frame(width: 58 * f, height: 6)
                        Spacer()
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(.system(size: 11.5 * f, weight: .bold, design: .monospaced))
                                .foregroundColor(accentOn ? theme.accent : .white)
                        } else {
                            Capsule()
                                .fill((accentOn ? theme.accent : Color.white).opacity(0.65))
                                .frame(width: 48 * f, height: 6.5)
                        }
                    }
                    .padding(.horizontal, 11)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 34 * f)

            case .sparkChartMini:
                StudioSurfaceShell(theme: theme, radius: max(8, r * 0.75), border: b, surface: s, isSunkenField: true) {
                    let bars: [CGFloat] = [0.35, 0.58, 0.42, 0.78, 0.64, 0.92, 0.70]
                    HStack(alignment: .bottom, spacing: 6) {
                        ForEach(Array(bars.enumerated()), id: \.offset) { idx, ratio in
                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                .fill(idx == 5 ? theme.accent : theme.accent.opacity(0.26))
                                .frame(maxWidth: .infinity)
                                .frame(height: max(8, (36 * f) * ratio))
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 54 * f)

            // ===== 5. Ô NHẬP & TIẾN ĐỘ (6) =====
            case .inputMini:
                StudioSurfaceShell(theme: theme, radius: max(8, r * 0.72), border: b, surface: s, isSunkenField: true) {
                    HStack {
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(.system(size: 12 * f))
                                .foregroundColor(theme.mutedText)
                                .lineLimit(1)
                        } else {
                            Capsule()
                                .fill(theme.mutedText.opacity(0.28))
                                .frame(width: 78 * f, height: 5.5)
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 12)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 38 * f)

            case .searchMini:
                StudioSurfaceShell(theme: theme, radius: 999, border: b, surface: s, isSunkenField: true, isPill: true) {
                    HStack(spacing: 7) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 11.5 * f, weight: .semibold))
                            .foregroundColor(theme.mutedText)
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(.system(size: 12 * f))
                                .foregroundColor(theme.mutedText)
                                .lineLimit(1)
                        } else {
                            Capsule()
                                .fill(theme.mutedText.opacity(0.28))
                                .frame(width: 68 * f, height: 5.5)
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 12)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 36 * f)

            case .dropdownMini:
                StudioSurfaceShell(theme: theme, radius: max(8, r * 0.72), border: b, surface: s, isSunkenField: true) {
                    HStack {
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(.system(size: 12 * f, weight: .medium))
                                .foregroundColor(.white)
                                .lineLimit(1)
                        } else {
                            Capsule()
                                .fill(theme.mutedText.opacity(0.35))
                                .frame(width: 74 * f, height: 5.5)
                        }
                        Spacer()
                        Image(systemName: "chevron.down")
                            .font(.system(size: 10 * f, weight: .bold))
                            .foregroundColor(theme.accent)
                    }
                    .padding(.horizontal, 12)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 38 * f)

            case .progressThin:
                GeometryReader { g in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(theme.sunken)
                            .overlay(Capsule().stroke(theme.border.opacity(0.6), lineWidth: 0.7))
                            .frame(height: 8 * f)
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [theme.accent, theme.second],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: max(18, g.size.width * 0.64), height: 8 * f)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 18 * f)

            case .sliderBarMini:
                GeometryReader { g in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(theme.sunken)
                            .frame(height: 5 * f)
                        Capsule()
                            .fill(theme.accent)
                            .frame(width: max(18, g.size.width * 0.52), height: 5 * f)
                        Circle()
                            .fill(Color.white)
                            .frame(width: 16 * f, height: 16 * f)
                            .shadow(color: theme.accent.opacity(0.55), radius: 4)
                            .offset(x: max(10, g.size.width * 0.52 - 8 * f))
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 24 * f)

            case .codeCopySlot:
                StudioSurfaceShell(theme: theme, radius: max(8, r * 0.72), border: b, surface: s, isSunkenField: true) {
                    HStack(spacing: 8) {
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(.system(size: 11.5 * f, weight: .semibold, design: .monospaced))
                                .foregroundColor(.white)
                                .lineLimit(1)
                        } else {
                            Capsule()
                                .fill(theme.mutedText.opacity(0.42))
                                .frame(width: 96 * f, height: 6)
                        }
                        Spacer()
                        Image(systemName: "doc.on.doc")
                            .font(.system(size: 11 * f, weight: .semibold))
                            .foregroundColor(theme.accent)
                    }
                    .padding(.horizontal, 12)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 36 * f)

            // ===== 6. Ô CON & NGĂN CÁCH (6) =====
            case .subCardBox:
                StudioSurfaceShell(theme: theme, radius: max(8, r * 0.85), border: b, surface: s, isSunkenField: true) {
                    EmptyView()
                }
                .frame(maxWidth: .infinity)
                .frame(height: 62 * f)

            case .subSquareTile:
                StudioSurfaceShell(theme: theme, radius: max(8, r * 0.85), border: b, surface: s, isSunkenField: true) {
                    VStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .fill(theme.card)
                            .overlay(RoundedRectangle(cornerRadius: 7, style: .continuous).stroke(theme.border.opacity(0.7), lineWidth: 0.8))
                            .frame(width: 24 * f, height: 24 * f)
                        Spacer()
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(10)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 76 * f)

            case .dividerLine:
                Rectangle()
                    .fill(accentOn ? theme.accent.opacity(0.55) : theme.border.opacity(0.85))
                    .frame(maxWidth: .infinity)
                    .frame(height: 1)
                    .padding(.vertical, 6)

            case .spacerGap:
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .stroke(isPreviewCard ? theme.border : Color.clear, style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                    .frame(maxWidth: .infinity)
                    .frame(height: 18 * f)

            case .chevronRowMini:
                StudioSurfaceShell(theme: theme, radius: max(8, r * 0.72), border: b, surface: s, isSunkenField: true) {
                    HStack(spacing: 9) {
                        Circle()
                            .fill(accentOn ? theme.accent : theme.mutedText.opacity(0.45))
                            .frame(width: 7, height: 7)
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(.system(size: 12 * f, weight: .medium))
                                .foregroundColor(.white)
                                .lineLimit(1)
                        } else {
                            Capsule()
                                .fill(theme.mutedText.opacity(0.38))
                                .frame(width: 86 * f, height: 6)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 10.5 * f, weight: .semibold))
                            .foregroundColor(theme.mutedText)
                    }
                    .padding(.horizontal, 12)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 38 * f)

            case .alertStripMini:
                StudioSurfaceShell(theme: theme, radius: max(8, r * 0.7), border: b, surface: s, isSunkenField: true) {
                    HStack(spacing: 10) {
                        Capsule()
                            .fill(accentOn ? theme.accent : theme.second)
                            .frame(width: 3.5, height: 20 * f)
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(.system(size: 11.5 * f, weight: .medium))
                                .foregroundColor(.white)
                                .lineLimit(1)
                        } else {
                            Capsule()
                                .fill(theme.mutedText.opacity(0.38))
                                .frame(width: 108 * f, height: 5.5)
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 10)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 36 * f)
            }
        }
    }
}

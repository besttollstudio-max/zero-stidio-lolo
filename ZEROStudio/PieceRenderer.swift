import SwiftUI

// MARK: - Live Motion Modifiers

struct StudioSpinModifier: ViewModifier {
    let active: Bool
    @State private var spinning: Bool = false

    func body(content: Content) -> some View {
        content
            .rotationEffect(.degrees(active && spinning ? 360 : 0))
            .animation(
                active ? .linear(duration: 1.1).repeatForever(autoreverses: false) : .default,
                value: spinning
            )
            .onAppear { if active { spinning = true } }
            .onChange(of: active) { on in spinning = on }
    }
}

struct StudioPulseModifier: ViewModifier {
    let active: Bool
    @State private var pulsing: Bool = false

    func body(content: Content) -> some View {
        content
            .scaleEffect(active && pulsing ? 1.16 : 0.92)
            .opacity(active && pulsing ? 1.0 : 0.55)
            .animation(
                active ? .easeInOut(duration: 1.0).repeatForever(autoreverses: true) : .default,
                value: pulsing
            )
            .onAppear { if active { pulsing = true } }
            .onChange(of: active) { on in pulsing = on }
    }
}

private struct LiveClockLabel: View {
    let live: Bool
    private static let fmt: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "HH:mm:ss"
        return df
    }()

    var body: some View {
        if live {
            TimelineView(.periodic(from: .now, by: 1.0)) { ctx in
                Text(Self.fmt.string(from: ctx.date))
                    .foregroundColor(ZeroTheme.textPrimary)
                    .monospacedDigit()
            }
        } else {
            Text("21:20:45")
                .foregroundColor(ZeroTheme.textPrimary)
                .monospacedDigit()
        }
    }
}

private struct AnimatedProgressBar: View {
    let color: Color
    let animate: Bool
    @State private var ratio: CGFloat = 0.72

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(ZeroTheme.bgOuter)
                Capsule()
                    .fill(color)
                    .frame(width: max(8, geo.size.width * (animate ? ratio : 0.76)))
            }
        }
        .frame(height: 6)
        .onAppear {
            guard animate else { return }
            ratio = 0.22
            withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                ratio = 0.94
            }
        }
    }
}

// MARK: - 15 EXACT ZERO ADMIN FRAMES RENDERER


// MARK: - Clean ZERO Frame Shell (Supports 100% Edge-to-Edge Dock & Hide Border)

private struct StudioFrameShellModifier: ViewModifier {
    let radius: CGFloat
    let edgeDock: StudioEdgeDock
    let hideBorder: Bool
    let fill: Color
    let border: Color

    private var effectiveRadius: CGFloat {
        edgeDock == .full ? 0 : radius
    }

    private var clipShape: StudioCornerRoundedShape {
        StudioCornerRoundedShape(radius: effectiveRadius, corners: edgeDock.uiRectCorners)
    }

    func body(content: Content) -> some View {
        content
            .background(fill)
            .clipShape(clipShape)
            .overlay(
                clipShape.strokeBorder(hideBorder ? Color.clear : border, lineWidth: 1)
            )
    }
}

struct PureFramePieceView: View {
    let piece: CanvasPiece
    var overrideWidth: CGFloat? = nil
    var overrideHeight: CGFloat? = nil
    var isPreviewMode: Bool = false
    var isExpanded: Bool = false
    var highlightedSlotId: String? = nil
    var selectedChip: Int = 0
    var liquidPreviewPulse: Bool = false
    var inputText: String = ""
    var onToggleExpand: (() -> Void)? = nil
    var onToggleSwitch: (() -> Void)? = nil
    var onSelectChip: ((Int) -> Void)? = nil
    var onCommitLiquidTab: ((Int) -> Void)? = nil
    var liquidShakeTrigger: Int = 0
    var liquidErrorFlash: Bool = false
    var tabFeedbackSeq: [String: Int] = [:]
    var tabToggledKeys: Set<String> = []
    var tabCounters: [String: Int] = [:]
    var onChangeInput: ((String) -> Void)? = nil

    private var w: CGFloat { overrideWidth ?? CGFloat(piece.width) }
    private var h: CGFloat { overrideHeight ?? CGFloat(piece.height) }
    private var r: CGFloat { CGFloat(piece.cornerRadius) }
    private var accent: Color { piece.effectiveAccentColor }
    private var softBg: Color { piece.effectiveSoftBgColor }
    private var customBorderActive: Bool { piece.applyColorToBorder || piece.useCustomColor }

    private func resolvedFill(_ base: Color) -> Color {
        if piece.hideBackground { return Color.clear }
        return piece.effectiveFillColor ?? base
    }

    private func resolvedBorder(_ base: Color, expandedBoost: Bool = false) -> Color {
        if customBorderActive {
            return expandedBoost ? accent : accent.opacity(0.86)
        }
        return base
    }
    private var title: String { piece.titleText.isEmpty ? piece.frameKind.defaultTitleText : piece.titleText }
    private var sub: String { piece.subText }

    private var resolvedSlots: [StudioFrameTextSlot] {
        piece.resolvedSmartSlots
    }

    private func slot(by id: String) -> StudioFrameTextSlot? {
        resolvedSlots.first(where: { $0.id == id })
    }

    private func resolvedSlotColor(_ sl: StudioFrameTextSlot?, fallback: Color) -> Color {
        if let custom = sl?.customTone {
            return custom.color
        }
        return fallback
    }

    private var hasCleanTypedLines: Bool {
        guard piece.isCleanEmptyFrame else { return false }
        return resolvedSlots.contains { !$0.isHidden && !$0.value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }

    @ViewBuilder
    private func cleanEmptyLinesView(alignment: Alignment = .leading) -> some View {
        let lines = resolvedSlots.filter { !$0.isHidden && !$0.value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        if !lines.isEmpty {
            VStack(alignment: alignment == .center ? .center : .leading, spacing: 3) {
                ForEach(lines) { sl in
                    let isHi = (highlightedSlotId == sl.id)
                    Text(sl.value)
                        .font(.system(size: CGFloat(max(8, min(32, sl.fontSize))), weight: sl.isBold ? .bold : .regular, design: .monospaced))
                        .foregroundColor(sl.customTone?.color ?? ZeroTheme.textWhite)
                        .lineLimit(2)
                        .padding(.horizontal, isHi ? 5.5 : 0)
                        .padding(.vertical, isHi ? 2 : 0)
                        .background(isHi ? ZeroTheme.badgeCyanBg.opacity(0.92) : Color.clear)
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .stroke(isHi ? ZeroTheme.cyan : Color.clear, lineWidth: 1.15)
                        )
                }
            }
        }
    }

    @ViewBuilder
    private func smartTextView(_ id: String, fallback: String, fallbackColor: Color, fallbackSize: CGFloat, fallbackBold: Bool, lines: Int = 1) -> some View {
        let sl = slot(by: id)
        if !(sl?.isHidden ?? false) {
            let txt = sl?.value ?? fallback
            let col = resolvedSlotColor(sl, fallback: fallbackColor)
            let sz = CGFloat(max(8, min(30, sl?.fontSize ?? Double(fallbackSize))))
            let bld = sl?.isBold ?? fallbackBold
            let isHi = (highlightedSlotId == id)

            if !txt.isEmpty {
                Group {
                    if txt == "LIVE_CLOCK" {
                        LiveClockLabel(live: isPreviewMode)
                            .font(.system(size: sz, weight: bld ? .bold : .regular, design: .monospaced))
                            .foregroundColor(col)
                    } else {
                        Text(txt)
                            .font(.system(size: sz, weight: bld ? .bold : .regular, design: .monospaced))
                            .foregroundColor(col)
                    }
                }
                .lineLimit(lines)
                .minimumScaleFactor(0.75)
                .padding(.horizontal, isHi ? 5.5 : 0)
                .padding(.vertical, isHi ? 2 : 0)
                .background(isHi ? ZeroTheme.badgeCyanBg.opacity(0.92) : Color.clear)
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .stroke(isHi ? ZeroTheme.cyan : Color.clear, lineWidth: 1.15)
                )
            }
        }
    }

    @ViewBuilder
    private func smartDotView(size: CGFloat, livePulseDefault: Bool) -> some View {
        let sl = slot(by: "dot")
        let visible = piece.showStatusDot && !(sl?.isHidden ?? false)
        if visible {
            let dotCol = resolvedSlotColor(sl, fallback: accent)
            let pulse = sl?.pulseDot ?? livePulseDefault
            let isHi = (highlightedSlotId == "dot")
            LivePulseDot(color: dotCol, size: size, active: isPreviewMode && pulse)
                .padding(isHi ? 4 : 0)
                .background(isHi ? ZeroTheme.badgeGreenBg.opacity(0.92) : Color.clear)
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .stroke(isHi ? ZeroTheme.green : Color.clear, lineWidth: 1.15)
                )
        }
    }

    @ViewBuilder
    private func smartSubRowView(fallbackColor: Color, fallbackSize: CGFloat, lines: Int = 1) -> some View {
        let multiSubs = resolvedSlots.filter { $0.id.hasPrefix("sub_") && !$0.isHidden && !$0.value.isEmpty }
        if !multiSubs.isEmpty {
            HStack(spacing: 4) {
                ForEach(Array(multiSubs.enumerated()), id: \.element.id) { idx, sl in
                    if idx > 0 && piece.showBulletSep {
                        Text("·")
                            .font(.system(size: fallbackSize, design: .monospaced))
                            .foregroundColor(ZeroTheme.textMuted)
                    }
                    smartTextView(sl.id, fallback: sl.value, fallbackColor: fallbackColor, fallbackSize: fallbackSize, fallbackBold: sl.isBold, lines: 1)
                }
            }
        } else {
            smartTextView("sub", fallback: sub, fallbackColor: fallbackColor, fallbackSize: fallbackSize, fallbackBold: false, lines: lines)
        }
    }

    var body: some View {
        let emptyShell = piece.isCleanEmptyFrame

        Group {
            switch piece.frameKind {

            // 1. THANH TRẠNG THÁI 2 TẦNG (Tách thông minh 10 mục độc lập)
            case .statusStrip2Tier:
                VStack(spacing: 0) {
                    if emptyShell {
                        if hasCleanTypedLines {
                            cleanEmptyLinesView()
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    } else {
                        let rightIds = ["ver", "ping", "clock"]
                        let visibleRight = rightIds.compactMap { id -> StudioFrameTextSlot? in
                            guard let sl = slot(by: id), !sl.isHidden, !sl.value.isEmpty else { return nil }
                            return sl
                        }

                        HStack(spacing: 6) {
                            smartDotView(size: 7.5, livePulseDefault: piece.motionEffect == .pulse)
                            smartTextView("title", fallback: title, fallbackColor: accent, fallbackSize: 11.5, fallbackBold: true)
                            Spacer(minLength: 4)
                            if !visibleRight.isEmpty {
                                HStack(spacing: 4) {
                                    ForEach(Array(visibleRight.enumerated()), id: \.element.id) { idx, sl in
                                        if idx > 0 && piece.showBulletSep {
                                            Text("·")
                                                .font(.system(size: 10.5, design: .monospaced))
                                                .foregroundColor(ZeroTheme.textMuted)
                                        }
                                        smartTextView(sl.id, fallback: sl.value, fallbackColor: sl.defaultTone.color, fallbackSize: 10.5, fallbackBold: sl.isBold)
                                    }
                                }
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)

                        let statSlots = resolvedSlots.filter { $0.kind == .statPair && !$0.isHidden }
                        if !statSlots.isEmpty {
                            Rectangle().fill(ZeroTheme.hairline).frame(height: 1).padding(.horizontal, 10)

                            HStack(spacing: 0) {
                                ForEach(Array(statSlots.enumerated()), id: \.element.id) { idx, sl in
                                    if idx > 0 { statSep }
                                    miniStatSlot(sl)
                                }
                            }
                            .padding(.horizontal, 6)
                            .padding(.vertical, 7)
                        }

                        Capsule()
                            .fill(isExpanded ? ZeroTheme.cyan.opacity(0.75) : ZeroTheme.borderInner.opacity(0.6))
                            .frame(width: 30, height: 3)
                            .padding(.bottom, 6)
                    }
                    Spacer(minLength: 0)
                }
                .frame(width: w, height: h, alignment: .top)
                .modifier(StudioFrameShellModifier(radius: r, edgeDock: piece.edgeDock, hideBorder: piece.hideBorder, fill: resolvedFill(ZeroTheme.bgInner), border: isExpanded ? accent.opacity(customBorderActive ? 1.0 : 0.65) : resolvedBorder(ZeroTheme.borderInner.opacity(0.65))))

            // 2. THẺ CHỨA + TIÊU ĐỀ CON
            case .sectionContainer:
                VStack(spacing: 0) {
                    if emptyShell {
                        if hasCleanTypedLines {
                            cleanEmptyLinesView()
                                .padding(.horizontal, 13)
                                .padding(.top, 11)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    } else {
                        HStack(spacing: 8) {
                            smartTextView("title", fallback: title, fallbackColor: ZeroTheme.textMuted, fallbackSize: 11.8, fallbackBold: true)
                            Spacer(minLength: 4)
                            let hasSub = resolvedSlots.contains { ($0.id == "sub" || $0.id.hasPrefix("sub_")) && !$0.isHidden && !$0.value.isEmpty }
                            if hasSub {
                                HStack(spacing: 4) {
                                    Image(systemName: "arrow.clockwise")
                                        .font(.system(size: 10, weight: .semibold))
                                        .foregroundColor(ZeroTheme.textMuted)
                                    smartSubRowView(fallbackColor: ZeroTheme.textMuted, fallbackSize: 10.8)
                                }
                            }
                        }
                        .padding(.horizontal, 13)
                        .padding(.top, 11)
                        .padding(.bottom, 9)

                        Rectangle().fill(ZeroTheme.hairline).frame(height: 1).padding(.horizontal, 11)
                    }
                    Spacer(minLength: 0)
                }
                .frame(width: w, height: h)
                .modifier(StudioFrameShellModifier(radius: r, edgeDock: piece.edgeDock, hideBorder: piece.hideBorder, fill: resolvedFill(ZeroTheme.bgInner), border: resolvedBorder(ZeroTheme.borderInner.opacity(0.65))))

            // 3. ĐƯỜNG GẠCH NGĂN
            case .dividerLine:
                Group {
                    if h > w {
                        Rectangle()
                            .fill(piece.tone == .muted ? ZeroTheme.hairline : accent.opacity(0.7))
                            .frame(width: 1.2, height: h)
                    } else {
                        Rectangle()
                            .fill(piece.tone == .muted ? ZeroTheme.hairline : accent.opacity(0.7))
                            .frame(width: w, height: 1.2)
                    }
                }
                .frame(width: w, height: h)

            // 3B. THANH TÁC VỤ KÍNH LỎNG
            case .liquidTabBar:
                LiquidGlassTabBarView(
                    piece: piece,
                    width: w,
                    height: h,
                    cornerRadius: r,
                    isPreviewMode: isPreviewMode,
                    selectedIndex: selectedChip,
                    externalPulse: liquidPreviewPulse,
                    shakeTrigger: liquidShakeTrigger,
                    errorFlash: liquidErrorFlash,
                    tabFeedbackSeq: tabFeedbackSeq,
                    tabToggledKeys: tabToggledKeys,
                    tabCounters: tabCounters,
                    onSelect: onSelectChip,
                    onCommit: onCommitLiquidTab
                )

            // 4. DÒNG VẠCH MÀU BÊN TRÁI
            case .accentBarRow:
                HStack(spacing: 10) {
                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .fill(accent.opacity(0.88))
                        .frame(width: 2.5, height: max(16, min(24, h * 0.48)))

                    if emptyShell {
                        if hasCleanTypedLines {
                            cleanEmptyLinesView()
                        }
                        Spacer(minLength: 0)
                    } else {
                        smartTextView("title", fallback: title, fallbackColor: ZeroTheme.textPrimary, fallbackSize: 13, fallbackBold: false)
                        Spacer(minLength: 4)
                        smartSubRowView(fallbackColor: ZeroTheme.textMuted, fallbackSize: 11)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 10.5, weight: .semibold))
                            .foregroundColor(ZeroTheme.textMuted.opacity(0.85))
                    }
                }
                .padding(.horizontal, 11)
                .frame(width: w, height: h)
                .modifier(StudioFrameShellModifier(radius: r, edgeDock: piece.edgeDock, hideBorder: piece.hideBorder, fill: resolvedFill(ZeroTheme.bgInput), border: resolvedBorder(ZeroTheme.hairline)))

            // 5. DÒNG 2 TẦNG GỌN
            case .compactTwoTierRow:
                HStack(spacing: 9) {
                    if emptyShell {
                        if hasCleanTypedLines {
                            cleanEmptyLinesView()
                        }
                        Spacer(minLength: 0)
                    } else {
                        smartDotView(size: 7.5, livePulseDefault: false)

                        VStack(alignment: .leading, spacing: 3) {
                            smartTextView("title", fallback: title, fallbackColor: piece.isToggledOn ? ZeroTheme.textWhite : ZeroTheme.textMuted, fallbackSize: 12.2, fallbackBold: true)
                            smartSubRowView(fallbackColor: ZeroTheme.gold, fallbackSize: 10.5)
                        }

                        Spacer(minLength: 4)

                        let pillLabel = Text(piece.isToggledOn ? "BẬT" : "TẮT")
                            .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                            .foregroundColor(piece.isToggledOn ? ZeroTheme.green : ZeroTheme.textMuted)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(piece.isToggledOn ? ZeroTheme.badgeGreenBg : ZeroTheme.bgBtnMuted)
                            .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))

                        if isPreviewMode && !piece.isDisabled, let onSw = onToggleSwitch {
                            Button(action: onSw) { pillLabel }.buttonStyle(ZeroScaleButtonStyle())
                        } else {
                            pillLabel
                        }
                    }
                }
                .padding(.horizontal, 11)
                .frame(width: w, height: h)
                .modifier(StudioFrameShellModifier(radius: r, edgeDock: piece.edgeDock, hideBorder: piece.hideBorder, fill: resolvedFill(ZeroTheme.bgInput), border: resolvedBorder(ZeroTheme.hairline)))

            // 6. DÒNG XỔ MỞ RỘNG (ACCORDION)
            case .accordionRow:
                let open = isPreviewMode && isExpanded && piece.touchMode != .expand
                let boxH = open ? max(h + 92, 146) : h
                VStack(spacing: 0) {
                    let headerContent = HStack(spacing: 8) {
                        if emptyShell {
                            if hasCleanTypedLines {
                                cleanEmptyLinesView()
                            }
                            Spacer(minLength: 0)
                        } else {
                            Circle()
                                .fill(accent)
                                .frame(width: 8, height: 8)
                            smartTextView("title", fallback: title, fallbackColor: ZeroTheme.textWhite, fallbackSize: 12.5, fallbackBold: true)
                            Spacer(minLength: 4)
                            smartSubRowView(fallbackColor: ZeroTheme.gold, fallbackSize: 11.8)
                            Image(systemName: open ? "chevron.up" : "chevron.down")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundColor(ZeroTheme.textMuted)
                        }
                    }
                    .padding(.horizontal, 11)
                    .frame(height: h)
                    .contentShape(Rectangle())

                    if isPreviewMode && !piece.isDisabled, let onExp = onToggleExpand {
                        Button(action: onExp) { headerContent }.buttonStyle(.plain)
                    } else {
                        headerContent
                    }

                    if open {
                        Rectangle().fill(ZeroTheme.hairline).frame(height: 1).padding(.horizontal, 10)
                        VStack(spacing: 7) {
                            HStack {
                                Text("Tạo: 23/12 23:02")
                                Spacer()
                                Text("Gần nhất: 25/12 20:02")
                            }
                            .font(.system(size: 9.8, design: .monospaced))
                            .foregroundColor(ZeroTheme.textMuted)

                            HStack(spacing: 6) {
                                Text("+ Cộng")
                                    .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                                    .foregroundColor(ZeroTheme.green)
                                    .frame(maxWidth: .infinity).frame(height: 28)
                                    .background(ZeroTheme.badgeGreenBg)
                                    .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                                Text("- Trừ")
                                    .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                                    .foregroundColor(ZeroTheme.amber)
                                    .frame(maxWidth: .infinity).frame(height: 28)
                                    .background(ZeroTheme.badgeAmberBg)
                                    .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                                Text("= Đặt")
                                    .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                                    .foregroundColor(ZeroTheme.cyan)
                                    .frame(maxWidth: .infinity).frame(height: 28)
                                    .background(ZeroTheme.badgeCyanBg)
                                    .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                            }
                        }
                        .padding(.horizontal, 11)
                        .padding(.vertical, 9)
                    }
                }
                .frame(width: w, height: boxH, alignment: .top)
                .modifier(StudioFrameShellModifier(radius: r, edgeDock: piece.edgeDock, hideBorder: piece.hideBorder, fill: resolvedFill(ZeroTheme.bgInput), border: open ? accent.opacity(customBorderActive ? 1.0 : 0.55) : resolvedBorder(ZeroTheme.hairline)))

            // 7. THẺ BANNER VIỀN MÀU
            case .coloredBanner:
                HStack(spacing: 9) {
                    if emptyShell {
                        if hasCleanTypedLines {
                            cleanEmptyLinesView()
                        }
                    } else {
                        smartDotView(size: 8.5, livePulseDefault: piece.motionEffect == .pulse)
                        VStack(alignment: .leading, spacing: 2.5) {
                            smartTextView("title", fallback: title, fallbackColor: accent, fallbackSize: 12.5, fallbackBold: true)
                            smartSubRowView(fallbackColor: ZeroTheme.textMuted, fallbackSize: 10.2, lines: 2)
                        }
                    }
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 11)
                .frame(width: w, height: h)
                .modifier(StudioFrameShellModifier(radius: r, edgeDock: piece.edgeDock, hideBorder: piece.hideBorder, fill: resolvedFill(softBg.opacity(0.55)), border: customBorderActive ? accent.opacity(0.9) : accent.opacity(0.42)))

            // 8. THẺ CHỈ SỐ & TIẾN ĐỘ
            case .statMetricCard:
                VStack(alignment: .leading, spacing: 8) {
                    if emptyShell {
                        if hasCleanTypedLines {
                            cleanEmptyLinesView()
                        }
                    } else {
                        HStack {
                            smartTextView("title", fallback: title, fallbackColor: ZeroTheme.textMuted, fallbackSize: 10, fallbackBold: true)
                            Spacer(minLength: 4)
                            smartSubRowView(fallbackColor: accent, fallbackSize: 13.5)
                        }
                        AnimatedProgressBar(color: accent, animate: isPreviewMode && piece.motionEffect == .progressRun)
                    }
                }
                .padding(.horizontal, 11)
                .padding(.vertical, 10)
                .frame(width: w, height: h)
                .modifier(StudioFrameShellModifier(radius: r, edgeDock: piece.edgeDock, hideBorder: piece.hideBorder, fill: resolvedFill(ZeroTheme.bgInput), border: customBorderActive ? accent.opacity(0.9) : accent.opacity(0.35)))

            // 9. KHUNG MÀN TRỐNG
            case .emptyStateCard:
                VStack(spacing: 6) {
                    if emptyShell {
                        if hasCleanTypedLines {
                            cleanEmptyLinesView(alignment: .center)
                        }
                    } else {
                        Image(systemName: piece.iconSymbol.isEmpty ? "tray.fill" : piece.iconSymbol)
                            .font(.system(size: 19))
                            .foregroundColor(piece.tone == .muted ? ZeroTheme.textMuted : accent)
                        smartTextView("title", fallback: title, fallbackColor: ZeroTheme.textMuted, fallbackSize: 11, fallbackBold: false, lines: 2)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.horizontal, 12)
                .frame(width: w, height: h)
                .modifier(StudioFrameShellModifier(radius: r, edgeDock: piece.edgeDock, hideBorder: piece.hideBorder, fill: resolvedFill(ZeroTheme.bgInput.opacity(0.65)), border: resolvedBorder(ZeroTheme.hairline)))

            // 10. THANH TÌM KIẾM
            case .searchBar:
                HStack(spacing: 8) {
                    if !emptyShell {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 11.5, weight: .semibold))
                            .foregroundColor(ZeroTheme.textMuted)
                    }
                    if emptyShell {
                        if hasCleanTypedLines {
                            cleanEmptyLinesView()
                        }
                    } else if isPreviewMode && !piece.isDisabled, let onCh = onChangeInput {
                        TextField(slot(by: "title")?.value ?? title, text: Binding(get: { inputText }, set: onCh))
                            .font(.system(size: 12, design: .monospaced))
                            .foregroundColor(ZeroTheme.textWhite)
                            .tint(ZeroTheme.cyan)
                    } else {
                        smartTextView("title", fallback: title, fallbackColor: ZeroTheme.textMuted, fallbackSize: 12, fallbackBold: false)
                    }
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 10)
                .frame(width: w, height: h)
                .modifier(StudioFrameShellModifier(radius: r, edgeDock: piece.edgeDock, hideBorder: piece.hideBorder, fill: resolvedFill(ZeroTheme.bgInput), border: resolvedBorder(ZeroTheme.hairline)))

            // 11. Ô NHẬP 1 DÒNG
            case .singleInput:
                HStack(spacing: 8) {
                    if emptyShell {
                        if hasCleanTypedLines {
                            cleanEmptyLinesView()
                        }
                    } else if isPreviewMode && !piece.isDisabled, let onCh = onChangeInput {
                        TextField(slot(by: "title")?.value ?? title, text: Binding(get: { inputText }, set: onCh))
                            .font(.system(size: 12, design: .monospaced))
                            .foregroundColor(ZeroTheme.textWhite)
                            .tint(ZeroTheme.cyan)
                    } else {
                        smartTextView("title", fallback: title, fallbackColor: ZeroTheme.textMuted, fallbackSize: 12, fallbackBold: false)
                    }
                    Spacer(minLength: 4)
                    if !emptyShell {
                        let subSl = slot(by: "sub")
                        if !(subSl?.isHidden ?? false) && !(subSl?.value ?? sub).isEmpty {
                            smartTextView("sub", fallback: sub, fallbackColor: ZeroTheme.cyan, fallbackSize: 10.5, fallbackBold: true)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(ZeroTheme.badgeCyanBg)
                                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                        }
                    }
                }
                .padding(.horizontal, 10)
                .frame(width: w, height: h)
                .modifier(StudioFrameShellModifier(radius: r, edgeDock: piece.edgeDock, hideBorder: piece.hideBorder, fill: resolvedFill(ZeroTheme.bgInputActive), border: resolvedBorder(ZeroTheme.hairline)))

            // 12. Ô NHẬP NHIỀU DÒNG
            case .multiTextArea:
                VStack(alignment: .leading, spacing: 4) {
                    if emptyShell {
                        if hasCleanTypedLines {
                            cleanEmptyLinesView()
                        }
                    } else {
                        HStack {
                            Text("NỘI DUNG")
                                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                .foregroundColor(ZeroTheme.cyan)
                            Spacer()
                            Text("\(isPreviewMode ? inputText.count : 0)/200")
                                .font(.system(size: 9.5, design: .monospaced))
                                .monospacedDigit()
                                .foregroundColor(ZeroTheme.textMuted)
                        }
                        if isPreviewMode && !piece.isDisabled, let onCh = onChangeInput {
                            TextField(slot(by: "title")?.value ?? title, text: Binding(get: { inputText }, set: { onCh(String($0.prefix(200))) }), axis: .vertical)
                                .lineLimit(2...4)
                                .font(.system(size: 11.5, design: .monospaced))
                                .foregroundColor(ZeroTheme.textWhite)
                                .tint(ZeroTheme.cyan)
                        } else {
                            smartTextView("title", fallback: title, fallbackColor: ZeroTheme.textMuted, fallbackSize: 11.5, fallbackBold: false, lines: 3)
                        }
                    }
                    Spacer(minLength: 0)
                }
                .padding(9)
                .frame(width: w, height: h, alignment: .topLeading)
                .modifier(StudioFrameShellModifier(radius: r, edgeDock: piece.edgeDock, hideBorder: piece.hideBorder, fill: resolvedFill(ZeroTheme.bgInputActive), border: resolvedBorder(ZeroTheme.hairline)))

            // 13. DẢI NÚT CHIP CHỌN / LỌC
            case .chipFilterRow:
                let chipSlots = resolvedSlots.filter { $0.id.hasPrefix("chip_") && !$0.isHidden }
                let activeIdx = min(max(0, chipSlots.count - 1), max(0, isPreviewMode ? selectedChip : 0))

                if emptyShell {
                    HStack {
                        if hasCleanTypedLines { cleanEmptyLinesView() }
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 10)
                    .frame(width: w, height: h)
                    .modifier(StudioFrameShellModifier(radius: r, edgeDock: piece.edgeDock, hideBorder: piece.hideBorder, fill: resolvedFill(ZeroTheme.bgInput), border: resolvedBorder(ZeroTheme.hairline)))
                } else {
                    HStack(spacing: 6) {
                        ForEach(Array(chipSlots.enumerated()), id: \.element.id) { idx, sl in
                            let on = (idx == activeIdx)
                            let isHi = (highlightedSlotId == sl.id)
                            let chipColor = resolvedSlotColor(sl, fallback: accent)
                            let chip = Text(sl.value)
                                .font(.system(size: CGFloat(max(8, min(20, sl.fontSize))), weight: sl.isBold ? .bold : .medium, design: .monospaced))
                                .foregroundColor(on ? chipColor : ZeroTheme.textMuted)
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                                .frame(maxWidth: .infinity)
                                .frame(height: h)
                                .background(isHi ? ZeroTheme.badgeCyanBg : (on ? softBg : ZeroTheme.bgInput))
                                .clipShape(RoundedRectangle(cornerRadius: r, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: r, style: .continuous)
                                        .stroke(isHi ? ZeroTheme.cyan : (on ? accent.opacity(0.6) : ZeroTheme.hairline), lineWidth: isHi ? 1.3 : 1)
                                )

                            if isPreviewMode && !piece.isDisabled, let onPick = onSelectChip {
                                Button(action: { onPick(idx) }) { chip }.buttonStyle(.plain)
                            } else {
                                chip
                            }
                        }
                    }
                    .frame(width: w, height: h)
                }

            // 14. KHUNG NÚT BẤM
            case .actionButton:
                HStack(spacing: 6) {
                    if emptyShell {
                        if hasCleanTypedLines {
                            cleanEmptyLinesView(alignment: .center)
                        }
                    } else {
                        if !piece.iconSymbol.isEmpty {
                            Image(systemName: piece.iconSymbol)
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(accent)
                        }
                        smartTextView("title", fallback: title, fallbackColor: accent, fallbackSize: 12, fallbackBold: true)
                    }
                }
                .frame(width: w, height: h)
                .modifier(StudioFrameShellModifier(radius: r, edgeDock: piece.edgeDock, hideBorder: piece.hideBorder, fill: resolvedFill(softBg), border: customBorderActive ? accent.opacity(0.95) : accent.opacity(0.5)))

            // 15. DÒNG CÔNG TẮC GẠT
            case .switchRow:
                HStack(spacing: 10) {
                    if emptyShell {
                        if hasCleanTypedLines {
                            cleanEmptyLinesView()
                        }
                    } else {
                        VStack(alignment: .leading, spacing: 2) {
                            smartTextView("title", fallback: title, fallbackColor: ZeroTheme.textPrimary, fallbackSize: 12, fallbackBold: true)
                            smartSubRowView(fallbackColor: ZeroTheme.textMuted, fallbackSize: 9.8)
                        }
                    }
                    Spacer(minLength: 6)

                    let toggleKnob = ZStack(alignment: piece.isToggledOn ? .trailing : .leading) {
                        Capsule()
                            .fill(piece.isToggledOn ? accent : ZeroTheme.bgBtnMuted)
                            .overlay(Capsule().stroke(piece.isToggledOn ? Color.clear : ZeroTheme.hairline, lineWidth: 1))
                        Circle()
                            .fill(ZeroTheme.textWhite)
                            .frame(width: 22, height: 22)
                            .padding(2.5)
                    }
                    .frame(width: 46, height: 27)
                    .animation(.spring(response: 0.22, dampingFraction: 0.78), value: piece.isToggledOn)

                    if isPreviewMode && !piece.isDisabled, let onSw = onToggleSwitch {
                        Button(action: onSw) { toggleKnob }.buttonStyle(.plain)
                    } else {
                        toggleKnob
                    }
                }
                .padding(.horizontal, 11)
                .frame(width: w, height: h)
                .modifier(StudioFrameShellModifier(radius: r, edgeDock: piece.edgeDock, hideBorder: piece.hideBorder, fill: resolvedFill(ZeroTheme.bgInput), border: resolvedBorder(ZeroTheme.hairline)))
            }
        }
        .opacity(piece.isDisabled ? 0.38 : 1.0)
    }

    private func miniStatSlot(_ sl: StudioFrameTextSlot) -> some View {
        let isHi = (highlightedSlotId == sl.id)
        let sz = CGFloat(max(8, min(18, sl.fontSize)))
        return HStack(spacing: 3.5) {
            if !sl.label.isEmpty {
                Text(sl.label)
                    .foregroundColor(isHi ? ZeroTheme.cyan : ZeroTheme.textMuted)
            }
            if !sl.value.isEmpty {
                Text(sl.value)
                    .fontWeight(sl.isBold ? .bold : .regular)
                    .monospacedDigit()
                    .foregroundColor(sl.displayTone.color)
            }
        }
        .font(.system(size: sz, design: .monospaced))
        .lineLimit(1)
        .minimumScaleFactor(0.72)
        .padding(.horizontal, isHi ? 4.5 : 2)
        .padding(.vertical, isHi ? 2.5 : 1)
        .background(isHi ? ZeroTheme.badgeCyanBg.opacity(0.92) : Color.clear)
        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .stroke(isHi ? ZeroTheme.cyan : Color.clear, lineWidth: 1.15)
        )
        .frame(maxWidth: .infinity)
    }

    private var statSep: some View {
        Rectangle().fill(ZeroTheme.hairline).frame(width: 1, height: 12)
    }
}

// MARK: - Standalone Icon Renderer

struct PureIconPieceView: View {
    let symbol: String
    let width: CGFloat
    let height: CGFloat
    let tone: StudioSemanticTone
    var customColor: Color? = nil
    var motionEffect: StudioMotionEffect = .none
    var isPreviewMode: Bool = false
    var isDisabled: Bool = false

    var body: some View {
        let iconSize = max(12, min(width, height) * 0.85)
        Image(systemName: symbol.isEmpty ? "sparkles" : symbol)
            .font(.system(size: iconSize, weight: .semibold))
            .foregroundColor(customColor ?? tone.color)
            .modifier(StudioSpinModifier(active: isPreviewMode && motionEffect == .spin))
            .modifier(StudioPulseModifier(active: isPreviewMode && motionEffect == .pulse))
            .frame(width: width, height: height)
            .opacity(isDisabled ? 0.38 : 1.0)
    }
}

// MARK: - Live Countdown Helper

struct StudioCountdownLabelView: View {
    let initialText: String
    let startDate: Date
    let isLive: Bool
    let fontSize: CGFloat
    let onTint: Color

    private var baseSeconds: Int {
        let parts = initialText.split(separator: ":").compactMap { Int($0.trimmingCharacters(in: .whitespaces)) }
        if parts.count == 3 { return parts[0] * 3600 + parts[1] * 60 + parts[2] }
        if parts.count == 2 { return parts[0] * 60 + parts[1] }
        return 5099
    }

    private func format(_ total: Int) -> String {
        let clamped = max(0, total)
        let h = clamped / 3600
        let m = (clamped % 3600) / 60
        let s = clamped % 60
        if initialText.split(separator: ":").count == 2 && h == 0 {
            return String(format: "%02d:%02d", m, s)
        }
        return String(format: "%02d:%02d:%02d", h, m, s)
    }

    var body: some View {
        if isLive {
            TimelineView(.periodic(from: startDate, by: 1.0)) { ctx in
                let elapsed = max(0, Int(ctx.date.timeIntervalSince(startDate)))
                labelText(format(max(0, baseSeconds - elapsed)))
            }
        } else {
            labelText(initialText.isEmpty ? "01:24:59" : initialText)
        }
    }

    private func labelText(_ str: String) -> some View {
        Text(str)
            .font(.system(size: fontSize, weight: .bold, design: .monospaced))
            .foregroundColor(onTint)
            .lineLimit(1)
            .minimumScaleFactor(0.65)
            .padding(.horizontal, 8)
    }
}

// MARK: - Standalone Badge Renderer (12 Static Styles + 405 Animated FX Badges!)

struct PureBadgePieceView: View {
    let text: String
    let style: StudioBadgeStyle
    let symbol: String
    let tone: StudioSemanticTone
    var customColor: Color? = nil
    var customOnSolid: Color? = nil
    let width: CGFloat
    let height: CGFloat
    var fxBadge: ZeroBadgeSpec? = nil
    var motionEffect: StudioMotionEffect = .none
    var isPreviewMode: Bool = false
    var isDisabled: Bool = false
    var hideBackground: Bool = false
    var previewStartDate: Date = Date()

    private var tint: Color { customColor ?? tone.color }
    private var solidFg: Color { customOnSolid ?? tone.onSolidText }
    private var fontSize: CGFloat { max(9.5, min(16, height * 0.44)) }

    var body: some View {
        if let fx = fxBadge {
            ZeroBadgeView(spec: fx, compact: false, animated: true, targetHeight: height, hideBackground: hideBackground)
                .frame(width: width, height: height)
                .opacity(isDisabled ? 0.38 : 1.0)
        } else {
            let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
            let display = trimmed.isEmpty ? (hideBackground ? "" : "Nhãn") : text
            Group {
                switch style {
                case .softPill:
                    Text(display)
                        .font(.system(size: fontSize, weight: .bold, design: .monospaced))
                        .foregroundColor(tint)
                        .lineLimit(1).minimumScaleFactor(0.7)
                        .padding(.horizontal, hideBackground ? 2 : 10)
                        .frame(width: width, height: height)
                        .background(hideBackground ? Color.clear : tint.opacity(0.16))
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(hideBackground ? Color.clear : tint.opacity(0.45), lineWidth: 0.9))

                case .dotPill:
                    let onlyDot = hideBackground && trimmed.isEmpty
                    let dotD = onlyDot ? max(9, min(width, height) * 0.48) : max(6, height * 0.26)
                    HStack(spacing: 5) {
                        Circle()
                            .fill(tint)
                            .frame(width: dotD, height: dotD)
                            .shadow(color: tint.opacity(0.75), radius: onlyDot ? 4 : 3)
                            .modifier(StudioPulseModifier(active: isPreviewMode && motionEffect == .pulse))
                        if !display.isEmpty {
                            Text(display)
                                .font(.system(size: fontSize, weight: .bold, design: .monospaced))
                                .foregroundColor(tint)
                                .lineLimit(1).minimumScaleFactor(0.7)
                        }
                    }
                    .padding(.horizontal, hideBackground ? 2 : 9)
                    .frame(width: width, height: height)
                    .background(hideBackground ? Color.clear : tint.opacity(0.14))
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(hideBackground ? Color.clear : tint.opacity(0.42), lineWidth: 0.9))

                case .solidPill:
                    Text(display)
                        .font(.system(size: fontSize, weight: .bold, design: .monospaced))
                        .foregroundColor(hideBackground ? tint : solidFg)
                        .lineLimit(1).minimumScaleFactor(0.7)
                        .padding(.horizontal, hideBackground ? 2 : 10)
                        .frame(width: width, height: height)
                        .background(hideBackground ? Color.clear : tint)
                        .clipShape(Capsule())

                case .iconPill:
                    let onlyIcon = hideBackground && trimmed.isEmpty
                    HStack(spacing: 5) {
                        Image(systemName: symbol.isEmpty ? "checkmark.circle.fill" : symbol)
                            .font(.system(size: onlyIcon ? max(14, min(width, height) * 0.62) : max(9.5, height * 0.44), weight: .bold))
                            .foregroundColor(tint)
                            .modifier(StudioSpinModifier(active: isPreviewMode && motionEffect == .spin))
                            .modifier(StudioPulseModifier(active: isPreviewMode && motionEffect == .pulse))
                        if !display.isEmpty {
                            Text(display)
                                .font(.system(size: fontSize, weight: .semibold, design: .monospaced))
                                .foregroundColor(tint)
                                .lineLimit(1).minimumScaleFactor(0.7)
                        }
                    }
                    .padding(.horizontal, hideBackground ? 2 : 9)
                    .frame(width: width, height: height)
                    .background(hideBackground ? Color.clear : tint.opacity(0.15))
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(hideBackground ? Color.clear : tint.opacity(0.45), lineWidth: 0.9))

                case .outlinePill:
                    Text(display)
                        .font(.system(size: fontSize, weight: .bold, design: .monospaced))
                        .foregroundColor(tint)
                        .lineLimit(1).minimumScaleFactor(0.7)
                        .padding(.horizontal, hideBackground ? 2 : 10)
                        .frame(width: width, height: height)
                        .background(hideBackground ? Color.clear : ZeroTheme.bgInner.opacity(0.6))
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(hideBackground ? Color.clear : tint.opacity(0.7), lineWidth: 1.0))

                case .plainText:
                    Text(display)
                        .font(.system(size: max(10, min(18, height * 0.54)), weight: .bold, design: .monospaced))
                        .foregroundColor(tint)
                        .lineLimit(1).minimumScaleFactor(0.65)
                        .frame(width: width, height: height)

                case .leftText:
                    Text(display)
                        .font(.system(size: max(10, min(18, height * 0.54)), weight: .semibold, design: .monospaced))
                        .foregroundColor(tint)
                        .lineLimit(1).minimumScaleFactor(0.65)
                        .frame(width: width, height: height, alignment: .leading)

                case .rightText:
                    Text(display)
                        .font(.system(size: max(10, min(18, height * 0.54)), weight: .semibold, design: .monospaced))
                        .foregroundColor(tint)
                        .lineLimit(1).minimumScaleFactor(0.65)
                        .frame(width: width, height: height, alignment: .trailing)

                case .counterDot:
                    Text(display)
                        .font(.system(size: max(9, min(13, height * 0.52)), weight: .heavy, design: .rounded))
                        .foregroundColor(hideBackground ? tint : solidFg)
                        .lineLimit(1).minimumScaleFactor(0.65)
                        .padding(.horizontal, 4)
                        .frame(width: width, height: height)
                        .background(hideBackground ? Color.clear : tint)
                        .clipShape(Capsule())
                        .shadow(color: hideBackground ? .clear : tint.opacity(0.45), radius: 4)

                case .strikePrice:
                    Text(display)
                        .font(.system(size: max(10, min(16, height * 0.52)), weight: .medium, design: .monospaced))
                        .strikethrough(true, color: ZeroTheme.textMuted)
                        .foregroundColor(ZeroTheme.textMuted)
                        .lineLimit(1).minimumScaleFactor(0.7)
                        .frame(width: width, height: height)

                case .starRating:
                    HStack(spacing: 2) {
                        ForEach(0..<5, id: \.self) { _ in
                            Image(systemName: "star.fill")
                                .font(.system(size: max(8.5, height * 0.34), weight: .bold))
                                .foregroundColor(ZeroTheme.amber)
                        }
                        if !display.isEmpty {
                            Text(display)
                                .font(.system(size: max(9.5, height * 0.42), weight: .bold, design: .monospaced))
                                .foregroundColor(ZeroTheme.textWhite)
                                .lineLimit(1)
                                .padding(.leading, 3)
                        }
                    }
                    .padding(.horizontal, hideBackground ? 2 : 8)
                    .frame(width: width, height: height)
                    .background(hideBackground ? Color.clear : ZeroTheme.badgeAmberBg.opacity(0.65))
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(hideBackground ? Color.clear : ZeroTheme.amber.opacity(0.45), lineWidth: 0.8))

                case .countdown:
                    StudioCountdownLabelView(
                        initialText: display,
                        startDate: previewStartDate,
                        isLive: isPreviewMode && !isDisabled,
                        fontSize: max(9.5, min(14, height * 0.45)),
                        onTint: hideBackground ? tint : solidFg
                    )
                    .frame(width: width, height: height)
                    .background(hideBackground ? Color.clear : tint)
                    .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                }
            }
            .opacity(isDisabled ? 0.38 : 1.0)
        }
    }
}


// MARK: - Standalone Text Renderer (Full Custom Font, Size, Weight, Align & Color!)

struct PureTextPieceView: View {
    let text: String
    let width: CGFloat
    let height: CGFloat
    let fontSize: Double
    let isBold: Bool
    let align: StudioTextAlign
    let useMono: Bool
    let tone: StudioSemanticTone
    var customColor: Color? = nil
    var motionEffect: StudioMotionEffect = .none
    var isPreviewMode: Bool = false
    var isDisabled: Bool = false

    var body: some View {
        let display = text.isEmpty ? "Nhập chữ..." : text
        Text(display)
            .font(.system(
                size: CGFloat(max(8, min(42, fontSize))),
                weight: isBold ? .bold : .regular,
                design: useMono ? .monospaced : .default
            ))
            .foregroundColor(customColor ?? tone.color)
            .multilineTextAlignment(align.multilineAlignment)
            .frame(width: width, height: height, alignment: align.swiftUIAlignment)
            .modifier(StudioPulseModifier(active: isPreviewMode && motionEffect == .pulse))
            .opacity(isDisabled ? 0.38 : 1.0)
    }
}

// MARK: - Unified Canvas Piece Dispatcher

struct CanvasPieceBodyView: View {
    let piece: CanvasPiece
    var overrideWidth: CGFloat? = nil
    var overrideHeight: CGFloat? = nil
    var isPreviewMode: Bool = false
    var previewStartDate: Date = Date()
    var isExpanded: Bool = false
    var highlightedSlotId: String? = nil
    var selectedChip: Int = 0
    var liquidPreviewPulse: Bool = false
    var inputText: String = ""
    var onToggleExpand: (() -> Void)? = nil
    var onToggleSwitch: (() -> Void)? = nil
    var onSelectChip: ((Int) -> Void)? = nil
    var onCommitLiquidTab: ((Int) -> Void)? = nil
    var liquidShakeTrigger: Int = 0
    var liquidErrorFlash: Bool = false
    var tabFeedbackSeq: [String: Int] = [:]
    var tabToggledKeys: Set<String> = []
    var tabCounters: [String: Int] = [:]
    var onChangeInput: ((String) -> Void)? = nil

    var body: some View {
        switch piece.pieceType {
        case .frame:
            PureFramePieceView(
                piece: piece,
                overrideWidth: overrideWidth,
                overrideHeight: overrideHeight,
                isPreviewMode: isPreviewMode,
                isExpanded: isExpanded,
                highlightedSlotId: highlightedSlotId,
                selectedChip: selectedChip,
                liquidPreviewPulse: liquidPreviewPulse,
                inputText: inputText,
                onToggleExpand: onToggleExpand,
                onToggleSwitch: onToggleSwitch,
                onSelectChip: onSelectChip,
                onCommitLiquidTab: onCommitLiquidTab,
                liquidShakeTrigger: liquidShakeTrigger,
                liquidErrorFlash: liquidErrorFlash,
                tabFeedbackSeq: tabFeedbackSeq,
                tabToggledKeys: tabToggledKeys,
                tabCounters: tabCounters,
                onChangeInput: onChangeInput
            )
        case .icon:
            PureIconPieceView(
                symbol: piece.iconSymbol,
                width: CGFloat(piece.width),
                height: CGFloat(piece.height),
                tone: piece.tone,
                customColor: piece.effectiveAccentColor,
                motionEffect: piece.motionEffect,
                isPreviewMode: isPreviewMode,
                isDisabled: piece.isDisabled
            )
        case .badge:
            PureBadgePieceView(
                text: piece.titleText,
                style: piece.badgeStyle,
                symbol: piece.iconSymbol,
                tone: piece.tone,
                customColor: piece.effectiveAccentColor,
                customOnSolid: piece.effectiveOnSolidText,
                width: CGFloat(piece.width),
                height: CGFloat(piece.height),
                fxBadge: piece.fxBadge,
                motionEffect: piece.motionEffect,
                isPreviewMode: isPreviewMode,
                isDisabled: piece.isDisabled,
                hideBackground: piece.hideBackground,
                previewStartDate: previewStartDate
            )
        case .text:
            PureTextPieceView(
                text: piece.titleText,
                width: CGFloat(piece.width),
                height: CGFloat(piece.height),
                fontSize: piece.fontSize,
                isBold: piece.isBoldText,
                align: piece.textAlign,
                useMono: piece.useMonoFont,
                tone: piece.tone,
                customColor: piece.effectiveAccentColor,
                motionEffect: piece.motionEffect,
                isPreviewMode: isPreviewMode,
                isDisabled: piece.isDisabled
            )
        case .widget:
            LiveWidgetPieceView(
                kind: piece.widgetKind,
                width: CGFloat(piece.width),
                height: CGFloat(piece.height),
                tone: piece.tone,
                customAccent: piece.effectiveAccentColor,
                customSoftBg: piece.effectiveSoftBgColor,
                customOnSolid: piece.effectiveOnSolidText,
                isOn: piece.isToggledOn,
                titleText: piece.titleText,
                isPreviewMode: isPreviewMode,
                isDisabled: piece.isDisabled,
                hideBackground: piece.hideBackground,
                onToggle: onToggleSwitch
            )
        }
    }
}


// MARK: - Reusable Liquid Glass Optics & Tab Bar (iOS 26 Authentic Optics · Pure SwiftUI iOS 16+)

struct LiquidGlassMetrics {
    let scaleX: CGFloat
    let scaleY: CGFloat

    static func compute(isTouching: Bool, stretch: Double, velocityX: CGFloat) -> LiquidGlassMetrics {
        guard isTouching else {
            return LiquidGlassMetrics(scaleX: 1.0, scaleY: 1.0)
        }
        let s = CGFloat(max(0.2, min(1.0, stretch)))
        let velBoost = min(0.18, abs(velocityX) / 135.0 * s)
        // Swells visibly past top & bottom edges + stretches elastically along swipe direction
        let sx = 1.0 + 0.14 * s + velBoost
        let sy = max(1.08, 1.0 + 0.34 * s - velBoost * 0.42)
        return LiquidGlassMetrics(scaleX: sx, scaleY: sy)
    }
}

struct LiquidGlassDropletView: View {
    let width: CGFloat
    let height: CGFloat
    let cornerRadius: CGFloat
    let accent: Color
    let darkness: Double
    let isTouching: Bool
    let stretch: Double
    var velocityX: CGFloat = 0

    var body: some View {
        let metrics = LiquidGlassMetrics.compute(isTouching: isTouching, stretch: stretch, velocityX: velocityX)
        let safeW = max(22, width)
        let safeH = max(22, height)
        let effR = min(cornerRadius, safeH / 2.0)
        let shape = RoundedRectangle(cornerRadius: effR, style: .continuous)
        let brightBoost = max(0.0, 1.0 - darkness)

        ZStack {
            if isTouching {
                // ACTIVE 3D LIQUID GLASS: Crystal-clear core + refractive bright edge band
                shape
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.white.opacity(0.03 + brightBoost * 0.03),
                                Color.white.opacity(0.06 + brightBoost * 0.04),
                                Color.white.opacity(0.18 + brightBoost * 0.07)
                            ],
                            center: .center,
                            startRadius: 2,
                            endRadius: max(safeW, safeH) * 0.58
                        )
                    )

                // Soft chromatic glass tint concentrated near perimeter
                shape
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.20),
                                Color.clear,
                                accent.opacity(0.14)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                // Subtle top curved specular caustic band
                shape
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.92),
                                Color.white.opacity(0.32),
                                accent.opacity(0.38),
                                Color.white.opacity(0.64)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.55
                    )
            } else {
                // RESTING STATE: Calm, sleek iOS frosted pill sitting neatly inside the bar
                shape
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.13 + brightBoost * 0.06),
                                Color.white.opacity(0.08 + brightBoost * 0.04)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                shape
                    .fill(accent.opacity(0.08))

                shape
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.26),
                                Color.white.opacity(0.06)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 0.8
                    )
            }
        }
        .frame(width: safeW, height: safeH)
        .scaleEffect(x: metrics.scaleX, y: metrics.scaleY)
        .shadow(
            color: isTouching ? Color.black.opacity(0.50) : Color.black.opacity(0.18),
            radius: isTouching ? 14 : 4,
            y: isTouching ? 5 : 1
        )
        .shadow(
            color: isTouching ? accent.opacity(0.24) : .clear,
            radius: isTouching ? 10 : 0
        )
    }
}

/// Top-layer crisp glass rim overlay so the glossy specular edge glints OVER the magnified lens content
struct LiquidGlassSpecularRimView: View {
    let width: CGFloat
    let height: CGFloat
    let cornerRadius: CGFloat
    let accent: Color
    let isTouching: Bool
    let stretch: Double
    var velocityX: CGFloat = 0

    var body: some View {
        let metrics = LiquidGlassMetrics.compute(isTouching: isTouching, stretch: stretch, velocityX: velocityX)
        let safeW = max(22, width)
        let safeH = max(22, height)
        let effR = min(cornerRadius, safeH / 2.0)
        let shape = RoundedRectangle(cornerRadius: effR, style: .continuous)

        ZStack {
            if isTouching {
                shape
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.82),
                                Color.clear,
                                Color.white.opacity(0.45)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 1.1
                    )
            }
        }
        .frame(width: safeW, height: safeH)
        .scaleEffect(x: metrics.scaleX, y: metrics.scaleY)
        .allowsHitTesting(false)
    }
}

struct LiquidGlassTabBarView: View {
    let piece: CanvasPiece
    let width: CGFloat
    let height: CGFloat
    let cornerRadius: CGFloat
    let isPreviewMode: Bool
    let selectedIndex: Int
    var externalPulse: Bool = false
    var shakeTrigger: Int = 0
    var errorFlash: Bool = false
    var tabFeedbackSeq: [String: Int] = [:]
    var tabToggledKeys: Set<String> = []
    var tabCounters: [String: Int] = [:]
    var onSelect: ((Int) -> Void)? = nil
    var onCommit: ((Int) -> Void)? = nil

    @State private var isDraggingBar: Bool = false
    @State private var liveDragX: CGFloat? = nil
    @State private var lastDragX: CGFloat? = nil
    @State private var dragVelocityX: CGFloat = 0
    @State private var edgeRubberX: CGFloat = 0
    @State private var hoverIndex: Int? = nil
    @State private var detachedPulse: Bool = false

    private var isGlassSwollen: Bool {
        isDraggingBar || externalPulse
    }

    private var springAnim: Animation {
        let b = max(0.2, min(1.0, piece.liquidBounce))
        return .spring(response: max(0.22, 0.38 - b * 0.12), dampingFraction: max(0.50, 0.86 - b * 0.32))
    }

    private var glassFillColor: Color {
        if let custom = piece.effectiveFillColor {
            return custom.opacity(0.46 + piece.liquidDarkness * 0.48)
        }
        let d = max(0.0, min(1.0, piece.liquidDarkness))
        return Color(
            red: (26 - d * 18) / 255.0,
            green: (30 - d * 20) / 255.0,
            blue: (40 - d * 24) / 255.0
        ).opacity(0.58 + d * 0.36)
    }

    private var shellBorderColor: Color {
        if errorFlash { return ZeroTheme.red.opacity(0.92) }
        if piece.hideBorder { return .clear }
        if piece.applyColorToBorder || piece.useCustomColor {
            return piece.effectiveAccentColor.opacity(0.80)
        }
        return Color.white.opacity(0.16)
    }

    var body: some View {
        let items = piece.liquidTabItems
        let hasDetached = piece.liquidDetachedRight && items.count >= 3
        let mainItems = hasDetached ? Array(items.dropLast()) : items
        let detachedItem = hasDetached ? items.last : nil
        let gap: CGFloat = hasDetached ? 10 : 0
        let circleSide: CGFloat = hasDetached ? min(height, max(44, height)) : 0
        let mainW = max(120, width - circleSide - gap)
        let activeIdx = max(0, min(items.count - 1, hoverIndex ?? selectedIndex))
        let accent = piece.liquidTabAccentColor(at: activeIdx)
        let barR = min(cornerRadius, height / 2.0)

        HStack(spacing: gap) {
            mainLiquidPill(
                mainItems: mainItems,
                barW: mainW,
                barH: height,
                barR: barR,
                activeIdx: activeIdx,
                accent: accent
            )

            if let det = detachedItem {
                let detIndex = items.count - 1
                let isDetActive = (activeIdx == detIndex)
                let detAccent = piece.liquidTabAccentColor(at: detIndex)
                let detCustom = piece.liquidTabCustomColor(at: detIndex)
                let detKey = "\(piece.id)_\(detIndex)"
                let detAct = piece.liquidAction(at: detIndex)
                let detSeq = tabFeedbackSeq[detKey] ?? 0
                let detTog = tabToggledKeys.contains(detKey)
                let detCount = tabCounters[detKey] ?? 0
                let cShape = Circle()

                ZStack {
                    // Clipped circular glass shell
                    ZStack {
                        cShape.fill(.ultraThinMaterial).opacity(0.55)
                        cShape.fill(glassFillColor)
                        cShape.fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.10), Color.clear],
                                startPoint: .top,
                                endPoint: .center
                            )
                        )
                    }
                    .clipShape(cShape)
                    .overlay(
                        cShape.strokeBorder(
                            isDetActive ? detAccent.opacity(0.68) : shellBorderColor,
                            lineWidth: isDetActive ? 1.15 : 0.95
                        )
                    )

                    // Unclipped 3D glass droplet when active or pressed
                    if isDetActive || detachedPulse {
                        LiquidGlassDropletView(
                            width: circleSide - 8,
                            height: circleSide - 8,
                            cornerRadius: circleSide / 2.0,
                            accent: detAccent,
                            darkness: piece.liquidDarkness,
                            isTouching: detachedPulse,
                            stretch: piece.liquidStretch
                        )
                    }

                    Image(systemName: det.icon)
                        .font(.system(size: max(15, circleSide * 0.34), weight: isDetActive ? .bold : .semibold))
                        .foregroundColor(isDetActive ? detAccent : (detCustom?.opacity(0.78) ?? ZeroTheme.textPrimary.opacity(0.84)))
                        .scaleEffect(detachedPulse ? 1.20 : (isDetActive ? 1.07 : 1.0))
                        .modifier(StudioTapFeedbackTransformModifier(
                            feedback: detAct.feedback,
                            triggerCount: detSeq,
                            isToggled: detTog,
                            accent: detAccent
                        ))

                    StudioTapFeedbackParticleLayer(
                        feedback: detAct.feedback,
                        triggerCount: detSeq,
                        accent: detAccent,
                        width: circleSide,
                        height: circleSide,
                        cornerRadius: circleSide / 2.0
                    )

                    if detCount > 0 {
                        Text("\(detCount)")
                            .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                            .foregroundColor(ZeroTheme.bgOuter)
                            .padding(.horizontal, 4.5).frame(minWidth: 16, minHeight: 15)
                            .background(detAccent)
                            .clipShape(Capsule())
                            .offset(x: circleSide * 0.30, y: -circleSide * 0.30)
                            .allowsHitTesting(false)
                    }
                }
                .frame(width: circleSide, height: circleSide)
                .shadow(color: Color.black.opacity(0.36), radius: 10, y: 4)
                .animation(springAnim, value: isDetActive)
                .animation(springAnim, value: detachedPulse)
                .contentShape(Circle())
                .onTapGesture {
                    guard isPreviewMode else { return }
                    StudioHaptics.selection()
                    detachedPulse = true
                    onSelect?(detIndex)
                    onCommit?(detIndex)
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
                        withAnimation(springAnim) {
                            detachedPulse = false
                        }
                    }
                }
            }
        }
        .frame(width: width, height: height)
        .modifier(StudioShakeEffect(amount: 8, shakesPerUnit: 3, animatableData: CGFloat(shakeTrigger)))
        .animation(.easeOut(duration: 0.36), value: shakeTrigger)
        .animation(.easeOut(duration: 0.20), value: errorFlash)
    }

    private func mainLiquidPill(
        mainItems: [LiquidTabItemSpec],
        barW: CGFloat,
        barH: CGFloat,
        barR: CGFloat,
        activeIdx: Int,
        accent: Color
    ) -> some View {
        let count = max(1, mainItems.count)
        let padX: CGFloat = 5
        let padY: CGFloat = 5
        let innerW = max(20, barW - padX * 2)
        let slotW = innerW / CGFloat(count)
        let pillW = max(38, slotW - 2)
        let pillH = max(28, barH - padY * 2)
        let pillR = max(12, barR - 4)
        let isMainSelected = activeIdx < count
        let snappedX = padX + (CGFloat(min(count - 1, max(0, activeIdx))) + 0.5) * slotW
        let minCenter = padX + pillW / 2.0
        let maxCenter = barW - padX - pillW / 2.0
        let dropletX = liveDragX.map { max(minCenter - 8, min(maxCenter + 8, $0)) } ?? snappedX
        let shape = StudioCornerRoundedShape(radius: barR, corners: piece.edgeDock.uiRectCorners)
        let metrics = LiquidGlassMetrics.compute(
            isTouching: isGlassSwollen,
            stretch: piece.liquidStretch,
            velocityX: dragVelocityX
        )
        let barRubberScaleX: CGFloat = 1.0 + min(0.055, abs(edgeRubberX) * 0.0042)
        let barRubberScaleY: CGFloat = max(0.95, 1.0 - min(0.035, abs(edgeRubberX) * 0.0022))
        let dropletAnim: Animation = isDraggingBar ? .interactiveSpring(response: 0.14, dampingFraction: 0.76) : springAnim

        return ZStack {
            // 1. CLIPPED OUTER BAR BACKGROUND (stays neatly shaped while glass droplet can overflow!)
            ZStack {
                shape.fill(.ultraThinMaterial).opacity(0.55)
                shape.fill(glassFillColor)
                shape.fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.09), Color.clear],
                        startPoint: .top,
                        endPoint: .center
                    )
                )
            }
            .frame(width: barW, height: barH)
            .clipShape(shape)
            .overlay(shape.strokeBorder(shellBorderColor, lineWidth: 1.0))
            .shadow(color: Color.black.opacity(0.38), radius: 12, y: 4)

            // 2. BASE LAYER: Normal unmagnified icons & labels (cleanly cut out under droplet -> ZERO double text!)
            tabItemsRow(
                mainItems: mainItems,
                barH: barH,
                padX: padX,
                accent: accent,
                isLensLayer: false
            )
            .frame(width: barW, height: barH)
            .mask(
                ZStack {
                    Rectangle().fill(Color.white)
                    if isMainSelected || isGlassSwollen {
                        RoundedRectangle(cornerRadius: min(pillR, pillH / 2.0), style: .continuous)
                            .fill(Color.black)
                            .frame(width: pillW, height: pillH)
                            .scaleEffect(x: metrics.scaleX, y: metrics.scaleY)
                            .position(x: dropletX, y: barH / 2.0)
                            .animation(dropletAnim, value: dropletX)
                            .animation(springAnim, value: isGlassSwollen)
                            .animation(dropletAnim, value: dragVelocityX)
                            .blendMode(.destinationOut)
                    }
                }
                .compositingGroup()
                .frame(width: barW, height: barH)
            )
            .allowsHitTesting(false)

            // 3. UNCLIPPED 3D LIQUID GLASS DROPLET (swells smoothly ABOVE & BELOW bar edges!)
            if isMainSelected || isGlassSwollen {
                LiquidGlassDropletView(
                    width: pillW,
                    height: pillH,
                    cornerRadius: pillR,
                    accent: accent,
                    darkness: piece.liquidDarkness,
                    isTouching: isGlassSwollen,
                    stretch: piece.liquidStretch,
                    velocityX: dragVelocityX
                )
                .position(x: dropletX, y: barH / 2.0)
                .animation(dropletAnim, value: dropletX)
                .animation(springAnim, value: isGlassSwollen)
                .animation(dropletAnim, value: dragVelocityX)
                .allowsHitTesting(false)
            }

            // 4. OPTICAL MAGNIFYING LENS LAYER: Bright + magnified icons/labels masked strictly to live droplet!
            if isMainSelected || isGlassSwollen {
                tabItemsRow(
                    mainItems: mainItems,
                    barH: barH,
                    padX: padX,
                    accent: accent,
                    isLensLayer: true
                )
                .frame(width: barW, height: barH)
                .mask(
                    RoundedRectangle(cornerRadius: min(pillR, pillH / 2.0), style: .continuous)
                        .frame(width: pillW, height: pillH)
                        .scaleEffect(x: metrics.scaleX, y: metrics.scaleY)
                        .position(x: dropletX, y: barH / 2.0)
                        .animation(dropletAnim, value: dropletX)
                        .animation(springAnim, value: isGlassSwollen)
                        .animation(dropletAnim, value: dragVelocityX)
                )
                .allowsHitTesting(false)

                // 5. TOP REFRACTIVE SPECULAR RIM GLINT (sits over magnified glass for authentic 3D depth)
                LiquidGlassSpecularRimView(
                    width: pillW,
                    height: pillH,
                    cornerRadius: pillR,
                    accent: accent,
                    isTouching: isGlassSwollen,
                    stretch: piece.liquidStretch,
                    velocityX: dragVelocityX
                )
                .position(x: dropletX, y: barH / 2.0)
                .animation(dropletAnim, value: dropletX)
                .animation(springAnim, value: isGlassSwollen)
                .animation(dropletAnim, value: dragVelocityX)
            }

            // 6. UNCLIPPED PER-TAB PARTICLES (Ripple · Star Burst · Heart Burst · Shine) & LIVE COUNTER BADGES
            HStack(spacing: 0) {
                ForEach(mainItems) { item in
                    let itemKey = "\(piece.id)_\(item.id)"
                    let itemAct = piece.liquidAction(at: item.id)
                    let itemAccent = piece.liquidTabAccentColor(at: item.id)
                    let itemSeq = tabFeedbackSeq[itemKey] ?? 0
                    let itemCount = tabCounters[itemKey] ?? 0

                    ZStack {
                        StudioTapFeedbackParticleLayer(
                            feedback: itemAct.feedback,
                            triggerCount: itemSeq,
                            accent: itemAccent,
                            width: slotW,
                            height: barH,
                            cornerRadius: pillR
                        )
                        if itemCount > 0 {
                            Text("\(itemCount)")
                                .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                                .foregroundColor(ZeroTheme.bgOuter)
                                .padding(.horizontal, 4.5).frame(minWidth: 16, minHeight: 15)
                                .background(itemAccent)
                                .clipShape(Capsule())
                                .shadow(color: Color.black.opacity(0.35), radius: 3)
                                .offset(x: min(22, slotW * 0.25), y: -barH * 0.26)
                        }
                    }
                    .frame(width: slotW, height: barH)
                }
            }
            .padding(.horizontal, padX)
            .allowsHitTesting(false)
        }
        .frame(width: barW, height: barH)
        .scaleEffect(x: barRubberScaleX, y: barRubberScaleY)
        .offset(x: edgeRubberX * 0.55)
        .animation(isDraggingBar ? .interactiveSpring(response: 0.16, dampingFraction: 0.80) : springAnim, value: edgeRubberX)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0, coordinateSpace: .local)
                .onChanged { val in
                    guard isPreviewMode else { return }
                    let lx = val.location.x
                    if !isDraggingBar {
                        isDraggingBar = true
                        lastDragX = lx
                        dragVelocityX = 0
                    } else if let prev = lastDragX {
                        let rawV = lx - prev
                        dragVelocityX = dragVelocityX * 0.55 + rawV * 0.45
                        lastDragX = lx
                    }

                    // Rubber-band elasticity when pulling past left or right edge
                    if lx < minCenter {
                        let excess = minCenter - lx
                        let damped = -11.0 * (1.0 - exp(-excess / 75.0))
                        edgeRubberX = damped
                        liveDragX = minCenter + damped * 0.55
                    } else if lx > maxCenter {
                        let excess = lx - maxCenter
                        let damped = 11.0 * (1.0 - exp(-excess / 75.0))
                        edgeRubberX = damped
                        liveDragX = maxCenter + damped * 0.55
                    } else {
                        edgeRubberX = 0
                        liveDragX = lx
                    }

                    let rawIdx = Int(((lx - padX) / slotW).rounded(.down))
                    let clamped = max(0, min(count - 1, rawIdx))
                    if (hoverIndex ?? selectedIndex) != clamped {
                        hoverIndex = clamped
                        StudioHaptics.selection()
                        onSelect?(clamped)
                    }
                }
                .onEnded { val in
                    guard isPreviewMode else { return }
                    let rawIdx = Int(((val.location.x - padX) / slotW).rounded(.down))
                    let clamped = max(0, min(count - 1, rawIdx))
                    if selectedIndex != clamped {
                        StudioHaptics.selection()
                        onSelect?(clamped)
                    }
                    onCommit?(clamped)
                    withAnimation(springAnim) {
                        isDraggingBar = false
                        liveDragX = nil
                        lastDragX = nil
                        dragVelocityX = 0
                        edgeRubberX = 0
                        hoverIndex = nil
                    }
                }
        )
    }

    private func tabItemsRow(
        mainItems: [LiquidTabItemSpec],
        barH: CGFloat,
        padX: CGFloat,
        accent: Color,
        isLensLayer: Bool
    ) -> some View {
        let showLbl = piece.liquidShowLabels && barH >= 50
        let lensScale: CGFloat = isLensLayer ? (isGlassSwollen ? (1.0 + CGFloat(0.20 * piece.liquidStretch)) : 1.05) : 1.0

        return HStack(spacing: 0) {
            ForEach(mainItems) { item in
                let itemAccent = piece.liquidTabAccentColor(at: item.id)
                let customColor = piece.liquidTabCustomColor(at: item.id)
                let iconFg: Color = isLensLayer
                    ? itemAccent
                    : (customColor?.opacity(0.76) ?? ZeroTheme.textPrimary.opacity(0.66))
                let textFg: Color = isLensLayer
                    ? itemAccent
                    : (customColor?.opacity(0.70) ?? ZeroTheme.textPrimary.opacity(0.62))

                VStack(spacing: showLbl ? 3 : 0) {
                    Image(systemName: item.icon)
                        .font(.system(
                            size: showLbl ? max(15, min(20, barH * 0.29)) : max(17, min(23, barH * 0.36)),
                            weight: isLensLayer ? .bold : .medium
                        ))
                        .foregroundColor(iconFg)
                        .shadow(color: (isLensLayer && isGlassSwollen) ? itemAccent.opacity(0.45) : .clear, radius: 5)

                    if showLbl {
                        Text(item.title)
                            .font(.system(
                                size: max(8.5, min(10.5, barH * 0.15)),
                                weight: isLensLayer ? .bold : .medium,
                                design: .rounded
                            ))
                            .foregroundColor(textFg)
                            .lineLimit(1)
                            .minimumScaleFactor(0.72)
                            .padding(.horizontal, 2)
                    }
                }
                .modifier(StudioTapFeedbackTransformModifier(
                    feedback: piece.liquidAction(at: item.id).feedback,
                    triggerCount: tabFeedbackSeq["\(piece.id)_\(item.id)"] ?? 0,
                    isToggled: tabToggledKeys.contains("\(piece.id)_\(item.id)"),
                    accent: itemAccent
                ))
                .scaleEffect(lensScale)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .padding(.horizontal, padX)
        .animation(springAnim, value: isGlassSwollen)
    }
}

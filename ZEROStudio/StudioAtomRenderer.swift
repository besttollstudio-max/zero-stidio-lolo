import SwiftUI

struct StudioAtomView: View {
    let kind: StudioAtomKind
    let theme: StudioThemePack
    let width: CGFloat
    let height: CGFloat
    let radius: CGFloat
    let border: StudioBorderStyle
    let surface: StudioSurfaceStyle
    let accentOn: Bool
    let isToggledOn: Bool
    let customLabel: String
    var customSubtitle: String = ""
    let customIcon: String
    var textConfig: StudioTextConfig = StudioTextConfig()

    private var lbl: String { textConfig.formatted(customLabel) }
    private var sub: String { customSubtitle.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var hideIcon: Bool { customIcon == "none" }
    private var ico: String { customIcon == "none" ? "" : customIcon.trimmingCharacters(in: .whitespacesAndNewlines) }

    private func mainFont(defaultSize: CGFloat, defaultWeight: Font.Weight = .semibold, defaultDesign: Font.Design = .default) -> Font {
        textConfig.resolvedFont(defaultSize: defaultSize, defaultWeight: defaultWeight, defaultDesign: defaultDesign)
    }

    private func mainColor(fallback: Color) -> Color {
        textConfig.resolvedColor(theme: theme, fallback: fallback)
    }

    var body: some View {
        Group {
            switch kind {

            // ===== 1. NHÃN & TRẠNG THÁI (6) =====
            case .pillSingle:
                StudioSurfaceShell(theme: theme, radius: 999, border: border, surface: surface, isAccentFilled: accentOn, isPill: true) {
                    if !lbl.isEmpty {
                        Text(lbl)
                            .font(mainFont(defaultSize: min(13, max(9.5, height * 0.40)), defaultWeight: .semibold))
                            .tracking(CGFloat(textConfig.letterSpacing))
                            .foregroundColor(mainColor(fallback: accentOn ? theme.accentText : theme.primaryText))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .padding(.horizontal, 10)
                            .frame(maxWidth: .infinity, alignment: textConfig.alignment.frameAlignment)
                    } else if !ico.isEmpty {
                        Image(systemName: ico)
                            .font(.system(size: min(13, height * 0.42), weight: .semibold))
                            .foregroundColor(accentOn ? theme.accentText : theme.accent)
                    }
                }

            case .statusDotPill:
                StudioSurfaceShell(theme: theme, radius: 999, border: border, surface: surface, isSunkenField: true, isPill: true) {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(accentOn ? theme.accent : theme.second)
                            .frame(width: max(6, min(10, height * 0.27)), height: max(6, min(10, height * 0.27)))
                            .shadow(color: (accentOn ? theme.accent : theme.second).opacity(0.75), radius: 4)
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(mainFont(defaultSize: min(12.5, max(9, height * 0.37)), defaultWeight: .bold, defaultDesign: .monospaced))
                                .tracking(CGFloat(textConfig.letterSpacing))
                                .foregroundColor(mainColor(fallback: theme.primaryText))
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                    }
                    .padding(.horizontal, 9)
                }

            case .vipBadge:
                let rVip = max(6, min(radius, height * 0.36))
                StudioSurfaceShell(theme: theme, radius: rVip, border: border, surface: surface, isSunkenField: true) {
                    HStack(spacing: 5) {
                        if !hideIcon {
                            Image(systemName: ico.isEmpty ? "crown.fill" : ico)
                                .font(.system(size: min(13, max(9, height * 0.38)), weight: .bold))
                                .foregroundColor(theme.accent)
                        }
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(mainFont(defaultSize: min(12.5, max(9, height * 0.38)), defaultWeight: .bold, defaultDesign: .monospaced))
                                .tracking(CGFloat(textConfig.letterSpacing))
                                .foregroundColor(mainColor(fallback: theme.accent))
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                    }
                    .padding(.horizontal, 8)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: rVip, style: .continuous)
                        .stroke(theme.accent.opacity(0.65), lineWidth: 1)
                )

            case .tagCompact:
                StudioSurfaceShell(theme: theme, radius: max(6, min(radius, height * 0.34)), border: border, surface: surface, isSunkenField: true) {
                    HStack(spacing: 4) {
                        if !ico.isEmpty {
                            Image(systemName: ico)
                                .font(.system(size: min(12, height * 0.38), weight: .semibold))
                                .foregroundColor(theme.accent)
                        }
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(mainFont(defaultSize: min(12, max(9, height * 0.38)), defaultWeight: .semibold, defaultDesign: .monospaced))
                                .tracking(CGFloat(textConfig.letterSpacing))
                                .foregroundColor(mainColor(fallback: theme.mutedText))
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                    }
                    .padding(.horizontal, 8)
                }

            case .countBubble:
                StudioSurfaceShell(theme: theme, radius: 999, border: border, surface: surface, isAccentFilled: accentOn, isPill: true) {
                    Text(lbl.isEmpty ? "0" : lbl)
                        .font(mainFont(defaultSize: min(14, max(10, height * 0.42)), defaultWeight: .bold, defaultDesign: .monospaced))
                        .foregroundColor(mainColor(fallback: accentOn ? theme.accentText : theme.accent))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .padding(.horizontal, 6)
                }

            case .livePulseDot:
                StudioSurfaceShell(theme: theme, radius: 999, border: border, surface: surface, isSunkenField: true, isCircle: true) {
                    let dotD = max(7, min(width, height) * 0.34)
                    Circle()
                        .fill(accentOn ? theme.accent : theme.second)
                        .frame(width: dotD, height: dotD)
                        .shadow(color: (accentOn ? theme.accent : theme.second).opacity(0.85), radius: 5)
                }

            // ===== 2. ICON & HÌNH KHỐI (6) =====
            case .iconBoxSmall:
                StudioSurfaceShell(theme: theme, radius: max(6, min(radius, min(width, height) * 0.34)), border: border, surface: surface, isAccentFilled: accentOn, isSunkenField: !accentOn) {
                    if !lbl.isEmpty {
                        Text(lbl)
                            .font(mainFont(defaultSize: max(10, min(width, height) * 0.30), defaultWeight: .bold))
                            .foregroundColor(mainColor(fallback: accentOn ? theme.accentText : theme.accent))
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)
                            .padding(.horizontal, 4)
                    } else if !hideIcon {
                        Image(systemName: ico.isEmpty ? "bolt.fill" : ico)
                            .font(.system(size: max(12, min(width, height) * 0.38), weight: .semibold))
                            .foregroundColor(accentOn ? theme.accentText : theme.accent)
                    }
                }

            case .iconBoxLarge:
                StudioSurfaceShell(theme: theme, radius: max(8, min(radius, min(width, height) * 0.32)), border: border, surface: surface, isAccentFilled: accentOn, isSunkenField: !accentOn) {
                    VStack(spacing: 3) {
                        if !hideIcon {
                            Image(systemName: ico.isEmpty ? "sparkles" : ico)
                                .font(.system(size: max(14, min(width, height) * (lbl.isEmpty ? 0.38 : 0.30)), weight: .semibold))
                                .foregroundColor(accentOn ? theme.accentText : theme.accent)
                        }
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(mainFont(defaultSize: max(9, min(width, height) * 0.19), defaultWeight: .bold))
                                .foregroundColor(mainColor(fallback: accentOn ? theme.accentText : theme.primaryText))
                                .lineLimit(1)
                                .minimumScaleFactor(0.65)
                                .padding(.horizontal, 4)
                        }
                    }
                }

            case .iconCircle:
                StudioSurfaceShell(theme: theme, radius: 999, border: border, surface: surface, isAccentFilled: accentOn, isCircle: true) {
                    if !lbl.isEmpty {
                        Text(lbl)
                            .font(mainFont(defaultSize: max(10, min(width, height) * 0.30), defaultWeight: .bold))
                            .foregroundColor(mainColor(fallback: accentOn ? theme.accentText : theme.primaryText))
                            .lineLimit(1)
                    } else if !hideIcon {
                        Image(systemName: ico.isEmpty ? "gearshape.fill" : ico)
                            .font(.system(size: max(12, min(width, height) * 0.36), weight: .semibold))
                            .foregroundColor(accentOn ? theme.accentText : theme.mutedText)
                    }
                }

            case .avatarSmall:
                StudioSurfaceShell(theme: theme, radius: 999, border: border, surface: surface, isSunkenField: true, isCircle: true) {
                    if !lbl.isEmpty {
                        Text(String(lbl.prefix(2)))
                            .font(mainFont(defaultSize: max(11, min(width, height) * 0.34), defaultWeight: .bold))
                            .foregroundColor(mainColor(fallback: theme.accent))
                    } else {
                        Circle().stroke(theme.accent.opacity(0.40), lineWidth: 1).padding(4)
                    }
                }

            case .avatarLarge:
                StudioSurfaceShell(theme: theme, radius: 999, border: border, surface: surface, isSunkenField: true, isCircle: true) {
                    if !lbl.isEmpty {
                        Text(String(lbl.prefix(2)))
                            .font(mainFont(defaultSize: max(14, min(width, height) * 0.34), defaultWeight: .bold))
                            .foregroundColor(mainColor(fallback: theme.accent))
                    } else {
                        Circle().stroke(theme.accent.opacity(0.45), lineWidth: 1.2).padding(6)
                    }
                }

            case .qrMiniBox:
                StudioSurfaceShell(theme: theme, radius: max(8, min(radius, min(width, height) * 0.25)), border: border, surface: surface, isSunkenField: true) {
                    VStack(spacing: 4) {
                        if !hideIcon {
                            Image(systemName: ico.isEmpty ? "qrcode" : ico)
                                .font(.system(size: max(16, min(width, height) * (lbl.isEmpty ? 0.42 : 0.32)), weight: .light))
                                .foregroundColor(theme.mutedText.opacity(0.55))
                        }
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(mainFont(defaultSize: 10, defaultWeight: .semibold, defaultDesign: .monospaced))
                                .foregroundColor(mainColor(fallback: theme.mutedText))
                                .lineLimit(1)
                                .padding(.horizontal, 4)
                        }
                    }
                }

            // ===== 3. NÚT & CÔNG TẮC (6) =====
            case .btnPrimaryMini:
                StudioSurfaceShell(theme: theme, radius: max(8, min(radius, height * 0.38)), border: border, surface: surface, isAccentFilled: true) {
                    HStack(spacing: 5) {
                        if !ico.isEmpty {
                            Image(systemName: ico)
                                .font(.system(size: min(14, height * 0.34), weight: .bold))
                                .foregroundColor(mainColor(fallback: theme.accentText))
                        }
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(mainFont(defaultSize: min(14.5, max(10, height * 0.34)), defaultWeight: .bold))
                                .tracking(CGFloat(textConfig.letterSpacing))
                                .foregroundColor(mainColor(fallback: theme.accentText))
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                    }
                    .padding(.horizontal, 10)
                    .frame(maxWidth: .infinity, alignment: textConfig.alignment == .leading ? .center : textConfig.alignment.frameAlignment)
                }

            case .btnSecondaryMini:
                StudioSurfaceShell(theme: theme, radius: max(8, min(radius, height * 0.38)), border: border, surface: surface, isSunkenField: true) {
                    HStack(spacing: 5) {
                        if !ico.isEmpty {
                            Image(systemName: ico)
                                .font(.system(size: min(14, height * 0.34), weight: .semibold))
                                .foregroundColor(mainColor(fallback: theme.primaryText))
                        }
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(mainFont(defaultSize: min(14, max(10, height * 0.34)), defaultWeight: .semibold))
                                .tracking(CGFloat(textConfig.letterSpacing))
                                .foregroundColor(mainColor(fallback: theme.primaryText))
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                    }
                    .padding(.horizontal, 10)
                    .frame(maxWidth: .infinity, alignment: textConfig.alignment == .leading ? .center : textConfig.alignment.frameAlignment)
                }

            case .btnWidePrimary:
                StudioSurfaceShell(theme: theme, radius: max(10, min(radius, height * 0.36)), border: border, surface: surface, isAccentFilled: true) {
                    HStack(spacing: 6) {
                        if !ico.isEmpty {
                            Image(systemName: ico)
                                .font(.system(size: min(15, height * 0.34), weight: .bold))
                                .foregroundColor(mainColor(fallback: theme.accentText))
                        }
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(mainFont(defaultSize: min(15, max(11, height * 0.33)), defaultWeight: .bold))
                                .tracking(CGFloat(textConfig.letterSpacing))
                                .foregroundColor(mainColor(fallback: theme.accentText))
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                    }
                    .padding(.horizontal, 12)
                    .frame(maxWidth: .infinity, alignment: textConfig.alignment == .leading ? .center : textConfig.alignment.frameAlignment)
                }

            case .btnWideOutline:
                let rBtn = max(10, min(radius, height * 0.36))
                StudioSurfaceShell(theme: theme, radius: rBtn, border: border, surface: .outline) {
                    HStack(spacing: 6) {
                        if !ico.isEmpty {
                            Image(systemName: ico)
                                .font(.system(size: min(14, height * 0.34), weight: .semibold))
                                .foregroundColor(theme.accent)
                        }
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(mainFont(defaultSize: min(14.5, max(11, height * 0.33)), defaultWeight: .semibold))
                                .tracking(CGFloat(textConfig.letterSpacing))
                                .foregroundColor(mainColor(fallback: theme.primaryText))
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                    }
                    .padding(.horizontal, 12)
                    .frame(maxWidth: .infinity, alignment: textConfig.alignment == .leading ? .center : textConfig.alignment.frameAlignment)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: rBtn, style: .continuous)
                        .stroke(accentOn ? theme.accent : theme.border, lineWidth: 1.1)
                )

            case .switchToggle:
                let knob = max(16, height - 6)
                ZStack(alignment: isToggledOn ? .trailing : .leading) {
                    Capsule()
                        .fill(isToggledOn ? (accentOn ? theme.accent : theme.second) : theme.sunken)
                        .overlay(Capsule().stroke(isToggledOn ? Color.clear : theme.border, lineWidth: 1))
                    Circle()
                        .fill(isToggledOn ? (accentOn ? theme.accentText : theme.secondText) : theme.mutedText)
                        .frame(width: knob, height: knob)
                        .padding(3)
                }

            case .stepperCounter:
                StudioSurfaceShell(theme: theme, radius: max(8, min(radius, height * 0.36)), border: border, surface: surface, isSunkenField: true) {
                    HStack(spacing: 0) {
                        Image(systemName: "minus")
                            .font(.system(size: max(9, height * 0.30), weight: .bold))
                            .foregroundColor(theme.mutedText)
                            .frame(maxWidth: .infinity)
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(mainFont(defaultSize: max(10, height * 0.36), defaultWeight: .bold, defaultDesign: .monospaced))
                                .foregroundColor(mainColor(fallback: theme.primaryText))
                                .lineLimit(1)
                                .padding(.horizontal, 4)
                        } else {
                            Rectangle().fill(theme.border).frame(width: 1, height: height * 0.45)
                        }
                        Image(systemName: "plus")
                            .font(.system(size: max(9, height * 0.30), weight: .bold))
                            .foregroundColor(theme.accent)
                            .frame(maxWidth: .infinity)
                    }
                }

            // ===== 4. CHỈ SỐ & CHỮ (8) =====
            case .metricHeroSlot:
                StudioSurfaceShell(theme: theme, radius: max(8, min(radius, 16)), border: border, surface: surface, isSunkenField: true) {
                    VStack(alignment: textConfig.alignment.horizontalAlignment, spacing: 2) {
                        if !sub.isEmpty {
                            Text(sub)
                                .font(textConfig.resolvedSubFont(defaultSize: min(14, max(10, height * 0.24))))
                                .foregroundColor(theme.mutedText)
                                .lineLimit(1)
                        }
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(mainFont(defaultSize: min(28, max(14, height * (sub.isEmpty ? 0.46 : 0.38))), defaultWeight: .bold, defaultDesign: .monospaced))
                                .tracking(CGFloat(textConfig.letterSpacing))
                                .foregroundColor(mainColor(fallback: accentOn ? theme.accent : theme.primaryText))
                                .lineLimit(1)
                                .minimumScaleFactor(0.55)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: textConfig.alignment.frameAlignment)
                    .padding(.horizontal, 12)
                }

            case .metricTile:
                StudioSurfaceShell(theme: theme, radius: max(8, min(radius, 16)), border: border, surface: surface, isSunkenField: true) {
                    VStack(alignment: textConfig.alignment.horizontalAlignment, spacing: 3) {
                        if !sub.isEmpty {
                            Text(sub)
                                .font(textConfig.resolvedSubFont(defaultSize: 12))
                                .foregroundColor(theme.mutedText)
                                .lineLimit(1)
                        }
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(mainFont(defaultSize: min(17, max(10.5, height * 0.28)), defaultWeight: .bold, defaultDesign: .monospaced))
                                .tracking(CGFloat(textConfig.letterSpacing))
                                .foregroundColor(mainColor(fallback: accentOn ? theme.accent : theme.primaryText))
                                .lineLimit(1)
                                .minimumScaleFactor(0.6)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: textConfig.alignment.frameAlignment)
                    .padding(10)
                }

            case .titleBarSlot:
                Group {
                    if !lbl.isEmpty || !sub.isEmpty {
                        VStack(alignment: textConfig.alignment.horizontalAlignment, spacing: 2) {
                            if !lbl.isEmpty {
                                Text(lbl)
                                    .font(mainFont(defaultSize: min(22, max(12, height * 0.56)), defaultWeight: .bold))
                                    .tracking(CGFloat(textConfig.letterSpacing))
                                    .foregroundColor(mainColor(fallback: accentOn ? theme.accent : theme.primaryText))
                                    .multilineTextAlignment(textConfig.alignment.multilineAlignment)
                                    .lineLimit(2)
                                    .minimumScaleFactor(0.65)
                            }
                            if !sub.isEmpty {
                                Text(sub)
                                    .font(textConfig.resolvedSubFont(defaultSize: 13))
                                    .foregroundColor(theme.mutedText)
                                    .lineLimit(1)
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: textConfig.alignment.frameAlignment)
                    } else {
                        StudioSurfaceShell(theme: theme, radius: max(6, min(radius, 10)), border: border, surface: surface, isSunkenField: true) {
                            EmptyView()
                        }
                    }
                }

            case .subtitleSlot:
                Group {
                    if !lbl.isEmpty {
                        Text(lbl)
                            .font(mainFont(defaultSize: min(15, max(10.5, height * 0.44)), defaultWeight: .regular))
                            .tracking(CGFloat(textConfig.letterSpacing))
                            .foregroundColor(mainColor(fallback: theme.mutedText))
                            .multilineTextAlignment(textConfig.alignment.multilineAlignment)
                            .lineLimit(3)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: textConfig.alignment.frameAlignment)
                    } else {
                        StudioSurfaceShell(theme: theme, radius: max(6, min(radius, 10)), border: border, surface: surface, isSunkenField: true) {
                            EmptyView()
                        }
                    }
                }

            case .kvRowSlot:
                StudioSurfaceShell(theme: theme, radius: max(6, min(radius, 14)), border: border, surface: surface, isSunkenField: true) {
                    HStack(spacing: 8) {
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(mainFont(defaultSize: min(13, max(10, height * 0.34)), defaultWeight: .medium))
                                .foregroundColor(mainColor(fallback: theme.mutedText))
                                .lineLimit(1)
                        }
                        Spacer(minLength: 4)
                        if !sub.isEmpty {
                            Text(sub)
                                .font(mainFont(defaultSize: min(13, max(10, height * 0.34)), defaultWeight: .bold, defaultDesign: .monospaced))
                                .foregroundColor(accentOn ? theme.accent : theme.primaryText)
                                .lineLimit(1)
                        }
                    }
                    .padding(.horizontal, 11)
                }

            case .sparkChartMini:
                StudioSurfaceShell(theme: theme, radius: max(8, min(radius, 16)), border: border, surface: surface, isSunkenField: true) {
                    let bars: [CGFloat] = [0.35, 0.58, 0.42, 0.78, 0.64, 0.92, 0.70]
                    VStack(alignment: .leading, spacing: 4) {
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(mainFont(defaultSize: 10.5, defaultWeight: .semibold, defaultDesign: .monospaced))
                                .foregroundColor(mainColor(fallback: theme.mutedText))
                                .lineLimit(1)
                        }
                        let maxBarH = max(10, height - (lbl.isEmpty ? 18 : 34))
                        HStack(alignment: .bottom, spacing: 6) {
                            ForEach(Array(bars.enumerated()), id: \.offset) { idx, ratio in
                                RoundedRectangle(cornerRadius: 4, style: .continuous)
                                    .fill(idx == 5 ? theme.accent : theme.accent.opacity(0.28))
                                    .frame(maxWidth: .infinity)
                                    .frame(height: max(6, maxBarH * ratio))
                            }
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                }

            case .freeText:
                ZStack {
                    if lbl.isEmpty && sub.isEmpty {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(theme.border.opacity(0.7), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                        Text("Chạm đúp để gõ chữ")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(theme.mutedText.opacity(0.75))
                            .lineLimit(1)
                            .padding(.horizontal, 6)
                    } else {
                        VStack(alignment: textConfig.alignment.horizontalAlignment, spacing: 2) {
                            if !lbl.isEmpty {
                                Text(lbl)
                                    .font(mainFont(defaultSize: min(24, max(12, height * 0.48)), defaultWeight: .semibold))
                                    .tracking(CGFloat(textConfig.letterSpacing))
                                    .foregroundColor(mainColor(fallback: accentOn ? theme.accent : theme.primaryText))
                                    .multilineTextAlignment(textConfig.alignment.multilineAlignment)
                                    .minimumScaleFactor(0.6)
                            }
                            if !sub.isEmpty {
                                Text(sub)
                                    .font(textConfig.resolvedSubFont(defaultSize: 13))
                                    .foregroundColor(theme.mutedText)
                                    .multilineTextAlignment(textConfig.alignment.multilineAlignment)
                                    .lineLimit(2)
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: textConfig.alignment.frameAlignment)
                        .padding(.horizontal, 4)
                    }
                }

            case .bigNumber:
                ZStack {
                    if lbl.isEmpty && sub.isEmpty {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(theme.accent.opacity(0.45), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                        Text("0.000đ")
                            .font(.system(size: 20, weight: .bold, design: .monospaced))
                            .foregroundColor(theme.mutedText.opacity(0.65))
                    } else {
                        VStack(alignment: textConfig.alignment.horizontalAlignment, spacing: 2) {
                            if !sub.isEmpty {
                                Text(sub)
                                    .font(textConfig.resolvedSubFont(defaultSize: 13))
                                    .foregroundColor(theme.mutedText)
                                    .lineLimit(1)
                            }
                            if !lbl.isEmpty {
                                Text(lbl)
                                    .font(mainFont(defaultSize: min(34, max(16, height * 0.56)), defaultWeight: .bold, defaultDesign: .monospaced))
                                    .tracking(CGFloat(textConfig.letterSpacing))
                                    .foregroundColor(mainColor(fallback: accentOn ? theme.accent : theme.primaryText))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.55)
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: textConfig.alignment.frameAlignment)
                        .padding(.horizontal, 4)
                    }
                }

            // ===== 5. Ô NHẬP & TIẾN ĐỘ (6) =====
            case .inputMini:
                StudioSurfaceShell(theme: theme, radius: max(8, min(radius, height * 0.34)), border: border, surface: surface, isSunkenField: true) {
                    HStack {
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(mainFont(defaultSize: min(14, max(10.5, height * 0.32)), defaultWeight: .regular))
                                .foregroundColor(mainColor(fallback: theme.mutedText))
                                .lineLimit(1)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 12)
                }

            case .searchMini:
                StudioSurfaceShell(theme: theme, radius: 999, border: border, surface: surface, isSunkenField: true, isPill: true) {
                    HStack(spacing: 7) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: min(14, height * 0.34), weight: .semibold))
                            .foregroundColor(theme.mutedText)
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(mainFont(defaultSize: min(13.5, max(10.5, height * 0.33)), defaultWeight: .regular))
                                .foregroundColor(mainColor(fallback: theme.mutedText))
                                .lineLimit(1)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 12)
                }

            case .dropdownMini:
                StudioSurfaceShell(theme: theme, radius: max(8, min(radius, height * 0.34)), border: border, surface: surface, isSunkenField: true) {
                    HStack {
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(mainFont(defaultSize: min(13.5, max(10.5, height * 0.33)), defaultWeight: .medium))
                                .foregroundColor(mainColor(fallback: theme.primaryText))
                                .lineLimit(1)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.down")
                            .font(.system(size: max(9, height * 0.28), weight: .bold))
                            .foregroundColor(theme.accent)
                    }
                    .padding(.horizontal, 12)
                }

            case .progressThin:
                VStack(alignment: textConfig.alignment.horizontalAlignment, spacing: 4) {
                    if !lbl.isEmpty {
                        HStack {
                            Text(lbl)
                                .font(mainFont(defaultSize: 10.5, defaultWeight: .semibold, defaultDesign: .monospaced))
                                .foregroundColor(mainColor(fallback: theme.mutedText))
                                .lineLimit(1)
                            if !sub.isEmpty {
                                Spacer()
                                Text(sub)
                                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                                    .foregroundColor(theme.accent)
                            }
                        }
                    }
                    let barH = max(6, min(12, height * (lbl.isEmpty ? 0.42 : 0.26)))
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(theme.sunken)
                            .overlay(Capsule().stroke(theme.border.opacity(0.65), lineWidth: 0.7))
                            .frame(height: barH)
                        Capsule()
                            .fill(LinearGradient(colors: [theme.accent, theme.second], startPoint: .leading, endPoint: .trailing))
                            .frame(width: max(18, width * 0.64), height: barH)
                    }
                }

            case .sliderBarMini:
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

            case .codeCopySlot:
                StudioSurfaceShell(theme: theme, radius: max(8, min(radius, height * 0.34)), border: border, surface: surface, isSunkenField: true) {
                    HStack(spacing: 8) {
                        if !lbl.isEmpty {
                            Text(lbl)
                                .font(mainFont(defaultSize: min(13, max(10, height * 0.32)), defaultWeight: .semibold, defaultDesign: .monospaced))
                                .foregroundColor(mainColor(fallback: theme.primaryText))
                                .lineLimit(1)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "doc.on.doc")
                            .font(.system(size: max(10, height * 0.30), weight: .semibold))
                            .foregroundColor(theme.accent)
                    }
                    .padding(.horizontal, 12)
                }

            // ===== 6. Ô CON & NGĂN CÁCH (6) =====
            case .subCardBox, .subSquareTile:
                StudioSurfaceShell(theme: theme, radius: max(8, min(radius, 18)), border: border, surface: surface, isSunkenField: true) {
                    if !lbl.isEmpty || !sub.isEmpty {
                        VStack(alignment: textConfig.alignment.horizontalAlignment, spacing: 3) {
                            if !lbl.isEmpty {
                                Text(lbl)
                                    .font(mainFont(defaultSize: 13.5, defaultWeight: .semibold))
                                    .tracking(CGFloat(textConfig.letterSpacing))
                                    .foregroundColor(mainColor(fallback: theme.primaryText))
                                    .multilineTextAlignment(textConfig.alignment.multilineAlignment)
                                    .lineLimit(2)
                            }
                            if !sub.isEmpty {
                                Text(sub)
                                    .font(textConfig.resolvedSubFont(defaultSize: 12))
                                    .foregroundColor(theme.mutedText)
                                    .multilineTextAlignment(textConfig.alignment.multilineAlignment)
                                    .lineLimit(2)
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: textConfig.alignment.frameAlignment)
                        .padding(10)
                    }
                }

            case .dividerLine:
                if !lbl.isEmpty {
                    HStack(spacing: 8) {
                        Rectangle().fill(accentOn ? theme.accent.opacity(0.6) : theme.border.opacity(0.85)).frame(height: 1)
                        Text(lbl)
                            .font(mainFont(defaultSize: 10, defaultWeight: .semibold, defaultDesign: .monospaced))
                            .foregroundColor(mainColor(fallback: theme.mutedText))
                            .lineLimit(1)
                        Rectangle().fill(accentOn ? theme.accent.opacity(0.6) : theme.border.opacity(0.85)).frame(height: 1)
                    }
                } else {
                    Rectangle()
                        .fill(accentOn ? theme.accent.opacity(0.6) : theme.border.opacity(0.85))
                        .frame(height: 1)
                }

            case .spacerGap:
                ZStack {
                    RoundedRectangle(cornerRadius: max(6, min(radius, 14)), style: .continuous)
                        .stroke(accentOn ? theme.accent.opacity(0.65) : theme.border, style: StrokeStyle(lineWidth: 1.1, dash: [5, 4]))
                    if !lbl.isEmpty {
                        Text(lbl)
                            .font(mainFont(defaultSize: 12, defaultWeight: .medium))
                            .foregroundColor(mainColor(fallback: theme.mutedText))
                            .lineLimit(2)
                            .padding(8)
                    }
                }

            case .chevronRowMini:
                StudioSurfaceShell(theme: theme, radius: max(8, min(radius, height * 0.34)), border: border, surface: surface, isSunkenField: true) {
                    HStack(spacing: 8) {
                        VStack(alignment: .leading, spacing: 1) {
                            if !lbl.isEmpty {
                                Text(lbl)
                                    .font(mainFont(defaultSize: min(13.5, max(10.5, height * 0.33)), defaultWeight: .medium))
                                    .foregroundColor(mainColor(fallback: theme.primaryText))
                                    .lineLimit(1)
                            }
                            if !sub.isEmpty {
                                Text(sub)
                                    .font(textConfig.resolvedSubFont(defaultSize: 11.5))
                                    .foregroundColor(theme.mutedText)
                                    .lineLimit(1)
                            }
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.right")
                            .font(.system(size: max(10, height * 0.28), weight: .semibold))
                            .foregroundColor(theme.mutedText)
                    }
                    .padding(.horizontal, 12)
                }

            case .alertStripMini:
                StudioSurfaceShell(theme: theme, radius: max(8, min(radius, height * 0.34)), border: border, surface: surface, isSunkenField: true) {
                    HStack(spacing: 9) {
                        Capsule()
                            .fill(accentOn ? theme.accent : theme.second)
                            .frame(width: 3.5, height: max(14, height * 0.55))
                        VStack(alignment: .leading, spacing: 1) {
                            if !lbl.isEmpty {
                                Text(lbl)
                                    .font(mainFont(defaultSize: min(13, max(10, height * 0.32)), defaultWeight: .medium))
                                    .foregroundColor(mainColor(fallback: theme.primaryText))
                                    .lineLimit(1)
                            }
                            if !sub.isEmpty {
                                Text(sub)
                                    .font(textConfig.resolvedSubFont(defaultSize: 11.5))
                                    .foregroundColor(theme.mutedText)
                                    .lineLimit(1)
                            }
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 10)
                }
            }
        }
        .frame(width: width, height: height)
    }
}

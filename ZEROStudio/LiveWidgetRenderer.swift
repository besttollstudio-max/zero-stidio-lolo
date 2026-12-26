import SwiftUI

struct LiveWidgetPieceView: View {
    let kind: StudioWidgetKind
    let width: CGFloat
    let height: CGFloat
    let tone: StudioSemanticTone
    var customAccent: Color? = nil
    var customSoftBg: Color? = nil
    var customOnSolid: Color? = nil
    let isOn: Bool
    let titleText: String
    var isPreviewMode: Bool = false
    var isDisabled: Bool = false
    var hideBackground: Bool = false
    var onToggle: (() -> Void)? = nil

    private var accent: Color { customAccent ?? tone.color }
    private var softBg: Color { customSoftBg ?? tone.softBg }
    private var onSolidText: Color { customOnSolid ?? tone.onSolidText }
    private var labelStr: String {
        titleText.isEmpty ? kind.defaultTitleText : titleText
    }

    var body: some View {
        let content = widgetCore
            .frame(width: width, height: height)
            .opacity(isDisabled ? 0.38 : 1.0)

        if isPreviewMode && !isDisabled, let onToggle = onToggle {
            Button(action: onToggle) {
                content.contentShape(Rectangle())
            }
            .buttonStyle(ZeroScaleButtonStyle(scale: 0.95))
        } else {
            content
        }
    }

    @ViewBuilder
    private var widgetCore: some View {
        switch kind {

        // =====================================================================
        // MARK: - 8 SWITCHES (APPLE iOS & DARK WEB)
        // =====================================================================

        case .iosClassic:
            let knob = max(14, height - 4)
            ZStack(alignment: isOn ? .trailing : .leading) {
                Capsule()
                    .fill(isOn ? accent : Color(red: 56/255, green: 60/255, blue: 72/255))
                Circle()
                    .fill(Color.white)
                    .frame(width: knob, height: knob)
                    .shadow(color: Color.black.opacity(0.28), radius: 2.5, y: 1)
                    .padding(2)
            }
            .animation(.spring(response: 0.26, dampingFraction: 0.72), value: isOn)

        case .iosIO:
            let knob = max(14, height - 4)
            ZStack {
                Capsule()
                    .fill(isOn ? accent : Color(red: 56/255, green: 60/255, blue: 72/255))
                HStack {
                    RoundedRectangle(cornerRadius: 1)
                        .fill(Color.white.opacity(isOn ? 0.92 : 0.0))
                        .frame(width: 2, height: max(8, height * 0.36))
                        .padding(.leading, max(8, width * 0.18))
                    Spacer()
                    Circle()
                        .stroke(Color.white.opacity(isOn ? 0.0 : 0.72), lineWidth: 1.6)
                        .frame(width: max(7, height * 0.30), height: max(7, height * 0.30))
                        .padding(.trailing, max(7, width * 0.15))
                }
                HStack {
                    if isOn { Spacer(minLength: 0) }
                    Circle()
                        .fill(Color.white)
                        .frame(width: knob, height: knob)
                        .shadow(color: Color.black.opacity(0.28), radius: 2.5, y: 1)
                        .padding(2)
                    if !isOn { Spacer(minLength: 0) }
                }
            }
            .animation(.spring(response: 0.26, dampingFraction: 0.72), value: isOn)

        case .iosIcon:
            let knob = max(16, height - 4)
            ZStack(alignment: isOn ? .trailing : .leading) {
                Capsule()
                    .fill(isOn ? accent : Color(red: 46/255, green: 51/255, blue: 64/255))
                    .overlay(Capsule().stroke(isOn ? accent.opacity(0.5) : ZeroTheme.hairline, lineWidth: 0.9))
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .shadow(color: Color.black.opacity(0.28), radius: 2.5, y: 1)
                    Image(systemName: isOn ? "checkmark" : "xmark")
                        .font(.system(size: max(8, knob * 0.44), weight: .heavy))
                        .foregroundColor(isOn ? accent : ZeroTheme.textMuted)
                }
                .frame(width: knob, height: knob)
                .padding(2)
            }
            .animation(.spring(response: 0.26, dampingFraction: 0.72), value: isOn)

        case .iosCompact:
            let knob = max(12, height - 4)
            ZStack(alignment: isOn ? .trailing : .leading) {
                Capsule()
                    .fill(isOn ? accent : ZeroTheme.bgBtnMuted)
                    .overlay(Capsule().stroke(isOn ? Color.clear : ZeroTheme.borderOuter, lineWidth: 1))
                Circle()
                    .fill(Color.white)
                    .frame(width: knob, height: knob)
                    .padding(2)
            }
            .animation(.spring(response: 0.22, dampingFraction: 0.74), value: isOn)

        case .pillOnOff:
            let knob = max(14, height - 6)
            ZStack {
                Capsule()
                    .fill(isOn ? softBg : ZeroTheme.bgInput)
                    .overlay(Capsule().stroke(isOn ? accent.opacity(0.65) : ZeroTheme.hairline, lineWidth: 1.1))
                HStack(spacing: 0) {
                    if isOn {
                        Text(labelStr.isEmpty ? "BẬT" : labelStr)
                            .font(.system(size: max(8.5, height * 0.34), weight: .bold, design: .monospaced))
                            .foregroundColor(accent)
                            .lineLimit(1)
                            .padding(.leading, 9)
                        Spacer(minLength: 2)
                        Circle()
                            .fill(accent)
                            .frame(width: knob, height: knob)
                            .shadow(color: accent.opacity(0.65), radius: 4)
                            .padding(.trailing, 3)
                    } else {
                        Circle()
                            .fill(ZeroTheme.textMuted)
                            .frame(width: knob, height: knob)
                            .padding(.leading, 3)
                        Spacer(minLength: 2)
                        Text("TẮT")
                            .font(.system(size: max(8.5, height * 0.34), weight: .bold, design: .monospaced))
                            .foregroundColor(ZeroTheme.textMuted)
                            .lineLimit(1)
                            .padding(.trailing, 9)
                    }
                }
            }
            .animation(.spring(response: 0.26, dampingFraction: 0.76), value: isOn)

        case .neonGlow:
            let knob = max(14, height - 6)
            ZStack(alignment: isOn ? .trailing : .leading) {
                Capsule()
                    .fill(isOn ? accent.opacity(0.22) : ZeroTheme.bgInner)
                    .overlay(Capsule().stroke(isOn ? accent : ZeroTheme.borderOuter, lineWidth: 1.5))
                    .shadow(color: isOn ? accent.opacity(0.55) : .clear, radius: 7)
                Circle()
                    .fill(isOn ? accent : ZeroTheme.textMuted)
                    .frame(width: knob, height: knob)
                    .shadow(color: isOn ? accent.opacity(0.85) : .clear, radius: 5)
                    .padding(3)
            }
            .animation(.spring(response: 0.25, dampingFraction: 0.72), value: isOn)

        case .powerButton:
            let iconSz = max(14, min(width, height) * (hideBackground ? 0.64 : 0.44))
            ZStack {
                if !hideBackground {
                    Circle()
                        .fill(isOn ? softBg : ZeroTheme.bgInput)
                        .overlay(Circle().stroke(isOn ? accent : ZeroTheme.borderOuter, lineWidth: 1.6))
                        .shadow(color: isOn ? accent.opacity(0.5) : .clear, radius: 7)
                }
                Image(systemName: "power")
                    .font(.system(size: iconSz, weight: .bold))
                    .foregroundColor(isOn ? accent : ZeroTheme.textMuted)
                    .shadow(color: (hideBackground && isOn) ? accent.opacity(0.55) : .clear, radius: 5)
            }
            .animation(.spring(response: 0.24, dampingFraction: 0.75), value: isOn)

        case .checkboxToggle:
            let side = min(width, height)
            ZStack {
                RoundedRectangle(cornerRadius: max(5, side * 0.26), style: .continuous)
                    .fill(isOn ? accent : ZeroTheme.bgInput)
                    .overlay(
                        RoundedRectangle(cornerRadius: max(5, side * 0.26), style: .continuous)
                            .stroke(isOn ? accent : ZeroTheme.borderInner, lineWidth: 1.4)
                    )
                if isOn {
                    Image(systemName: "checkmark")
                        .font(.system(size: max(10, side * 0.52), weight: .heavy))
                        .foregroundColor(onSolidText)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .frame(width: side, height: side)
            .animation(.spring(response: 0.22, dampingFraction: 0.72), value: isOn)

        // =====================================================================
        // MARK: - 10 ANIMATED LOADERS & PROGRESS BARS (60FPS TIMELINEVIEW)
        // =====================================================================

        case .barLinear:
            TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: !isOn)) { ctx in
                let t = ctx.date.timeIntervalSinceReferenceDate
                let raw = (t * 0.32).truncatingRemainder(dividingBy: 1.15)
                let pct = isOn ? min(1.0, raw) : 0.65
                VStack(spacing: 3) {
                    if height >= 20 {
                        HStack {
                            Text(labelStr.isEmpty ? "Đang tải..." : labelStr)
                                .font(.system(size: 9.2, weight: .semibold, design: .monospaced))
                                .foregroundColor(ZeroTheme.textPrimary)
                                .lineLimit(1)
                            Spacer(minLength: 4)
                            Text("\(Int(pct * 100))%")
                                .font(.system(size: 9.2, weight: .bold, design: .monospaced))
                                .monospacedDigit()
                                .foregroundColor(accent)
                        }
                    }
                    ZStack(alignment: .leading) {
                        Capsule().fill(ZeroTheme.bgInput)
                        Capsule()
                            .fill(accent)
                            .frame(width: max(6, width * CGFloat(pct)))
                    }
                    .frame(height: max(5, min(9, height * 0.36)))
                }
            }

        case .barStriped:
            TimelineView(.animation(minimumInterval: 1.0 / 40.0, paused: !isOn)) { ctx in
                let t = ctx.date.timeIntervalSinceReferenceDate
                let phase = CGFloat((t * 48).truncatingRemainder(dividingBy: 16))
                let fillW = width * 0.78
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(ZeroTheme.bgInput)
                        .overlay(Capsule().stroke(ZeroTheme.hairline, lineWidth: 0.8))
                    ZStack(alignment: .leading) {
                        Capsule().fill(accent)
                        Canvas { g, sz in
                            var x: CGFloat = -sz.height + phase - 16
                            while x < sz.width + sz.height {
                                var p = Path()
                                p.move(to: CGPoint(x: x, y: sz.height))
                                p.addLine(to: CGPoint(x: x + 6, y: sz.height))
                                p.addLine(to: CGPoint(x: x + 6 + sz.height * 0.8, y: 0))
                                p.addLine(to: CGPoint(x: x + sz.height * 0.8, y: 0))
                                p.closeSubpath()
                                g.fill(p, with: .color(Color.white.opacity(0.28)))
                                x += 16
                            }
                        }
                        .clipShape(Capsule())
                    }
                    .frame(width: max(10, fillW))
                }
                .frame(height: max(7, min(16, height)))
            }

        case .barNeonGlow:
            TimelineView(.animation(minimumInterval: 1.0 / 45.0, paused: !isOn)) { ctx in
                let t = ctx.date.timeIntervalSinceReferenceDate
                let pct = isOn ? (0.12 + 0.86 * (0.5 + 0.5 * sin(t * 1.9))) : 0.72
                let barH = max(5, min(10, height * 0.55))
                let fillW = max(10, width * CGFloat(pct))
                ZStack(alignment: .leading) {
                    Capsule().fill(ZeroTheme.bgInput)
                    Capsule()
                        .fill(LinearGradient(colors: [accent.opacity(0.35), accent], startPoint: .leading, endPoint: .trailing))
                        .frame(width: fillW)
                        .shadow(color: accent.opacity(0.65), radius: 5)
                    Circle()
                        .fill(Color.white)
                        .frame(width: barH + 3, height: barH + 3)
                        .shadow(color: accent, radius: 5)
                        .offset(x: max(0, fillW - (barH + 3) * 0.6))
                }
                .frame(height: barH)
            }

        case .barSegmented:
            TimelineView(.animation(minimumInterval: 1.0 / 16.0, paused: !isOn)) { ctx in
                let t = ctx.date.timeIntervalSinceReferenceDate
                let lit = isOn ? (Int(t * 5.0) % 11) : 7
                HStack(spacing: 3) {
                    ForEach(0..<10, id: \.self) { idx in
                        let on = idx < lit
                        RoundedRectangle(cornerRadius: 3, style: .continuous)
                            .fill(on ? accent : ZeroTheme.bgInput)
                            .overlay(
                                RoundedRectangle(cornerRadius: 3, style: .continuous)
                                    .stroke(on ? accent.opacity(0.5) : ZeroTheme.hairline, lineWidth: 0.7)
                            )
                            .shadow(color: on ? accent.opacity(0.42) : .clear, radius: 3)
                    }
                }
                .frame(height: max(8, min(16, height)))
            }

        case .barIndeterminate:
            TimelineView(.animation(minimumInterval: 1.0 / 45.0, paused: !isOn)) { ctx in
                let t = ctx.date.timeIntervalSinceReferenceDate
                let travel = 0.5 + 0.5 * sin(t * 2.8)
                let segW = max(26, width * 0.34)
                let barH = max(5, min(10, height * 0.6))
                ZStack(alignment: .leading) {
                    Capsule().fill(ZeroTheme.bgInput)
                    Capsule()
                        .fill(LinearGradient(colors: [accent.opacity(0.25), accent, accent.opacity(0.25)], startPoint: .leading, endPoint: .trailing))
                        .frame(width: segW, height: barH)
                        .shadow(color: accent.opacity(0.5), radius: 4)
                        .offset(x: CGFloat(travel) * max(0, width - segW))
                }
                .frame(width: width, height: barH)
                .clipShape(Capsule())
            }

        case .spinArc:
            let side = min(width, height)
            TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: !isOn)) { ctx in
                let deg = (ctx.date.timeIntervalSinceReferenceDate * 360.0).truncatingRemainder(dividingBy: 360.0)
                ZStack {
                    Circle()
                        .stroke(accent.opacity(0.18), lineWidth: max(2.2, side * 0.12))
                    Circle()
                        .trim(from: 0.1, to: 0.82)
                        .stroke(accent, style: StrokeStyle(lineWidth: max(2.2, side * 0.12), lineCap: .round))
                        .rotationEffect(.degrees(isOn ? deg : 0))
                }
                .frame(width: side - 4, height: side - 4)
            }

        case .spinDualRing:
            let side = min(width, height)
            TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: !isOn)) { ctx in
                let t = ctx.date.timeIntervalSinceReferenceDate
                let deg1 = (t * 280.0).truncatingRemainder(dividingBy: 360.0)
                let deg2 = (-t * 420.0).truncatingRemainder(dividingBy: 360.0)
                let lw = max(2.0, side * 0.09)
                ZStack {
                    Circle()
                        .trim(from: 0.08, to: 0.72)
                        .stroke(accent, style: StrokeStyle(lineWidth: lw, lineCap: .round))
                        .frame(width: side - 4, height: side - 4)
                        .rotationEffect(.degrees(isOn ? deg1 : 0))
                    Circle()
                        .trim(from: 0.15, to: 0.65)
                        .stroke(ZeroTheme.green, style: StrokeStyle(lineWidth: lw, lineCap: .round))
                        .frame(width: max(10, side * 0.58), height: max(10, side * 0.58))
                        .rotationEffect(.degrees(isOn ? deg2 : 0))
                }
            }

        case .ringPercent:
            let side = min(width, height)
            TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: !isOn)) { ctx in
                let t = ctx.date.timeIntervalSinceReferenceDate
                let raw = (t * 0.30).truncatingRemainder(dividingBy: 1.15)
                let pct = isOn ? min(1.0, raw) : 0.78
                let lw = max(3.0, side * 0.10)
                ZStack {
                    Circle().stroke(ZeroTheme.bgInput, lineWidth: lw)
                    Circle()
                        .trim(from: 0, to: CGFloat(pct))
                        .stroke(accent, style: StrokeStyle(lineWidth: lw, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Text("\(Int(pct * 100))%")
                        .font(.system(size: max(9, side * 0.24), weight: .bold, design: .monospaced))
                        .monospacedDigit()
                        .foregroundColor(ZeroTheme.textWhite)
                }
                .frame(width: side - 4, height: side - 4)
            }

        case .dotsBounce:
            TimelineView(.animation(minimumInterval: 1.0 / 45.0, paused: !isOn)) { ctx in
                let t = ctx.date.timeIntervalSinceReferenceDate * 5.2
                let dotD = max(6, min(12, min(height * 0.44, width * 0.22)))
                HStack(spacing: max(4, dotD * 0.6)) {
                    ForEach(0..<3, id: \.self) { idx in
                        let wave = isOn ? max(0, sin(t - Double(idx) * 0.9)) : 0.3
                        Circle()
                            .fill(accent.opacity(0.45 + 0.55 * wave))
                            .frame(width: dotD, height: dotD)
                            .offset(y: CGFloat(-wave * Double(dotD * 0.65)))
                    }
                }
            }

        case .waveBars:
            TimelineView(.animation(minimumInterval: 1.0 / 45.0, paused: !isOn)) { ctx in
                let t = ctx.date.timeIntervalSinceReferenceDate * 5.6
                let barW = max(3.5, min(7, (width - 16) / 5.0))
                HStack(spacing: max(3, barW * 0.65)) {
                    ForEach(0..<5, id: \.self) { idx in
                        let v = isOn ? (0.28 + 0.72 * (0.5 + 0.5 * sin(t + Double(idx) * 0.85))) : 0.45
                        Capsule()
                            .fill(accent)
                            .frame(width: barW, height: max(6, height * CGFloat(v)))
                    }
                }
            }

        // =====================================================================
        // MARK: - 8 LIVE SERVER STATUS DOTS (TOGGLEABLE ONLINE ↔ OFFLINE!)
        // =====================================================================

        case .dotPulse:
            let d = max(8, min(width, height) * 0.56)
            let activeColor = isOn ? accent : ZeroTheme.red
            TimelineView(.animation(minimumInterval: 1.0 / 40.0, paused: !isOn)) { ctx in
                let p = isOn ? (0.5 + 0.5 * sin(ctx.date.timeIntervalSinceReferenceDate * 3.2)) : 0.0
                Circle()
                    .fill(activeColor)
                    .frame(width: d, height: d)
                    .scaleEffect(isOn ? (0.90 + 0.24 * p) : 0.90)
                    .shadow(color: activeColor.opacity(isOn ? (0.35 + 0.60 * p) : 0.25), radius: isOn ? (2 + 5 * p) : 2)
            }

        case .dotRadar:
            let d = max(8, min(width, height) * 0.38)
            let activeColor = isOn ? accent : ZeroTheme.red
            TimelineView(.animation(minimumInterval: 1.0 / 45.0, paused: !isOn)) { ctx in
                let prog = isOn ? (ctx.date.timeIntervalSinceReferenceDate * 0.85).truncatingRemainder(dividingBy: 1.0) : 0.0
                ZStack {
                    if isOn {
                        Circle()
                            .stroke(activeColor.opacity(1.0 - prog), lineWidth: 1.6)
                            .frame(width: d * CGFloat(1.0 + 1.55 * prog), height: d * CGFloat(1.0 + 1.55 * prog))
                    }
                    Circle()
                        .fill(activeColor)
                        .frame(width: d, height: d)
                        .shadow(color: activeColor.opacity(0.75), radius: 3)
                }
            }

        case .dotDoubleRing:
            let d = max(8, min(width, height) * (hideBackground ? 0.56 : 0.36))
            let activeColor = isOn ? accent : ZeroTheme.textMuted
            TimelineView(.animation(minimumInterval: 1.0 / 40.0, paused: !isOn)) { ctx in
                let p = isOn ? (0.5 + 0.5 * sin(ctx.date.timeIntervalSinceReferenceDate * 2.8)) : 0.0
                ZStack {
                    if !hideBackground {
                        Circle()
                            .fill(activeColor.opacity(isOn ? (0.10 + 0.14 * p) : 0.08))
                            .frame(width: d * CGFloat(2.2 + 0.35 * p), height: d * CGFloat(2.2 + 0.35 * p))
                        Circle()
                            .fill(activeColor.opacity(isOn ? (0.24 + 0.18 * p) : 0.16))
                            .frame(width: d * 1.55, height: d * 1.55)
                    }
                    Circle()
                        .fill(activeColor)
                        .frame(width: d, height: d)
                        .scaleEffect(hideBackground && isOn ? (0.92 + 0.18 * p) : 1.0)
                        .shadow(color: hideBackground ? activeColor.opacity(isOn ? (0.45 + 0.45 * p) : 0.2) : .clear, radius: 5)
                }
            }

        case .dotOnlineBadge:
            let activeColor = isOn ? accent : ZeroTheme.red
            let bgColor = isOn ? softBg : ZeroTheme.badgeRedBg
            let customEmpty = hideBackground && titleText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            let txt = customEmpty ? "" : (isOn ? (labelStr.isEmpty ? "SERVER ONLINE" : labelStr) : "SERVER OFFLINE")
            TimelineView(.animation(minimumInterval: 1.0 / 35.0, paused: !isOn)) { ctx in
                let p = isOn ? (0.5 + 0.5 * sin(ctx.date.timeIntervalSinceReferenceDate * 3.4)) : 0.0
                HStack(spacing: 6) {
                    Circle()
                        .fill(activeColor)
                        .frame(width: customEmpty ? max(10, min(width, height) * 0.5) : 8, height: customEmpty ? max(10, min(width, height) * 0.5) : 8)
                        .scaleEffect(isOn ? (0.92 + 0.2 * p) : 0.92)
                        .shadow(color: activeColor.opacity(isOn ? (0.35 + 0.6 * p) : 0.25), radius: isOn ? (2 + 4 * p) : 2)
                    if !txt.isEmpty {
                        Text(txt)
                            .font(.system(size: max(9.5, min(13, height * 0.42)), weight: .bold, design: .monospaced))
                            .foregroundColor(activeColor)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                }
                .padding(.horizontal, hideBackground ? 2 : 10)
                .frame(width: width, height: height)
                .background(hideBackground ? Color.clear : bgColor.opacity(0.75))
                .clipShape(Capsule())
                .overlay(Capsule().stroke(hideBackground ? Color.clear : activeColor.opacity(0.5), lineWidth: 1))
            }

        case .dotLivePill:
            let activeColor = isOn ? accent : ZeroTheme.textMuted
            let customEmpty = hideBackground && titleText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            let txt = customEmpty ? "" : (isOn ? (labelStr.isEmpty ? "LIVE" : labelStr) : "OFF")
            TimelineView(.animation(minimumInterval: 1.0 / 40.0, paused: !isOn)) { ctx in
                let prog = isOn ? (ctx.date.timeIntervalSinceReferenceDate * 1.1).truncatingRemainder(dividingBy: 1.0) : 0.0
                let dotSz: CGFloat = customEmpty ? max(8.5, min(width, height) * 0.42) : 6.5
                HStack(spacing: 5) {
                    ZStack {
                        if isOn {
                            Circle()
                                .stroke(activeColor.opacity(1.0 - prog), lineWidth: 1.4)
                                .frame(width: dotSz + CGFloat(10 * prog), height: dotSz + CGFloat(10 * prog))
                        }
                        Circle().fill(activeColor).frame(width: dotSz, height: dotSz)
                    }
                    .frame(width: max(14, dotSz + 8), height: max(14, dotSz + 8))
                    if !txt.isEmpty {
                        Text(txt)
                            .font(.system(size: max(9, min(12.5, height * 0.42)), weight: .heavy, design: .monospaced))
                            .foregroundColor(activeColor)
                            .lineLimit(1)
                    }
                }
                .padding(.horizontal, hideBackground ? 2 : 9)
                .frame(width: width, height: height)
                .background(hideBackground ? Color.clear : activeColor.opacity(0.15))
                .clipShape(Capsule())
                .overlay(Capsule().stroke(hideBackground ? Color.clear : activeColor.opacity(0.55), lineWidth: 1))
            }

        case .signalBars:
            let activeColor = isOn ? accent : ZeroTheme.red
            TimelineView(.animation(minimumInterval: 1.0 / 10.0, paused: !isOn)) { ctx in
                let step = isOn ? (Int(ctx.date.timeIntervalSinceReferenceDate * 2.2) % 4) : -1
                let activeBars = isOn ? (step == 0 ? 3 : 4) : 1
                let bw = max(3, (width - 12) / 4.0)
                HStack(alignment: .bottom, spacing: 3) {
                    ForEach(0..<4, id: \.self) { idx in
                        let frac = CGFloat(idx + 1) / 4.0
                        let lit = idx < activeBars
                        RoundedRectangle(cornerRadius: 2, style: .continuous)
                            .fill(lit ? activeColor : ZeroTheme.bgBtnMuted)
                            .frame(width: bw, height: max(5, height * frac))
                    }
                }
            }

        case .heartbeatDot:
            let d = max(9, min(width, height) * 0.48)
            let activeColor = isOn ? accent : ZeroTheme.red
            TimelineView(.animation(minimumInterval: 1.0 / 50.0, paused: !isOn)) { ctx in
                let cycle = isOn ? ctx.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 1.4) : 1.0
                let beat: Double = {
                    if !isOn { return 0 }
                    if cycle < 0.16 { return sin(cycle / 0.16 * .pi) }
                    if cycle >= 0.24 && cycle < 0.40 { return sin((cycle - 0.24) / 0.16 * .pi) * 0.85 }
                    return 0
                }()
                Circle()
                    .fill(activeColor)
                    .frame(width: d, height: d)
                    .scaleEffect(1.0 + 0.38 * beat)
                    .shadow(color: activeColor.opacity(0.35 + 0.65 * beat), radius: 2 + 6 * beat)
            }

        case .dotPingLive:
            let activeColor = isOn ? accent : ZeroTheme.red
            TimelineView(.animation(minimumInterval: 1.2, paused: !isOn)) { ctx in
                let tick = Int(ctx.date.timeIntervalSinceReferenceDate / 1.2)
                let pings = [184, 228, 265, 212, 319, 241, 196]
                let msText = isOn ? "\(pings[abs(tick) % pings.count])ms" : "OFFLINE"
                HStack(spacing: 6) {
                    LivePulseDot(color: activeColor, size: 7.5, active: isOn)
                    Text(msText)
                        .font(.system(size: max(9.5, min(12.5, height * 0.44)), weight: .bold, design: .monospaced))
                        .monospacedDigit()
                        .foregroundColor(activeColor)
                        .lineLimit(1)
                }
                .padding(.horizontal, hideBackground ? 2 : 9)
                .frame(width: width, height: height)
                .background(hideBackground ? Color.clear : ZeroTheme.bgInner)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(hideBackground ? Color.clear : activeColor.opacity(0.45), lineWidth: 1))
            }
        }
    }
}

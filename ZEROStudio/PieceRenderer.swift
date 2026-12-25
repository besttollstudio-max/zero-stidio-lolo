import SwiftUI
import UIKit

struct StudioCornerRoundedShape: Shape {
    var radius: CGFloat
    var corners: UIRectCorner

    func path(in rect: CGRect) -> Path {
        let p = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(p.cgPath)
    }
}


struct StudioShakeEffect: GeometryEffect {
    var travelDistance: CGFloat = 8
    var shakesPerUnit: CGFloat = 3
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(
            CGAffineTransform(
                translationX: travelDistance * sin(animatableData * .pi * shakesPerUnit),
                y: 0
            )
        )
    }
}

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

// MARK: - Live Motion Helpers (GPU-Smooth Spin, Pulse & Animated Progress Fill!)

struct StudioSpinModifier: ViewModifier {
    let active: Bool
    @State private var spinning: Bool = false

    func body(content: Content) -> some View {
        content
            .rotationEffect(.degrees(active && spinning ? 360 : 0))
            .animation(
                active ? .linear(duration: 1.15).repeatForever(autoreverses: false) : .default,
                value: spinning
            )
            .onAppear {
                if active { spinning = true }
            }
            .onChange(of: active) { isOn in
                spinning = isOn
            }
    }
}

struct StudioPulseModifier: ViewModifier {
    let active: Bool
    @State private var pulsing: Bool = false

    func body(content: Content) -> some View {
        content
            .scaleEffect(active && pulsing ? 1.18 : 0.94)
            .opacity(active && pulsing ? 1.0 : 0.52)
            .animation(
                active ? .easeInOut(duration: 0.95).repeatForever(autoreverses: true) : .default,
                value: pulsing
            )
            .onAppear {
                if active { pulsing = true }
            }
            .onChange(of: active) { isOn in
                pulsing = isOn
            }
    }
}

struct AnimatedProgressTrack: View {
    let theme: StudioThemePack
    let trackWidth: CGFloat
    let barHeight: CGFloat
    let animate: Bool
    @State private var fillRatio: CGFloat = 0.25

    var body: some View {
        ZStack(alignment: .leading) {
            Capsule()
                .fill(theme.sunken)
                .overlay(Capsule().stroke(theme.border.opacity(0.6), lineWidth: 0.7))
                .frame(width: trackWidth, height: barHeight)
            Capsule()
                .fill(LinearGradient(colors: [theme.accent, theme.second], startPoint: .leading, endPoint: .trailing))
                .frame(width: max(16, trackWidth * (animate ? fillRatio : 0.62)), height: barHeight)
        }
        .onAppear {
            guard animate else { return }
            fillRatio = 0.18
            withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                fillRatio = 0.92
            }
        }
    }
}

// MARK: - 54 Pure Standalone Frames (+ Live Preview Interactive Controls!)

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
    var motionEffect: StudioMotionEffect = .none
    var isPreviewMode: Bool = false
    var isDisabled: Bool = false

    // Live Preview Interactive Callbacks (Only active in Preview Mode!)
    var segmentIndex: Int = 0
    var onSelectSegment: ((Int) -> Void)? = nil
    var sliderValue: Double = 0.54
    var onChangeSlider: ((Double) -> Void)? = nil
    var stepperValue: Int = 1
    var onStepChange: ((Int) -> Void)? = nil
    var inputText: String = ""
    var placeholderText: String = ""
    var onChangeInput: ((String) -> Void)? = nil
    var pinCount: Int = 0
    var onTapPin: (() -> Void)? = nil
    var onNumPadKey: ((String) -> Void)? = nil

    private var innerR: CGFloat { max(0, min(radius, height * 0.36)) }

    var body: some View {
        Group {
            switch kind {
            // ===== 1. KHUNG LỚN (14) =====
            case .heroCard, .largeSquare:
                PureSurface(theme: theme, radius: radius, border: border, surface: surface, isAccent: accentOn) {
                    EmptyView()
                }

            case .tallContainer:
                if radius <= 1 && border == .none && surface == .sunken && !accentOn {
                    ZStack {
                        LinearGradient(
                            colors: [Color(studioHex: "#151926"), Color(studioHex: "#0C0F18"), Color(studioHex: "#07090F")],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        RadialGradient(
                            colors: [theme.accent.opacity(0.18), .clear],
                            center: .center,
                            startRadius: 12,
                            endRadius: max(width, height) * 0.55
                        )
                    }
                } else {
                    PureSurface(theme: theme, radius: radius, border: border, surface: surface, isAccent: accentOn) {
                        EmptyView()
                    }
                }

            case .mediumBanner:
                if accentOn {
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [theme.headerTopColor, theme.headerBottomColor],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: theme.headerBottomColor.opacity(0.24), radius: 8, y: 3)
                } else {
                    PureSurface(theme: theme, radius: radius, border: border, surface: surface, isAccent: false) {
                        EmptyView()
                    }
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
                        Circle()
                            .fill(theme.second)
                            .frame(width: 8, height: 8)
                            .modifier(StudioPulseModifier(active: isPreviewMode && motionEffect == .pulse))
                        Spacer()
                        Capsule()
                            .fill(theme.accent.opacity(0.22))
                            .overlay(Capsule().stroke(theme.accent.opacity(0.5), lineWidth: 0.8))
                            .frame(width: 52, height: 22)
                    }
                    .padding(.horizontal, 14)
                }

            case .headerBar:
                if accentOn {
                    let topGrad = theme.headerTopColor
                    let botGrad = theme.headerBottomColor
                    if radius <= 2 {
                        Rectangle().fill(topGrad)
                    } else {
                        LinearGradient(
                            colors: [topGrad, botGrad],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .clipShape(StudioCornerRoundedShape(radius: radius, corners: [.bottomLeft, .bottomRight]))
                    }
                } else {
                    PureSurface(theme: theme, radius: radius, border: border, surface: surface, isAccent: false) {
                        EmptyView()
                    }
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

            case .dockCenterFAB:
                let isFlush = radius <= 2
                let isCradle = isFlush && (theme.id == "vnpay_qr" || surface == .shadow)
                let barH = isFlush ? max(44, height * 0.82) : max(36, height * 0.78)
                let fabD = isCradle ? min(height * 0.74, 46) : (isFlush ? max(44, min(height * 0.86, 54)) : max(34, min(height * 0.86, 52)))
                let fabTop = theme.headerTopColor
                ZStack(alignment: .bottom) {
                    if isCradle {
                        Circle()
                            .fill(theme.card)
                            .frame(width: fabD + 20, height: fabD + 20)
                            .shadow(color: Color.black.opacity(theme.isLight ? 0.08 : 0.32), radius: 8, y: -2)
                            .offset(y: -(height - barH + 10))
                    }

                    if isFlush {
                        Rectangle()
                            .fill(theme.card)
                            .overlay(
                                VStack(spacing: 0) {
                                    Rectangle()
                                        .fill(theme.border.opacity(isCradle ? 0.55 : 0.95))
                                        .frame(height: 0.6)
                                    Spacer(minLength: 0)
                                }
                            )
                            .shadow(color: Color.black.opacity(theme.isLight ? 0.05 : 0.35), radius: 8, y: -2)
                            .frame(width: width, height: barH)
                    } else {
                        PureSurface(theme: theme, radius: min(24, max(radius, 14)), border: border, surface: surface) {
                            EmptyView()
                        }
                        .frame(width: width, height: barH)
                    }

                    if isCradle {
                        Circle()
                            .fill(theme.card)
                            .frame(width: fabD + 16, height: fabD + 16)
                            .offset(y: -(height - barH + 11))
                    }

                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [fabTop, theme.headerBottomColor],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: fabD, height: fabD)
                        .overlay(
                            Circle().stroke(
                                theme.id == "bank_vip" ? theme.accent.opacity(0.75) : (isCradle ? Color.clear : (isFlush ? theme.card : theme.bg)),
                                lineWidth: theme.id == "bank_vip" ? 2.2 : 3.2
                            )
                        )
                        .shadow(color: theme.headerBottomColor.opacity(0.32), radius: 6, y: 2)
                        .offset(y: isCradle ? -(height - barH + 18) : (isFlush ? -(height - barH + 5) : -(height - barH) * 0.65))
                }

            case .tabBarFlush:
                Rectangle()
                    .fill(theme.card)
                    .overlay(
                        VStack(spacing: 0) {
                            Rectangle()
                                .fill(theme.border.opacity(0.95))
                                .frame(height: 0.6)
                            Spacer(minLength: 0)
                        }
                    )
                    .shadow(color: Color.black.opacity(theme.isLight ? 0.06 : 0.34), radius: 8, y: -2)

            case .progressCard:
                PureSurface(theme: theme, radius: radius, border: border, surface: surface) {
                    AnimatedProgressTrack(
                        theme: theme,
                        trackWidth: max(24, width - 28),
                        barHeight: 8,
                        animate: isPreviewMode && motionEffect == .progressRun
                    )
                }

            case .mapCanvas:
                PureSurface(theme: theme, radius: radius, border: border, surface: surface, isSunken: true) {
                    ZStack {
                        // Subtle clean road grid lines (no fake street labels)
                        VStack(spacing: max(18, height * 0.22)) {
                            ForEach(0..<3, id: \.self) { _ in
                                Rectangle()
                                    .fill(theme.border.opacity(theme.isLight ? 0.55 : 0.42))
                                    .frame(height: 1.2)
                            }
                        }
                        HStack(spacing: max(24, width * 0.24)) {
                            ForEach(0..<3, id: \.self) { _ in
                                Rectangle()
                                    .fill(theme.border.opacity(theme.isLight ? 0.55 : 0.42))
                                    .frame(width: 1.2)
                            }
                        }
                        // Diagonal avenue accent
                        Rectangle()
                            .fill(theme.accent.opacity(0.14))
                            .frame(width: max(width, height) * 1.2, height: 6)
                            .rotationEffect(.degrees(-24))
                        // Subtle radar ring
                        Circle()
                            .fill(theme.accent.opacity(0.14))
                            .frame(width: min(width, height) * 0.26, height: min(width, height) * 0.26)
                            .overlay(
                                Circle()
                                    .fill(theme.accent)
                                    .frame(width: 9, height: 9)
                                    .overlay(Circle().stroke(Color.white, lineWidth: 2))
                            )
                    }
                }

            case .receiptCard:
                PureSurface(theme: theme, radius: radius, border: border, surface: surface) {
                    VStack(spacing: 0) {
                        Spacer()
                        HStack(spacing: 0) {
                            Circle()
                                .fill(theme.bg)
                                .frame(width: 14, height: 14)
                                .offset(x: -7)
                            Rectangle()
                                .fill(Color.clear)
                                .frame(height: 1)
                                .overlay(
                                    GeometryReader { g in
                                        Path { path in
                                            path.move(to: CGPoint(x: 4, y: 0.5))
                                            path.addLine(to: CGPoint(x: max(4, g.size.width - 4), y: 0.5))
                                        }
                                        .stroke(theme.border, style: StrokeStyle(lineWidth: 1.1, dash: [4, 4]))
                                    }
                                )
                            Circle()
                                .fill(theme.bg)
                                .frame(width: 14, height: 14)
                                .offset(x: 7)
                        }
                        .frame(height: 14)
                        Spacer()
                        Spacer()
                    }
                }

            case .numPadGrid:
                numPadGridView

            case .skeletonCard:
                PureSurface(theme: theme, radius: radius, border: border, surface: surface) {
                    TimelineView(.animation(minimumInterval: 0.06, paused: !isPreviewMode)) { ctx in
                        let t = isPreviewMode ? ctx.date.timeIntervalSinceReferenceDate : 0
                        let op = isPreviewMode ? (0.42 + 0.34 * (0.5 + 0.5 * sin(t * 3.4))) : 0.62
                        HStack(spacing: 12) {
                            Circle()
                                .fill(theme.mutedText.opacity(0.26 * op))
                                .frame(width: min(44, height * 0.48), height: min(44, height * 0.48))
                            VStack(alignment: .leading, spacing: 8) {
                                Capsule()
                                    .fill(theme.mutedText.opacity(0.30 * op))
                                    .frame(width: max(40, width * 0.46), height: 10)
                                Capsule()
                                    .fill(theme.mutedText.opacity(0.22 * op))
                                    .frame(width: max(30, width * 0.62), height: 8)
                                Capsule()
                                    .fill(theme.mutedText.opacity(0.18 * op))
                                    .frame(width: max(24, width * 0.34), height: 8)
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, 14)
                    }
                }

            case .emptyStateCard:
                RoundedRectangle(cornerRadius: max(radius, 14), style: .continuous)
                    .fill(theme.sunken.opacity(0.65))
                    .overlay(
                        RoundedRectangle(cornerRadius: max(radius, 14), style: .continuous)
                            .stroke(theme.border, style: StrokeStyle(lineWidth: 1.1, dash: [6, 5]))
                    )
                    .overlay(
                        VStack(spacing: 8) {
                            Circle()
                                .fill(theme.mutedText.opacity(0.14))
                                .frame(width: min(48, height * 0.30), height: min(48, height * 0.30))
                            Spacer().frame(height: min(26, height * 0.22))
                        }
                    )

            case .offlineErrorCard:
                let errCol = Color(studioHex: theme.isLight ? "#E11D48" : "#F8525E")
                PureSurface(theme: theme, radius: max(radius, 16), border: border, surface: surface) {
                    VStack(spacing: 0) {
                        Rectangle()
                            .fill(errCol.opacity(0.85))
                            .frame(height: 4)
                        Spacer(minLength: 0)
                        Circle()
                            .fill(errCol.opacity(0.14))
                            .frame(width: min(48, height * 0.30), height: min(48, height * 0.30))
                        Spacer(minLength: 0)
                    }
                }

            // ===== 2. KHUNG VỪA & THANH (18) =====
            case .bentoSquare, .bentoTall, .bentoWide, .kpiThirdTile, .shortcutTile, .singleRow:
                PureSurface(theme: theme, radius: radius, border: border, surface: surface, isAccent: accentOn) {
                    EmptyView()
                }

            case .productCard:
                let imgH = max(24, height * 0.56)
                PureSurface(theme: theme, radius: radius, border: border, surface: surface) {
                    VStack(spacing: 0) {
                        ZStack {
                            Rectangle().fill(theme.sunken)
                            Image(systemName: "photo")
                                .font(.system(size: max(14, min(width, imgH) * 0.22), weight: .light))
                                .foregroundColor(theme.mutedText.opacity(0.28))
                        }
                        .frame(height: imgH)
                        Rectangle()
                            .fill(theme.border.opacity(0.55))
                            .frame(height: 0.8)
                        Spacer(minLength: 0)
                    }
                }

            case .voucherTicket:
                let stubW = max(22, min(width * 0.24, 72))
                PureSurface(theme: theme, radius: min(radius, 14), border: border, surface: surface) {
                    HStack(spacing: 0) {
                        ZStack {
                            Rectangle()
                                .fill(theme.accent.opacity(theme.isLight ? 0.16 : 0.24))
                            Image(systemName: "ticket.fill")
                                .font(.system(size: max(12, min(stubW, height) * 0.32), weight: .semibold))
                                .foregroundColor(theme.accent)
                        }
                        .frame(width: stubW)

                        Rectangle()
                            .fill(Color.clear)
                            .frame(width: 1.2)
                            .overlay(
                                GeometryReader { g in
                                    Path { path in
                                        path.move(to: CGPoint(x: 0.6, y: 4))
                                        path.addLine(to: CGPoint(x: 0.6, y: max(4, g.size.height - 4)))
                                    }
                                    .stroke(theme.accent.opacity(0.55), style: StrokeStyle(lineWidth: 1.2, dash: [4, 3]))
                                }
                            )
                        Spacer(minLength: 0)
                    }
                }

            case .routeTrackCard:
                PureSurface(theme: theme, radius: radius, border: border, surface: surface) {
                    HStack(spacing: 0) {
                        VStack(spacing: 3) {
                            Circle()
                                .fill(Color(studioHex: "#40E894"))
                                .frame(width: 10, height: 10)
                            Rectangle()
                                .fill(Color.clear)
                                .frame(width: 1.5, height: max(14, height * 0.34))
                                .overlay(
                                    GeometryReader { g in
                                        Path { path in
                                            path.move(to: CGPoint(x: 0.75, y: 0))
                                            path.addLine(to: CGPoint(x: 0.75, y: g.size.height))
                                        }
                                        .stroke(theme.mutedText.opacity(0.55), style: StrokeStyle(lineWidth: 1.4, dash: [3, 3]))
                                    }
                                )
                            Circle()
                                .fill(Color(studioHex: "#F8525E"))
                                .frame(width: 10, height: 10)
                        }
                        .padding(.leading, 14)
                        .padding(.trailing, 10)

                        VStack(spacing: 0) {
                            Spacer()
                            Rectangle()
                                .fill(theme.border.opacity(0.65))
                                .frame(height: 0.8)
                                .padding(.trailing, 12)
                            Spacer()
                        }
                    }
                }

            case .pinCodeRow:
                let gap: CGFloat = max(4, min(8, width * 0.025))
                let cellW = max(18, (width - gap * 5) / 6.0)
                let cellH = max(24, height)
                let filled = isPreviewMode ? pinCount : 2
                let rowView = HStack(spacing: gap) {
                    ForEach(0..<6, id: \.self) { idx in
                        let isFilled = idx < filled
                        RoundedRectangle(cornerRadius: max(6, min(radius, 12)), style: .continuous)
                            .fill(theme.sunken)
                            .overlay(
                                RoundedRectangle(cornerRadius: max(6, min(radius, 12)), style: .continuous)
                                    .stroke(isFilled ? theme.accent : theme.border, lineWidth: isFilled ? 1.4 : 1.0)
                            )
                            .overlay(
                                Circle()
                                    .fill(theme.accent)
                                    .frame(width: min(10, cellH * 0.24), height: min(10, cellH * 0.24))
                                    .scaleEffect(isFilled ? 1.0 : 0.2)
                                    .opacity(isFilled ? 1.0 : 0.0)
                                    .animation(.spring(response: 0.22, dampingFraction: 0.58), value: isFilled)
                            )
                            .frame(width: cellW, height: cellH)
                    }
                }
                .contentShape(Rectangle())

                if isPreviewMode && !isDisabled, let onTap = onTapPin {
                    Button(action: onTap) { rowView }
                        .buttonStyle(.plain)
                } else {
                    rowView
                }

            case .bankCard:
                PureSurface(theme: theme, radius: max(radius, 14), border: border, surface: surface, isAccent: accentOn) {
                    ZStack {
                        LinearGradient(
                            colors: [
                                (accentOn ? Color.white.opacity(0.18) : theme.accent.opacity(theme.isLight ? 0.08 : 0.14)),
                                .clear
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        HStack {
                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                .fill(Color(studioHex: "#F8C040").opacity(0.82))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                                        .stroke(Color.white.opacity(0.35), lineWidth: 0.7)
                                )
                                .frame(width: min(30, width * 0.11), height: min(20, height * 0.28))
                            Spacer()
                        }
                        .padding(.horizontal, 14)
                    }
                }

            case .richRow:
                PureSurface(theme: theme, radius: radius, border: border, surface: surface) {
                    EmptyView()
                }

            case .inputField:
                PureSurface(theme: theme, radius: innerR, border: border, surface: surface, isSunken: true) {
                    if isPreviewMode && !isDisabled, let onChange = onChangeInput {
                        TextField(placeholderText.isEmpty ? "Nhập nội dung..." : placeholderText, text: Binding(get: { inputText }, set: onChange))
                            .font(.system(size: min(14, max(11, height * 0.32))))
                            .foregroundColor(theme.primaryText)
                            .padding(.horizontal, 12)
                    } else {
                        EmptyView()
                    }
                }

            case .textArea:
                let taHint = placeholderText.isEmpty ? "Gõ ghi chú..." : placeholderText
                PureSurface(theme: theme, radius: innerR, border: border, surface: surface, isSunken: true) {
                    if isPreviewMode && !isDisabled, let onChange = onChangeInput {
                        TextField(taHint, text: Binding(get: { inputText }, set: onChange), axis: .vertical)
                            .font(.system(size: 12.5))
                            .foregroundColor(theme.primaryText)
                            .padding(12)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    } else {
                        Text(taHint)
                            .font(.system(size: 12))
                            .foregroundColor(theme.mutedText.opacity(0.65))
                            .lineLimit(3)
                            .padding(12)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    }
                }

            case .segmentedBar:
                let parsedLabels = placeholderText
                    .split(separator: "|")
                    .map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
                    .filter { !$0.isEmpty }
                let segLabels = parsedLabels.count >= 2 ? parsedLabels : ["Mục 1", "Mục 2", "Mục 3"]
                let hasCustomLabels = parsedLabels.count >= 2
                PureSurface(theme: theme, radius: innerR, border: border, surface: surface, isSunken: true) {
                    HStack(spacing: 4) {
                        ForEach(0..<segLabels.count, id: \.self) { idx in
                            let on = (isPreviewMode ? (segmentIndex % segLabels.count) : 0) == idx
                            let cell = RoundedRectangle(cornerRadius: max(0, innerR - 4), style: .continuous)
                                .fill(on ? (theme.isLight ? theme.card : theme.accent.opacity(0.26)) : Color.clear)
                                .shadow(color: (on && theme.isLight) ? Color.black.opacity(0.06) : .clear, radius: 3, y: 1)
                                .overlay(
                                    RoundedRectangle(cornerRadius: max(0, innerR - 4), style: .continuous)
                                        .stroke(on ? theme.accent.opacity(theme.isLight ? 0.35 : 0.60) : Color.clear, lineWidth: 0.9)
                                )
                                .overlay(
                                    Text(segLabels[idx])
                                        .font(.system(size: max(10, min(12.5, height * 0.30)), weight: on ? .bold : .medium))
                                        .foregroundColor(on ? theme.accent : theme.mutedText)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.75)
                                        .padding(.horizontal, 4)
                                        .opacity((isPreviewMode || hasCustomLabels) ? 1.0 : 0.0)
                                )
                            if isPreviewMode && !isDisabled, let onSel = onSelectSegment {
                                Button(action: { onSel(idx) }) { cell.contentShape(Rectangle()) }
                                    .buttonStyle(.plain)
                            } else {
                                cell
                            }
                        }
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
                PureSurface(theme: theme, radius: 999, border: border, surface: surface, isSunken: (surface != .shadow && !accentOn), isPill: true) {
                    HStack(spacing: 8) {
                        if !accentOn {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: min(14, height * 0.36), weight: .semibold))
                                .foregroundColor(theme.mutedText)
                        }
                        if isPreviewMode && !isDisabled, let onChange = onChangeInput {
                            TextField(placeholderText.isEmpty ? "Tìm kiếm..." : placeholderText, text: Binding(get: { inputText }, set: onChange))
                                .font(.system(size: min(13.5, max(11, height * 0.34))))
                                .foregroundColor(theme.primaryText)
                        } else if !placeholderText.isEmpty {
                            Text(placeholderText)
                                .font(.system(size: min(12.5, max(10.5, height * 0.33))))
                                .foregroundColor(theme.mutedText.opacity(0.8))
                                .lineLimit(1)
                        }
                        Spacer(minLength: 0)
                        if accentOn {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: min(15.5, height * 0.42), weight: .semibold))
                                .foregroundColor(theme.mutedText.opacity(0.85))
                        }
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

            // ===== 3. Ô NHỎ & LINH KIỆN LẺ (22) =====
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
                            .modifier(StudioPulseModifier(active: isPreviewMode && motionEffect == .pulse))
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
                        .modifier(StudioPulseModifier(active: isPreviewMode && motionEffect == .pulse))
                }

            case .iconBoxSmall, .iconBoxLarge:
                PureSurface(theme: theme, radius: max(6, min(radius, min(width, height) * 0.34)), border: border, surface: surface, isAccent: accentOn, isSunken: (!accentOn && surface != .flat && surface != .shadow)) {
                    EmptyView()
                }

            case .circleIcon:
                PureSurface(theme: theme, radius: 999, border: border, surface: surface, isAccent: accentOn, isSunken: !accentOn, isCircle: true) {
                    EmptyView()
                }

            case .avatarSmall, .avatarLarge:
                let dAv = min(width, height)
                PureSurface(theme: theme, radius: 999, border: border, surface: surface, isAccent: accentOn, isSunken: !accentOn, isCircle: true) {
                    Image(systemName: "person.fill")
                        .font(.system(size: max(12, dAv * 0.40), weight: .medium))
                        .foregroundColor(accentOn ? theme.accentText.opacity(0.85) : theme.mutedText.opacity(0.65))
                }

            case .avatarStory:
                let d = min(width, height)
                ZStack {
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [theme.accent, theme.second],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 2.2
                        )
                    Circle()
                        .fill(theme.sunken)
                        .padding(3.5)
                        .overlay(
                            Image(systemName: "person.fill")
                                .font(.system(size: max(11, d * 0.34), weight: .medium))
                                .foregroundColor(theme.mutedText.opacity(0.55))
                        )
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
                let trackIsWhite = (accentOn && (theme.accentHex.uppercased() == "#FFFFFF" || theme.accentHex.uppercased() == "#F1F5F9"))
                    || (!accentOn && theme.secondHex.uppercased() == "#FFFFFF")
                let onKnobColor: Color = trackIsWhite ? Color(studioHex: "#111418") : Color.white
                ZStack(alignment: isToggledOn ? .trailing : .leading) {
                    Capsule()
                        .fill(isToggledOn ? (accentOn ? theme.accent : theme.second) : theme.sunken)
                        .overlay(Capsule().stroke(isToggledOn ? Color.clear : theme.border, lineWidth: 1))
                    Circle()
                        .fill(isToggledOn ? onKnobColor : Color.white.opacity(theme.isLight ? 0.96 : 0.78))
                        .frame(width: knob, height: knob)
                        .shadow(color: Color.black.opacity(0.22), radius: 2.5, y: 1)
                        .padding(3)
                }
                .animation(.spring(response: 0.24, dampingFraction: 0.76), value: isToggledOn)

            case .stepperBox:
                PureSurface(theme: theme, radius: innerR, border: border, surface: surface, isSunken: true) {
                    HStack(spacing: 0) {
                        let minusBtn = Image(systemName: "minus")
                            .font(.system(size: max(9, height * 0.30), weight: .bold))
                            .foregroundColor(theme.mutedText)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .contentShape(Rectangle())

                        if isPreviewMode && !isDisabled, let onStep = onStepChange {
                            Button(action: { onStep(-1) }) { minusBtn }.buttonStyle(.plain)
                            Text("\(stepperValue)")
                                .font(.system(size: max(10, height * 0.36), weight: .bold, design: .monospaced))
                                .foregroundColor(theme.primaryText)
                                .frame(minWidth: 22)
                            Button(action: { onStep(1) }) {
                                Image(systemName: "plus")
                                    .font(.system(size: max(9, height * 0.30), weight: .bold))
                                    .foregroundColor(theme.accent)
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                                    .contentShape(Rectangle())
                            }.buttonStyle(.plain)
                        } else {
                            minusBtn
                            Rectangle().fill(theme.border).frame(width: 1, height: height * 0.46)
                            Image(systemName: "plus")
                                .font(.system(size: max(9, height * 0.30), weight: .bold))
                                .foregroundColor(theme.accent)
                                .frame(maxWidth: .infinity)
                        }
                    }
                }

            case .progressThin:
                AnimatedProgressTrack(
                    theme: theme,
                    trackWidth: max(20, width),
                    barHeight: max(6, min(12, height * 0.48)),
                    animate: isPreviewMode && motionEffect == .progressRun
                )

            case .sliderThin:
                let knob = max(14, min(22, height * 0.62))
                let ratio = CGFloat(max(0.0, min(1.0, isPreviewMode ? sliderValue : 0.54)))
                let fillW = max(knob / 2, width * ratio)
                let trackView = ZStack(alignment: .leading) {
                    Capsule().fill(theme.sunken).frame(height: 5)
                    Capsule().fill(theme.accent).frame(width: fillW, height: 5)
                    Circle()
                        .fill(theme.isLight ? theme.primaryText : Color.white)
                        .frame(width: knob, height: knob)
                        .shadow(color: theme.accent.opacity(0.55), radius: 4)
                        .offset(x: max(0, min(width - knob, width * ratio - knob / 2)))
                }
                .contentShape(Rectangle())

                if isPreviewMode && !isDisabled, let onCh = onChangeSlider {
                    trackView.gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { val in
                                let pct = max(0.0, min(1.0, Double(val.location.x / max(1, width))))
                                onCh(pct)
                            }
                    )
                } else {
                    trackView
                }

            case .dividerLine:
                Rectangle()
                    .fill(accentOn ? theme.accent.opacity(0.65) : theme.border)
                    .frame(height: 1.2)

            case .branchLine:
                Capsule()
                    .fill(accentOn ? theme.accent.opacity(0.65) : theme.mutedText.opacity(0.42))
                    .frame(height: 1.5)

            case .dashedBox:
                RoundedRectangle(cornerRadius: max(6, min(radius, 16)), style: .continuous)
                    .stroke(accentOn ? theme.accent.opacity(0.75) : theme.border, style: StrokeStyle(lineWidth: 1.2, dash: [5, 4]))

            case .pushBannerCard:
                PureSurface(theme: theme, radius: max(radius, 18), border: border, surface: .shadow) {
                    HStack(spacing: 10) {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(theme.accent.opacity(0.16))
                            .frame(width: min(38, height * 0.56), height: min(38, height * 0.56))
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 12)
                }

            case .inlineErrorBar:
                let errCol = Color(studioHex: theme.isLight ? "#E11D48" : "#F8525E")
                RoundedRectangle(cornerRadius: max(8, min(radius, 12)), style: .continuous)
                    .fill(errCol.opacity(theme.isLight ? 0.10 : 0.16))
                    .overlay(
                        RoundedRectangle(cornerRadius: max(8, min(radius, 12)), style: .continuous)
                            .stroke(errCol.opacity(0.55), lineWidth: 1.0)
                    )
                    .overlay(
                        HStack(spacing: 0) {
                            Rectangle()
                                .fill(errCol)
                                .frame(width: 3.5)
                            Spacer()
                        }
                        .clipShape(RoundedRectangle(cornerRadius: max(8, min(radius, 12)), style: .continuous))
                    )

            case .loadingHudBox:
                RoundedRectangle(cornerRadius: max(radius, 18), style: .continuous)
                    .fill(theme.elevated.opacity(0.94))
                    .overlay(
                        RoundedRectangle(cornerRadius: max(radius, 18), style: .continuous)
                            .stroke(theme.border, lineWidth: 1.0)
                    )
                    .overlay(
                        TimelineView(.animation(minimumInterval: 0.03, paused: !isPreviewMode)) { ctx in
                            let deg = isPreviewMode ? (ctx.date.timeIntervalSinceReferenceDate * 240.0).truncatingRemainder(dividingBy: 360) : 45
                            Circle()
                                .trim(from: 0.0, to: 0.72)
                                .stroke(theme.accent, style: StrokeStyle(lineWidth: 3.2, lineCap: .round))
                                .frame(width: min(32, min(width, height) * 0.34), height: min(32, min(width, height) * 0.34))
                                .rotationEffect(.degrees(deg))
                        }
                    )

            case .posterCard:
                let rPost = max(10, min(radius, 18))
                ZStack {
                    LinearGradient(
                        colors: accentOn
                            ? [theme.headerTopColor, theme.headerBottomColor, Color(studioHex: "#0B1222")]
                            : [Color(studioHex: "#1D2A44"), Color(studioHex: "#10182B"), Color(studioHex: "#070B14")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    LinearGradient(
                        colors: [Color.white.opacity(0.14), .clear, Color.black.opacity(0.58)],
                        startPoint: .topLeading,
                        endPoint: .bottom
                    )
                    VStack {
                        Spacer()
                        Image(systemName: "film.fill")
                            .font(.system(size: max(18, min(width, height) * 0.22), weight: .light))
                            .foregroundColor(Color.white.opacity(0.16))
                        Spacer()
                        Spacer()
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: rPost, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: rPost, style: .continuous)
                        .stroke(Color.white.opacity(0.14), lineWidth: 0.8)
                )
                .shadow(color: Color.black.opacity(theme.isLight ? 0.14 : 0.35), radius: 8, y: 4)

            case .pagerDots:
                let dotCount = width >= 54 ? 6 : 2
                let activeCol: Color = accentOn ? Color.white : theme.accent
                let idleCol: Color = accentOn ? Color.white.opacity(0.45) : theme.border.opacity(0.95)
                HStack(spacing: dotCount > 2 ? 5 : 4) {
                    ForEach(0..<dotCount, id: \.self) { idx in
                        if idx == 0 {
                            Capsule()
                                .fill(activeCol)
                                .frame(width: dotCount > 2 ? 14 : 16, height: 4.5)
                        } else {
                            Circle()
                                .fill(idleCol)
                                .frame(width: 4.8, height: 4.8)
                        }
                    }
                }

            case .metricChart:
                let ratios: [CGFloat] = [0.34, 0.48, 0.42, 0.62, 0.55, 0.72, 0.66, 0.80, 0.74, 0.88, 0.82, 0.94, 0.86, 1.0]
                let barAreaH = max(24, height - 28)
                PureSurface(theme: theme, radius: radius, border: border, surface: surface, isSunken: !accentOn) {
                    ZStack(alignment: .bottom) {
                        VStack(spacing: max(12, barAreaH * 0.30)) {
                            ForEach(0..<3, id: \.self) { _ in
                                Rectangle()
                                    .fill(theme.border.opacity(0.45))
                                    .frame(height: 0.7)
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.bottom, 14)

                        HStack(alignment: .bottom, spacing: max(3, min(7, width * 0.018))) {
                            ForEach(0..<ratios.count, id: \.self) { idx in
                                let isLiveBar = idx >= ratios.count - 2
                                let barCol: Color = isLiveBar ? theme.accent : (idx >= ratios.count - 5 ? theme.second.opacity(0.75) : theme.accent.opacity(0.32))
                                RoundedRectangle(cornerRadius: 3.5, style: .continuous)
                                    .fill(barCol)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: max(8, barAreaH * ratios[idx]))
                                    .shadow(color: isLiveBar ? theme.accent.opacity(0.45) : .clear, radius: 4)
                                    .modifier(StudioPulseModifier(active: isPreviewMode && idx == ratios.count - 1 && motionEffect == .pulse))
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.bottom, 10)
                    }
                }

            case .codeBlock:
                let lineCount = max(4, min(10, Int((height - 20) / 22)))
                PureSurface(theme: theme, radius: max(8, min(radius, 14)), border: border, surface: .sunken, isSunken: true) {
                    HStack(alignment: .top, spacing: 0) {
                        VStack(alignment: .trailing, spacing: 8) {
                            ForEach(1...lineCount, id: \.self) { ln in
                                Text(String(format: "%02d", ln))
                                    .font(.system(size: 9.5, weight: .medium, design: .monospaced))
                                    .foregroundColor(theme.mutedText.opacity(0.55))
                                    .frame(height: 14)
                            }
                        }
                        .frame(width: 28)
                        .padding(.vertical, 12)
                        .background(theme.bg.opacity(0.45))

                        Rectangle()
                            .fill(theme.border.opacity(0.65))
                            .frame(width: 0.8)

                        if !accentOn {
                            let barWidths: [CGFloat] = [0.64, 0.82, 0.52, 0.76, 0.44, 0.68, 0.58, 0.72, 0.48, 0.60]
                            VStack(alignment: .leading, spacing: 8) {
                                ForEach(0..<lineCount, id: \.self) { idx in
                                    let col: Color = (idx % 3 == 0) ? theme.accent.opacity(0.45) : ((idx % 3 == 1) ? theme.second.opacity(0.40) : theme.mutedText.opacity(0.28))
                                    Capsule()
                                        .fill(col)
                                        .frame(width: max(28, (width - 56) * barWidths[idx % barWidths.count]), height: 6)
                                        .frame(height: 14, alignment: .leading)
                                }
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 12)
                        }
                        Spacer(minLength: 0)
                    }
                }

            case .uptimeBars:
                let barCount = max(12, min(26, Int(width / 13)))
                let okCol = Color(studioHex: theme.isLight ? "#15803D" : "#40E894")
                let warnCol = Color(studioHex: "#F8C040")
                PureSurface(theme: theme, radius: max(8, min(radius, 12)), border: border, surface: surface, isSunken: !accentOn) {
                    HStack(spacing: max(2.5, min(4.5, width * 0.011))) {
                        ForEach(0..<barCount, id: \.self) { idx in
                            let isWarn = (idx == barCount - 7)
                            let isLatest = (idx == barCount - 1)
                            Capsule()
                                .fill(isWarn ? warnCol : okCol.opacity(isLatest ? 1.0 : 0.86))
                                .frame(maxWidth: .infinity)
                                .frame(height: max(12, height - 16))
                                .shadow(color: isLatest ? okCol.opacity(0.55) : .clear, radius: 4)
                                .modifier(StudioPulseModifier(active: isPreviewMode && isLatest))
                        }
                    }
                    .padding(.horizontal, 10)
                }

            case .ringGauge:
                let d = max(36, min(width, height) - 8)
                let pct: CGFloat = {
                    if let v = Double(placeholderText.replacingOccurrences(of: "%", with: "").trimmingCharacters(in: .whitespaces)) {
                        return CGFloat(max(0.08, min(1.0, v / 100.0)))
                    }
                    return accentOn ? 0.72 : 0.42
                }()
                let strokeW = max(5, d * 0.105)
                let ringCol: Color = pct >= 0.80 ? Color(studioHex: "#F8525E") : (pct >= 0.60 ? Color(studioHex: "#F8C040") : theme.accent)
                ZStack {
                    Circle()
                        .stroke(theme.sunken, lineWidth: strokeW)
                    Circle()
                        .stroke(theme.border.opacity(0.45), lineWidth: 0.7)
                    Circle()
                        .trim(from: 0, to: pct)
                        .stroke(
                            LinearGradient(colors: [ringCol, theme.second], startPoint: .topLeading, endPoint: .bottomTrailing),
                            style: StrokeStyle(lineWidth: strokeW, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                        .shadow(color: ringCol.opacity(0.35), radius: 4)
                }
                .frame(width: d, height: d)

            case .videoPlayer:
                let rVid = max(0, min(radius, 18))
                ZStack {
                    LinearGradient(
                        colors: accentOn
                            ? [Color(studioHex: "#1E1216"), Color(studioHex: "#100B12"), Color(studioHex: "#07070A")]
                            : [Color(studioHex: "#1A1E2A"), Color(studioHex: "#10121A"), Color(studioHex: "#08090D")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    RadialGradient(
                        colors: [theme.accent.opacity(0.22), .clear],
                        center: .center,
                        startRadius: 8,
                        endRadius: max(width, height) * 0.55
                    )
                    Circle()
                        .fill(Color.black.opacity(0.45))
                        .frame(width: min(46, height * 0.28), height: min(46, height * 0.28))
                        .overlay(
                            Image(systemName: "play.fill")
                                .font(.system(size: min(19, height * 0.12), weight: .bold))
                                .foregroundColor(.white)
                                .offset(x: 1.5)
                        )
                    VStack {
                        Spacer()
                        ZStack(alignment: .leading) {
                            Rectangle()
                                .fill(Color.white.opacity(0.24))
                                .frame(height: 3.2)
                            Rectangle()
                                .fill(theme.accent)
                                .frame(width: max(18, width * 0.42), height: 3.2)
                        }
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: rVid, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: rVid, style: .continuous)
                        .stroke(rVid > 0 ? Color.white.opacity(0.10) : .clear, lineWidth: 0.7)
                )

            case .miniPlayerBar:
                let rMini = max(8, min(radius, 14))
                ZStack(alignment: .bottom) {
                    RoundedRectangle(cornerRadius: rMini, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [theme.elevated, theme.headerBottomColor],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .overlay(
                            HStack(spacing: 10) {
                                RoundedRectangle(cornerRadius: 6, style: .continuous)
                                    .fill(theme.accent.opacity(0.26))
                                    .frame(width: max(28, height - 16), height: max(28, height - 16))
                                    .overlay(
                                        Image(systemName: "music.note")
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundColor(theme.accent)
                                    )
                                Spacer()
                            }
                            .padding(.horizontal, 8)
                        )
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.white.opacity(0.18))
                            .frame(height: 2.5)
                        Capsule()
                            .fill(theme.accent)
                            .frame(width: max(24, (width - 20) * 0.56), height: 2.5)
                    }
                    .padding(.horizontal, 10)
                    .padding(.bottom, 2)
                }
                .clipShape(RoundedRectangle(cornerRadius: rMini, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: rMini, style: .continuous)
                        .stroke(Color.white.opacity(0.10), lineWidth: 0.8)
                )
                .shadow(color: Color.black.opacity(0.35), radius: 10, y: 4)

            case .chatBubble:
                let rBub = max(12, min(radius, 20))
                let corners: UIRectCorner = accentOn
                    ? [.topLeft, .topRight, .bottomLeft]
                    : [.topLeft, .topRight, .bottomRight]
                StudioCornerRoundedShape(radius: rBub, corners: corners)
                    .fill(accentOn ? theme.accent.opacity(theme.isLight ? 0.92 : 0.24) : theme.card)
                    .overlay(
                        StudioCornerRoundedShape(radius: rBub, corners: corners)
                            .stroke(accentOn ? theme.accent.opacity(0.55) : theme.border.opacity(0.85), lineWidth: 0.9)
                    )

            case .mediaSquare:
                let rSq = max(6, min(radius, 18))
                ZStack {
                    LinearGradient(
                        colors: accentOn
                            ? [theme.accent.opacity(0.85), theme.headerBottomColor, Color(studioHex: "#101418")]
                            : [theme.elevated, theme.sunken],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    Image(systemName: accentOn ? "music.note" : "sparkles")
                        .font(.system(size: max(16, min(width, height) * 0.24), weight: .semibold))
                        .foregroundColor(accentOn ? Color.white.opacity(0.28) : theme.accent.opacity(0.28))
                }
                .clipShape(RoundedRectangle(cornerRadius: rSq, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: rSq, style: .continuous)
                        .stroke(Color.white.opacity(0.10), lineWidth: 0.8)
                )

            case .candleChart:
                let bullCol = Color(studioHex: "#0ECB81")
                let bearCol = Color(studioHex: "#F6465D")
                let candles: [(CGFloat, CGFloat, CGFloat, CGFloat, Bool)] = [
                    // (low, open, close, high, isBull) in 0...1 from bottom
                    (0.14, 0.22, 0.36, 0.42, true),
                    (0.28, 0.36, 0.31, 0.44, false),
                    (0.24, 0.30, 0.46, 0.52, true),
                    (0.38, 0.46, 0.54, 0.60, true),
                    (0.42, 0.54, 0.45, 0.58, false),
                    (0.36, 0.45, 0.40, 0.50, false),
                    (0.38, 0.41, 0.58, 0.65, true),
                    (0.50, 0.58, 0.66, 0.72, true),
                    (0.54, 0.66, 0.60, 0.71, false),
                    (0.56, 0.60, 0.74, 0.81, true),
                    (0.64, 0.74, 0.70, 0.79, false),
                    (0.66, 0.70, 0.84, 0.90, true),
                    (0.74, 0.84, 0.80, 0.89, false),
                    (0.76, 0.80, 0.92, 0.97, true)
                ]
                let chartH = max(44, height - 26)
                PureSurface(theme: theme, radius: radius, border: border, surface: surface, isSunken: true) {
                    ZStack {
                        VStack(spacing: max(12, chartH * 0.24)) {
                            ForEach(0..<4, id: \.self) { _ in
                                Rectangle()
                                    .fill(theme.border.opacity(0.42))
                                    .frame(height: 0.6)
                            }
                        }
                        .padding(.horizontal, 10)

                        // Moving Average Curve
                        GeometryReader { geo in
                            Path { path in
                                let stepX = geo.size.width / CGFloat(max(1, candles.count - 1))
                                for (idx, cd) in candles.enumerated() {
                                    let mx = CGFloat(idx) * stepX
                                    let avg = (cd.1 + cd.2) * 0.5
                                    let my = geo.size.height * (1.0 - avg)
                                    if idx == 0 { path.move(to: CGPoint(x: mx, y: my)) }
                                    else { path.addLine(to: CGPoint(x: mx, y: my)) }
                                }
                            }
                            .stroke(theme.accent.opacity(0.75), style: StrokeStyle(lineWidth: 1.4, lineCap: .round, lineJoin: .round))
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)

                        // OHLC Candlesticks
                        HStack(alignment: .bottom, spacing: max(3, min(8, width * 0.018))) {
                            ForEach(0..<candles.count, id: \.self) { idx in
                                let cd = candles[idx]
                                let col = cd.4 ? bullCol : bearCol
                                let lowY = cd.0 * chartH
                                let highY = cd.3 * chartH
                                let bodyBot = min(cd.1, cd.2) * chartH
                                let bodyTop = max(cd.1, cd.2) * chartH
                                let bodyH = max(4, bodyTop - bodyBot)
                                let wickH = max(6, highY - lowY)
                                let isLive = idx == candles.count - 1
                                ZStack(alignment: .bottom) {
                                    Color.clear.frame(height: chartH)
                                    Rectangle()
                                        .fill(col.opacity(0.85))
                                        .frame(width: 1.5, height: wickH)
                                        .offset(y: -lowY)
                                    RoundedRectangle(cornerRadius: 1.8, style: .continuous)
                                        .fill(col)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: bodyH)
                                        .offset(y: -bodyBot)
                                        .shadow(color: isLive ? col.opacity(0.55) : .clear, radius: 4)
                                        .modifier(StudioPulseModifier(active: isPreviewMode && isLive))
                                }
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 12)
                    }
                }

            case .orderBookCard:
                let askCol = Color(studioHex: "#F6465D")
                let bidCol = Color(studioHex: "#0ECB81")
                let asks: [(String, String, CGFloat)] = [
                    ("96,438", "0.42", 0.82),
                    ("96,432", "0.28", 0.56),
                    ("96,427", "0.19", 0.38),
                    ("96,423", "0.64", 0.92)
                ]
                let bids: [(String, String, CGFloat)] = [
                    ("96,419", "0.51", 0.78),
                    ("96,415", "0.33", 0.48),
                    ("96,410", "0.86", 0.96),
                    ("96,404", "0.24", 0.35)
                ]
                PureSurface(theme: theme, radius: radius, border: border, surface: surface, isSunken: true) {
                    VStack(spacing: 3) {
                        HStack {
                            Text("Giá")
                            Spacer()
                            Text("SL")
                        }
                        .font(.system(size: 8.5, weight: .semibold, design: .monospaced))
                        .foregroundColor(theme.mutedText)
                        .padding(.bottom, 1)

                        ForEach(0..<asks.count, id: \.self) { i in
                            ZStack(alignment: .trailing) {
                                GeometryReader { g in
                                    Rectangle()
                                        .fill(askCol.opacity(0.16))
                                        .frame(width: g.size.width * asks[i].2)
                                        .frame(maxWidth: .infinity, alignment: .trailing)
                                }
                                HStack {
                                    Text(asks[i].0).foregroundColor(askCol)
                                    Spacer()
                                    Text(asks[i].1).foregroundColor(theme.primaryText.opacity(0.85))
                                }
                                .font(.system(size: 9.2, weight: .bold, design: .monospaced))
                                .padding(.horizontal, 4)
                            }
                            .frame(maxHeight: .infinity)
                        }

                        HStack(spacing: 4) {
                            Text("96,420.5")
                                .font(.system(size: 11, weight: .heavy, design: .monospaced))
                                .foregroundColor(bidCol)
                            Image(systemName: "arrow.up.right")
                                .font(.system(size: 8.5, weight: .bold))
                                .foregroundColor(bidCol)
                            Spacer()
                        }
                        .padding(.vertical, 2)
                        .padding(.horizontal, 4)

                        ForEach(0..<bids.count, id: \.self) { i in
                            ZStack(alignment: .trailing) {
                                GeometryReader { g in
                                    Rectangle()
                                        .fill(bidCol.opacity(0.16))
                                        .frame(width: g.size.width * bids[i].2)
                                        .frame(maxWidth: .infinity, alignment: .trailing)
                                }
                                HStack {
                                    Text(bids[i].0).foregroundColor(bidCol)
                                    Spacer()
                                    Text(bids[i].1).foregroundColor(theme.primaryText.opacity(0.85))
                                }
                                .font(.system(size: 9.2, weight: .bold, design: .monospaced))
                                .padding(.horizontal, 4)
                            }
                            .frame(maxHeight: .infinity)
                        }
                    }
                    .padding(7)
                }

            case .sparklineChart:
                let pts: [CGFloat] = accentOn
                    ? [0.22, 0.28, 0.24, 0.36, 0.32, 0.48, 0.44, 0.56, 0.52, 0.68, 0.62, 0.78, 0.74, 0.90, 0.86, 0.95]
                    : [0.84, 0.78, 0.82, 0.68, 0.72, 0.58, 0.62, 0.48, 0.52, 0.38, 0.42, 0.30, 0.34, 0.24, 0.28, 0.18]
                let lineCol = accentOn ? Color(studioHex: "#0ECB81") : Color(studioHex: "#F6465D")
                PureSurface(theme: theme, radius: radius, border: border, surface: surface, isSunken: true) {
                    GeometryReader { geo in
                        let w = max(10, geo.size.width - 20)
                        let h = max(10, geo.size.height - 20)
                        let stepX = w / CGFloat(max(1, pts.count - 1))
                        ZStack {
                            Path { path in
                                path.move(to: CGPoint(x: 10, y: 10 + h))
                                for (idx, p) in pts.enumerated() {
                                    path.addLine(to: CGPoint(x: 10 + CGFloat(idx) * stepX, y: 10 + h * (1.0 - p)))
                                }
                                path.addLine(to: CGPoint(x: 10 + w, y: 10 + h))
                                path.closeSubpath()
                            }
                            .fill(
                                LinearGradient(
                                    colors: [lineCol.opacity(0.28), lineCol.opacity(0.02)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )

                            Path { path in
                                for (idx, p) in pts.enumerated() {
                                    let pt = CGPoint(x: 10 + CGFloat(idx) * stepX, y: 10 + h * (1.0 - p))
                                    if idx == 0 { path.move(to: pt) }
                                    else { path.addLine(to: pt) }
                                }
                            }
                            .stroke(lineCol, style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round))
                            .shadow(color: lineCol.opacity(0.45), radius: 4)

                            if let last = pts.last {
                                Circle()
                                    .fill(lineCol)
                                    .frame(width: 7, height: 7)
                                    .shadow(color: lineCol.opacity(0.8), radius: 5)
                                    .position(x: 10 + w, y: 10 + h * (1.0 - last))
                                    .modifier(StudioPulseModifier(active: isPreviewMode))
                            }
                        }
                    }
                }

            case .swapPairBox:
                let rBox = max(12, min(radius, 18))
                ZStack {
                    VStack(spacing: 6) {
                        RoundedRectangle(cornerRadius: rBox, style: .continuous)
                            .fill(theme.card)
                            .overlay(
                                RoundedRectangle(cornerRadius: rBox, style: .continuous)
                                    .stroke(theme.border.opacity(0.9), lineWidth: 1.0)
                            )
                        RoundedRectangle(cornerRadius: rBox, style: .continuous)
                            .fill(theme.sunken)
                            .overlay(
                                RoundedRectangle(cornerRadius: rBox, style: .continuous)
                                    .stroke(theme.border.opacity(0.9), lineWidth: 1.0)
                            )
                    }

                    Circle()
                        .fill(accentOn ? theme.accent : theme.elevated)
                        .frame(width: 34, height: 34)
                        .overlay(Circle().stroke(theme.bg, lineWidth: 3))
                        .overlay(
                            Image(systemName: "arrow.up.arrow.down")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(accentOn ? theme.accentText : theme.accent)
                        )
                        .shadow(color: Color.black.opacity(0.28), radius: 5, y: 2)
                }

            case .securityVaultPanel:
                ServerSecurityVaultView(theme: theme, isPreviewMode: isPreviewMode)
                    .frame(width: width, height: height)

            case .dotMatrixLogo:
                ZeroDotMatrixLogoPieceView(theme: theme, animated: isPreviewMode)
                    .frame(width: width, height: height)
            }
        }
        .frame(width: width, height: height)
        .opacity(isDisabled ? 0.38 : 1.0)
    }

    @ViewBuilder
    private var numPadGridView: some View {
        let rows: [[String]] = [
            ["1", "2", "3"],
            ["4", "5", "6"],
            ["7", "8", "9"],
            ["faceid", "0", "del"]
        ]
        let gap: CGFloat = max(4, min(8, width * 0.024))
        let keyW = max(24, (width - gap * 2) / 3.0)
        let keyH = max(18, (height - gap * 3) / 4.0)
        let fontSz = max(11, min(20, keyH * 0.44))
        VStack(spacing: gap) {
            ForEach(0..<rows.count, id: \.self) { r in
                HStack(spacing: gap) {
                    ForEach(rows[r], id: \.self) { key in
                        if isPreviewMode && !isDisabled, let onKey = onNumPadKey {
                            Button(action: { onKey(key) }) {
                                numPadKeyCell(key: key, keyW: keyW, keyH: keyH, fontSz: fontSz)
                            }
                            .buttonStyle(StudioTapScaleStyle(scale: 0.92))
                        } else {
                            numPadKeyCell(key: key, keyW: keyW, keyH: keyH, fontSz: fontSz)
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func numPadKeyCell(key: String, keyW: CGFloat, keyH: CGFloat, fontSz: CGFloat) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: max(8, min(radius, 14)), style: .continuous)
                .fill(key == "faceid" || key == "del" ? theme.sunken : theme.card)
                .overlay(
                    RoundedRectangle(cornerRadius: max(8, min(radius, 14)), style: .continuous)
                        .stroke(theme.border.opacity(0.85), lineWidth: 0.9)
                )
            if key == "faceid" {
                Image(systemName: "faceid")
                    .font(.system(size: fontSz * 0.95, weight: .semibold))
                    .foregroundColor(theme.accent)
            } else if key == "del" {
                Image(systemName: "delete.left.fill")
                    .font(.system(size: fontSz * 0.88, weight: .semibold))
                    .foregroundColor(theme.mutedText)
            } else {
                Text(key)
                    .font(.system(size: fontSz, weight: .bold, design: .rounded))
                    .foregroundColor(theme.primaryText)
            }
        }
        .frame(width: keyW, height: keyH)
        .contentShape(Rectangle())
    }
}

// MARK: - Standalone Icon Piece Renderer (Supports Spin, Pulse & Disabled!)

struct PureIconPieceView: View {
    let symbol: String
    let theme: StudioThemePack
    let width: CGFloat
    let height: CGFloat
    let tone: StudioSemanticTone
    var motionEffect: StudioMotionEffect = .none
    var isPreviewMode: Bool = false
    var isDisabled: Bool = false

    var body: some View {
        let iconSize = max(12, min(width, height) * 0.86)
        Image(systemName: symbol.isEmpty ? "sparkles" : symbol)
            .font(.system(size: iconSize, weight: .semibold))
            .foregroundColor(tone.color(theme: theme))
            .modifier(StudioSpinModifier(active: isPreviewMode && motionEffect == .spin))
            .modifier(StudioPulseModifier(active: isPreviewMode && motionEffect == .pulse))
            .frame(width: width, height: height)
            .opacity(isDisabled ? 0.38 : 1.0)
    }
}

// MARK: - Live Ticking Flash Sale Countdown Helper

struct StudioCountdownLabelView: View {
    let initialText: String
    let startDate: Date
    let isLive: Bool
    let fontSize: CGFloat
    let tint: Color
    let onTint: Color

    private var baseSeconds: Int {
        let parts = initialText.split(separator: ":").compactMap { Int($0.trimmingCharacters(in: .whitespaces)) }
        if parts.count == 3 { return parts[0] * 3600 + parts[1] * 60 + parts[2] }
        if parts.count == 2 { return parts[0] * 60 + parts[1] }
        return 3600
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
                let remaining = max(0, baseSeconds - elapsed)
                badgeText(format(remaining))
            }
        } else {
            badgeText(initialText.isEmpty ? "00:00:00" : initialText)
        }
    }

    private func badgeText(_ str: String) -> some View {
        Text(str)
            .font(.system(size: fontSize, weight: .bold, design: .monospaced))
            .foregroundColor(onTint)
            .lineLimit(1)
            .minimumScaleFactor(0.65)
            .padding(.horizontal, 8)
    }
}

// MARK: - Standalone Badge / Label Piece Renderer (ALL 10 Styles + Live Motion!)

struct PureBadgePieceView: View {
    let text: String
    let style: StudioBadgeStyle
    let symbol: String
    let tone: StudioSemanticTone
    let theme: StudioThemePack
    let width: CGFloat
    let height: CGFloat
    var motionEffect: StudioMotionEffect = .none
    var isPreviewMode: Bool = false
    var isDisabled: Bool = false
    var previewStartDate: Date = Date()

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
                        .modifier(StudioPulseModifier(active: isPreviewMode && motionEffect == .pulse))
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
                        .modifier(StudioSpinModifier(active: isPreviewMode && motionEffect == .spin))
                        .modifier(StudioPulseModifier(active: isPreviewMode && motionEffect == .pulse))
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

            case .leftText:
                Text(display)
                    .font(.system(size: max(10, min(18, height * 0.54)), weight: .bold))
                    .foregroundColor(tone == .neutral ? theme.primaryText : tint)
                    .lineLimit(1)
                    .minimumScaleFactor(0.68)
                    .multilineTextAlignment(.leading)
                    .frame(width: width, height: height, alignment: .leading)

            case .rightText:
                Text(display)
                    .font(.system(size: max(10, min(18, height * 0.54)), weight: .bold))
                    .foregroundColor(tone == .neutral ? theme.primaryText : tint)
                    .lineLimit(1)
                    .minimumScaleFactor(0.68)
                    .multilineTextAlignment(.trailing)
                    .frame(width: width, height: height, alignment: .trailing)

            case .counterDot:
                Text(display)
                    .font(.system(size: max(9, min(13, height * 0.52)), weight: .heavy, design: .rounded))
                    .foregroundColor(tone.onSolidColor(theme: theme))
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                    .padding(.horizontal, 4)
                    .frame(width: width, height: height)
                    .background(tint)
                    .clipShape(Capsule())
                    .shadow(color: tint.opacity(0.45), radius: 4)

            case .strikePrice:
                Text(display)
                    .font(.system(size: max(10, min(16, height * 0.52)), weight: .medium, design: .monospaced))
                    .strikethrough(true, color: theme.mutedText)
                    .foregroundColor(theme.mutedText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(width: width, height: height)

            case .starRating:
                HStack(spacing: 2) {
                    ForEach(0..<5, id: \.self) { _ in
                        Image(systemName: "star.fill")
                            .font(.system(size: max(8.5, height * 0.34), weight: .bold))
                            .foregroundColor(Color(studioHex: "#F8C040"))
                    }
                    Text(display)
                        .font(.system(size: max(9.5, height * 0.42), weight: .bold, design: .monospaced))
                        .foregroundColor(theme.primaryText)
                        .lineLimit(1)
                        .padding(.leading, 3)
                }
                .padding(.horizontal, 8)
                .frame(width: width, height: height)
                .background(Color(studioHex: "#F8C040").opacity(theme.isLight ? 0.14 : 0.15))
                .clipShape(Capsule())
                .overlay(Capsule().stroke(Color(studioHex: "#F8C040").opacity(0.42), lineWidth: 0.8))

            case .countdown:
                StudioCountdownLabelView(
                    initialText: display,
                    startDate: previewStartDate,
                    isLive: isPreviewMode && !isDisabled,
                    fontSize: max(9.5, min(14, height * 0.45)),
                    tint: tint,
                    onTint: tone.onSolidColor(theme: theme)
                )
                .frame(width: width, height: height)
                .background(tint)
                .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
            }
        }
        .opacity(isDisabled ? 0.38 : 1.0)
    }
}

// MARK: - Unified Canvas Piece Dispatcher (Frame / Icon / Badge)

struct CanvasPieceBodyView: View {
    let piece: CanvasPiece
    let theme: StudioThemePack
    let globalRadius: Double
    let globalBorder: StudioBorderStyle
    let globalSurface: StudioSurfaceStyle
    var isPreviewMode: Bool = false
    var previewStartDate: Date = Date()
    var segmentIndex: Int = 0
    var onSelectSegment: ((Int) -> Void)? = nil
    var sliderValue: Double = 0.54
    var onChangeSlider: ((Double) -> Void)? = nil
    var stepperValue: Int = 1
    var onStepChange: ((Int) -> Void)? = nil
    var inputText: String = ""
    var placeholderText: String = ""
    var onChangeInput: ((String) -> Void)? = nil
    var pinCount: Int = 0
    var onTapPin: (() -> Void)? = nil
    var onNumPadKey: ((String) -> Void)? = nil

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
                isToggledOn: piece.isToggledOn,
                motionEffect: piece.motionEffect,
                isPreviewMode: isPreviewMode,
                isDisabled: piece.isDisabled,
                segmentIndex: segmentIndex,
                onSelectSegment: onSelectSegment,
                sliderValue: sliderValue,
                onChangeSlider: onChangeSlider,
                stepperValue: stepperValue,
                onStepChange: onStepChange,
                inputText: inputText,
                placeholderText: piece.badgeText,
                onChangeInput: onChangeInput,
                pinCount: pinCount,
                onTapPin: onTapPin,
                onNumPadKey: onNumPadKey
            )
        case .icon:
            PureIconPieceView(
                symbol: piece.iconSymbol,
                theme: theme,
                width: CGFloat(piece.width),
                height: CGFloat(piece.height),
                tone: piece.semanticTone,
                motionEffect: piece.motionEffect,
                isPreviewMode: isPreviewMode,
                isDisabled: piece.isDisabled
            )
        case .badge:
            if let fx = piece.fxBadge {
                ZeroBadgeView(
                    spec: fx,
                    compact: false,
                    animated: true,
                    targetHeight: CGFloat(piece.height)
                )
                .id("\(fx.anim.rawValue)_\(fx.shape.rawValue)")
                .frame(width: CGFloat(piece.width), height: CGFloat(piece.height))
                .opacity(piece.isDisabled ? 0.38 : 1.0)
            } else {
                PureBadgePieceView(
                    text: piece.badgeText,
                    style: piece.badgeStyle,
                    symbol: piece.iconSymbol,
                    tone: piece.semanticTone,
                    theme: theme,
                    width: CGFloat(piece.width),
                    height: CGFloat(piece.height),
                    motionEffect: piece.motionEffect,
                    isPreviewMode: isPreviewMode,
                    isDisabled: piece.isDisabled,
                    previewStartDate: previewStartDate
                )
            }
        }
    }
}


// MARK: - Standalone Movable 60fps Dot-Matrix ZERO Logo Piece (from ZERO ADMIN v5.4)

struct ZeroDotMatrixLogoPieceView: View {
    let theme: StudioThemePack
    var animated: Bool = true

    private static let matrix: [String] = [
        "1111111..1111111..1111110..01111110",
        "0000011..1100000..1100011..11000011",
        "0000110..1100000..1100011..11000011",
        "0001100..1111110..1111110..11000011",
        "0011000..1100000..1100110..11000011",
        "0110000..1100000..1100011..11000011",
        "1111111..1111111..1100011..01111110"
    ]

    var body: some View {
        TimelineView(.animation(minimumInterval: animated ? (1.0 / 60.0) : 1.0)) { timeline in
            let t = animated ? timeline.date.timeIntervalSinceReferenceDate : 0.7
            Canvas { context, size in
                let rows = Self.matrix.count
                guard rows > 0 else { return }
                let cols = Self.matrix[0].count
                guard cols > 0 else { return }

                let pitch = min(size.width / CGFloat(cols), size.height / CGFloat(rows))
                let totalW = pitch * CGFloat(cols)
                let totalH = pitch * CGFloat(rows)
                let originX = (size.width - totalW) * 0.5
                let originY = (size.height - totalH) * 0.5
                let dotD = max(2.2, pitch * 0.68)

                let cycle = t.truncatingRemainder(dividingBy: 4.0)
                let sweep = cycle < 1.9
                let prog = sweep ? (cycle / 1.9) : 0.0
                let env = sweep ? min(1.0, sin(Double.pi * prog) * 1.25) : 0.0
                let centerCol = -4.0 + prog * (Double(cols) + 8.0)

                let baseR = 158.0 / 255.0
                let baseG = 168.0 / 255.0
                let baseB = 186.0 / 255.0

                for (rIdx, rowStr) in Self.matrix.enumerated() {
                    for (cIdx, ch) in rowStr.enumerated() where ch == "1" {
                        var boost = 0.0
                        if sweep {
                            let dist = (Double(cIdx) - centerCol) / 3.8
                            boost = env * exp(-(dist * dist))
                        }
                        let r = min(1.0, baseR + (1.0 - baseR) * boost)
                        let g = min(1.0, baseG + (1.0 - baseG) * boost)
                        let b = min(1.0, baseB + (1.0 - baseB) * boost)

                        let cx = originX + (CGFloat(cIdx) + 0.5) * pitch
                        let cy = originY + (CGFloat(rIdx) + 0.5) * pitch
                        let rect = CGRect(x: cx - dotD * 0.5, y: cy - dotD * 0.5, width: dotD, height: dotD)

                        if boost > 0.28 {
                            let halo = rect.insetBy(dx: -1.6, dy: -1.6)
                            context.fill(
                                Path(ellipseIn: halo),
                                with: .color(theme.accent.opacity(boost * 0.30))
                            )
                        }
                        context.fill(Path(ellipseIn: rect), with: .color(Color(red: r, green: g, blue: b)))
                    }
                }
            }
        }
    }
}

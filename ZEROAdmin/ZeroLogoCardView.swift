import SwiftUI

/// Card 1: Logo LED ma trận chấm tròn ZERO (35×7) + đường kẻ ngang + ZERO ADMIN · CONTROL CORE
struct ZeroLogoCardView: View {
    private static let rawRows: [String] = [
        "#######..#######..######....######.",
        ".....##..##.......##...##..##....##",
        "....##...##.......##...##..##....##",
        "...##....######...######...##....##",
        "..##.....##.......##..##...##....##",
        ".##......##.......##...##..##....##",
        "#######..#######..##...##...######."
    ]

    private static let colsCount: Int = 35
    private static let rowsCount: Int = 7

    private static let activeDots: [(col: Int, row: Int)] = {
        var dots: [(Int, Int)] = []
        dots.reserveCapacity(140)
        for (r, line) in rawRows.enumerated() {
            for (c, ch) in line.enumerated() where ch == "#" {
                dots.append((c, r))
            }
        }
        return dots
    }()

    @State private var sweepEpoch: TimeInterval = Date.timeIntervalSinceReferenceDate

    var body: some View {
        VStack(spacing: 0) {
            TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { timeline in
                let elapsed = max(0.0, timeline.date.timeIntervalSinceReferenceDate - sweepEpoch)
                Canvas(opaque: false, rendersAsynchronously: true) { context, size in
                    drawLEDLogo(in: &context, size: size, elapsed: elapsed)
                }
                .frame(maxWidth: .infinity)
                .aspectRatio(CGFloat(Self.colsCount) / CGFloat(Self.rowsCount), contentMode: .fit)
                .padding(.horizontal, 22)
                .padding(.top, 14)
                .padding(.bottom, 12)
            }

            Rectangle()
                .fill(ZeroTheme.hairline)
                .frame(height: 1)
                .padding(.horizontal, 14)

            // Dòng chữ phụ phối màu đúng mẫu: ZERO trắng · ADMIN cyan · CONTROL CORE xám
            HStack(spacing: 6) {
                Text("ZERO")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundColor(ZeroTheme.textWhite)
                Text("ADMIN")
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundColor(ZeroTheme.cyan)
                Text("·")
                    .font(.system(size: 11, weight: .regular, design: .monospaced))
                    .foregroundColor(ZeroTheme.textMuted)
                Text("CONTROL CORE")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .tracking(0.8)
                    .foregroundColor(ZeroTheme.textMuted)
            }
            .padding(.vertical, 9)
        }
        .background(ZeroTheme.bgInner)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(ZeroTheme.borderCard, lineWidth: 1)
        )
        .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .onTapGesture {
            ZeroHaptics.soft()
            sweepEpoch = Date.timeIntervalSinceReferenceDate
        }
    }

    private func drawLEDLogo(in context: inout GraphicsContext, size: CGSize, elapsed: TimeInterval) {
        let cols = Double(Self.colsCount)
        let rows = Double(Self.rowsCount)
        guard size.width > 8, size.height > 8 else { return }

        let cell = min(size.width / cols, size.height / rows)
        let totalW = cell * cols
        let totalH = cell * rows
        let originX = (size.width - totalW) * 0.5
        let originY = (size.height - totalH) * 0.5
        let dotDiameter = max(2.2, cell * 0.67)
        let halfDot = dotDiameter * 0.5

        // Chu kỳ 4.0 giây: 1.7s quét mượt trái → phải + 2.3s nghỉ dịu
        let cycle: Double = 4.0
        let sweepDur: Double = 1.7
        let phase = elapsed.truncatingRemainder(dividingBy: cycle)
        let isSweeping = phase < sweepDur
        let prog = isSweeping ? (phase / sweepDur) : 0.0
        let env = isSweeping ? min(1.0, sin(.pi * prog) * 1.28) : 0.0
        let beamCenter = -4.0 + prog * (cols + 8.0)
        let beamSpread = 3.8

        let base = ZeroTheme.logoBaseRGB
        let peak = ZeroTheme.logoPeakRGB
        let baseColor = Color(red: base.r, green: base.g, blue: base.b)

        var colColors = [Color](repeating: baseColor, count: Self.colsCount)
        var colBoosts = [Double](repeating: 0.0, count: Self.colsCount)

        if isSweeping {
            for c in 0..<Self.colsCount {
                let d = (Double(c) - beamCenter) / beamSpread
                let boost = env * exp(-(d * d))
                if boost >= 0.01 {
                    colBoosts[c] = boost
                    let r = min(1.0, base.r + (peak.r - base.r) * boost)
                    let g = min(1.0, base.g + (peak.g - base.g) * boost)
                    let b = min(1.0, base.b + (peak.b - base.b) * boost)
                    colColors[c] = Color(red: r, green: g, blue: b)
                }
            }
        }

        for dot in Self.activeDots {
            let cx = originX + (Double(dot.col) + 0.5) * cell
            let cy = originY + (Double(dot.row) + 0.5) * cell
            let boost = colBoosts[dot.col]

            if boost > 0.30 {
                let glowD = dotDiameter * (1.0 + 0.72 * boost)
                let glowRect = CGRect(x: cx - glowD * 0.5, y: cy - glowD * 0.5, width: glowD, height: glowD)
                context.fill(
                    Path(ellipseIn: glowRect),
                    with: .color(Color.white.opacity(0.20 * boost))
                )
            }

            let rect = CGRect(x: cx - halfDot, y: cy - halfDot, width: dotDiameter, height: dotDiameter)
            context.fill(
                Path(ellipseIn: rect),
                with: .color(colColors[dot.col])
            )
        }
    }
}

import SwiftUI

/// Card 1: Logo ZERO ma trận điểm Braille (82×20) nguyên bản từ admin_zero.py
/// Hiệu ứng vệt sáng bạc trắng quét ngang 120Hz siêu mượt, tự căn tỷ lệ theo mọi màn iPhone.
struct ZeroLogoCardView: View {
    private static let rawRows: [String] = [
        "################......################......##############...........##########...",
        "################......################......###############.........############..",
        "################......################......################.......##############.",
        "################......################......################......################",
        "...........#####......####..................####........####......#####......#####",
        "...........####.......####..................####........####......####........####",
        "..........####........####..................####........####......####........####",
        ".........####.........####..................####........####......####........####",
        "........####..........##############........################......####........####",
        ".......####...........##############........###############.......####........####",
        "......#####...........##############........##############........####........####",
        "......####............##############........##############........####........####",
        ".....####.............####..................####...####...........####........####",
        "....####..............####..................####....####..........####........####",
        "...####...............####..................####....####..........####........####",
        "..####................####..................####.....####.........#####......#####",
        "################......################......####......####........################",
        "################......################......####......#####........##############.",
        "################......################......####.......####.........############..",
        "################......################......####........####.........##########..."
    ]

    private static let colsCount: Int = 82
    private static let rowsCount: Int = 20

    private static let activeDots: [(col: Int, row: Int)] = {
        var dots: [(Int, Int)] = []
        dots.reserveCapacity(820)
        for (r, line) in rawRows.enumerated() {
            for (c, ch) in line.enumerated() where ch == "#" {
                dots.append((c, r))
            }
        }
        return dots
    }()

    /// Cho phép chạm nhẹ vào Logo để kích quét lại vệt sáng ngay lập tức
    @State private var sweepEpoch: TimeInterval = Date.timeIntervalSinceReferenceDate

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { timeline in
            let elapsed = max(0.0, timeline.date.timeIntervalSinceReferenceDate - sweepEpoch)
            let tick = elapsed * 16.0 // Nhịp chuẩn 16 tick/giây giống admin_zero.py

            Canvas(opaque: false, rendersAsynchronously: true) { context, size in
                drawLogo(in: &context, size: size, tick: tick)
            }
            .frame(maxWidth: .infinity)
            .aspectRatio(CGFloat(Self.colsCount) / CGFloat(Self.rowsCount), contentMode: .fit)
            .padding(.horizontal, 18)
            .padding(.vertical, 20)
        }
        .background(ZeroTheme.bgInner)
        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .strokeBorder(ZeroTheme.borderInner.opacity(0.68), lineWidth: 1)
        )
        .contentShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
        .onTapGesture {
            ZeroHaptics.soft()
            sweepEpoch = Date.timeIntervalSinceReferenceDate
        }
    }

    private func drawLogo(in context: inout GraphicsContext, size: CGSize, tick: Double) {
        let cols = Double(Self.colsCount)
        let rows = Double(Self.rowsCount)
        guard size.width > 8, size.height > 8 else { return }

        let cell = min(size.width / cols, size.height / rows)
        let totalW = cell * cols
        let totalH = cell * rows
        let originX = (size.width - totalW) * 0.5
        let originY = (size.height - totalH) * 0.5
        let dotDiameter = max(1.6, cell * 0.78)
        let halfDot = dotDiameter * 0.5

        // Nhịp quét sáng bạc giống hệt _logo_rgb() trong admin_zero.py:
        // Chu kỳ 64 tick (~4.0s): 30 tick quét ngang êm + 34 tick nghỉ trầm
        let phase = tick.truncatingRemainder(dividingBy: 64.0)
        let isSweeping = phase < 30.0
        let prog = isSweeping ? (phase / 30.0) : 0.0
        let env = isSweeping ? min(1.0, sin(.pi * prog) * 1.25) : 0.0
        let beamCenter = -8.0 + prog * (cols + 16.0)
        let beamSpread = 8.8 // Tương đương 4.4 cột Braille đôi

        let base = ZeroTheme.logoBaseRGB
        let peak = ZeroTheme.logoPeakRGB
        let baseColor = Color(red: base.r, green: base.g, blue: base.b)

        // Tính sẵn màu theo từng cột (82 cột thay vì 815 lần) để đạt 120Hz cực nhẹ CPU
        var colColors = [Color](repeating: baseColor, count: Self.colsCount)
        var colBoosts = [Double](repeating: 0.0, count: Self.colsCount)

        if isSweeping {
            for c in 0..<Self.colsCount {
                let d = (Double(c) - beamCenter) / beamSpread
                let boost = env * exp(-(d * d))
                if boost >= 0.008 {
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

            if boost > 0.35 {
                let glowD = dotDiameter * (1.0 + 0.85 * boost)
                let glowRect = CGRect(x: cx - glowD * 0.5, y: cy - glowD * 0.5, width: glowD, height: glowD)
                context.fill(
                    Path(ellipseIn: glowRect),
                    with: .color(Color.white.opacity(0.18 * boost))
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

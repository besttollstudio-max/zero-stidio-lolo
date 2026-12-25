import SwiftUI

struct ZeroLogoCard: View {
    // Lưới điểm ma trận sắc nét cho chữ "ZERO" (7 hàng x 35 cột chuẩn đối xứng)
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
        VStack(spacing: 0) {
            TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                Canvas { context, size in
                    drawDotLogo(context: &context, size: size, time: t)
                }
                .frame(height: 88)
                .padding(.horizontal, 16)
                .padding(.top, 22)
                .padding(.bottom, 18)
            }

            Rectangle()
                .fill(ZeroTheme.hairline)
                .frame(height: 1)
                .padding(.horizontal, 14)

            HStack(spacing: 4) {
                Text("© 2026")
                    .foregroundColor(ZeroTheme.textMuted)
                Text("ZERO APEX")
                    .fontWeight(.semibold)
                    .foregroundColor(ZeroTheme.cyan)
                Text("· All Rights Reserved")
                    .foregroundColor(ZeroTheme.textMuted)
            }
            .font(.system(size: 11.5, design: .monospaced))
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .padding(.vertical, 11)
            .padding(.horizontal, 12)
        }
        .background(ZeroTheme.bgInner)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(ZeroTheme.borderInner.opacity(0.65), lineWidth: 1)
        )
    }

    private func drawDotLogo(context: inout GraphicsContext, size: CGSize, time: TimeInterval) {
        let rows = Self.matrix.count
        guard rows > 0 else { return }
        let cols = Self.matrix[0].count
        guard cols > 0 else { return }

        let pitchX = size.width / CGFloat(cols)
        let pitchY = size.height / CGFloat(rows)
        let pitch = min(pitchX, pitchY)

        let totalW = pitch * CGFloat(cols)
        let totalH = pitch * CGFloat(rows)
        let originX = (size.width - totalW) * 0.5
        let originY = (size.height - totalH) * 0.5
        let dotDiameter = max(2.8, pitch * 0.68)

        // Chu kỳ 4.0s: 1.9s vệt sáng bạc quét ngang, 2.1s nghỉ êm
        let cycle = time.truncatingRemainder(dividingBy: 4.0)
        let sweepActive = cycle < 1.9
        let prog = sweepActive ? (cycle / 1.9) : 0.0
        let env = sweepActive ? min(1.0, sin(Double.pi * prog) * 1.25) : 0.0
        let centerCol = -4.0 + prog * (Double(cols) + 8.0)

        let baseR = 158.0 / 255.0
        let baseG = 168.0 / 255.0
        let baseB = 186.0 / 255.0

        for (rIdx, rowStr) in Self.matrix.enumerated() {
            for (cIdx, ch) in rowStr.enumerated() where ch == "1" {
                var boost = 0.0
                if sweepActive {
                    let dist = (Double(cIdx) - centerCol) / 3.8
                    boost = env * exp(-(dist * dist))
                }

                let r = min(1.0, baseR + (1.0 - baseR) * boost)
                let g = min(1.0, baseG + (1.0 - baseG) * boost)
                let b = min(1.0, baseB + (1.0 - baseB) * boost)

                let cx = originX + (CGFloat(cIdx) + 0.5) * pitch
                let cy = originY + (CGFloat(rIdx) + 0.5) * pitch
                let rect = CGRect(
                    x: cx - dotDiameter * 0.5,
                    y: cy - dotDiameter * 0.5,
                    width: dotDiameter,
                    height: dotDiameter
                )

                if boost > 0.28 {
                    let haloRect = rect.insetBy(dx: -1.8, dy: -1.8)
                    context.fill(
                        Path(ellipseIn: haloRect),
                        with: .color(Color(red: 0.72, green: 0.92, blue: 1.0).opacity(boost * 0.28))
                    )
                }

                context.fill(
                    Path(ellipseIn: rect),
                    with: .color(Color(red: r, green: g, blue: b))
                )
            }
        }
    }
}

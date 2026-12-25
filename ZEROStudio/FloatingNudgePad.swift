import SwiftUI

private struct MobaArrowButton: View {
    let systemName: String
    let isLocked: Bool
    let onStep: (Bool) -> Void

    @State private var isPressed: Bool = false
    @State private var repeatTask: Task<Void, Never>? = nil

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: 19, weight: .bold))
            .foregroundColor(isLocked ? ZeroTheme.textMuted.opacity(0.5) : (isPressed ? ZeroTheme.bgOuter : ZeroTheme.textWhite))
            .frame(width: 52, height: 48)
            .background(
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .fill(isPressed && !isLocked ? ZeroTheme.cyan : ZeroTheme.bgInputActive.opacity(0.95))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .stroke(isPressed && !isLocked ? ZeroTheme.cyan : ZeroTheme.borderInner.opacity(0.75), lineWidth: 1.1)
            )
            .scaleEffect(isPressed ? 0.92 : 1.0)
            .animation(.easeOut(duration: 0.09), value: isPressed)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        guard !isPressed else { return }
                        isPressed = true
                        onStep(true)
                        guard !isLocked else { return }
                        repeatTask?.cancel()
                        repeatTask = Task { @MainActor in
                            try? await Task.sleep(nanoseconds: 320_000_000)
                            while !Task.isCancelled {
                                onStep(false)
                                try? await Task.sleep(nanoseconds: 75_000_000)
                            }
                        }
                    }
                    .onEnded { _ in
                        isPressed = false
                        repeatTask?.cancel()
                        repeatTask = nil
                    }
            )
            .onDisappear {
                repeatTask?.cancel()
                repeatTask = nil
            }
    }
}

struct FloatingMobaNudgePad: View {
    let piece: CanvasPiece
    let canvasSize: CGSize
    @Binding var position: CGPoint?
    @Binding var isCollapsed: Bool
    @Binding var stepIndex: Int
    let onNudge: (Double, Double, Bool) -> Void

    @State private var dragDelta: CGSize = .zero
    @State private var isDraggingPad: Bool = false

    private let stepValues: [Double] = [0.5, 1.0, 2.0, 5.0]

    private var currentStep: Double {
        let safeIdx = max(0, min(stepValues.count - 1, stepIndex))
        return stepValues[safeIdx]
    }

    private var stepLabel: String {
        if currentStep == 0.5 { return "0.5" }
        return "\(Int(currentStep))px"
    }

    private var padWidth: CGFloat { isCollapsed ? 52 : 178 }
    private var padHeight: CGFloat { isCollapsed ? 52 : 196 }

    private func clampedCenter(_ raw: CGPoint) -> CGPoint {
        let halfW = padWidth / 2.0 + 6
        let halfH = padHeight / 2.0 + 6
        let minX = min(canvasSize.width / 2.0, halfW)
        let maxX = max(canvasSize.width / 2.0, canvasSize.width - halfW)
        let minY = min(canvasSize.height / 2.0, halfH + 4)
        let maxY = max(canvasSize.height / 2.0, canvasSize.height - halfH - 58)
        return CGPoint(
            x: max(minX, min(maxX, raw.x)),
            y: max(minY, min(maxY, raw.y))
        )
    }

    private var resolvedCenter: CGPoint {
        let fallback = CGPoint(
            x: max(96, canvasSize.width - 98),
            y: max(120, min(canvasSize.height - 170, canvasSize.height * 0.62))
        )
        let base = position ?? fallback
        return clampedCenter(CGPoint(x: base.x + dragDelta.width, y: base.y + dragDelta.height))
    }

    private func fmtCoord(_ v: Double) -> String {
        if v.truncatingRemainder(dividingBy: 1) == 0 { return "\(Int(v))" }
        return String(format: "%.1f", v)
    }

    var body: some View {
        Group {
            if isCollapsed {
                assistiveOrbView
            } else {
                expandedMobaPadView
            }
        }
        .position(resolvedCenter)
        .zIndex(2600)
    }

    // MARK: - Collapsed AssistiveTouch Home-Style Orb (Draggable Anywhere!)

    private var assistiveOrbView: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(ZeroTheme.bgInner.opacity(isDraggingPad ? 0.96 : 0.86))
                .frame(width: 52, height: 52)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(ZeroTheme.cyan.opacity(isDraggingPad ? 0.9 : 0.55), lineWidth: 1.2)
                )
                .shadow(color: Color.black.opacity(0.48), radius: 10, y: 4)

            Circle()
                .fill(ZeroTheme.cyan.opacity(0.16))
                .frame(width: 36, height: 36)
                .overlay(Circle().stroke(ZeroTheme.cyan.opacity(0.45), lineWidth: 1))

            Image(systemName: "arrow.up.and.down.and.arrow.left.and.right")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(ZeroTheme.cyan)
        }
        .scaleEffect(isDraggingPad ? 1.07 : 1.0)
        .contentShape(Rectangle())
        .onTapGesture {
            StudioHaptics.medium()
            withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                isCollapsed = false
            }
        }
        .gesture(padDragGesture)
    }

    // MARK: - Expanded MOBA 4-Way Precision Pad (Big Buttons · Tiny Micro-Step · Draggable!)

    private var expandedMobaPadView: some View {
        VStack(spacing: 6) {
            // Top Draggable Header Grip + Live X/Y + Minimize to Home Orb
            HStack(spacing: 5) {
                Image(systemName: "line.3.horizontal")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(ZeroTheme.cyan)

                Text("X:\(fmtCoord(piece.x)) Y:\(fmtCoord(piece.y))")
                    .font(.system(size: 9.2, weight: .bold, design: .monospaced))
                    .monospacedDigit()
                    .foregroundColor(ZeroTheme.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)

                Spacer(minLength: 2)

                Button(action: {
                    StudioHaptics.light()
                    withAnimation(.spring(response: 0.26, dampingFraction: 0.82)) {
                        isCollapsed = true
                    }
                }) {
                    Image(systemName: "minus")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(ZeroTheme.textMuted)
                        .frame(width: 24, height: 22)
                        .background(ZeroTheme.bgInput)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 8)
            .padding(.top, 7)
            .contentShape(Rectangle())
            .gesture(padDragGesture)

            // 4-Way MOBA Directional Cross (52x48 Big Buttons!)
            VStack(spacing: 5) {
                MobaArrowButton(systemName: "chevron.up", isLocked: piece.isLocked) { first in
                    onNudge(0, -currentStep, first)
                }

                HStack(spacing: 5) {
                    MobaArrowButton(systemName: "chevron.left", isLocked: piece.isLocked) { first in
                        onNudge(-currentStep, 0, first)
                    }

                    // Center Step Switcher (Tap to cycle 0.5 / 1px / 2px / 5px)
                    Button(action: {
                        StudioHaptics.selection()
                        stepIndex = (stepIndex + 1) % stepValues.count
                    }) {
                        VStack(spacing: 1) {
                            Image(systemName: piece.isLocked ? "lock.fill" : "scope")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(piece.isLocked ? ZeroTheme.amber : ZeroTheme.cyan)
                            Text(piece.isLocked ? "Khóa" : stepLabel)
                                .font(.system(size: 9.8, weight: .bold, design: .monospaced))
                                .monospacedDigit()
                                .foregroundColor(piece.isLocked ? ZeroTheme.amber : ZeroTheme.textWhite)
                        }
                        .frame(width: 52, height: 48)
                        .background(ZeroTheme.bgOuter.opacity(0.9))
                        .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 13, style: .continuous)
                                .stroke((piece.isLocked ? ZeroTheme.amber : ZeroTheme.cyan).opacity(0.55), lineWidth: 1)
                        )
                    }
                    .buttonStyle(ZeroScaleButtonStyle(scale: 0.93))

                    MobaArrowButton(systemName: "chevron.right", isLocked: piece.isLocked) { first in
                        onNudge(currentStep, 0, first)
                    }
                }

                MobaArrowButton(systemName: "chevron.down", isLocked: piece.isLocked) { first in
                    onNudge(0, currentStep, first)
                }
            }
            .padding(.horizontal, 6)
            .padding(.bottom, 7)
        }
        .frame(width: padWidth)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(ZeroTheme.bgInner.opacity(isDraggingPad ? 0.96 : 0.90))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(isDraggingPad ? ZeroTheme.cyan : ZeroTheme.borderInner.opacity(0.75), lineWidth: 1.1)
        )
        .shadow(color: Color.black.opacity(0.52), radius: 14, y: 6)
        .gesture(padDragGesture)
    }

    private var padDragGesture: some Gesture {
        DragGesture(minimumDistance: 5)
            .onChanged { val in
                if !isDraggingPad {
                    StudioHaptics.soft()
                    isDraggingPad = true
                }
                dragDelta = val.translation
            }
            .onEnded { val in
                let finalCenter = resolvedCenter
                position = finalCenter
                dragDelta = .zero
                isDraggingPad = false
            }
    }
}

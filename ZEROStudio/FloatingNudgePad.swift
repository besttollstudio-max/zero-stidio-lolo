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

    @State private var dragStartCenter: CGPoint? = nil
    @State private var liveDragCenter: CGPoint? = nil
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

    private var defaultCenter: CGPoint {
        CGPoint(
            x: max(96, canvasSize.width - 98),
            y: max(120, min(canvasSize.height - 170, canvasSize.height * 0.62))
        )
    }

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
        if let live = liveDragCenter {
            return live
        }
        return clampedCenter(position ?? defaultCenter)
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

    // MARK: - Collapsed AssistiveTouch Home-Style Orb (120Hz Global-Space Drag + Crisp Tap!)

    private var assistiveOrbView: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(ZeroTheme.bgInner.opacity(isDraggingPad ? 0.96 : 0.88))
                .frame(width: 52, height: 52)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(ZeroTheme.cyan.opacity(isDraggingPad ? 0.92 : 0.55), lineWidth: 1.2)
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
        .animation(.easeOut(duration: 0.12), value: isDraggingPad)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0, coordinateSpace: .global)
                .onChanged { val in
                    let dist = hypot(val.translation.width, val.translation.height)
                    if !isDraggingPad && dist > 5 {
                        StudioHaptics.soft()
                        isDraggingPad = true
                        dragStartCenter = clampedCenter(position ?? defaultCenter)
                    }
                    if isDraggingPad, let start = dragStartCenter {
                        liveDragCenter = clampedCenter(CGPoint(
                            x: start.x + val.translation.width,
                            y: start.y + val.translation.height
                        ))
                    }
                }
                .onEnded { val in
                    if isDraggingPad, let start = dragStartCenter {
                        position = clampedCenter(CGPoint(
                            x: start.x + val.translation.width,
                            y: start.y + val.translation.height
                        ))
                    } else {
                        StudioHaptics.medium()
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                            isCollapsed = false
                        }
                    }
                    dragStartCenter = nil
                    liveDragCenter = nil
                    isDraggingPad = false
                }
        )
    }

    // MARK: - Expanded MOBA 4-Way Precision Pad (120Hz Global-Space Drag!)

    private var expandedMobaPadView: some View {
        VStack(spacing: 6) {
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

            VStack(spacing: 5) {
                MobaArrowButton(systemName: "chevron.up", isLocked: piece.isLocked) { first in
                    onNudge(0, -currentStep, first)
                }

                HStack(spacing: 5) {
                    MobaArrowButton(systemName: "chevron.left", isLocked: piece.isLocked) { first in
                        onNudge(-currentStep, 0, first)
                    }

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
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 6, coordinateSpace: .global)
                .onChanged { val in
                    if !isDraggingPad {
                        StudioHaptics.soft()
                        isDraggingPad = true
                        dragStartCenter = clampedCenter(position ?? defaultCenter)
                    }
                    if let start = dragStartCenter {
                        liveDragCenter = clampedCenter(CGPoint(
                            x: start.x + val.translation.width,
                            y: start.y + val.translation.height
                        ))
                    }
                }
                .onEnded { val in
                    if let start = dragStartCenter {
                        position = clampedCenter(CGPoint(
                            x: start.x + val.translation.width,
                            y: start.y + val.translation.height
                        ))
                    }
                    dragStartCenter = nil
                    liveDragCenter = nil
                    isDraggingPad = false
                }
        )
    }
}


// MARK: - Standalone Floating Draggable "Bấm" Button (AssistiveTouch Home-Pencil Style · Big & Easy To Tap!)

struct FloatingActionHomeButton: View {
    let linkBadge: PieceLinkBadge?
    let isOpen: Bool
    let canvasSize: CGSize
    @Binding var position: CGPoint?
    let onTap: () -> Void

    @State private var dragStartCenter: CGPoint? = nil
    @State private var liveDragCenter: CGPoint? = nil
    @State private var isDragging: Bool = false

    private let btnSize: CGFloat = 56

    private var defaultCenter: CGPoint {
        CGPoint(
            x: 38,
            y: max(120, min(canvasSize.height - 150, canvasSize.height * 0.66))
        )
    }

    private func clampedCenter(_ raw: CGPoint) -> CGPoint {
        let half = btnSize / 2.0 + 6
        let minX = min(canvasSize.width / 2.0, half)
        let maxX = max(canvasSize.width / 2.0, canvasSize.width - half)
        let minY = min(canvasSize.height / 2.0, half + 6)
        let maxY = max(canvasSize.height / 2.0, canvasSize.height - half - 62)
        return CGPoint(
            x: max(minX, min(maxX, raw.x)),
            y: max(minY, min(maxY, raw.y))
        )
    }

    private var resolvedCenter: CGPoint {
        if let live = liveDragCenter {
            return live
        }
        return clampedCenter(position ?? defaultCenter)
    }

    private var accentColor: Color {
        if let b = linkBadge { return b.color }
        return ZeroTheme.green
    }

    private var isActiveStyle: Bool {
        isOpen || linkBadge != nil
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 17, style: .continuous)
                .fill(isActiveStyle ? accentColor.opacity(isDragging ? 0.96 : 0.90) : ZeroTheme.bgInner.opacity(isDragging ? 0.96 : 0.90))
                .frame(width: btnSize, height: btnSize)
                .overlay(
                    RoundedRectangle(cornerRadius: 17, style: .continuous)
                        .stroke(
                            isActiveStyle ? Color.white.opacity(0.45) : ZeroTheme.green.opacity(isDragging ? 0.92 : 0.60),
                            lineWidth: 1.3
                        )
                )
                .shadow(color: Color.black.opacity(0.50), radius: 11, y: 4)

            VStack(spacing: 2.5) {
                Image(systemName: linkBadge?.icon ?? "bolt.fill")
                    .font(.system(size: 16, weight: .bold))
                Text(linkBadge == nil ? "Bấm" : "Đã nối")
                    .font(.system(size: 9.2, weight: .bold, design: .monospaced))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .foregroundColor(
                isActiveStyle
                    ? ((linkBadge?.isBroken == true) ? .white : ZeroTheme.bgOuter)
                    : ZeroTheme.green
            )
            .padding(.horizontal, 4)
        }
        .scaleEffect(isDragging ? 1.07 : 1.0)
        .animation(.easeOut(duration: 0.12), value: isDragging)
        .contentShape(Rectangle())
        .position(resolvedCenter)
        .zIndex(2650)
        .gesture(
            DragGesture(minimumDistance: 0, coordinateSpace: .global)
                .onChanged { val in
                    let dist = hypot(val.translation.width, val.translation.height)
                    if !isDragging && dist > 5 {
                        StudioHaptics.soft()
                        isDragging = true
                        dragStartCenter = clampedCenter(position ?? defaultCenter)
                    }
                    if isDragging, let start = dragStartCenter {
                        liveDragCenter = clampedCenter(CGPoint(
                            x: start.x + val.translation.width,
                            y: start.y + val.translation.height
                        ))
                    }
                }
                .onEnded { val in
                    if isDragging, let start = dragStartCenter {
                        position = clampedCenter(CGPoint(
                            x: start.x + val.translation.width,
                            y: start.y + val.translation.height
                        ))
                    } else {
                        onTap()
                    }
                    dragStartCenter = nil
                    liveDragCenter = nil
                    isDragging = false
                }
        )
    }
}

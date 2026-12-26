import SwiftUI

// MARK: - 3D Card Flip Transition Modifier (For "Lật 3D" Effect)

private struct StudioFlipCardModifier: ViewModifier {
    let angle: Double
    let opacity: Double

    func body(content: Content) -> some View {
        content
            .rotation3DEffect(.degrees(angle), axis: (x: 0, y: 1, z: 0), perspective: 0.48)
            .opacity(opacity)
    }
}

private func makeInnerPageTransition(effect: StudioPageEffect, isBack: Bool) -> AnyTransition {
    switch effect {
    case .blurZoom:
        return .asymmetric(
            insertion: .modifier(
                active: StudioBlurZoomModifier(scale: 0.92, blurRadius: 8, opacity: 0),
                identity: StudioBlurZoomModifier(scale: 1.0, blurRadius: 0, opacity: 1)
            ),
            removal: .modifier(
                active: StudioBlurZoomModifier(scale: 1.06, blurRadius: 8, opacity: 0),
                identity: StudioBlurZoomModifier(scale: 1.0, blurRadius: 0, opacity: 1)
            )
        )
    case .fade:
        return .opacity
    case .softSlide:
        return .asymmetric(
            insertion: .modifier(
                active: StudioBlurZoomModifier(scale: 0.96, blurRadius: 5, opacity: 0),
                identity: StudioBlurZoomModifier(scale: 1.0, blurRadius: 0, opacity: 1)
            ).combined(with: .move(edge: isBack ? .leading : .trailing)),
            removal: .modifier(
                active: StudioBlurZoomModifier(scale: 0.96, blurRadius: 5, opacity: 0),
                identity: StudioBlurZoomModifier(scale: 1.0, blurRadius: 0, opacity: 1)
            ).combined(with: .move(edge: isBack ? .trailing : .leading))
        )
    case .staggerLeft, .staggerRight, .staggerUp:
        return .identity
    case .slideRight:
        return .asymmetric(
            insertion: .opacity.combined(with: .move(edge: isBack ? .leading : .trailing)),
            removal: .opacity.combined(with: .move(edge: isBack ? .trailing : .leading))
        )
    case .slideLeft:
        return .asymmetric(
            insertion: .opacity.combined(with: .move(edge: isBack ? .trailing : .leading)),
            removal: .opacity.combined(with: .move(edge: isBack ? .leading : .trailing))
        )
    case .slideUp:
        return .asymmetric(
            insertion: .opacity.combined(with: .move(edge: isBack ? .top : .bottom)),
            removal: .opacity
        )
    case .slideDown:
        return .asymmetric(
            insertion: .opacity.combined(with: .move(edge: isBack ? .bottom : .top)),
            removal: .opacity
        )
    case .cardStack:
        return .asymmetric(
            insertion: .modifier(
                active: StudioCardStackModifier(offsetX: isBack ? -80 : 120, scale: 1.0, opacity: 0.0),
                identity: StudioCardStackModifier(offsetX: 0, scale: 1.0, opacity: 1.0)
            ),
            removal: .modifier(
                active: StudioCardStackModifier(offsetX: isBack ? 90 : -34, scale: 0.92, opacity: 0.0),
                identity: StudioCardStackModifier(offsetX: 0, scale: 1.0, opacity: 1.0)
            )
        )
    case .circularReveal:
        return .asymmetric(
            insertion: .modifier(
                active: StudioCircularRevealModifier(progress: 0.01, opacity: 0.25),
                identity: StudioCircularRevealModifier(progress: 1.25, opacity: 1.0)
            ),
            removal: .opacity
        )
    case .zoom:
        return .asymmetric(
            insertion: .scale(scale: 0.90).combined(with: .opacity),
            removal: .scale(scale: 1.05).combined(with: .opacity)
        )
    case .flipCard:
        return .asymmetric(
            insertion: .modifier(
                active: StudioFlipCardModifier(angle: isBack ? -75 : 75, opacity: 0),
                identity: StudioFlipCardModifier(angle: 0, opacity: 1)
            ),
            removal: .modifier(
                active: StudioFlipCardModifier(angle: isBack ? 75 : -75, opacity: 0),
                identity: StudioFlipCardModifier(angle: 0, opacity: 1)
            )
        )
    }
}

// MARK: - Live Interactive Piece (120Hz Smooth Drag · Bung Khung In-Place · Zero Clutter!)

struct LiveCanvasPieceView: View {
    let piece: CanvasPiece
    let maxContainerWidth: Double
    let isSelected: Bool
    let isMovementLocked: Bool
    let isFullscreen: Bool
    var isCanvasLocked: Bool = false
    var isInsideScrollView: Bool = false
    var highlightedSlotId: String? = nil
    @ObservedObject var store: CanvasStore
    let onSelect: () -> Void
    let onDragGuides: (Bool, Bool) -> Void
    let onCommitPosition: (Double, Double) -> Void

    @State private var dragDelta: CGSize = .zero
    @State private var isDragging: Bool = false

    private var isExpandActive: Bool {
        (piece.touchMode == .expand || store.liveForceExpandedIds.contains(piece.id)) && store.liveExpandedIds.contains(piece.id)
    }

    private var isAccordionActive: Bool {
        piece.pieceType == .frame && piece.frameKind == .accordionRow && piece.touchMode != .expand && store.liveExpandedIds.contains(piece.id)
    }

    private var renderWidth: CGFloat {
        if isExpandActive && piece.expandDirection == .zoom {
            return CGFloat(min(maxContainerWidth, piece.width + 24.0))
        }
        return CGFloat(piece.width)
    }

    private var renderHeight: CGFloat {
        if isExpandActive {
            return CGFloat(piece.effectiveExpandHeight)
        }
        return CGFloat(piece.height)
    }

    private var expandYOffset: CGFloat {
        if isExpandActive {
            let delta = CGFloat(piece.effectiveExpandHeight - piece.height)
            switch piece.expandDirection {
            case .down: return delta / 2.0
            case .up:   return -delta / 2.0
            case .zoom: return 0
            }
        }
        if isAccordionActive {
            let baseH = CGFloat(piece.height)
            let openH = max(baseH + 92, 146)
            return (openH - baseH) / 2.0
        }
        return 0
    }

    @State private var shellIsDragging: Bool = false
    @State private var shellDragX: CGFloat? = nil
    @State private var shellHoverIdx: Int? = nil

    private var isControlLive: Bool {
        isFullscreen || isMovementLocked
    }

    private var isPresetLiquidBar: Bool {
        piece.pieceType == .frame && piece.frameKind == .liquidTabBar
    }

    private var isCustomLiquidShell: Bool {
        piece.pieceType == .frame && piece.touchMode == .liquidGlass && piece.frameKind != .liquidTabBar
    }

    private var hasTouchAction: Bool {
        (piece.touchMode != .off && piece.touchMode != .liquidGlass) || (!isPresetLiquidBar && piece.tapFeedback != .none)
    }

    var body: some View {
        let sib = store.siblingExpandEffect(for: piece)
        let finalHeight = max(4, renderHeight + sib.heightDelta)
        let effectiveR = piece.edgeDock == .full ? CGFloat(0) : CGFloat(piece.pieceType == .frame ? piece.cornerRadius : max(6, piece.cornerRadius))
        let selShape = StudioCornerRoundedShape(radius: effectiveR, corners: piece.edgeDock.uiRectCorners)
        let enclosingLiquid = store.enclosingLiquidGlassShell(for: piece)
        let liquidFocus = store.liquidLensFocusIntensity(for: piece)
        let liquidScaleBoost: CGFloat = {
            guard let sh = enclosingLiquid, liquidFocus.intensity > 0.01 else { return 1.0 }
            let maxBoost: CGFloat = liquidFocus.isTouching ? CGFloat(0.20 * sh.liquidStretch) : 0.06
            return 1.0 + maxBoost * liquidFocus.intensity
        }()
        let passThroughToLiquidShell = isControlLive && enclosingLiquid != nil

        ZStack {
            CanvasPieceBodyView(
                piece: piece,
                overrideWidth: renderWidth,
                overrideHeight: finalHeight,
                isPreviewMode: isControlLive,
                previewStartDate: store.liveClockSeed,
                isExpanded: isExpandActive || isAccordionActive,
                highlightedSlotId: (isSelected && !isFullscreen) ? highlightedSlotId : nil,
                selectedChip: store.liveChipIndex[piece.id] ?? 0,
                liquidPreviewPulse: store.liveLiquidPulseIds.contains(piece.id),
                inputText: store.liveInputText[piece.id] ?? "",
                onToggleExpand: {
                    if !isFullscreen { onSelect() }
                    store.toggleLiveExpanded(piece.id)
                },
                onToggleSwitch: {
                    if !isFullscreen { onSelect() }
                    store.toggleLiveControl(piece.id)
                },
                onSelectChip: { idx in
                    let b = max(0.2, min(1.0, piece.liquidBounce))
                    let anim: Animation = isPresetLiquidBar
                        ? .spring(response: max(0.22, 0.38 - b * 0.12), dampingFraction: max(0.52, 0.88 - b * 0.30))
                        : .easeOut(duration: 0.16)
                    withAnimation(anim) {
                        store.liveChipIndex[piece.id] = idx
                    }
                },
                onCommitLiquidTab: { idx in
                    store.triggerLiquidTabAction(barId: piece.id, tabIndex: idx)
                },
                liquidShakeTrigger: store.liveShakeCounts[piece.id] ?? 0,
                liquidErrorFlash: store.liveErrorFlashIds.contains(piece.id),
                tabFeedbackSeq: store.liveTabFeedbackSeq,
                tabToggledKeys: store.liveTabToggledKeys,
                tabCounters: store.liveTabCounters,
                onChangeInput: { txt in
                    store.liveInputText[piece.id] = txt
                }
            )
            .allowsHitTesting(isControlLive && (!hasTouchAction || isPresetLiquidBar))

            // Kiểu 1: Elastic Liquid Glass droplet on ANY custom Frame!
            if isCustomLiquidShell {
                CustomLiquidGlassShellOverlay(
                    shell: piece,
                    width: renderWidth,
                    height: finalHeight,
                    cornerRadius: effectiveR,
                    isLive: isControlLive,
                    isDragging: $shellIsDragging,
                    liveDragX: $shellDragX,
                    hoverIndex: $shellHoverIdx,
                    store: store
                )
            }

            // Live tap feedback particles for regular pieces (Ripple · Star Burst · Heart Burst · Shine Sweep)
            if !isPresetLiquidBar && piece.tapFeedback != .none {
                StudioTapFeedbackParticleLayer(
                    feedback: piece.tapFeedback,
                    triggerCount: store.liveTabFeedbackSeq[piece.id] ?? 0,
                    accent: piece.effectiveAccentColor,
                    width: renderWidth,
                    height: finalHeight,
                    cornerRadius: effectiveR
                )
            }

            // Direct State 1 <-> State 2 bound children inside Expanding Frame (move 1:1 with parent, zero push-out!)
            if store.isExpandHost(piece) {
                let expandKids = store.expandChildren(of: piece.id)
                if !expandKids.isEmpty {
                    ZStack(alignment: .topLeading) {
                        Color.clear
                            .frame(width: renderWidth, height: finalHeight)
                            .allowsHitTesting(false)

                        ForEach(expandKids) { child in
                            let showChild = !child.expandStateOnly || isExpandActive
                            ExpandChildPieceView(
                                piece: child,
                                maxContainerWidth: Double(renderWidth) - 8.0,
                                isSelected: store.selectedId == child.id,
                                isMovementLocked: isFullscreen || isCanvasLocked || child.isLocked,
                                isFullscreen: isFullscreen,
                                highlightedSlotId: highlightedSlotId,
                                store: store,
                                onSelect: {
                                    if store.selectedId != child.id {
                                        StudioHaptics.soft()
                                        store.selectedId = child.id
                                    }
                                },
                                onCommitPosition: { nx, ny in
                                    store.commitPosition(id: child.id, x: nx, y: ny)
                                }
                            )
                            .opacity(showChild ? 1.0 : 0.0)
                            .scaleEffect(showChild ? 1.0 : 0.94)
                            .allowsHitTesting(showChild)
                            .animation(.easeInOut(duration: 0.22), value: showChild)
                        }
                    }
                    .frame(width: renderWidth, height: finalHeight, alignment: .topLeading)
                    .clipShape(selShape)
                }
            }
        }
        .modifier(StudioTapFeedbackTransformModifier(
            feedback: isPresetLiquidBar ? .none : piece.tapFeedback,
            triggerCount: store.liveTabFeedbackSeq[piece.id] ?? 0,
            isToggled: store.liveTabToggledKeys.contains(piece.id),
            accent: piece.effectiveAccentColor
        ))
        .scaleEffect(liquidScaleBoost)
        .brightness(Double(liquidFocus.intensity) * (liquidFocus.isTouching ? 0.16 : 0.04))
        .shadow(
            color: liquidFocus.intensity > 0.25 ? (enclosingLiquid?.effectiveAccentColor ?? ZeroTheme.cyan).opacity(Double(liquidFocus.intensity) * (liquidFocus.isTouching ? 0.50 : 0.22)) : .clear,
            radius: liquidFocus.isTouching ? 8 : 4
        )
        .animation(.interactiveSpring(response: 0.20, dampingFraction: 0.74), value: liquidScaleBoost)
        .overlay(alignment: .topLeading) {
            if !isFullscreen && isExpandActive && store.isExpandHost(piece) {
                let kidsCount = store.expandChildren(of: piece.id).count
                HStack(spacing: 4) {
                    Circle().fill(ZeroTheme.bgOuter).frame(width: 5.5, height: 5.5)
                    Text(kidsCount > 0 ? "TT2 · \(kidsCount) mục" : "TT2 · Thêm / Kéo vào")
                        .font(.system(size: 8.3, weight: .bold, design: .monospaced))
                        .lineLimit(1)
                }
                .foregroundColor(ZeroTheme.bgOuter)
                .padding(.horizontal, 7.5).padding(.vertical, 2.8)
                .background(ZeroTheme.green)
                .clipShape(Capsule())
                .offset(x: 8, y: -11)
                .onTapGesture {
                    StudioHaptics.soft()
                    onSelect()
                }
            }
        }
        .overlay(alignment: .topTrailing) {
            if !isFullscreen && piece.isLocked {
                Image(systemName: "lock.fill")
                    .font(.system(size: 7.5, weight: .bold))
                    .foregroundColor(ZeroTheme.textMuted)
                    .padding(.horizontal, 5).padding(.vertical, 2.5)
                    .background(ZeroTheme.bgOuter.opacity(0.90))
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(ZeroTheme.hairline, lineWidth: 0.7))
                    .offset(x: -5, y: 5)
                    .allowsHitTesting(false)
            }
        }
        .overlay(
            selShape
                .strokeBorder(
                    (isSelected && !isFullscreen)
                        ? ((piece.applyColorToBorder || piece.useCustomColor) ? piece.effectiveAccentColor : ZeroTheme.cyan.opacity(0.88))
                        : Color.clear,
                    lineWidth: 1.45
                )
                .allowsHitTesting(false)
        )
        .scaleEffect(isDragging ? 1.02 : 1.0)
        .shadow(
            color: isDragging
                ? ZeroTheme.cyan.opacity(0.32)
                : ((isSelected && !isFullscreen)
                    ? piece.effectiveAccentColor.opacity(0.36)
                    : ((piece.applyColorToBorder || piece.useCustomColor) && piece.pieceType == .frame && !piece.hideBorder ? piece.effectiveAccentColor.opacity(0.18) : .clear)),
            radius: isDragging ? 12 : ((isSelected && !isFullscreen) ? 9 : 6)
        )
        .animation(.spring(response: 0.22, dampingFraction: 0.82), value: isDragging)
        .scaleEffect(store.liveHiddenPieceIds.contains(piece.id) ? 0.94 : 1.0)
        .opacity(store.liveHiddenPieceIds.contains(piece.id) ? 0.0 : sib.opacity)
        .allowsHitTesting(sib.opacity > 0.15 && !passThroughToLiquidShell && !store.liveHiddenPieceIds.contains(piece.id))
        .contentShape(Rectangle())
        .position(
            x: CGFloat(piece.x) + dragDelta.width,
            y: CGFloat(piece.y) + dragDelta.height + expandYOffset + sib.offsetY
        )
        .zIndex(Double(piece.zIndex) + (isDragging ? 1200 : 0) + ((isExpandActive || isAccordionActive) ? (piece.expandPushMode == .none ? 420 : 120) : 0) + (shellIsDragging ? 50 : 0))
        .modifier(PieceInteractionModifier(
            isFullscreen: isFullscreen,
            isMovementLocked: isMovementLocked,
            isSelected: isSelected,
            hasTouchAction: hasTouchAction,
            isLiquidInteractive: isPresetLiquidBar || isCustomLiquidShell,
            pieceCenter: CGPoint(x: piece.x, y: piece.y),
            canvasSize: store.canvasSize,
            isTopLevel: !isInsideScrollView,
            dragDelta: $dragDelta,
            isDragging: $isDragging,
            onSelect: onSelect,
            onLiveTap: { store.handleLiveTap(on: piece) },
            onDragGuides: onDragGuides,
            onCommit: { dx, dy in
                onDragGuides(false, false)
                onCommitPosition(piece.x + dx, piece.y + dy)
            }
        ))
    }
}


// Dedicated non-recursive child view rendered inside an Expanding Frame (Trạng thái 1 <-> 2)
private struct ExpandChildPieceView: View {
    let piece: CanvasPiece
    let maxContainerWidth: Double
    let isSelected: Bool
    let isMovementLocked: Bool
    let isFullscreen: Bool
    var highlightedSlotId: String? = nil
    @ObservedObject var store: CanvasStore
    let onSelect: () -> Void
    let onCommitPosition: (Double, Double) -> Void

    @State private var dragDelta: CGSize = .zero
    @State private var isDragging: Bool = false

    private var isControlLive: Bool {
        isFullscreen || isMovementLocked
    }

    private var hasChildTouchAction: Bool {
        (piece.touchMode != .off && piece.touchMode != .liquidGlass) || piece.tapFeedback != .none
    }

    var body: some View {
        let effectiveR = piece.edgeDock == .full ? CGFloat(0) : CGFloat(piece.pieceType == .frame ? piece.cornerRadius : max(6, piece.cornerRadius))
        let selShape = StudioCornerRoundedShape(radius: effectiveR, corners: piece.edgeDock.uiRectCorners)

        ZStack {
            CanvasPieceBodyView(
                piece: piece,
                overrideWidth: CGFloat(piece.width),
                overrideHeight: CGFloat(piece.height),
                isPreviewMode: isControlLive,
                previewStartDate: store.liveClockSeed,
                isExpanded: false,
                highlightedSlotId: (isSelected && !isFullscreen) ? highlightedSlotId : nil,
                selectedChip: store.liveChipIndex[piece.id] ?? 0,
                liquidPreviewPulse: store.liveLiquidPulseIds.contains(piece.id),
                inputText: store.liveInputText[piece.id] ?? "",
                onToggleExpand: {
                    if !isFullscreen { onSelect() }
                    store.toggleLiveExpanded(piece.id)
                },
                onToggleSwitch: {
                    if !isFullscreen { onSelect() }
                    store.toggleLiveControl(piece.id)
                },
                onSelectChip: { idx in
                    withAnimation(.easeOut(duration: 0.16)) {
                        store.liveChipIndex[piece.id] = idx
                    }
                },
                onCommitLiquidTab: nil,
                liquidShakeTrigger: store.liveShakeCounts[piece.id] ?? 0,
                liquidErrorFlash: store.liveErrorFlashIds.contains(piece.id),
                tabFeedbackSeq: store.liveTabFeedbackSeq,
                tabToggledKeys: store.liveTabToggledKeys,
                tabCounters: store.liveTabCounters,
                onChangeInput: { txt in
                    store.liveInputText[piece.id] = txt
                }
            )
            .allowsHitTesting(isControlLive && !hasChildTouchAction)

            if piece.tapFeedback != .none {
                StudioTapFeedbackParticleLayer(
                    feedback: piece.tapFeedback,
                    triggerCount: store.liveTabFeedbackSeq[piece.id] ?? 0,
                    accent: piece.effectiveAccentColor,
                    width: CGFloat(piece.width),
                    height: CGFloat(piece.height),
                    cornerRadius: effectiveR
                )
            }
        }
        .modifier(StudioTapFeedbackTransformModifier(
            feedback: piece.tapFeedback,
            triggerCount: store.liveTabFeedbackSeq[piece.id] ?? 0,
            isToggled: store.liveTabToggledKeys.contains(piece.id),
            accent: piece.effectiveAccentColor
        ))
        .overlay(
            selShape
                .strokeBorder(
                    (isSelected && !isFullscreen) ? ZeroTheme.cyan.opacity(0.92) : Color.clear,
                    lineWidth: 1.4
                )
                .allowsHitTesting(false)
        )
        .scaleEffect(isDragging ? 1.02 : 1.0)
        .shadow(color: (isSelected && !isFullscreen) ? ZeroTheme.cyan.opacity(0.32) : .clear, radius: 7)
        .contentShape(Rectangle())
        .position(
            x: CGFloat(piece.x) + dragDelta.width,
            y: CGFloat(piece.y) + dragDelta.height
        )
        .zIndex(Double(piece.zIndex) + (isDragging ? 500 : 0))
        .modifier(PieceInteractionModifier(
            isFullscreen: isFullscreen,
            isMovementLocked: isMovementLocked,
            isSelected: isSelected,
            hasTouchAction: hasChildTouchAction,
            isLiquidInteractive: false,
            pieceCenter: CGPoint(x: piece.x, y: piece.y),
            canvasSize: store.canvasSize,
            isTopLevel: true,
            dragDelta: $dragDelta,
            isDragging: $isDragging,
            onSelect: onSelect,
            onLiveTap: { store.handleLiveTap(on: piece) },
            onDragGuides: { _, _ in },
            onCommit: { dx, dy in
                onCommitPosition(piece.x + dx, piece.y + dy)
            }
        ))
    }
}

// Conflict-Free Gesture Router:
// - Top-level unlocked: single DragGesture(0) handles both tap & drag cleanly.
// - Inside ScrollParent unlocked: unselected items only listen to Tap so ScrollView scrolls smoothly; once selected, drag freely!
// - Locked / Fullscreen: taps trigger live Touch actions (Bung khung / Mở trang / Quay lại) with zero drag conflict.
private struct PieceInteractionModifier: ViewModifier {
    let isFullscreen: Bool
    let isMovementLocked: Bool
    let isSelected: Bool
    let hasTouchAction: Bool
    let isLiquidInteractive: Bool
    let pieceCenter: CGPoint
    let canvasSize: CGSize
    let isTopLevel: Bool
    @Binding var dragDelta: CGSize
    @Binding var isDragging: Bool
    let onSelect: () -> Void
    let onLiveTap: () -> Void
    let onDragGuides: (Bool, Bool) -> Void
    let onCommit: (Double, Double) -> Void

    func body(content: Content) -> some View {
        if isFullscreen {
            if hasTouchAction {
                content.onTapGesture { onLiveTap() }
            } else {
                content
            }
        } else if isMovementLocked {
            if isLiquidInteractive {
                content
                    .simultaneousGesture(
                        LongPressGesture(minimumDuration: 0.45)
                            .onEnded { _ in
                                StudioHaptics.medium()
                                onSelect()
                            }
                    )
            } else if hasTouchAction {
                content
                    .onTapGesture { onLiveTap() }
                    .onLongPressGesture(minimumDuration: 0.35) {
                        StudioHaptics.medium()
                        onSelect()
                    }
            } else {
                content.onTapGesture { onSelect() }
            }
        } else if !isTopLevel && !isSelected {
            // Unselected child inside ScrollView: tap selects, drag scrolls container smoothly!
            content.onTapGesture { onSelect() }
        } else {
            // Single unified gesture for tap + smooth 120Hz drag
            content.gesture(
                DragGesture(minimumDistance: 0, coordinateSpace: .global)
                    .onChanged { val in
                        let dist = hypot(val.translation.width, val.translation.height)
                        if !isDragging && dist > 3 {
                            StudioHaptics.soft()
                            isDragging = true
                            onSelect()
                        }
                        if isDragging {
                            dragDelta = val.translation
                            if isTopLevel {
                                let curX = pieceCenter.x + val.translation.width
                                let curY = pieceCenter.y + val.translation.height
                                onDragGuides(
                                    abs(curX - canvasSize.width / 2.0) <= 5.0,
                                    abs(curY - canvasSize.height / 2.0) <= 5.0
                                )
                            }
                        }
                    }
                    .onEnded { val in
                        let d = val.translation
                        let moved = isDragging && (abs(d.width) > 1.5 || abs(d.height) > 1.5)
                        dragDelta = .zero
                        isDragging = false
                        onDragGuides(false, false)
                        if moved {
                            onCommit(Double(d.width), Double(d.height))
                        } else {
                            onSelect()
                        }
                    }
            )
        }
    }
}

// MARK: - Always-Live Scroll & In-Frame Page Container ("Khung mẹ" — Outer Shell Stays Fixed!)

struct ScrollParentContainerView: View {
    let parent: CanvasPiece
    let isSelected: Bool
    let isCanvasLocked: Bool
    let isFullscreen: Bool
    var highlightedSlotId: String? = nil
    @ObservedObject var store: CanvasStore

    @State private var dragDelta: CGSize = .zero
    @State private var isDragging: Bool = false
    @State private var innerSwipeOffset: CGFloat = 0
    @State private var liquidIsDragging: Bool = false
    @State private var liquidDragX: CGFloat? = nil
    @State private var liquidHoverIdx: Int? = nil
    @State private var scrollOffsetY: CGFloat = 0

    private var parentMovementLocked: Bool {
        isFullscreen || isCanvasLocked || parent.isLocked
    }

    var body: some View {
        let sib = store.siblingExpandEffect(for: parent)
        let baseParentH = max(4, CGFloat(parent.height))
        let visibleParentH = max(4, baseParentH - sib.shrinkTop - sib.shrinkBot)
        let curPageId = store.currentPageId(for: parent.id)
        let kids = store.visibleChildren(of: parent.id)
        let baseContentH = store.effectiveScrollContentHeight(for: parent, preloadedKids: kids)
        let paddedContentH = baseContentH + sib.shrinkTop + sib.shrinkBot
        let effectiveR = parent.edgeDock == .full ? CGFloat(0) : CGFloat(parent.cornerRadius)
        let insetShape = StudioInsetRoundedShape(
            topInset: sib.shrinkTop,
            bottomInset: sib.shrinkBot,
            radius: effectiveR,
            corners: parent.edgeDock.uiRectCorners
        )
        let accent = parent.effectiveAccentColor
        let hasCustomBorder = parent.applyColorToBorder || parent.useCustomColor
        let lastTrans = store.containerLastTransition[parent.id] ?? (effect: .slideRight, isBack: false)
        let innerTransition = makeInnerPageTransition(effect: lastTrans.effect, isBack: lastTrans.isBack)
        let scrollSpaceName = "spc_scroll_\(parent.id)"
        let useDepthScale = (parent.edgeFadeStyle == .fadeDepth) && (parent.edgeFadeAxis == .vertical || parent.edgeFadeAxis == .both)
        let orderMap: [String: Int] = lastTrans.effect.isStagger
            ? Dictionary(uniqueKeysWithValues: kids.sorted { $0.y < $1.y }.enumerated().map { ($0.element.id, $0.offset) })
            : [:]

        ZStack(alignment: .topLeading) {
            // 1. Fixed-frame Animatable Shell (Bottom edge stays mathematically locked at 0px during Ép co!)
            insetShape
                .fill(parent.hideBackground ? Color.clear : (parent.effectiveFillColor ?? ZeroTheme.bgInner))
                .overlay(
                    insetShape.strokeBorder(
                        (isSelected && !isFullscreen)
                            ? (hasCustomBorder ? accent : ZeroTheme.cyan.opacity(0.90))
                            : (parent.hideBorder ? Color.clear : (hasCustomBorder ? accent.opacity(0.86) : ZeroTheme.borderOuter.opacity(0.82))),
                        lineWidth: (isSelected && !isFullscreen) ? 1.5 : 1.0
                    )
                )
                .allowsHitTesting(false)

            // Kiểu 1: Unclipped 3D Liquid Glass droplet on Khung mẹ when enabled!
            if parent.touchMode == .liquidGlass {
                CustomLiquidGlassShellOverlay(
                    shell: parent,
                    width: CGFloat(parent.width),
                    height: visibleParentH,
                    cornerRadius: effectiveR,
                    isLive: false,
                    isDragging: $liquidIsDragging,
                    liveDragX: $liquidDragX,
                    hoverIndex: $liquidHoverIdx,
                    store: store
                )
                .offset(y: sib.shrinkTop)
                .allowsHitTesting(false)
            }

            // 2. Inner ScrollView Viewport: keeps CONSTANT height (baseParentH) so UIScrollView NEVER snaps or jitters!
            ZStack(alignment: .topLeading) {
                ScrollView(.vertical, showsIndicators: false) {
                    ZStack(alignment: .topLeading) {
                        if useDepthScale {
                            Color.clear
                                .frame(width: 1, height: 1)
                                .background(
                                    GeometryReader { g in
                                        Color.clear.preference(
                                            key: StudioScrollOffsetKey.self,
                                            value: g.frame(in: .named(scrollSpaceName)).minY
                                        )
                                    }
                                )
                                .allowsHitTesting(false)
                        }

                        Color.clear
                            .frame(width: CGFloat(parent.width), height: paddedContentH)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                if !isFullscreen {
                                    StudioHaptics.soft()
                                    store.selectedId = parent.id
                                }
                            }

                        if kids.isEmpty && !isFullscreen {
                            VStack(spacing: 4) {
                                Image(systemName: curPageId == nil ? "arrow.up.and.down.circle" : "rectangle.on.rectangle")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(accent.opacity(0.65))
                                Text(curPageId == nil
                                     ? "Khung mẹ · Kéo hoặc bấm + thêm mục con"
                                     : "Trang trống (\(store.pageName(for: curPageId ?? ""))) · Bấm + hoặc T để thiết kế")
                                    .font(.system(size: 9.6, design: .monospaced))
                                    .foregroundColor(ZeroTheme.textMuted)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(width: CGFloat(parent.width) - 28)
                            .position(x: CGFloat(parent.width) / 2.0, y: visibleParentH / 2.0)
                            .allowsHitTesting(false)
                        }

                        ForEach(kids) { child in
                            StudioStaggerAppearWrapper(
                                effect: lastTrans.effect,
                                orderIndex: orderMap[child.id] ?? 0,
                                totalCount: kids.count,
                                triggerKey: curPageId ?? "__root__"
                            ) {
                                LiveCanvasPieceView(
                                    piece: child,
                                    maxContainerWidth: parent.width - 8,
                                    isSelected: store.selectedId == child.id,
                                    isMovementLocked: isFullscreen || isCanvasLocked || child.isLocked,
                                    isFullscreen: isFullscreen,
                                    isCanvasLocked: isCanvasLocked,
                                    isInsideScrollView: true,
                                    highlightedSlotId: highlightedSlotId,
                                    store: store,
                                    onSelect: {
                                        if store.selectedId != child.id {
                                            StudioHaptics.soft()
                                            store.selectedId = child.id
                                        }
                                    },
                                    onDragGuides: { _, _ in },
                                    onCommitPosition: { nx, ny in
                                        store.commitPosition(id: child.id, x: nx, y: ny)
                                    }
                                )
                                .modifier(StudioDepthScrollItemModifier(
                                    enabled: useDepthScale,
                                    itemCenterY: CGFloat(child.y),
                                    itemHeight: CGFloat(child.height),
                                    scrollOffset: scrollOffsetY,
                                    viewportHeight: visibleParentH,
                                    fadeSize: CGFloat(parent.edgeFadeSize),
                                    isProtected: !isFullscreen && store.selectedId == child.id
                                ))
                            }
                        }
                    }
                    .frame(width: CGFloat(parent.width), height: paddedContentH, alignment: .topLeading)
                }
                .frame(width: CGFloat(parent.width), height: baseParentH)
                .offset(y: sib.shrinkTop)
                .coordinateSpace(name: scrollSpaceName)
                .onPreferenceChange(StudioScrollOffsetKey.self) { val in
                    scrollOffsetY = val
                }
                .id(curPageId ?? "__root__")
                .transition(innerTransition)
                .offset(x: innerSwipeOffset)

                // Left-edge swipe-back strip inside container when viewing a sub-page
                if curPageId != nil {
                    Color.clear
                        .frame(width: 22, height: visibleParentH)
                        .offset(y: sib.shrinkTop)
                        .contentShape(Rectangle())
                        .gesture(
                            DragGesture(minimumDistance: 10, coordinateSpace: .local)
                                .onChanged { val in
                                    if val.translation.width > 0 {
                                        innerSwipeOffset = min(96, val.translation.width * 0.55)
                                    }
                                }
                                .onEnded { val in
                                    let shouldPop = val.translation.width > 56
                                    withAnimation(.spring(response: 0.26, dampingFraction: 0.84)) {
                                        innerSwipeOffset = 0
                                    }
                                    if shouldPop {
                                        store.goBackInContainer(parent.id)
                                    }
                                }
                        )
                        .zIndex(200)
                }
            }
            .frame(width: CGFloat(parent.width), height: baseParentH)
            .modifier(StudioEdgeFadeMaskModifier(
                style: parent.edgeFadeStyle,
                axis: parent.edgeFadeAxis,
                fadeSize: CGFloat(parent.edgeFadeSize),
                viewportSize: CGSize(width: CGFloat(parent.width), height: baseParentH),
                topInset: sib.shrinkTop,
                bottomInset: sib.shrinkBot
            ))
            .clipShape(insetShape)
            .contentShape(insetShape)

            // Live Liquid Glass horizontal slide surface when Khung mẹ is locked / Xem!
            if parent.touchMode == .liquidGlass && parentMovementLocked {
                CustomLiquidGlassShellOverlay(
                    shell: parent,
                    width: CGFloat(parent.width),
                    height: visibleParentH,
                    cornerRadius: effectiveR,
                    isLive: true,
                    onlyGestureLayer: true,
                    isDragging: $liquidIsDragging,
                    liveDragX: $liquidDragX,
                    hoverIndex: $liquidHoverIdx,
                    store: store
                )
                .offset(y: sib.shrinkTop)
                .clipShape(insetShape)
                .contentShape(insetShape)
                .zIndex(45)
            }

            // Subtle Top Handle Pill (glides in 1:1 lockstep with top border; hidden in Xem mode!)
            if !isFullscreen {
                let badgeLabel = curPageId == nil
                    ? "Khung mẹ · \(kids.count)"
                    : "\(store.pageName(for: curPageId ?? "")) · \(kids.count)"

                HStack(spacing: 5) {
                    Image(systemName: parentMovementLocked ? "lock.fill" : "line.3.horizontal")
                        .font(.system(size: 8.2, weight: .bold))
                    Text(badgeLabel)
                        .font(.system(size: 8.6, weight: .bold, design: .monospaced))
                        .lineLimit(1)
                }
                .foregroundColor(isSelected ? ZeroTheme.bgOuter : (curPageId != nil ? ZeroTheme.cyan : ZeroTheme.green))
                .padding(.horizontal, 8).padding(.vertical, 3)
                .background(isSelected ? ZeroTheme.cyan : (curPageId != nil ? ZeroTheme.badgeCyanBg.opacity(0.95) : ZeroTheme.badgeGreenBg.opacity(0.95)))
                .clipShape(Capsule())
                .overlay(Capsule().stroke((isSelected ? ZeroTheme.cyan : (curPageId != nil ? ZeroTheme.cyan : ZeroTheme.green)).opacity(0.65), lineWidth: 0.9))
                .offset(x: 10, y: -11 + sib.shrinkTop)
                .contentShape(Rectangle())
                .onTapGesture {
                    StudioHaptics.soft()
                    store.selectedId = parent.id
                }
                .gesture(
                    DragGesture(minimumDistance: 4, coordinateSpace: .global)
                        .onChanged { val in
                            guard !parentMovementLocked else { return }
                            if !isDragging {
                                isDragging = true
                                store.selectedId = parent.id
                            }
                            dragDelta = val.translation
                        }
                        .onEnded { val in
                            guard !parentMovementLocked else { return }
                            let d = val.translation
                            dragDelta = .zero
                            isDragging = false
                            if abs(d.width) > 1 || abs(d.height) > 1 {
                                store.commitPosition(id: parent.id, x: parent.x + Double(d.width), y: parent.y + Double(d.height))
                            }
                        }
                )
                .zIndex(50)
            }
        }
        .frame(width: CGFloat(parent.width), height: baseParentH)
        .scaleEffect(store.liveHiddenPieceIds.contains(parent.id) ? 0.95 : 1.0)
        .opacity(store.liveHiddenPieceIds.contains(parent.id) ? 0.0 : sib.opacity)
        .allowsHitTesting(sib.opacity > 0.15 && !store.liveHiddenPieceIds.contains(parent.id))
        .scaleEffect(isDragging ? 1.01 : 1.0)
        .shadow(
            color: (isSelected && !isFullscreen)
                ? (hasCustomBorder ? accent.opacity(0.32) : ZeroTheme.cyan.opacity(0.24))
                : (hasCustomBorder && !parent.hideBorder ? accent.opacity(0.16) : .clear),
            radius: (isSelected && !isFullscreen) ? 10 : 6
        )
        .position(
            x: CGFloat(parent.x) + dragDelta.width,
            y: CGFloat(parent.y) + dragDelta.height + sib.pushOffsetY
        )
        .zIndex(Double(parent.zIndex) + (isDragging ? 800 : 0))
    }
}

// MARK: - Main Workspace (v4.3.0 — Clean ZERO Dark Mode · Chạm 4 Chế Độ · Zero Rác!)

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var store = CanvasStore()
    @State private var showAddSheet: Bool = false
    @State private var showEditCompartment: Bool = false
    @State private var isEditTabDrilledIn: Bool = false
    @State private var activeEditTab: StudioEditTab = .text
    @State private var colorEditFillMode: Bool = false
    @State private var liquidColorScope: Int = 0
    @State private var liquidEditTabIndex: Int = 0
    @State private var showLiquidGlassSettings: Bool = false
    @State private var activeTextSlotId: String = "title"
    @State private var showSlotTonePicker: Bool = false

    private var activeHighlightedSlotId: String? {
        guard showEditCompartment && isEditTabDrilledIn && activeEditTab == .text else { return nil }
        return activeTextSlotId
    }
    @State private var isCanvasLocked: Bool = false
    @State private var showClearAlert: Bool = false
    @State private var showScreenPanel: Bool = false
    @State private var mainScrollOffsetY: CGFloat = 0

    // Compact Floating Home Orb & Freely Draggable Editing Panel
    @State private var isPanelOpen: Bool = false
    @State private var homeOrbPos: CGPoint? = nil
    @State private var homeOrbDragOffset: CGSize = .zero
    @State private var isDraggingHomeOrb: Bool = false

    @State private var drawerPos: CGPoint? = nil
    @State private var drawerDragOffset: CGSize = .zero
    @State private var isDraggingDrawer: Bool = false

    // Fullscreen Exit Orb & Magnetic Center Guides
    @State private var fullscreenOrbPos: CGPoint? = nil
    @State private var isDraggingFullscreenOrb: Bool = false
    @State private var showCenterGuideX: Bool = false
    @State private var showCenterGuideY: Bool = false

    var body: some View {
        ZStack {
            ZeroTheme.bgOuter.ignoresSafeArea()

            // 100% EDGE-TO-EDGE FULL-SCREEN CANVAS
            GeometryReader { fullGeo in
                let pagePieces = store.activeMainPagePieces
                let pinnedBars = store.pinnedLiquidBars
                let pageTrans = makeInnerPageTransition(effect: store.activeTabPageEffect, isBack: false)

                ZStack(alignment: .topLeading) {
                    ZeroTheme.bgOuter
                        .contentShape(Rectangle())
                        .onTapGesture {
                            store.dismissKeyboard()
                            if !store.isFullscreenPreview && store.selectedId != nil {
                                withAnimation(.easeOut(duration: 0.14)) {
                                    store.selectedId = nil
                                    showEditCompartment = false
                                    isPanelOpen = false
                                }
                            } else if isPanelOpen {
                                withAnimation(.easeOut(duration: 0.14)) {
                                    isPanelOpen = false
                                }
                            }
                        }

                    if store.pieces.isEmpty && !store.isFullscreenPreview {
                        blankPlusCenter
                    } else {
                        // LAYER 1: Active Page Content (Supports Default Phone Scroll + 2-End Fade/Blur/Depth!)
                        let scfg = store.screenConfig
                        let mainScrollH = store.effectiveMainScrollHeight
                        let mainUseDepth = scfg.scrollEnabled && scfg.edgeFadeStyle == .fadeDepth && (scfg.edgeFadeAxis == .vertical || scfg.edgeFadeAxis == .both)
                        let mainPageInner = ZStack(alignment: .topLeading) {
                            if mainUseDepth {
                                Color.clear
                                    .frame(width: 1, height: 1)
                                    .background(
                                        GeometryReader { g in
                                            Color.clear.preference(
                                                key: StudioScrollOffsetKey.self,
                                                value: g.frame(in: .named("studio_main_scroll")).minY
                                            )
                                        }
                                    )
                                    .allowsHitTesting(false)
                            }

                            Color.clear
                                .frame(width: fullGeo.size.width, height: scfg.scrollEnabled ? mainScrollH : fullGeo.size.height)
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    store.dismissKeyboard()
                                    if !store.isFullscreenPreview && store.selectedId != nil {
                                        withAnimation(.easeOut(duration: 0.14)) {
                                            store.selectedId = nil
                                            showEditCompartment = false
                                            isPanelOpen = false
                                        }
                                    } else if isPanelOpen {
                                        withAnimation(.easeOut(duration: 0.14)) {
                                            isPanelOpen = false
                                        }
                                    }
                                }

                            if pagePieces.isEmpty && store.activeTabPageId != nil && !store.isFullscreenPreview {
                                VStack(spacing: 6) {
                                    Image(systemName: "rectangle.on.rectangle")
                                        .font(.system(size: 20, weight: .semibold))
                                        .foregroundColor(ZeroTheme.cyan.opacity(0.65))
                                    Text("Trang \(store.activeTabPageTitle)")
                                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                                        .foregroundColor(ZeroTheme.textPrimary)
                                    Text("Bấm + hoặc T để thêm nội dung")
                                        .font(.system(size: 10, design: .monospaced))
                                        .foregroundColor(ZeroTheme.textMuted)
                                }
                                .position(x: fullGeo.size.width / 2.0, y: fullGeo.size.height * 0.42)
                                .allowsHitTesting(false)
                            }

                            let mainOrderMap: [String: Int] = store.activeTabPageEffect.isStagger
                                ? Dictionary(uniqueKeysWithValues: pagePieces.sorted { $0.y < $1.y }.enumerated().map { ($0.element.id, $0.offset) })
                                : [:]
                            let pageKey = store.activeTabPageId ?? "__home_page__"
                            ForEach(pagePieces) { item in
                                StudioStaggerAppearWrapper(
                                    effect: store.activeTabPageEffect,
                                    orderIndex: mainOrderMap[item.id] ?? 0,
                                    totalCount: pagePieces.count,
                                    triggerKey: pageKey
                                ) {
                                    Group {
                                        if item.pieceType == .frame && item.frameRole == .scrollParent {
                                            ScrollParentContainerView(
                                                parent: item,
                                                isSelected: store.selectedId == item.id,
                                                isCanvasLocked: isCanvasLocked,
                                                isFullscreen: store.isFullscreenPreview,
                                                highlightedSlotId: activeHighlightedSlotId,
                                                store: store
                                            )
                                        } else {
                                            LiveCanvasPieceView(
                                                piece: item,
                                                maxContainerWidth: Double(fullGeo.size.width) - 16.0,
                                                isSelected: store.selectedId == item.id,
                                                isMovementLocked: isCanvasLocked || item.isLocked,
                                                isFullscreen: store.isFullscreenPreview,
                                                isCanvasLocked: isCanvasLocked,
                                                isInsideScrollView: scfg.scrollEnabled,
                                                highlightedSlotId: activeHighlightedSlotId,
                                                store: store,
                                                onSelect: {
                                                    if store.selectedId != item.id {
                                                        StudioHaptics.soft()
                                                        store.selectedId = item.id
                                                    }
                                                },
                                                onDragGuides: { gx, gy in
                                                    if showCenterGuideX != gx || showCenterGuideY != gy {
                                                        showCenterGuideX = gx
                                                        showCenterGuideY = gy
                                                        if gx || gy { StudioHaptics.selection() }
                                                    }
                                                },
                                                onCommitPosition: { nx, ny in
                                                    store.commitPosition(id: item.id, x: nx, y: ny)
                                                }
                                            )
                                        }
                                    }
                                    .modifier(StudioDepthScrollItemModifier(
                                        enabled: mainUseDepth,
                                        itemCenterY: CGFloat(item.y),
                                        itemHeight: CGFloat(item.height),
                                        scrollOffset: mainScrollOffsetY,
                                        viewportHeight: fullGeo.size.height,
                                        fadeSize: CGFloat(scfg.edgeFadeSize),
                                        isProtected: !store.isFullscreenPreview && store.selectedId == item.id
                                    ))
                                }
                            }
                        }
                        .frame(width: fullGeo.size.width, height: scfg.scrollEnabled ? mainScrollH : fullGeo.size.height, alignment: .topLeading)

                        Group {
                            if scfg.scrollEnabled {
                                ScrollView(.vertical, showsIndicators: false) {
                                    mainPageInner
                                }
                                .coordinateSpace(name: "studio_main_scroll")
                                .onPreferenceChange(StudioScrollOffsetKey.self) { val in
                                    mainScrollOffsetY = val
                                }
                            } else {
                                mainPageInner
                            }
                        }
                        .frame(width: fullGeo.size.width, height: fullGeo.size.height)
                        .modifier(StudioEdgeFadeMaskModifier(
                            style: scfg.edgeFadeStyle,
                            axis: scfg.edgeFadeAxis,
                            fadeSize: CGFloat(scfg.edgeFadeSize),
                            viewportSize: fullGeo.size
                        ))
                        .id(store.activeTabPageId ?? "__home_page__")
                        .transition(pageTrans)

                        // LAYER 2: Persistent Pinned Liquid Glass Tab Bars (Stay rock-solid while pages switch!)
                        ForEach(pinnedBars) { bar in
                            LiveCanvasPieceView(
                                piece: bar,
                                maxContainerWidth: Double(fullGeo.size.width) - 16.0,
                                isSelected: store.selectedId == bar.id,
                                isMovementLocked: isCanvasLocked || bar.isLocked,
                                isFullscreen: store.isFullscreenPreview,
                                store: store,
                                onSelect: {
                                    if store.selectedId != bar.id {
                                        StudioHaptics.soft()
                                        store.selectedId = bar.id
                                    }
                                },
                                onDragGuides: { gx, gy in
                                    if showCenterGuideX != gx || showCenterGuideY != gy {
                                        showCenterGuideX = gx
                                        showCenterGuideY = gy
                                        if gx || gy { StudioHaptics.selection() }
                                    }
                                },
                                onCommitPosition: { nx, ny in
                                    store.commitPosition(id: bar.id, x: nx, y: ny)
                                }
                            )
                            .zIndex(Double(bar.zIndex) + 600)
                        }

                        // LAYER 3: Bottom Sheet & Dialog Overlay (Live preview + Direct canvas editing!)
                        if let ov = store.activeOverlay {
                            StudioTabOverlayStageView(
                                ov: ov,
                                canvasSize: fullGeo.size,
                                isCanvasLocked: isCanvasLocked,
                                highlightedSlotId: activeHighlightedSlotId,
                                showEditCompartment: $showEditCompartment,
                                store: store
                            )
                            .id("\(ov.pageId)_\(ov.kind.rawValue)_\(ov.isEditing)")
                            .zIndex(1400)
                        }
                    }

                    // Magnetic Center Snap Hairlines
                    if showCenterGuideX && !store.isFullscreenPreview {
                        Rectangle()
                            .fill(ZeroTheme.cyan.opacity(0.65))
                            .frame(width: 1, height: fullGeo.size.height)
                            .position(x: fullGeo.size.width / 2.0, y: fullGeo.size.height / 2.0)
                            .allowsHitTesting(false)
                    }
                    if showCenterGuideY && !store.isFullscreenPreview {
                        Rectangle()
                            .fill(ZeroTheme.cyan.opacity(0.65))
                            .frame(width: fullGeo.size.width, height: 1)
                            .position(x: fullGeo.size.width / 2.0, y: fullGeo.size.height / 2.0)
                            .allowsHitTesting(false)
                    }

                    // Compact Floating Home Orb & Draggable Panel
                    if !store.isFullscreenPreview {
                        if isPanelOpen {
                            floatingDraggablePanel(in: fullGeo.size)
                                .transition(.scale(scale: 0.90).combined(with: .opacity))
                                .zIndex(2000)
                        } else {
                            floatingHomeOrb(in: fullGeo.size)
                                .transition(.scale(scale: 0.85).combined(with: .opacity))
                                .zIndex(2000)
                        }
                    } else {
                        fullscreenExitOrb(geo: fullGeo)
                            .zIndex(2000)
                    }
                }
                .frame(width: fullGeo.size.width, height: fullGeo.size.height)
                .clipped()
                .coordinateSpace(name: "studio_main_canvas")
                .onAppear { store.canvasSize = fullGeo.size }
                .onChange(of: fullGeo.size) { newSize in store.canvasSize = newSize }
            }
            .ignoresSafeArea()

            // Floating Top Bar
            if !store.isFullscreenPreview && (!store.pieces.isEmpty || store.canGoBackInAnyContainer || store.isEditingTabScope) {
                VStack(spacing: 0) {
                    topBar
                    Spacer()
                }
            }

            // Live Top Notification Banner (Thông báo · Xử lý → Xong · Sao chép · Lắc lỗi)
            if let banner = store.liveTopBanner {
                let bannerAccent: Color = banner.isError ? ZeroTheme.red : (banner.isSuccess ? ZeroTheme.green : ZeroTheme.cyan)
                VStack {
                    HStack(spacing: 8) {
                        if banner.isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: ZeroTheme.cyan))
                                .scaleEffect(0.85)
                        } else {
                            Image(systemName: banner.icon)
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(bannerAccent)
                        }
                        Text(banner.title)
                            .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                            .foregroundColor(ZeroTheme.textWhite)
                            .lineLimit(2)
                        Spacer(minLength: 4)
                    }
                    .padding(.horizontal, 14).padding(.vertical, 11)
                    .frame(maxWidth: 332)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(ZeroTheme.bgInner.opacity(0.96))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(bannerAccent.opacity(0.68), lineWidth: 1.1)
                    )
                    .shadow(color: Color.black.opacity(0.48), radius: 14, y: 6)
                    .padding(.top, store.isFullscreenPreview ? 12 : 52)
                    Spacer()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
                .allowsHitTesting(false)
                .zIndex(2600)
            }

            // Floating Toast
            if let toast = store.toastText {
                VStack {
                    Text(toast)
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .foregroundColor(ZeroTheme.textWhite)
                        .padding(.horizontal, 13).padding(.vertical, 7)
                        .background(ZeroTheme.bgInner.opacity(0.96))
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(ZeroTheme.cyan.opacity(0.5), lineWidth: 0.9))
                        .shadow(color: Color.black.opacity(0.42), radius: 10, y: 4)
                        .padding(.top, store.isFullscreenPreview ? 12 : 52)
                    Spacer()
                }
                .allowsHitTesting(false)
                .transition(.opacity)
            }
        }
        .preferredColorScheme(.dark)
        .onChange(of: scenePhase) { newPhase in
            if newPhase == .background || newPhase == .inactive {
                store.flushSaveNow()
            }
        }
        .onChange(of: store.selectedId) { newId in
            showSlotTonePicker = false
            if newId != nil { showScreenPanel = false }
            if let sel = store.selectedPiece {
                let slots = sel.resolvedSmartSlots
                if let preferred = slots.first(where: { $0.id == "title" }) ?? slots.first {
                    activeTextSlotId = preferred.id
                }
            }
        }
        .sheet(isPresented: $showAddSheet) {
            AddPickerSheet(store: store)
        }
        .confirmationDialog(
            store.activeOverlay != nil ? "Xóa sạch nội dung bảng này?" : (store.activeTabPageId != nil ? "Xóa sạch trang hiện tại?" : (store.canGoBackInAnyContainer ? "Xóa sạch trang con hiện tại?" : "Xóa toàn bộ phần tử trên màn hình?")),
            isPresented: $showClearAlert,
            titleVisibility: .visible
        ) {
            Button(store.canGoBackInAnyContainer ? "Xóa sạch trang con này" : "Xóa sạch màn hình", role: .destructive) {
                showEditCompartment = false
                isPanelOpen = false
                store.clearCurrentScope()
            }
            Button("Hủy", role: .cancel) {}
        }
    }

    // MARK: - Floating Top Bar

    private var topBar: some View {
        HStack(spacing: 6) {
            if store.isEditingTabScope {
                Button(action: {
                    showEditCompartment = false
                    store.exitTabScope()
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left").font(.system(size: 10, weight: .bold))
                        Text(store.activeOverlay != nil ? "Xong · \(store.activeOverlay!.title)" : "Trang chính")
                            .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                            .lineLimit(1)
                    }
                    .foregroundColor(ZeroTheme.bgOuter)
                    .padding(.horizontal, 11).frame(height: 30)
                    .background(ZeroTheme.green)
                    .clipShape(Capsule())
                }
                .buttonStyle(ZeroScaleButtonStyle())
            } else if store.canGoBackInAnyContainer {
                Button(action: { store.goBackInContainer() }) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left").font(.system(size: 10, weight: .bold))
                        Text("Về trang trước")
                            .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                            .lineLimit(1)
                    }
                    .foregroundColor(ZeroTheme.cyan)
                    .padding(.horizontal, 10).frame(height: 30)
                    .background(ZeroTheme.badgeCyanBg)
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(ZeroTheme.cyan.opacity(0.45), lineWidth: 1))
                }
                .buttonStyle(ZeroScaleButtonStyle())
            } else if store.canUndo {
                Button(action: { store.undo() }) {
                    Image(systemName: "arrow.uturn.backward")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(ZeroTheme.textPrimary)
                        .frame(width: 30, height: 30)
                        .background(ZeroTheme.bgInner)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(ZeroTheme.hairline, lineWidth: 1))
                }
                .buttonStyle(ZeroScaleButtonStyle())
            }

            if store.canGoBackInAnyContainer && store.canUndo {
                Button(action: { store.undo() }) {
                    Image(systemName: "arrow.uturn.backward")
                        .font(.system(size: 10.5, weight: .bold))
                        .foregroundColor(ZeroTheme.textPrimary)
                        .frame(width: 28, height: 28)
                        .background(ZeroTheme.bgInner)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(ZeroTheme.hairline, lineWidth: 1))
                }
                .buttonStyle(ZeroScaleButtonStyle())
            }

            Spacer(minLength: 4)

            Button(action: {
                StudioHaptics.selection()
                store.dismissKeyboard()
                withAnimation(.spring(response: 0.24, dampingFraction: 0.84)) {
                    if isPanelOpen && showScreenPanel {
                        showScreenPanel = false
                        isPanelOpen = false
                    } else {
                        showScreenPanel = true
                        isPanelOpen = true
                    }
                }
            }) {
                let screenActive = store.screenConfig.isAnyFeatureActive || (isPanelOpen && showScreenPanel)
                Image(systemName: "iphone")
                    .font(.system(size: 11.5, weight: .bold))
                    .foregroundColor(screenActive ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                    .frame(width: 30, height: 30)
                    .background(screenActive ? ZeroTheme.cyan : ZeroTheme.bgInner)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(screenActive ? ZeroTheme.cyan : ZeroTheme.hairline, lineWidth: 1))
            }
            .buttonStyle(ZeroScaleButtonStyle())

            Button(action: {
                StudioHaptics.medium()
                isCanvasLocked.toggle()
                store.showToast(isCanvasLocked ? "🔒 Khóa kéo · Chạm chạy sống trực tiếp!" : "🔓 Đã mở kéo thả")
            }) {
                Image(systemName: isCanvasLocked ? "lock.fill" : "lock.open")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(isCanvasLocked ? ZeroTheme.bgOuter : ZeroTheme.textMuted)
                    .frame(width: 30, height: 30)
                    .background(isCanvasLocked ? ZeroTheme.amber : ZeroTheme.bgInner)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(isCanvasLocked ? ZeroTheme.amber : ZeroTheme.hairline, lineWidth: 1))
            }
            .buttonStyle(ZeroScaleButtonStyle())

            Button(action: {
                StudioHaptics.light()
                showClearAlert = true
            }) {
                Image(systemName: "trash")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(ZeroTheme.textMuted)
                    .frame(width: 30, height: 30)
                    .background(ZeroTheme.bgInner)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(ZeroTheme.hairline, lineWidth: 1))
            }
            .buttonStyle(ZeroScaleButtonStyle())

            Button(action: {
                StudioHaptics.medium()
                store.selectedId = nil
                showEditCompartment = false
                isPanelOpen = false
                store.dismissKeyboard()
                withAnimation(.easeInOut(duration: 0.2)) {
                    store.isFullscreenPreview = true
                }
            }) {
                HStack(spacing: 4) {
                    Image(systemName: "eye.fill").font(.system(size: 10.5, weight: .bold))
                    Text("Xem").font(.system(size: 11, weight: .bold, design: .monospaced))
                }
                .foregroundColor(ZeroTheme.textWhite)
                .padding(.horizontal, 10).frame(height: 30)
                .background(ZeroTheme.bgInner)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(ZeroTheme.hairline, lineWidth: 1))
            }
            .buttonStyle(ZeroScaleButtonStyle())

            Button(action: {
                store.addText()
                activeEditTab = .text
                withAnimation(.spring(response: 0.24, dampingFraction: 0.84)) {
                    isPanelOpen = true
                    showEditCompartment = true
                }
            }) {
                Text("T")
                    .font(.system(size: 12.5, weight: .bold, design: .monospaced))
                    .foregroundColor(ZeroTheme.green)
                    .frame(width: 30, height: 30)
                    .background(ZeroTheme.badgeGreenBg)
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(ZeroTheme.green.opacity(0.5), lineWidth: 1))
            }
            .buttonStyle(ZeroScaleButtonStyle())

            Button(action: {
                StudioHaptics.light()
                showAddSheet = true
            }) {
                Image(systemName: "plus")
                    .font(.system(size: 13.5, weight: .bold))
                    .foregroundColor(ZeroTheme.bgOuter)
                    .frame(width: 32, height: 30)
                    .background(ZeroTheme.cyan)
                    .clipShape(Capsule())
            }
            .buttonStyle(ZeroScaleButtonStyle())
        }
        .padding(.horizontal, 12)
        .padding(.top, 4)
        .padding(.bottom, 4)
    }

    private var blankPlusCenter: some View {
        HStack(spacing: 16) {
            Button(action: {
                StudioHaptics.medium()
                showAddSheet = true
            }) {
                Image(systemName: "plus")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundColor(ZeroTheme.cyan)
                    .frame(width: 62, height: 62)
                    .background(ZeroTheme.bgInner)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(ZeroTheme.cyan.opacity(0.55), lineWidth: 1.2))
                    .shadow(color: ZeroTheme.cyan.opacity(0.18), radius: 14, y: 4)
            }
            .buttonStyle(ZeroScaleButtonStyle(scale: 0.93))

            Button(action: {
                store.addText()
                activeEditTab = .text
                withAnimation(.spring(response: 0.24, dampingFraction: 0.84)) {
                    isPanelOpen = true
                    showEditCompartment = true
                }
            }) {
                Text("T")
                    .font(.system(size: 23, weight: .bold, design: .monospaced))
                    .foregroundColor(ZeroTheme.green)
                    .frame(width: 62, height: 62)
                    .background(ZeroTheme.bgInner)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(ZeroTheme.green.opacity(0.5), lineWidth: 1.2))
                    .shadow(color: ZeroTheme.green.opacity(0.14), radius: 14, y: 4)
            }
            .buttonStyle(ZeroScaleButtonStyle(scale: 0.93))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Compact Floating Home Orb

    private func floatingHomeOrb(in size: CGSize) -> some View {
        let base = homeOrbPos ?? CGPoint(x: size.width - 28, y: size.height * 0.72)
        let curX = max(26, min(size.width - 26, base.x + homeOrbDragOffset.width))
        let curY = max(76, min(size.height - 54, base.y + homeOrbDragOffset.height))
        let hasSel = store.selectedPiece != nil

        return ZStack(alignment: .topTrailing) {
            ZStack {
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .fill(ZeroTheme.bgInner.opacity(isDraggingHomeOrb ? 0.95 : 0.86))
                    .frame(width: 42, height: 42)
                    .overlay(
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .stroke(
                                hasSel ? ZeroTheme.cyan.opacity(0.75) : ZeroTheme.borderInner.opacity(0.65),
                                lineWidth: hasSel ? 1.2 : 1.0
                            )
                    )

                Image(systemName: hasSel ? "slider.horizontal.3" : "pencil")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(hasSel ? ZeroTheme.cyan : ZeroTheme.textWhite)
            }

            if hasSel {
                Circle()
                    .fill(ZeroTheme.cyan)
                    .frame(width: 7, height: 7)
                    .offset(x: 2, y: -2)
            }
        }
        .scaleEffect(isDraggingHomeOrb ? 1.06 : 1.0)
        .shadow(color: Color.black.opacity(0.40), radius: 8, y: 3)
        .position(x: curX, y: curY)
        .gesture(
            DragGesture(minimumDistance: 0, coordinateSpace: .named("studio_main_canvas"))
                .onChanged { val in
                    let dist = hypot(val.translation.width, val.translation.height)
                    if dist > 4 || isDraggingHomeOrb {
                        isDraggingHomeOrb = true
                        homeOrbDragOffset = val.translation
                    }
                }
                .onEnded { val in
                    if isDraggingHomeOrb {
                        let rawX = base.x + val.translation.width
                        let snapX: CGFloat = (rawX < size.width / 2.0) ? 28 : (size.width - 28)
                        let ny = max(76, min(size.height - 54, base.y + val.translation.height))
                        withAnimation(.spring(response: 0.30, dampingFraction: 0.80)) {
                            homeOrbPos = CGPoint(x: snapX, y: ny)
                            homeOrbDragOffset = .zero
                            isDraggingHomeOrb = false
                        }
                    } else {
                        StudioHaptics.medium()
                        let safeY = max(170, min(size.height - 170, curY))
                        if drawerPos == nil {
                            drawerPos = CGPoint(x: size.width / 2.0, y: safeY)
                        }
                        withAnimation(.spring(response: 0.26, dampingFraction: 0.84)) {
                            isPanelOpen = true
                        }
                    }
                }
        )
        .zIndex(2400)
    }

    // MARK: - Freely Draggable Editing Panel

    private func floatingDraggablePanel(in size: CGSize) -> some View {
        let panelW = min(size.width - 18, 374.0)
        let base = drawerPos ?? CGPoint(x: size.width / 2.0, y: size.height - 185)
        let curX = max(panelW / 2.0 + 6, min(size.width - panelW / 2.0 - 6, base.x + drawerDragOffset.width))
        let curY = max(116, min(size.height - 96, base.y + drawerDragOffset.height))

        return Group {
            if showScreenPanel {
                draggableScreenSettingsCard(panelW: panelW, canvasSize: size, basePos: base)
            } else if let sel = store.selectedPiece {
                draggableEditingCard(for: sel, panelW: panelW, canvasSize: size, basePos: base)
            } else {
                draggableQuickActionDock(panelW: min(panelW, 336), canvasSize: size, basePos: base)
            }
        }
        .scaleEffect(isDraggingDrawer ? 1.015 : 1.0)
        .position(x: curX, y: curY)
        .zIndex(2500)
    }

    private func draggableQuickActionDock(panelW: CGFloat, canvasSize: CGSize, basePos: CGPoint) -> some View {
        VStack(spacing: 8) {
            HStack(spacing: 6) {
                Capsule().fill(ZeroTheme.borderInner).frame(width: 34, height: 4)
                Spacer()
                Text("ZERO HOME")
                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                    .foregroundColor(ZeroTheme.textMuted)
                Spacer()
                Button(action: {
                    StudioHaptics.light()
                    withAnimation(.spring(response: 0.24, dampingFraction: 0.84)) {
                        isPanelOpen = false
                    }
                }) {
                    Image(systemName: "minus.circle.fill")
                        .font(.system(size: 16))
                        .foregroundColor(ZeroTheme.textMuted)
                }
                .buttonStyle(.plain)
            }
            .contentShape(Rectangle())
            .gesture(panelDragGesture(canvasSize: canvasSize, basePos: basePos, panelW: panelW))

            HStack(spacing: 8) {
                quickHomeBtn("plus", "Thêm", ZeroTheme.cyan) {
                    isPanelOpen = false
                    showAddSheet = true
                }
                quickHomeBtn("textformat", "Chữ", ZeroTheme.green) {
                    store.addText()
                    activeEditTab = .text
                    showEditCompartment = true
                    isEditTabDrilledIn = true
                }
                quickHomeBtn(isCanvasLocked ? "lock.fill" : "lock.open", isCanvasLocked ? "Mở khóa" : "Khóa", ZeroTheme.amber) {
                    StudioHaptics.medium()
                    isCanvasLocked.toggle()
                    store.showToast(isCanvasLocked ? "🔒 Khóa kéo · Chạm chạy sống!" : "🔓 Đã mở kéo thả")
                }
                quickHomeBtn("iphone", "Màn hình", store.screenConfig.isAnyFeatureActive ? ZeroTheme.cyan : ZeroTheme.textPrimary) {
                    StudioHaptics.selection()
                    withAnimation(.spring(response: 0.24, dampingFraction: 0.84)) {
                        showScreenPanel = true
                    }
                }
                quickHomeBtn("eye.fill", "Xem", ZeroTheme.textWhite) {
                    isPanelOpen = false
                    showScreenPanel = false
                    store.isFullscreenPreview = true
                }
            }
        }
        .padding(11)
        .frame(width: panelW)
        .background(ZeroTheme.bgInner.opacity(0.97))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(ZeroTheme.borderInner.opacity(0.72), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.55), radius: 16, y: 6)
    }

    private func quickHomeBtn(_ icon: String, _ title: String, _ color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 13.5, weight: .bold))
                    .foregroundColor(color)
                    .frame(width: 34, height: 34)
                    .background(ZeroTheme.bgInput)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(ZeroTheme.hairline, lineWidth: 0.9))
                Text(title)
                    .font(.system(size: 8.8, weight: .semibold, design: .monospaced))
                    .foregroundColor(ZeroTheme.textPrimary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(ZeroScaleButtonStyle(scale: 0.92))
    }


    // MARK: - Default Phone Screen Settings Card ("Màn hình điện thoại — Không cần tạo Khung mẹ!")

    private func draggableScreenSettingsCard(panelW: CGFloat, canvasSize: CGSize, basePos: CGPoint) -> some View {
        let cfg = store.screenConfig

        return VStack(alignment: .leading, spacing: 9) {
            // Draggable Header
            VStack(spacing: 5) {
                Capsule()
                    .fill(isDraggingDrawer ? ZeroTheme.cyan : ZeroTheme.borderInner)
                    .frame(width: 38, height: 4)

                HStack(spacing: 6) {
                    Image(systemName: "iphone")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(ZeroTheme.cyan)
                    Text("Màn hình điện thoại")
                        .font(.system(size: 10.8, weight: .bold, design: .monospaced))
                        .foregroundColor(ZeroTheme.textWhite)
                        .lineLimit(1)
                    Spacer()
                    Button(action: {
                        StudioHaptics.light()
                        withAnimation(.spring(response: 0.24, dampingFraction: 0.84)) {
                            showScreenPanel = false
                            isPanelOpen = false
                        }
                    }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(ZeroTheme.textMuted)
                            .frame(width: 24, height: 24)
                            .background(ZeroTheme.bgInput)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 8).padding(.vertical, 5)
                .background(ZeroTheme.bgOuter.opacity(0.85))
                .clipShape(Capsule())
                .overlay(Capsule().stroke(ZeroTheme.hairline, lineWidth: 0.9))
            }
            .contentShape(Rectangle())
            .gesture(panelDragGesture(canvasSize: canvasSize, basePos: basePos, panelW: panelW))

            // 1. Apple Switch: Cuộn dọc màn hình
            Button(action: {
                StudioHaptics.medium()
                withAnimation(.spring(response: 0.24, dampingFraction: 0.78)) {
                    store.updateScreenConfig { $0.scrollEnabled.toggle() }
                }
                store.showToast(store.screenConfig.scrollEnabled ? "✓ Đã bật cuộn dọc toàn màn hình" : "Đã tắt cuộn dọc màn hình")
            }) {
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Cuộn dọc màn hình")
                            .font(.system(size: 10.8, weight: .bold, design: .monospaced))
                            .foregroundColor(ZeroTheme.textWhite)
                        Text("Vuốt lên xuống cả trang mà không cần Khung mẹ")
                            .font(.system(size: 8.6, design: .monospaced))
                            .foregroundColor(ZeroTheme.textMuted)
                            .lineLimit(1)
                    }
                    Spacer(minLength: 4)
                    ZStack(alignment: cfg.scrollEnabled ? .trailing : .leading) {
                        Capsule()
                            .fill(cfg.scrollEnabled ? ZeroTheme.green : ZeroTheme.bgBtnMuted)
                            .overlay(Capsule().stroke(cfg.scrollEnabled ? Color.clear : ZeroTheme.hairline, lineWidth: 1))
                        Circle()
                            .fill(ZeroTheme.textWhite)
                            .frame(width: 20, height: 20)
                            .padding(2.5)
                    }
                    .frame(width: 42, height: 25)
                }
                .padding(.horizontal, 10).padding(.vertical, 7.5)
                .background(ZeroTheme.bgOuter)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(cfg.scrollEnabled ? ZeroTheme.green.opacity(0.55) : ZeroTheme.hairline, lineWidth: 0.9)
                )
            }
            .buttonStyle(.plain)

            if cfg.scrollEnabled {
                HStack(spacing: 6) {
                    toggleChip("+ Dài trang", active: false, color: ZeroTheme.green) {
                        store.extendMainScrollHeight(delta: 180)
                    }
                    if cfg.scrollHeight > 0 {
                        toggleChip("Độ dài tự động", active: false, color: ZeroTheme.textMuted) {
                            store.resetMainScrollHeight()
                        }
                    }
                    Spacer()
                    Text("\(Int(store.effectiveMainScrollHeight))pt")
                        .font(.system(size: 9.2, weight: .bold, design: .monospaced))
                        .foregroundColor(ZeroTheme.cyan)
                }
            }

            Rectangle().fill(ZeroTheme.hairline).frame(height: 1)

            // 2. Reusable 2-End Fade / Blur / Depth Controls (Clear Vietnamese names!)
            edgeFadeControlsSection(
                title: "Hiệu ứng mờ 2 đầu màn hình",
                style: cfg.edgeFadeStyle,
                axis: cfg.edgeFadeAxis,
                size: cfg.edgeFadeSize,
                onStyle: { st in store.updateScreenConfig { $0.edgeFadeStyle = st } },
                onAxis: { ax in store.updateScreenConfig { $0.edgeFadeAxis = ax } },
                onSize: { sz in store.updateScreenConfig { $0.edgeFadeSize = sz } }
            )
        }
        .padding(11)
        .frame(width: panelW)
        .background(ZeroTheme.bgInner.opacity(0.97))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(ZeroTheme.borderInner.opacity(0.76), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.58), radius: 18, y: 8)
    }

    @ViewBuilder
    private func edgeFadeControlsSection(
        title: String,
        style: StudioEdgeFadeStyle,
        axis: StudioEdgeFadeAxis,
        size: Double,
        onStyle: @escaping (StudioEdgeFadeStyle) -> Void,
        onAxis: @escaping (StudioEdgeFadeAxis) -> Void,
        onSize: @escaping (Double) -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 9.4, weight: .bold, design: .monospaced))
                .foregroundColor(ZeroTheme.textPrimary)

            HStack(spacing: 5) {
                ForEach(StudioEdgeFadeStyle.allCases) { st in
                    let on = (style == st)
                    let tint: Color = (st == .none) ? ZeroTheme.bgBtnMuted : (st == .fade ? ZeroTheme.cyan : (st == .frostBlur ? ZeroTheme.purple : ZeroTheme.green))
                    let fg: Color = (st == .none || st == .frostBlur) ? ZeroTheme.textWhite : ZeroTheme.bgOuter
                    Button(action: {
                        StudioHaptics.selection()
                        withAnimation(.easeOut(duration: 0.18)) {
                            onStyle(st)
                        }
                    }) {
                        Text(st.title)
                            .font(.system(size: 9.2, weight: on ? .bold : .semibold, design: .monospaced))
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                            .foregroundColor(on ? fg : ZeroTheme.textPrimary)
                            .frame(maxWidth: .infinity).frame(height: 28)
                            .background(on ? tint : ZeroTheme.bgInput)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(on ? (st == .none ? ZeroTheme.borderInner : tint) : ZeroTheme.hairline, lineWidth: 0.85))
                    }
                    .buttonStyle(.plain)
                }
            }

            Text(style.shortHint)
                .font(.system(size: 8.8, design: .monospaced))
                .foregroundColor(ZeroTheme.textMuted)
                .lineLimit(2)

            if style != .none {
                HStack(spacing: 5) {
                    Text("Hướng mờ")
                        .font(.system(size: 9.0, weight: .semibold, design: .monospaced))
                        .foregroundColor(ZeroTheme.textMuted)
                        .frame(width: 56, alignment: .leading)
                    ForEach(StudioEdgeFadeAxis.allCases) { ax in
                        let on = (axis == ax)
                        Button(action: {
                            StudioHaptics.selection()
                            withAnimation(.easeOut(duration: 0.16)) {
                                onAxis(ax)
                            }
                        }) {
                            Text(ax.title)
                                .font(.system(size: 9.0, weight: on ? .bold : .medium, design: .monospaced))
                                .lineLimit(1)
                                .foregroundColor(on ? ZeroTheme.cyan : ZeroTheme.textPrimary)
                                .frame(maxWidth: .infinity).frame(height: 26)
                                .background(on ? ZeroTheme.bgBtnPrimary : ZeroTheme.bgOuter)
                                .clipShape(Capsule())
                                .overlay(Capsule().stroke(on ? ZeroTheme.cyan.opacity(0.7) : ZeroTheme.hairline, lineWidth: 0.85))
                        }
                        .buttonStyle(.plain)
                    }
                }

                sizeSliderRow("Độ mờ", value: min(110, max(16, size)), range: 16...110, step: 2, tint: ZeroTheme.cyan) { v in
                    onSize(v)
                }
            }
        }
    }

    private func draggableEditingCard(for sel: CanvasPiece, panelW: CGFloat, canvasSize: CGSize, basePos: CGPoint) -> some View {
        let childChips = store.selectionBarChips(for: sel)

        return VStack(spacing: 8) {
            // Draggable Top Toolbar
            VStack(spacing: 5) {
                Capsule()
                    .fill(isDraggingDrawer ? ZeroTheme.cyan : ZeroTheme.borderInner)
                    .frame(width: 38, height: 4)

                HStack(spacing: 5.5) {
                    Text(store.pieceDisplayName(sel))
                        .font(.system(size: 10.6, weight: .bold, design: .monospaced))
                        .foregroundColor(ZeroTheme.textWhite)
                        .lineLimit(1)
                        .padding(.leading, 5)

                    Spacer(minLength: 2)

                    if let expHost = store.expandHostFrame(for: sel.id) {
                        let isTT2 = store.liveExpandedIds.contains(expHost.id)
                        Button(action: {
                            store.toggleLiveExpanded(expHost.id)
                        }) {
                            Text(isTT2 ? "TT2" : "TT1")
                                .font(.system(size: 9.6, weight: .bold, design: .monospaced))
                                .foregroundColor(isTT2 ? ZeroTheme.bgOuter : ZeroTheme.green)
                                .padding(.horizontal, 8.5).frame(height: 27)
                                .background(isTT2 ? ZeroTheme.green : ZeroTheme.badgeGreenBg)
                                .clipShape(Capsule())
                                .overlay(Capsule().stroke(ZeroTheme.green.opacity(0.65), lineWidth: 0.9))
                        }
                        .buttonStyle(.plain)
                    }

                    Button(action: {
                        StudioHaptics.selection()
                        withAnimation(.spring(response: 0.24, dampingFraction: 0.84)) {
                            showEditCompartment.toggle()
                            if !showEditCompartment {
                                isEditTabDrilledIn = false
                            }
                        }
                    }) {
                        HStack(spacing: 3.5) {
                            Image(systemName: showEditCompartment ? "chevron.up" : "slider.horizontal.3")
                                .font(.system(size: 9.8, weight: .bold))
                            Text("Sửa").font(.system(size: 10.2, weight: .bold, design: .monospaced))
                        }
                        .foregroundColor(showEditCompartment ? ZeroTheme.bgOuter : ZeroTheme.cyan)
                        .padding(.horizontal, 10).frame(height: 28)
                        .background(showEditCompartment ? ZeroTheme.cyan : ZeroTheme.bgInput)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(ZeroTheme.cyan.opacity(0.5), lineWidth: 0.9))
                    }
                    .buttonStyle(.plain)

                    Button(action: { store.togglePieceLock(sel.id) }) {
                        Image(systemName: sel.isLocked ? "lock.fill" : "lock.open")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(sel.isLocked ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                            .frame(width: 27, height: 27)
                            .background(sel.isLocked ? ZeroTheme.amber : ZeroTheme.bgInput)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)

                    microBtn("square.3.layers.3d.top.filled") { store.bringToFront(sel.id) }
                    microBtn("plus.square.on.square") { store.duplicate(sel.id) }
                    microBtn("trash", tint: ZeroTheme.red) {
                        showEditCompartment = false
                        isPanelOpen = false
                        store.delete(sel.id)
                    }
                    microBtn("minus.circle.fill", tint: ZeroTheme.textMuted) {
                        StudioHaptics.light()
                        withAnimation(.spring(response: 0.24, dampingFraction: 0.84)) {
                            isPanelOpen = false
                        }
                    }
                }
                .padding(.horizontal, 6).padding(.vertical, 5)
                .background(ZeroTheme.bgOuter.opacity(0.85))
                .clipShape(Capsule())
                .overlay(Capsule().stroke(ZeroTheme.hairline, lineWidth: 0.9))
            }
            .contentShape(Rectangle())
            .gesture(panelDragGesture(canvasSize: canvasSize, basePos: basePos, panelW: panelW))

            // Child Picker Strip
            if !childChips.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(childChips) { chip in
                            Button(action: {
                                StudioHaptics.selection()
                                store.selectedId = chip.id
                            }) {
                                HStack(spacing: 4) {
                                    if chip.isParent {
                                        Image(systemName: "square.dashed")
                                            .font(.system(size: 9, weight: .bold))
                                    } else {
                                        Circle()
                                            .fill(chip.tone.color)
                                            .frame(width: 6, height: 6)
                                    }
                                    Text(chip.label)
                                        .font(.system(size: 9.8, weight: chip.isSelected ? .bold : .semibold, design: .monospaced))
                                        .lineLimit(1)
                                }
                                .foregroundColor(chip.isSelected ? ZeroTheme.bgOuter : (chip.isParent ? ZeroTheme.cyan : ZeroTheme.textPrimary))
                                .padding(.horizontal, 9.5).frame(height: 26)
                                .background(
                                    chip.isSelected
                                        ? ZeroTheme.cyan
                                        : (chip.isParent ? ZeroTheme.badgeCyanBg : ZeroTheme.bgOuter)
                                )
                                .clipShape(Capsule())
                                .overlay(
                                    Capsule().stroke(
                                        chip.isSelected ? ZeroTheme.cyan : ZeroTheme.hairline,
                                        lineWidth: 0.85
                                    )
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 2)
                }
            }

            // Expandable 6 Pill Tabs -> Collapses to compact `<  Title` when drilled in!
            if showEditCompartment {
                VStack(spacing: 9) {
                    if isEditTabDrilledIn {
                        ZStack {
                            HStack(spacing: 6) {
                                Image(systemName: activeEditTab.icon)
                                    .font(.system(size: 11.5, weight: .bold))
                                    .foregroundColor(ZeroTheme.green)
                                Text(activeEditTab.rawValue)
                                    .font(.system(size: 12.2, weight: .bold, design: .monospaced))
                                    .foregroundColor(ZeroTheme.textWhite)
                            }
                            HStack {
                                Button(action: {
                                    StudioHaptics.selection()
                                    withAnimation(.spring(response: 0.24, dampingFraction: 0.86)) {
                                        isEditTabDrilledIn = false
                                    }
                                }) {
                                    Image(systemName: "chevron.left")
                                        .font(.system(size: 11.5, weight: .bold))
                                        .foregroundColor(ZeroTheme.textPrimary)
                                        .frame(width: 28, height: 28)
                                        .background(ZeroTheme.bgInput)
                                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                        .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(ZeroTheme.hairline, lineWidth: 0.9))
                                }
                                .buttonStyle(.plain)
                                Spacer()
                            }
                        }
                        .frame(height: 28)

                        activeTabCompartment(for: sel)
                    } else {
                        let row1: [StudioEditTab] = [.text, .size, .color]
                        let row2: [StudioEditTab] = [.shell, .frame, .touch]

                        VStack(spacing: 6) {
                            pillTabRow(row1)
                            pillTabRow(row2)
                        }
                    }
                }
                .padding(.top, 1)
                .transition(.opacity)
            }
        }
        .padding(10)
        .frame(width: panelW)
        .background(ZeroTheme.bgInner.opacity(0.97))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(ZeroTheme.borderInner.opacity(0.72), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.55), radius: 18, y: 6)
    }

    private func panelDragGesture(canvasSize: CGSize, basePos: CGPoint, panelW: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 3, coordinateSpace: .named("studio_main_canvas"))
            .onChanged { val in
                if !isDraggingDrawer {
                    StudioHaptics.soft()
                    isDraggingDrawer = true
                }
                drawerDragOffset = val.translation
            }
            .onEnded { val in
                let nx = max(panelW / 2.0 + 6, min(canvasSize.width - panelW / 2.0 - 6, basePos.x + val.translation.width))
                let ny = max(116, min(canvasSize.height - 96, basePos.y + val.translation.height))
                withAnimation(.spring(response: 0.30, dampingFraction: 0.82)) {
                    drawerPos = CGPoint(x: nx, y: ny)
                    drawerDragOffset = .zero
                    isDraggingDrawer = false
                }
            }
    }

    private func pillTabRow(_ tabs: [StudioEditTab]) -> some View {
        HStack(spacing: 6) {
            ForEach(tabs) { tab in
                let on = activeEditTab == tab
                Button(action: {
                    StudioHaptics.selection()
                    withAnimation(.spring(response: 0.24, dampingFraction: 0.86)) {
                        activeEditTab = tab
                        isEditTabDrilledIn = true
                    }
                }) {
                    HStack(spacing: 4.5) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 10, weight: .bold))
                        Text(tab.rawValue)
                            .font(.system(size: 10.6, weight: on ? .bold : .semibold, design: .monospaced))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .foregroundColor(on ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 31)
                    .background(on ? ZeroTheme.green : ZeroTheme.bgOuter)
                    .clipShape(Capsule())
                    .overlay(
                        Capsule().stroke(
                            on ? ZeroTheme.green : ZeroTheme.hairline,
                            lineWidth: 1
                        )
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - 6 Focused Compartments

    @ViewBuilder
    private func activeTabCompartment(for sel: CanvasPiece) -> some View {
        switch activeEditTab {
        case .text:  textCompartment(sel)
        case .size:  sizeCompartment(sel)
        case .color: colorCompartment(sel)
        case .shell: shellCompartment(sel)
        case .frame: frameRoleCompartment(sel)
        case .touch: touchCompartment(sel)
        }
    }

    // 1. TEXT
    @ViewBuilder
    private func textCompartment(_ sel: CanvasPiece) -> some View {
        VStack(spacing: 8) {
            if sel.pieceType == .text {
                TextField("Gõ nội dung chữ...", text: Binding(
                    get: { sel.titleText },
                    set: { v in store.updatePiece(sel.id) { $0.titleText = v } }
                ), axis: .vertical)
                .lineLimit(1...3)
                .font(.system(size: 13, weight: .semibold, design: .monospaced))
                .foregroundColor(ZeroTheme.textWhite)
                .tint(ZeroTheme.cyan)
                .padding(.horizontal, 10).padding(.vertical, 8)
                .background(ZeroTheme.bgInputActive)
                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

                sizeSliderRow("Cỡ chữ", value: sel.fontSize, range: 9...36, step: 1, tint: ZeroTheme.green) { fs in
                    store.updatePiece(sel.id) {
                        $0.fontSize = fs
                        let minH = max(20.0, fs * 1.45)
                        if $0.height < minH { $0.height = minH }
                    }
                }

                HStack(spacing: 6) {
                    toggleChip(sel.isBoldText ? "Đậm" : "Thường", active: sel.isBoldText, color: ZeroTheme.green) {
                        store.updatePiece(sel.id) { $0.isBoldText.toggle() }
                    }
                    toggleChip(sel.useMonoFont ? "Mono" : "Chuẩn", active: sel.useMonoFont, color: ZeroTheme.cyan) {
                        store.updatePiece(sel.id) { $0.useMonoFont.toggle() }
                    }
                    Spacer()
                    ForEach(StudioTextAlign.allCases) { al in
                        let on = sel.textAlign == al
                        Button(action: {
                            StudioHaptics.selection()
                            store.updatePiece(sel.id) { $0.textAlign = al }
                        }) {
                            Image(systemName: al.icon)
                                .font(.system(size: 10.5, weight: .bold))
                                .foregroundColor(on ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                                .frame(width: 28, height: 26)
                                .background(on ? ZeroTheme.green : ZeroTheme.bgInput)
                                .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
            } else if sel.pieceType == .badge {
                if let fx = sel.fxBadge {
                    HStack(spacing: 6) {
                        TextField("Để trống nếu chỉ giữ chấm/icon...", text: Binding(
                            get: { fx.text },
                            set: { v in store.updatePiece(sel.id) { $0.titleText = v; $0.fxBadge?.text = v } }
                        ))
                        .font(.system(size: 12, weight: .semibold, design: .monospaced))
                        .foregroundColor(ZeroTheme.textWhite)
                        .padding(.horizontal, 10).frame(height: 34)
                        .background(ZeroTheme.bgInputActive)
                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

                        toggleChip(sel.hideBackground ? "Chỉ Icon: BẬT" : "Ẩn nền", active: sel.hideBackground, color: ZeroTheme.green) {
                            store.updatePiece(sel.id) { $0.hideBackground.toggle() }
                        }
                    }

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 5) {
                            ForEach(ZeroBadgeAnim.allCases) { an in
                                toggleChip(an.title, active: fx.anim == an, color: ZeroTheme.green) {
                                    store.updatePiece(sel.id) { $0.fxBadge?.anim = an }
                                }
                            }
                        }
                    }
                } else {
                    HStack(spacing: 6) {
                        TextField("Để trống nếu chỉ giữ chấm/icon...", text: Binding(
                            get: { sel.titleText },
                            set: { v in store.updatePiece(sel.id) { $0.titleText = v } }
                        ))
                        .font(.system(size: 12, weight: .semibold, design: .monospaced))
                        .foregroundColor(ZeroTheme.textWhite)
                        .padding(.horizontal, 10).frame(height: 34)
                        .background(ZeroTheme.bgInputActive)
                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

                        toggleChip(sel.hideBackground ? "Chỉ Icon: BẬT" : "Ẩn nền", active: sel.hideBackground, color: ZeroTheme.green) {
                            store.updatePiece(sel.id) { $0.hideBackground.toggle() }
                        }
                    }

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 5) {
                            ForEach(StudioBadgeStyle.allCases) { st in
                                toggleChip(st.title, active: sel.badgeStyle == st, color: ZeroTheme.green) {
                                    store.updatePiece(sel.id) {
                                        $0.badgeStyle = st
                                        if st == .counterDot && $0.width > 42 { $0.width = 24; $0.height = 20 }
                                    }
                                }
                            }
                        }
                    }
                }
            } else if sel.pieceType == .widget {
                if sel.widgetKind.supportsCustomText {
                    TextField("Gõ chữ hiển thị...", text: Binding(
                        get: { sel.titleText },
                        set: { v in store.updatePiece(sel.id) { $0.titleText = v } }
                    ))
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .foregroundColor(ZeroTheme.textWhite)
                    .padding(.horizontal, 10).frame(height: 34)
                    .background(ZeroTheme.bgInputActive)
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                } else {
                    Text("Linh kiện này không dùng chữ riêng. Dùng mục Phóng to hoặc Màu để chỉnh.")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(ZeroTheme.textMuted)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            } else if sel.pieceType == .icon {
                Text("Icon dùng SF Symbol — qua mục Phóng to hoặc Màu để chỉnh cỡ và màu sắc.")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(ZeroTheme.textMuted)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else if sel.frameKind == .liquidTabBar {
                let items = sel.liquidTabItems
                let safeIdx = max(0, min(items.count - 1, liquidEditTabIndex))
                let curItem = items[safeIdx]
                let quickSymbols = [
                    "house.fill", "gamecontroller.fill", "square.grid.2x2.fill", "arcade.stick", "magnifyingglass",
                    "person.fill", "bell.fill", "flame.fill", "sparkles", "cart.fill",
                    "creditcard.fill", "chart.bar.fill", "gearshape.fill", "message.fill", "heart.fill",
                    "star.fill", "bolt.fill", "shield.fill", "play.circle.fill", "folder.fill"
                ]

                VStack(alignment: .leading, spacing: 7) {
                    HStack(spacing: 5) {
                        ForEach(items) { item in
                            let on = (item.id == safeIdx)
                            Button(action: {
                                StudioHaptics.selection()
                                liquidEditTabIndex = item.id
                            }) {
                                HStack(spacing: 3.5) {
                                    Image(systemName: item.icon).font(.system(size: 9.5, weight: .bold))
                                    Text("\(item.id + 1)")
                                        .font(.system(size: 9.6, weight: on ? .bold : .semibold, design: .monospaced))
                                }
                                .foregroundColor(on ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                                .frame(maxWidth: .infinity).frame(height: 27)
                                .background(on ? ZeroTheme.cyan : ZeroTheme.bgInput)
                                .clipShape(Capsule())
                                .overlay(Capsule().stroke(on ? ZeroTheme.cyan : ZeroTheme.hairline, lineWidth: 0.85))
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    TextField("Tên nút \(safeIdx + 1)...", text: Binding(
                        get: { curItem.title },
                        set: { v in store.updateLiquidTabItem(id: sel.id, index: safeIdx, title: v) }
                    ))
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .foregroundColor(ZeroTheme.textWhite)
                    .padding(.horizontal, 10).frame(height: 33)
                    .background(ZeroTheme.bgInputActive)
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 5) {
                            ForEach(quickSymbols, id: \.self) { sym in
                                let on = (curItem.icon == sym)
                                Button(action: {
                                    StudioHaptics.selection()
                                    store.updateLiquidTabItem(id: sel.id, index: safeIdx, icon: sym)
                                }) {
                                    Image(systemName: sym)
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(on ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                                        .frame(width: 30, height: 28)
                                        .background(on ? ZeroTheme.green : ZeroTheme.bgInput)
                                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            } else {
                smartSplitFrameTextEditor(sel)
            }
        }
    }


    // 1B. SMART-SPLIT 3-ROW COMPACT FRAME TEXT EDITOR ("Tách thông minh chấm ● · từng chữ · cụm dấu •")
    @ViewBuilder
    private func smartSplitFrameTextEditor(_ sel: CanvasPiece) -> some View {
        let slots = sel.resolvedSmartSlots
        if slots.isEmpty {
            Text("Khung này không có ô chữ riêng.")
                .font(.system(size: 10, design: .monospaced))
                .foregroundColor(ZeroTheme.textMuted)
                .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            let activeSlot = slots.first(where: { $0.id == activeTextSlotId })
                ?? slots.first(where: { $0.id == "title" })
                ?? slots[0]
            let hasHiddenAny = slots.contains { $0.isHidden } || !sel.showStatusDot

            VStack(alignment: .leading, spacing: 8) {
                // ROW 1: Horizontal smart-split pill strip
                HStack(spacing: 6) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 5) {
                            ForEach(slots) { sl in
                                let on = (sl.id == activeSlot.id)
                                Button(action: {
                                    StudioHaptics.selection()
                                    showSlotTonePicker = false
                                    activeTextSlotId = sl.id
                                }) {
                                    HStack(spacing: 4) {
                                        if sl.kind == .dot {
                                            Circle()
                                                .fill(on ? ZeroTheme.bgOuter : sl.displayTone.color)
                                                .frame(width: 6.5, height: 6.5)
                                        }
                                        Text(sl.pillTitle)
                                            .font(.system(size: 9.2, weight: on ? .bold : .medium, design: .monospaced))
                                            .lineLimit(1)
                                            .strikethrough(sl.isHidden, color: ZeroTheme.red)
                                    }
                                    .foregroundColor(on ? ZeroTheme.bgOuter : (sl.kind == .dot ? sl.displayTone.color : ZeroTheme.textPrimary))
                                    .padding(.horizontal, 9.5).frame(height: 27)
                                    .background(
                                        on
                                            ? ZeroTheme.cyan
                                            : (sl.kind == .dot ? ZeroTheme.badgeGreenBg : ZeroTheme.bgOuter)
                                    )
                                    .clipShape(Capsule())
                                    .overlay(
                                        Capsule().stroke(
                                            on ? ZeroTheme.cyan : (sl.kind == .dot ? sl.displayTone.color.opacity(0.55) : ZeroTheme.hairline),
                                            lineWidth: 0.9
                                        )
                                    )
                                    .opacity(sl.isHidden && !on ? 0.50 : 1.0)
                                }
                                .buttonStyle(.plain)
                            }

                            if sel.isCleanEmptyFrame {
                                Button(action: {
                                    if let newId = store.addCleanEmptyTextLine(pieceId: sel.id) {
                                        activeTextSlotId = newId
                                    }
                                }) {
                                    HStack(spacing: 3) {
                                        Image(systemName: "plus").font(.system(size: 8.5, weight: .bold))
                                        Text("Dòng").font(.system(size: 9.0, weight: .bold, design: .monospaced))
                                    }
                                    .foregroundColor(ZeroTheme.cyan)
                                    .padding(.horizontal, 9).frame(height: 27)
                                    .background(ZeroTheme.bgBtnPrimary)
                                    .clipShape(Capsule())
                                    .overlay(Capsule().stroke(ZeroTheme.cyan.opacity(0.5), lineWidth: 0.85))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    Text("\(slots.count) mục")
                        .font(.system(size: 8.6, weight: .semibold, design: .monospaced))
                        .foregroundColor(ZeroTheme.textMuted)
                        .padding(.horizontal, 7).frame(height: 24)
                        .background(ZeroTheme.bgOuter)
                        .clipShape(Capsule())
                }

                // ROW 2: Direct input tailored strictly to the active slot
                if activeSlot.kind == .dot {
                    HStack(spacing: 6) {
                        toggleChip(activeSlot.pulseDot ? "Nhấp nháy: BẬT" : "Đứng yên", active: activeSlot.pulseDot, color: ZeroTheme.green) {
                            store.updateFrameTextSlot(pieceId: sel.id, slotId: activeSlot.id) { $0.pulseDot.toggle() }
                        }
                        toggleChip(sel.showStatusDot && !activeSlot.isHidden ? "Chấm: HIỆN" : "Chấm: ẨN", active: sel.showStatusDot && !activeSlot.isHidden, color: ZeroTheme.cyan) {
                            store.toggleFrameStatusDot(pieceId: sel.id)
                        }
                        Spacer()
                    }
                } else if activeSlot.kind == .statPair {
                    HStack(spacing: 7) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Nhãn cột")
                                .font(.system(size: 8.5, design: .monospaced))
                                .foregroundColor(ZeroTheme.textMuted)
                            TextField("ONL", text: Binding(
                                get: { activeSlot.label },
                                set: { v in store.updateFrameTextSlot(pieceId: sel.id, slotId: activeSlot.id) { $0.label = v } }
                            ))
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundColor(ZeroTheme.textPrimary)
                            .padding(.horizontal, 9).frame(height: 33)
                            .background(ZeroTheme.bgInputActive)
                            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                        }
                        .frame(width: 102)

                        VStack(alignment: .leading, spacing: 3) {
                            Text("Số / Chữ hiển thị")
                                .font(.system(size: 8.5, design: .monospaced))
                                .foregroundColor(ZeroTheme.textMuted)
                            HStack(spacing: 4) {
                                TextField("0", text: Binding(
                                    get: { activeSlot.value },
                                    set: { v in store.updateFrameTextSlot(pieceId: sel.id, slotId: activeSlot.id) { $0.value = v } }
                                ))
                                .font(.system(size: 12.2, weight: .bold, design: .monospaced))
                                .foregroundColor(ZeroTheme.textWhite)
                                .tint(ZeroTheme.cyan)
                                if !activeSlot.value.isEmpty {
                                    Button(action: {
                                        store.updateFrameTextSlot(pieceId: sel.id, slotId: activeSlot.id) { $0.value = "" }
                                    }) {
                                        Image(systemName: "xmark.circle.fill")
                                            .font(.system(size: 12))
                                            .foregroundColor(ZeroTheme.textMuted)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, 9).frame(height: 33)
                            .background(ZeroTheme.bgInputActive)
                            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(ZeroTheme.cyan.opacity(0.6), lineWidth: 1))
                        }
                    }
                } else {
                    HStack(spacing: 6) {
                        HStack(spacing: 4) {
                            TextField(
                                sel.isCleanEmptyFrame ? "Gõ chữ (không bung mẫu cũ)..." : "Nội dung chữ...",
                                text: Binding(
                                    get: { activeSlot.value == "LIVE_CLOCK" ? "" : activeSlot.value },
                                    set: { v in store.updateFrameTextSlot(pieceId: sel.id, slotId: activeSlot.id) { $0.value = v } }
                                )
                            )
                            .font(.system(size: 12.2, weight: .semibold, design: .monospaced))
                            .foregroundColor(ZeroTheme.textWhite)
                            .tint(ZeroTheme.cyan)
                            if !activeSlot.value.isEmpty && activeSlot.value != "LIVE_CLOCK" {
                                Button(action: {
                                    store.updateFrameTextSlot(pieceId: sel.id, slotId: activeSlot.id) { $0.value = "" }
                                }) {
                                    Image(systemName: "xmark.circle.fill")
                                        .font(.system(size: 12))
                                        .foregroundColor(ZeroTheme.textMuted)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 10).frame(height: 34)
                        .background(ZeroTheme.bgInputActive)
                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(ZeroTheme.cyan.opacity(0.6), lineWidth: 1))

                        if activeSlot.id == "clock" {
                            let isLiveClk = (activeSlot.value == "LIVE_CLOCK")
                            toggleChip(isLiveClk ? "Giờ sống" : "Dùng giờ", active: isLiveClk, color: ZeroTheme.green) {
                                store.updateFrameTextSlot(pieceId: sel.id, slotId: activeSlot.id) {
                                    $0.value = isLiveClk ? "12:00:00" : "LIVE_CLOCK"
                                }
                            }
                        }
                    }
                }

                // ROW 3: Micro controls for ONLY this slot
                HStack(spacing: 5.5) {
                    Button(action: {
                        StudioHaptics.selection()
                        withAnimation(.easeOut(duration: 0.16)) { showSlotTonePicker.toggle() }
                    }) {
                        HStack(spacing: 4.5) {
                            Circle().fill(activeSlot.displayTone.color).frame(width: 7.5, height: 7.5)
                            Text(activeSlot.customTone?.title ?? "Theo khung")
                                .font(.system(size: 9.0, weight: .bold, design: .monospaced))
                                .foregroundColor(ZeroTheme.textPrimary)
                                .lineLimit(1)
                        }
                        .padding(.horizontal, 9).frame(height: 27)
                        .background(ZeroTheme.bgInput)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(activeSlot.displayTone.color.opacity(0.6), lineWidth: 0.9))
                    }
                    .buttonStyle(.plain)

                    if activeSlot.kind != .dot {
                        HStack(spacing: 3) {
                            Button(action: {
                                StudioHaptics.selection()
                                store.updateFrameTextSlot(pieceId: sel.id, slotId: activeSlot.id) {
                                    $0.fontSize = max(8.0, $0.fontSize - 1.0)
                                }
                            }) {
                                Image(systemName: "minus")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundColor(ZeroTheme.textWhite)
                                    .frame(width: 21, height: 21)
                                    .background(ZeroTheme.bgInput)
                                    .clipShape(Circle())
                            }
                            .buttonStyle(.plain)

                            Text("\(Int(activeSlot.fontSize.rounded()))")
                                .font(.system(size: 9.6, weight: .bold, design: .monospaced))
                                .monospacedDigit()
                                .foregroundColor(ZeroTheme.cyan)
                                .frame(minWidth: 20)

                            Button(action: {
                                StudioHaptics.selection()
                                store.updateFrameTextSlot(pieceId: sel.id, slotId: activeSlot.id) {
                                    $0.fontSize = min(28.0, $0.fontSize + 1.0)
                                }
                            }) {
                                Image(systemName: "plus")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundColor(ZeroTheme.textWhite)
                                    .frame(width: 21, height: 21)
                                    .background(ZeroTheme.bgInput)
                                    .clipShape(Circle())
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 3).frame(height: 27)
                        .background(ZeroTheme.bgOuter)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(ZeroTheme.hairline, lineWidth: 0.85))

                        toggleChip("Đậm", active: activeSlot.isBold, color: ZeroTheme.green) {
                            store.updateFrameTextSlot(pieceId: sel.id, slotId: activeSlot.id) { $0.isBold.toggle() }
                        }
                    }

                    Spacer(minLength: 2)

                    Button(action: {
                        StudioHaptics.selection()
                        if activeSlot.kind == .dot {
                            store.toggleFrameStatusDot(pieceId: sel.id)
                        } else {
                            store.updateFrameTextSlot(pieceId: sel.id, slotId: activeSlot.id) { $0.isHidden.toggle() }
                        }
                    }) {
                        let currentlyHidden = activeSlot.kind == .dot ? !sel.showStatusDot : activeSlot.isHidden
                        Text(currentlyHidden ? "Hiện lại" : (activeSlot.kind == .statPair ? "Ẩn cột" : "Ẩn mục"))
                            .font(.system(size: 9.1, weight: .bold, design: .monospaced))
                            .foregroundColor(currentlyHidden ? ZeroTheme.bgOuter : ZeroTheme.red)
                            .padding(.horizontal, 9.5).frame(height: 27)
                            .background(currentlyHidden ? ZeroTheme.green : ZeroTheme.badgeRedBg)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(currentlyHidden ? ZeroTheme.green : ZeroTheme.red.opacity(0.5), lineWidth: 0.85))
                    }
                    .buttonStyle(.plain)
                }

                // Inline compact color swatch strip when Color pill is tapped
                if showSlotTonePicker {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 5) {
                            Button(action: {
                                StudioHaptics.selection()
                                store.updateFrameTextSlot(pieceId: sel.id, slotId: activeSlot.id) { $0.customTone = nil }
                                withAnimation(.easeOut(duration: 0.14)) { showSlotTonePicker = false }
                            }) {
                                Text("Mặc định")
                                    .font(.system(size: 9.0, weight: activeSlot.customTone == nil ? .bold : .medium, design: .monospaced))
                                    .foregroundColor(activeSlot.customTone == nil ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                                    .padding(.horizontal, 8.5).frame(height: 25)
                                    .background(activeSlot.customTone == nil ? ZeroTheme.cyan : ZeroTheme.bgOuter)
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)

                            ForEach(StudioSemanticTone.allCases) { t in
                                let on = (activeSlot.customTone == t)
                                Button(action: {
                                    StudioHaptics.selection()
                                    store.updateFrameTextSlot(pieceId: sel.id, slotId: activeSlot.id) { $0.customTone = t }
                                    withAnimation(.easeOut(duration: 0.14)) { showSlotTonePicker = false }
                                }) {
                                    HStack(spacing: 4) {
                                        Circle().fill(t.color).frame(width: 7.5, height: 7.5)
                                        Text(t.title)
                                            .font(.system(size: 9.0, weight: on ? .bold : .medium, design: .monospaced))
                                            .foregroundColor(on ? t.onSolidText : ZeroTheme.textPrimary)
                                    }
                                    .padding(.horizontal, 8.5).frame(height: 25)
                                    .background(on ? t.color : ZeroTheme.bgOuter)
                                    .clipShape(Capsule())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .transition(.opacity)
                }

                // Compact Smart-Split Footer
                if !sel.isCleanEmptyFrame {
                    Rectangle().fill(ZeroTheme.hairline).frame(height: 1)
                    HStack(spacing: 5) {
                        if sel.frameHasStatusDot {
                            toggleChip(sel.showStatusDot ? "Chấm: Bật" : "Chấm: Tắt", active: sel.showStatusDot, color: ZeroTheme.green) {
                                store.toggleFrameStatusDot(pieceId: sel.id)
                            }
                        }
                        if sel.frameUsesBulletSeparators {
                            toggleChip(sel.showBulletSep ? "Dấu •: Bật" : "Dấu •: Tắt", active: sel.showBulletSep, color: ZeroTheme.cyan) {
                                store.toggleFrameBulletSep(pieceId: sel.id)
                            }
                        }
                        if hasHiddenAny {
                            toggleChip("Hiện hết", active: false, color: ZeroTheme.amber) {
                                store.showAllHiddenTextSlots(pieceId: sel.id)
                            }
                        }
                        Spacer(minLength: 2)
                        Button(action: {
                            store.resetFrameToCleanEmpty(pieceId: sel.id)
                            activeTextSlotId = "clean_0"
                        }) {
                            Text("Về trống")
                                .font(.system(size: 8.8, weight: .semibold, design: .monospaced))
                                .foregroundColor(ZeroTheme.textMuted)
                                .padding(.horizontal, 9).frame(height: 25)
                                .background(ZeroTheme.bgOuter)
                                .clipShape(Capsule())
                                .overlay(Capsule().stroke(ZeroTheme.hairline, lineWidth: 0.8))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    // 2. PHÓNG TO
    private func sizeCompartment(_ sel: CanvasPiece) -> some View {
        let maxW: Double = {
            if let pid = sel.parentId, let parent = store.piece(by: pid) {
                return max(80, parent.width)
            }
            return Double(max(320, store.canvasSize.width))
        }()
        let maxFullH = Double(max(580, store.canvasSize.height))

        return VStack(spacing: 7) {
            if sel.pieceType == .icon {
                sizeSliderRow("Cỡ", value: sel.width, range: 14...110, step: 2, tint: ZeroTheme.green) {
                    store.setSize(id: sel.id, width: $0, height: $0)
                }
            } else {
                sizeSliderRow("Rộng", value: sel.width, range: Double(sel.minSize.width)...maxW, step: 2, tint: ZeroTheme.cyan) {
                    store.setSize(id: sel.id, width: $0, height: sel.height)
                }
                let maxH: Double = sel.pieceType == .badge ? 56 : (sel.pieceType == .widget ? 140 : maxFullH)
                sizeSliderRow("Cao", value: sel.height, range: Double(sel.minSize.height)...maxH, step: 2, tint: ZeroTheme.green) {
                    store.setSize(id: sel.id, width: sel.width, height: $0)
                }
                if sel.pieceType == .frame {
                    sizeSliderRow("Bo góc", value: sel.cornerRadius, range: 0...38, step: 1, tint: ZeroTheme.amber) { v in
                        store.updatePiece(sel.id) { $0.cornerRadius = v }
                    }
                }
            }

            if sel.pieceType == .frame {
                HStack(spacing: 5) {
                    edgeSnapBtn("Tràn ngang", active: abs(sel.width - maxW) < 2) {
                        store.snapFullWidth(id: sel.id)
                    }
                    edgeSnapBtn("Dính đỉnh", active: sel.edgeDock == .top) {
                        store.snapDockTop(id: sel.id)
                    }
                    edgeSnapBtn("Dính đáy", active: sel.edgeDock == .bottom) {
                        store.snapDockBottom(id: sel.id)
                    }
                    edgeSnapBtn("Tràn full", active: sel.edgeDock == .full) {
                        store.snapFullScreen(id: sel.id)
                    }
                }
            }

            HStack(spacing: 6) {
                toggleChip("Căn giữa", active: false, color: ZeroTheme.cyan) {
                    store.centerHorizontally(id: sel.id)
                }
                toggleChip("Xuống dưới", active: false, color: ZeroTheme.cyan) {
                    store.sendToBack(sel.id)
                }
                if sel.pieceType == .frame && sel.edgeDock != .none {
                    toggleChip("Gỡ dính mép", active: true, color: ZeroTheme.amber) {
                        store.updatePiece(sel.id) { $0.edgeDock = .none }
                    }
                }
                if sel.pieceType == .widget {
                    toggleChip("Cỡ gốc", active: false, color: ZeroTheme.green) {
                        let def = sel.widgetKind.defaultSize
                        store.setSize(id: sel.id, width: Double(def.width), height: Double(def.height))
                    }
                }
                Spacer()
            }
        }
    }

    private func edgeSnapBtn(_ title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 9.2, weight: active ? .bold : .semibold, design: .monospaced))
                .lineLimit(1)
                .minimumScaleFactor(0.76)
                .foregroundColor(active ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                .frame(maxWidth: .infinity).frame(height: 27)
                .background(active ? ZeroTheme.green : ZeroTheme.bgInput)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(active ? ZeroTheme.green : ZeroTheme.hairline, lineWidth: 0.85))
        }
        .buttonStyle(.plain)
    }

    // 3. MÀU (Bảng màu nhanh + Dải màu Hue + Thanh kéo Sáng - Tối · Hỗ trợ đổi màu từng icon Thanh tác vụ!)
    private func colorCompartment(_ sel: CanvasPiece) -> some View {
        let isFrame = sel.pieceType == .frame
        let isLiquidBar = isFrame && sel.frameKind == .liquidTabBar
        let items = isLiquidBar ? sel.liquidTabItems : []
        let safeIdx = isLiquidBar ? max(0, min(items.count - 1, liquidEditTabIndex)) : 0
        let editingPerIcon = isLiquidBar && liquidColorScope == 0
        let editingFill = isLiquidBar ? (liquidColorScope == 2) : (isFrame && colorEditFillMode)

        let iconCfg = editingPerIcon ? sel.liquidTabColorConfig(at: safeIdx) : LiquidTabColorConfig()
        let fallbackHSB: (hue: Double, sat: Double, bri: Double) = sel.useCustomColor
            ? (sel.customHue, sel.customSaturation, sel.customBrightness)
            : sel.tone.defaultHSB

        let curHue: Double = {
            if editingPerIcon {
                return iconCfg.enabled ? iconCfg.hue : fallbackHSB.hue
            }
            if editingFill { return sel.fillHue }
            return sel.useCustomColor ? sel.customHue : sel.tone.defaultHSB.hue
        }()
        let curSat: Double = {
            if editingPerIcon {
                return iconCfg.enabled ? iconCfg.saturation : fallbackHSB.sat
            }
            if editingFill { return sel.fillSaturation }
            return sel.useCustomColor ? sel.customSaturation : sel.tone.defaultHSB.sat
        }()
        let curBri: Double = {
            if editingPerIcon {
                return iconCfg.enabled ? iconCfg.brightness : fallbackHSB.bri
            }
            if editingFill { return sel.fillBrightness }
            return sel.useCustomColor ? sel.customBrightness : sel.tone.defaultHSB.bri
        }()

        let previewColor: Color = {
            if editingPerIcon { return sel.liquidTabAccentColor(at: safeIdx) }
            if editingFill { return StudioColorMath.color(hue: curHue, saturation: curSat, brightness: curBri) }
            return sel.effectiveAccentColor
        }()
        let previewHex: String = {
            if editingPerIcon { return sel.liquidTabHex(at: safeIdx) }
            if editingFill { return StudioColorMath.hexString(hue: curHue, saturation: curSat, brightness: curBri) }
            return sel.effectiveAccentHex
        }()
        let briPct = Int((curBri * 100.0).rounded())
        let hueDeg = Int(curHue.rounded())
        let isCustomized: Bool = {
            if editingPerIcon { return iconCfg.enabled }
            if editingFill { return sel.useCustomFill }
            return sel.useCustomColor || sel.applyColorToBorder
        }()

        return VStack(alignment: .leading, spacing: 8) {
            // Target selector:
            // - Liquid Tab Bar: Từng icon · Viền · Nền (+ Gốc)
            // - Regular Frame:  Viền khung · Nền khung (+ Gốc)
            if isLiquidBar {
                HStack(spacing: 5) {
                    colorTargetPill("Từng icon", active: liquidColorScope == 0, tint: ZeroTheme.green) {
                        liquidColorScope = 0
                    }
                    colorTargetPill("Viền", active: liquidColorScope == 1, tint: ZeroTheme.cyan) {
                        liquidColorScope = 1
                    }
                    colorTargetPill("Nền", active: liquidColorScope == 2, tint: ZeroTheme.amber) {
                        liquidColorScope = 2
                    }
                    Spacer(minLength: 4)
                    if isCustomized {
                        Button(action: {
                            StudioHaptics.light()
                            if editingPerIcon {
                                store.updateLiquidTabColor(barId: sel.id, tabIndex: safeIdx) {
                                    $0.enabled = false
                                }
                            } else {
                                store.updatePiece(sel.id) {
                                    if editingFill {
                                        $0.useCustomFill = false
                                        $0.fillHue = 220
                                        $0.fillSaturation = 0.24
                                        $0.fillBrightness = 0.14
                                    } else {
                                        $0.useCustomColor = false
                                        $0.applyColorToBorder = false
                                    }
                                }
                            }
                        }) {
                            Text("Gốc")
                                .font(.system(size: 9.4, weight: .bold, design: .monospaced))
                                .foregroundColor(ZeroTheme.textMuted)
                                .padding(.horizontal, 9).frame(height: 25)
                                .background(ZeroTheme.bgOuter)
                                .clipShape(Capsule())
                                .overlay(Capsule().stroke(ZeroTheme.hairline, lineWidth: 0.85))
                        }
                        .buttonStyle(.plain)
                    }
                }

                // Exact same per-icon selector strip [🏠 1] · [🎮 2] · ... as Text & Chạm!
                if editingPerIcon {
                    HStack(spacing: 5) {
                        ForEach(items) { item in
                            let on = (item.id == safeIdx)
                            let customCol = sel.liquidTabCustomColor(at: item.id)
                            let activeTint = customCol ?? ZeroTheme.cyan
                            Button(action: {
                                StudioHaptics.selection()
                                liquidEditTabIndex = item.id
                                withAnimation(.spring(response: 0.28, dampingFraction: 0.78)) {
                                    store.liveChipIndex[sel.id] = item.id
                                }
                            }) {
                                HStack(spacing: 3.5) {
                                    Image(systemName: item.icon).font(.system(size: 9.5, weight: .bold))
                                    Text("\(item.id + 1)")
                                        .font(.system(size: 9.6, weight: on ? .bold : .semibold, design: .monospaced))
                                    if let dotCol = customCol, !on {
                                        Circle().fill(dotCol).frame(width: 5, height: 5)
                                    }
                                }
                                .foregroundColor(on ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                                .frame(maxWidth: .infinity).frame(height: 27)
                                .background(on ? activeTint : ZeroTheme.bgInput)
                                .clipShape(Capsule())
                                .overlay(
                                    Capsule().stroke(
                                        on ? activeTint : (customCol?.opacity(0.55) ?? ZeroTheme.hairline),
                                        lineWidth: 0.85
                                    )
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            } else if isFrame {
                HStack(spacing: 6) {
                    colorTargetPill("Viền khung", active: !colorEditFillMode, tint: ZeroTheme.green) {
                        colorEditFillMode = false
                    }
                    colorTargetPill("Nền khung", active: colorEditFillMode, tint: ZeroTheme.cyan) {
                        colorEditFillMode = true
                    }
                    Spacer(minLength: 4)
                    if isCustomized {
                        Button(action: {
                            StudioHaptics.light()
                            store.updatePiece(sel.id) {
                                if editingFill {
                                    $0.useCustomFill = false
                                    $0.fillHue = 220
                                    $0.fillSaturation = 0.24
                                    $0.fillBrightness = 0.14
                                } else {
                                    $0.useCustomColor = false
                                    $0.applyColorToBorder = false
                                }
                            }
                        }) {
                            Text("Gốc")
                                .font(.system(size: 9.4, weight: .bold, design: .monospaced))
                                .foregroundColor(ZeroTheme.textMuted)
                                .padding(.horizontal, 9).frame(height: 25)
                                .background(ZeroTheme.bgOuter)
                                .clipShape(Capsule())
                                .overlay(Capsule().stroke(ZeroTheme.hairline, lineWidth: 0.85))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            // Quick preset pills + "+ Tự chọn"
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 5) {
                    ForEach(StudioSemanticTone.allCases) { t in
                        let on: Bool = {
                            if editingPerIcon {
                                guard iconCfg.enabled else { return false }
                                let d = t.defaultHSB
                                return abs(iconCfg.hue - d.hue) < 2.0 && abs(iconCfg.brightness - d.bri) < 0.03
                            }
                            if editingFill { return false }
                            return !sel.useCustomColor && sel.tone == t
                        }()

                        Button(action: {
                            StudioHaptics.selection()
                            let d = t.defaultHSB
                            if editingPerIcon {
                                store.updateLiquidTabColor(barId: sel.id, tabIndex: safeIdx) {
                                    $0.enabled = true
                                    $0.hue = d.hue
                                    $0.saturation = d.sat
                                    $0.brightness = d.bri
                                }
                            } else {
                                store.updatePiece(sel.id) {
                                    if editingFill {
                                        $0.useCustomFill = true
                                        $0.fillHue = d.hue
                                        $0.fillSaturation = d.sat
                                        $0.fillBrightness = (t == .onColor || t == .neutral) ? d.bri : 0.22
                                    } else {
                                        $0.tone = t
                                        $0.useCustomColor = false
                                        $0.customHue = d.hue
                                        $0.customSaturation = d.sat
                                        $0.customBrightness = d.bri
                                        if $0.pieceType == .frame {
                                            $0.applyColorToBorder = true
                                        }
                                        if $0.fxBadge != nil {
                                            $0.fxBadge?.primaryHex = StudioColorMath.hexString(hue: d.hue, saturation: d.sat, brightness: d.bri)
                                        }
                                    }
                                }
                            }
                        }) {
                            HStack(spacing: 4) {
                                Circle().fill(t.color).frame(width: 8, height: 8)
                                Text(t.title)
                                    .font(.system(size: 9.6, weight: on ? .bold : .medium, design: .monospaced))
                                    .foregroundColor(on ? t.onSolidText : ZeroTheme.textPrimary)
                            }
                            .padding(.horizontal, 9).frame(height: 27)
                            .background(on ? t.color : ZeroTheme.bgInput)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(on ? t.color : ZeroTheme.hairline, lineWidth: 0.85))
                        }
                        .buttonStyle(.plain)
                    }

                    let customActive: Bool = editingPerIcon ? iconCfg.enabled : (editingFill ? sel.useCustomFill : sel.useCustomColor)
                    Button(action: {
                        StudioHaptics.selection()
                        if editingPerIcon {
                            store.updateLiquidTabColor(barId: sel.id, tabIndex: safeIdx) {
                                $0.enabled = true
                                if $0.saturation < 0.05 { $0.saturation = 0.74 }
                            }
                        } else {
                            store.updatePiece(sel.id) {
                                if editingFill {
                                    $0.useCustomFill = true
                                    if $0.fillSaturation < 0.05 { $0.fillSaturation = 0.65 }
                                } else {
                                    $0.useCustomColor = true
                                    if $0.customSaturation < 0.05 { $0.customSaturation = 0.74 }
                                    if $0.pieceType == .frame { $0.applyColorToBorder = true }
                                }
                            }
                        }
                    }) {
                        HStack(spacing: 3.5) {
                            Image(systemName: "plus")
                                .font(.system(size: 8.8, weight: .bold))
                            Text("Tự chọn")
                                .font(.system(size: 9.6, weight: customActive ? .bold : .medium, design: .monospaced))
                        }
                        .foregroundColor(customActive ? ZeroTheme.bgOuter : ZeroTheme.cyan)
                        .padding(.horizontal, 9).frame(height: 27)
                        .background(customActive ? previewColor : ZeroTheme.bgOuter)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(customActive ? previewColor : ZeroTheme.cyan.opacity(0.45), lineWidth: 0.9))
                    }
                    .buttonStyle(.plain)
                }
            }

            // 1. DẢI MÀU (Hue 0°...360°)
            VStack(spacing: 4) {
                HStack(spacing: 5) {
                    Image(systemName: "paintpalette.fill")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(previewColor)
                    Text("Dải màu")
                        .font(.system(size: 10.2, weight: .bold, design: .monospaced))
                        .foregroundColor(ZeroTheme.textWhite)
                    Spacer()
                    Text("Hue: \(hueDeg)°")
                        .font(.system(size: 9.6, weight: .semibold, design: .monospaced))
                        .monospacedDigit()
                        .foregroundColor(ZeroTheme.textMuted)
                }

                StudioGradientSlider(
                    value: Binding(
                        get: { curHue / 360.0 },
                        set: { norm in
                            let newHue = max(0.0, min(360.0, norm * 360.0))
                            if editingPerIcon {
                                store.updateLiquidTabColor(barId: sel.id, tabIndex: safeIdx) {
                                    $0.enabled = true
                                    $0.hue = newHue
                                    if $0.saturation < 0.15 { $0.saturation = 0.74 }
                                    if $0.brightness < 0.12 { $0.brightness = 0.80 }
                                }
                            } else {
                                store.updatePiece(sel.id) {
                                    if editingFill {
                                        $0.useCustomFill = true
                                        $0.fillHue = newHue
                                        if $0.fillSaturation < 0.15 { $0.fillSaturation = 0.65 }
                                        if $0.fillBrightness < 0.12 { $0.fillBrightness = 0.28 }
                                    } else {
                                        $0.useCustomColor = true
                                        $0.customHue = newHue
                                        if $0.customSaturation < 0.15 { $0.customSaturation = 0.74 }
                                        if $0.pieceType == .frame { $0.applyColorToBorder = true }
                                        if $0.fxBadge != nil {
                                            $0.fxBadge?.primaryHex = StudioColorMath.hexString(hue: newHue, saturation: $0.customSaturation, brightness: $0.customBrightness)
                                        }
                                    }
                                }
                            }
                        }
                    ),
                    gradientColors: [
                        Color(hue: 0.00, saturation: 0.82, brightness: 1.0),
                        Color(hue: 0.16, saturation: 0.82, brightness: 1.0),
                        Color(hue: 0.33, saturation: 0.82, brightness: 1.0),
                        Color(hue: 0.50, saturation: 0.82, brightness: 1.0),
                        Color(hue: 0.67, saturation: 0.82, brightness: 1.0),
                        Color(hue: 0.83, saturation: 0.82, brightness: 1.0),
                        Color(hue: 1.00, saturation: 0.82, brightness: 1.0)
                    ],
                    thumbColor: StudioColorMath.color(hue: curHue, saturation: max(0.70, curSat), brightness: 0.82)
                )
            }

            // 2. SÁNG - TỐI (0%...100%)
            VStack(spacing: 4) {
                HStack(spacing: 5) {
                    Image(systemName: "sun.max.fill")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(ZeroTheme.textPrimary)
                    Text("Sáng - Tối")
                        .font(.system(size: 10.2, weight: .bold, design: .monospaced))
                        .foregroundColor(ZeroTheme.textWhite)
                    Spacer()
                    Text("Độ sáng: \(briPct)%")
                        .font(.system(size: 9.6, weight: .semibold, design: .monospaced))
                        .monospacedDigit()
                        .foregroundColor(ZeroTheme.textMuted)
                }

                StudioGradientSlider(
                    value: Binding(
                        get: { curBri },
                        set: { newBri in
                            let clamped = max(0.0, min(1.0, newBri))
                            if editingPerIcon {
                                store.updateLiquidTabColor(barId: sel.id, tabIndex: safeIdx) {
                                    $0.enabled = true
                                    $0.hue = curHue
                                    $0.saturation = curSat
                                    $0.brightness = clamped
                                }
                            } else {
                                store.updatePiece(sel.id) {
                                    if editingFill {
                                        $0.useCustomFill = true
                                        $0.fillBrightness = clamped
                                    } else {
                                        $0.useCustomColor = true
                                        $0.customHue = curHue
                                        $0.customSaturation = curSat
                                        $0.customBrightness = clamped
                                        if $0.pieceType == .frame { $0.applyColorToBorder = true }
                                        if $0.fxBadge != nil {
                                            $0.fxBadge?.primaryHex = StudioColorMath.hexString(hue: $0.customHue, saturation: $0.customSaturation, brightness: clamped)
                                        }
                                    }
                                }
                            }
                        }
                    ),
                    gradientColors: [
                        StudioColorMath.color(hue: curHue, saturation: curSat, brightness: 0.0),
                        StudioColorMath.color(hue: curHue, saturation: curSat, brightness: 0.35),
                        StudioColorMath.color(hue: curHue, saturation: curSat, brightness: 0.82),
                        StudioColorMath.color(hue: curHue, saturation: curSat, brightness: 1.0)
                    ],
                    thumbColor: previewColor
                )

                HStack {
                    HStack(spacing: 3) {
                        Image(systemName: "moon.fill").font(.system(size: 8.5))
                        Text("Tối").font(.system(size: 8.8, design: .monospaced))
                    }
                    .foregroundColor(ZeroTheme.textMuted)
                    Spacer()
                    HStack(spacing: 3) {
                        Text("Sáng").font(.system(size: 8.8, design: .monospaced))
                        Image(systemName: "sun.max").font(.system(size: 8.5))
                    }
                    .foregroundColor(ZeroTheme.textMuted)
                }
            }

            // 3. Live status pill
            HStack(spacing: 6) {
                HStack(spacing: 6) {
                    Circle()
                        .fill(previewColor)
                        .frame(width: 8, height: 8)
                        .overlay(Circle().stroke(ZeroTheme.textWhite.opacity(0.35), lineWidth: 0.6))
                    Text(
                        editingPerIcon
                            ? "\(items[safeIdx].title): \(previewHex) · Sáng \(briPct)%"
                            : "Màu đang chọn: \(previewHex) · Sáng \(briPct)%"
                    )
                        .font(.system(size: 9.2, weight: .semibold, design: .monospaced))
                        .monospacedDigit()
                        .foregroundColor(ZeroTheme.textPrimary)
                        .lineLimit(1)
                }
                .padding(.horizontal, 10).frame(height: 26)
                .background(ZeroTheme.bgOuter)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(ZeroTheme.hairline, lineWidth: 0.85))

                Spacer(minLength: 2)

                if sel.pieceType == .widget {
                    let isLoader = sel.widgetKind.group == .loaders
                    toggleChip(
                        isLoader ? (sel.isToggledOn ? "Chạy" : "Dừng") : (sel.isToggledOn ? "BẬT" : "TẮT"),
                        active: sel.isToggledOn,
                        color: ZeroTheme.green
                    ) {
                        store.toggleLiveControl(sel.id)
                    }
                }
            }
        }
    }

    private func colorTargetPill(_ title: String, active: Bool, tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: {
            StudioHaptics.selection()
            action()
        }) {
            Text(title)
                .font(.system(size: 9.5, weight: active ? .bold : .semibold, design: .monospaced))
                .foregroundColor(active ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                .padding(.horizontal, 11).frame(height: 25)
                .background(active ? tint : ZeroTheme.bgInput)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(active ? tint : ZeroTheme.hairline, lineWidth: 0.85))
        }
        .buttonStyle(.plain)
    }

    // 4. VỎ TRỐNG + ẨN NỀN / CHỈ GIỮ ICON (Apple-Style Toggle!)
    private func shellCompartment(_ sel: CanvasPiece) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if sel.pieceType == .badge || sel.pieceType == .widget {
                // Clean Apple-style switch row: Ẩn vỏ khung (Chỉ giữ Icon/Chấm)
                Button(action: {
                    StudioHaptics.medium()
                    withAnimation(.spring(response: 0.24, dampingFraction: 0.78)) {
                        store.updatePiece(sel.id) {
                            $0.hideBackground.toggle()
                        }
                    }
                    store.showToast(sel.hideBackground ? "Đã hiện lại nền vỏ" : "✓ Đã ẩn nền · Chỉ giữ Icon/Chấm")
                }) {
                    HStack(spacing: 10) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Ẩn nền vỏ (Chỉ giữ Icon)")
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundColor(ZeroTheme.textWhite)
                            Text("Tắt sạch nền, viền & hộp bọc ngoài")
                                .font(.system(size: 8.8, design: .monospaced))
                                .foregroundColor(ZeroTheme.textMuted)
                        }
                        Spacer(minLength: 6)
                        ZStack(alignment: sel.hideBackground ? .trailing : .leading) {
                            Capsule()
                                .fill(sel.hideBackground ? ZeroTheme.green : ZeroTheme.bgBtnMuted)
                                .overlay(Capsule().stroke(sel.hideBackground ? Color.clear : ZeroTheme.hairline, lineWidth: 1))
                            Circle()
                                .fill(ZeroTheme.textWhite)
                                .frame(width: 21, height: 21)
                                .padding(2.5)
                        }
                        .frame(width: 44, height: 26)
                    }
                    .padding(.horizontal, 11).padding(.vertical, 8)
                    .background(ZeroTheme.bgOuter)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(sel.hideBackground ? ZeroTheme.green.opacity(0.55) : ZeroTheme.hairline, lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)

                if sel.pieceType == .widget && sel.widgetKind.group == .statusDots {
                    let dotKinds: [(StudioWidgetKind, String)] = [
                        (.dotPulse, "Nhịp thở"),
                        (.dotRadar, "Radar"),
                        (.dotDoubleRing, "2 Vòng"),
                        (.heartbeatDot, "Nhịp tim")
                    ]
                    HStack(spacing: 5) {
                        ForEach(dotKinds, id: \.0) { pair in
                            let on = (sel.widgetKind == pair.0)
                            Button(action: {
                                StudioHaptics.selection()
                                store.updatePiece(sel.id) { $0.widgetKind = pair.0 }
                            }) {
                                Text(pair.1)
                                    .font(.system(size: 9.2, weight: on ? .bold : .medium, design: .monospaced))
                                    .foregroundColor(on ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                                    .frame(maxWidth: .infinity).frame(height: 27)
                                    .background(on ? ZeroTheme.cyan : ZeroTheme.bgInput)
                                    .clipShape(Capsule())
                                    .overlay(Capsule().stroke(on ? ZeroTheme.cyan : ZeroTheme.hairline, lineWidth: 0.85))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            HStack(spacing: 6) {
                if sel.pieceType == .frame {
                    toggleChip(sel.isCleanEmptyFrame ? "Vỏ trống: BẬT" : "Vỏ trống: TẮT", active: sel.isCleanEmptyFrame, color: ZeroTheme.green) {
                        store.updatePiece(sel.id) { $0.isCleanEmptyFrame.toggle() }
                    }
                    toggleChip(sel.hideBorder ? "Ẩn viền: BẬT" : "Ẩn viền", active: sel.hideBorder, color: ZeroTheme.cyan) {
                        store.updatePiece(sel.id) { $0.hideBorder.toggle() }
                    }
                    toggleChip(sel.hideBackground ? "Ẩn nền: BẬT" : "Ẩn nền", active: sel.hideBackground, color: ZeroTheme.amber) {
                        store.updatePiece(sel.id) { $0.hideBackground.toggle() }
                    }
                }
                toggleChip(sel.isDisabled ? "Đang mờ" : "Rõ nét", active: sel.isDisabled, color: ZeroTheme.red) {
                    store.updatePiece(sel.id) { $0.isDisabled.toggle() }
                }
                Spacer()
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 5) {
                    ForEach(StudioMotionEffect.allCases) { m in
                        toggleChip(m.title, active: sel.motionEffect == m, color: ZeroTheme.green) {
                            store.updatePiece(sel.id) { $0.motionEffect = m }
                        }
                    }
                }
            }
        }
    }

    // 5. KHUNG (Khung thường · Khung mẹ)
    private func frameRoleCompartment(_ sel: CanvasPiece) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if sel.pieceType == .frame {
                HStack(spacing: 6) {
                    ForEach(StudioFrameRole.allCases) { role in
                        let on = sel.frameRole == role
                        Button(action: {
                            store.setFrameRole(id: sel.id, role: role)
                        }) {
                            HStack(spacing: 4.5) {
                                Image(systemName: role.icon).font(.system(size: 10, weight: .bold))
                                Text(role.title)
                                    .font(.system(size: 10.4, weight: on ? .bold : .semibold, design: .monospaced))
                                    .lineLimit(1)
                            }
                            .foregroundColor(on ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                            .frame(maxWidth: .infinity).frame(height: 31)
                            .background(on ? ZeroTheme.green : ZeroTheme.bgInput)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(on ? ZeroTheme.green : ZeroTheme.hairline, lineWidth: 0.9))
                        }
                        .buttonStyle(.plain)
                    }
                }

                Text(sel.frameRole.hint)
                    .font(.system(size: 9.6, design: .monospaced))
                    .foregroundColor(ZeroTheme.textMuted)

                if sel.frameRole == .scrollParent {
                    HStack(spacing: 6) {
                        toggleChip("Gom ô đè lên", active: false, color: ZeroTheme.cyan) {
                            store.adoptOverlappingPieces(into: sel.id)
                        }
                        toggleChip("+ Dài vùng cuộn", active: false, color: ZeroTheme.green) {
                            store.extendScrollHeight(for: sel.id, delta: 140)
                        }
                        Spacer()
                    }

                    Rectangle().fill(ZeroTheme.hairline).frame(height: 1)

                    edgeFadeControlsSection(
                        title: "Mờ 2 đầu (Cuộn & Đổi trang)",
                        style: sel.edgeFadeStyle,
                        axis: sel.edgeFadeAxis,
                        size: sel.edgeFadeSize,
                        onStyle: { st in store.updatePiece(sel.id) { $0.edgeFadeStyle = st } },
                        onAxis: { ax in store.updatePiece(sel.id) { $0.edgeFadeAxis = ax } },
                        onSize: { sz in store.updatePiece(sel.id) { $0.edgeFadeSize = sz } }
                    )
                }
            } else {
                Text("Chọn 1 khung to → bật \"Khung mẹ\" để làm vỏ chứa cuộn dọc & mở trang con ngay bên trong.")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(ZeroTheme.textMuted)
            }

            if let pid = sel.parentId, let parent = store.piece(by: pid) {
                let inExp = store.isExpandHost(parent)
                HStack(spacing: 6) {
                    if inExp {
                        toggleChip(sel.expandStateOnly ? "Hiện: Chỉ TT2" : "Hiện: Cả TT1 & TT2", active: sel.expandStateOnly, color: ZeroTheme.green) {
                            store.updatePiece(sel.id) { $0.expandStateOnly.toggle() }
                        }
                    }
                    toggleChip(inExp ? "Tách khỏi TT2" : "Tách khỏi Khung mẹ", active: true, color: ZeroTheme.amber) {
                        store.detachFromParent(id: sel.id)
                    }
                    Spacer()
                }
            }
        }
    }

    // 6. CHẠM (Từng nút Thanh tác vụ Kính lỏng HOẶC 5 chế độ khung thường)
    @ViewBuilder
    private func touchCompartment(_ sel: CanvasPiece) -> some View {
        if sel.pieceType == .frame && sel.frameKind == .liquidTabBar {
            liquidTabBarTouchEditor(sel)
        } else {
            standardTouchCompartment(sel)
        }
    }

    private func liquidTabBarTouchEditor(_ sel: CanvasPiece) -> some View {
        let items = sel.liquidTabItems
        let safeIdx = max(0, min(items.count - 1, liquidEditTabIndex))
        let curItem = items[safeIdx]
        let act = sel.liquidAction(at: safeIdx)
        let tabCount = items.count

        return VStack(alignment: .leading, spacing: 8) {
            // Row 1: Tab selector [🏠 1] · [🎮 2] · [⊞ 3] · [🕹 4] · [🔍 5]
            HStack(spacing: 5) {
                ForEach(items) { item in
                    let on = (item.id == safeIdx)
                    let itemAct = sel.liquidAction(at: item.id)
                    let wired = (itemAct.type != .off || itemAct.feedback != .none)
                    Button(action: {
                        StudioHaptics.selection()
                        liquidEditTabIndex = item.id
                    }) {
                        HStack(spacing: 3.5) {
                            Image(systemName: item.icon).font(.system(size: 9.5, weight: .bold))
                            Text("\(item.id + 1)")
                                .font(.system(size: 9.6, weight: on ? .bold : .semibold, design: .monospaced))
                            if wired && !on {
                                Circle().fill(ZeroTheme.green).frame(width: 4.5, height: 4.5)
                            }
                        }
                        .foregroundColor(on ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                        .frame(maxWidth: .infinity).frame(height: 27)
                        .background(on ? ZeroTheme.cyan : ZeroTheme.bgInput)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(on ? ZeroTheme.cyan : (wired ? ZeroTheme.green.opacity(0.45) : ZeroTheme.hairline), lineWidth: 0.85))
                    }
                    .buttonStyle(.plain)
                }
            }

            // Row 2: Phản hồi (10 instant tactile effects — tapping previews immediately on the bar!)
            VStack(alignment: .leading, spacing: 4) {
                Text("Phản hồi")
                    .font(.system(size: 9.2, weight: .semibold, design: .monospaced))
                    .foregroundColor(ZeroTheme.textMuted)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 5) {
                        ForEach(StudioTapFeedback.allCases) { fb in
                            let on = (act.feedback == fb)
                            Button(action: {
                                store.updateLiquidTabAction(barId: sel.id, tabIndex: safeIdx) { $0.feedback = fb }
                                if fb != .none {
                                    store.fireTapFeedback(key: "\(sel.id)_\(safeIdx)", feedback: fb)
                                } else {
                                    StudioHaptics.selection()
                                }
                            }) {
                                Text(fb.title)
                                    .font(.system(size: 9.2, weight: on ? .bold : .medium, design: .monospaced))
                                    .foregroundColor(on ? ZeroTheme.cyan : ZeroTheme.textPrimary)
                                    .padding(.horizontal, 10).frame(height: 27)
                                    .background(on ? ZeroTheme.bgBtnPrimary : ZeroTheme.bgOuter)
                                    .clipShape(Capsule())
                                    .overlay(Capsule().stroke(on ? ZeroTheme.cyan.opacity(0.75) : ZeroTheme.hairline, lineWidth: 0.9))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            // Row 3: Hành động (13 interactive actions)
            VStack(alignment: .leading, spacing: 4) {
                Text("Hành động")
                    .font(.system(size: 9.2, weight: .semibold, design: .monospaced))
                    .foregroundColor(ZeroTheme.textMuted)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 5) {
                        ForEach(LiquidTabActionType.allCases) { mode in
                            let on = (act.type == mode)
                            let activeTint: Color = {
                                switch mode {
                                case .off:           return ZeroTheme.bgBtnMuted
                                case .switchPage:    return ZeroTheme.green
                                case .morphMenu:     return ZeroTheme.cyan
                                case .bottomSheet:   return ZeroTheme.cyan
                                case .dialog:        return ZeroTheme.purple
                                case .sideDrawer:    return ZeroTheme.cyan
                                case .popoverMenu:   return ZeroTheme.amber
                                case .loadingFlow:   return ZeroTheme.green
                                case .topBanner:     return ZeroTheme.amber
                                case .toggleVisible: return ZeroTheme.cyan
                                case .triggerExpand: return ZeroTheme.green
                                case .counterPlus:   return ZeroTheme.pink
                                case .copyText:      return ZeroTheme.cyan
                                case .shakeError:    return ZeroTheme.red
                                }
                            }()
                            let fg: Color = (mode == .off || mode == .dialog || mode == .shakeError) ? ZeroTheme.textWhite : ZeroTheme.bgOuter

                            Button(action: {
                                StudioHaptics.selection()
                                store.updateLiquidTabAction(barId: sel.id, tabIndex: safeIdx) { cfg in
                                    cfg.type = mode
                                    if mode == .bottomSheet {
                                        cfg.effect = .slideUp
                                    } else if mode == .sideDrawer {
                                        cfg.effect = .slideLeft
                                    } else if mode == .dialog || mode == .popoverMenu || mode == .morphMenu {
                                        cfg.effect = .blurZoom
                                    }
                                }
                            }) {
                                Text(mode.title)
                                    .font(.system(size: 9.3, weight: on ? .bold : .medium, design: .monospaced))
                                    .foregroundColor(on ? fg : ZeroTheme.textPrimary)
                                    .padding(.horizontal, 10.5).frame(height: 28)
                                    .background(on ? activeTint : ZeroTheme.bgInput)
                                    .clipShape(Capsule())
                                    .overlay(Capsule().stroke(on ? (mode == .off ? ZeroTheme.borderInner : activeTint) : ZeroTheme.hairline, lineWidth: 0.85))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            // Row 4: Context controls (10 Transitions + Vào sửa, OR text input, OR target picker, OR counter test)
            if act.type.ownsPage {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(act.type == .morphMenu ? "Hiệu ứng mục bên trong" : "Hiệu ứng")
                            .font(.system(size: 9.2, weight: .semibold, design: .monospaced))
                            .foregroundColor(ZeroTheme.textMuted)
                        Spacer()
                        if act.type.supportsTransparentShell {
                            toggleChip("Không vỏ hộp", active: act.hideOverlayShell, color: ZeroTheme.green) {
                                store.updateLiquidTabAction(barId: sel.id, tabIndex: safeIdx) { $0.hideOverlayShell.toggle() }
                            }
                        }
                    }

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 5) {
                            ForEach(StudioPageEffect.allCases) { eff in
                                let on = (act.effect == eff)
                                Button(action: {
                                    StudioHaptics.selection()
                                    store.updateLiquidTabAction(barId: sel.id, tabIndex: safeIdx) { $0.effect = eff }
                                }) {
                                    Text(eff.title)
                                        .font(.system(size: 9.1, weight: on ? .bold : .medium, design: .monospaced))
                                        .foregroundColor(on ? ZeroTheme.cyan : ZeroTheme.textPrimary)
                                        .padding(.horizontal, 10).frame(height: 26)
                                        .background(on ? ZeroTheme.bgBtnPrimary : ZeroTheme.bgOuter)
                                        .clipShape(Capsule())
                                        .overlay(Capsule().stroke(on ? ZeroTheme.cyan.opacity(0.75) : ZeroTheme.hairline, lineWidth: 0.85))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }

                if act.type == .morphMenu {
                    sizeSliderRow("Rộng menu", value: sel.morphMenuWidth, range: 160...340, step: 4, tint: ZeroTheme.cyan) { v in
                        store.updatePiece(sel.id) { $0.morphMenuWidth = v }
                    }
                    sizeSliderRow("Cao menu", value: sel.morphMenuHeight, range: 120...420, step: 4, tint: ZeroTheme.green) { v in
                        store.updatePiece(sel.id) { $0.morphMenuHeight = v }
                    }
                }

                Button(action: {
                    showEditCompartment = false
                    isEditTabDrilledIn = false
                    isPanelOpen = false
                    store.enterLiquidTabContentEditor(barId: sel.id, tabIndex: safeIdx)
                }) {
                    HStack(spacing: 6) {
                        Spacer(minLength: 4)
                        Text("Vào sửa \(curItem.title)")
                            .font(.system(size: 10.4, weight: .bold, design: .monospaced))
                            .lineLimit(1)
                        Image(systemName: "arrow.right")
                            .font(.system(size: 10, weight: .bold))
                        Spacer(minLength: 4)
                    }
                    .foregroundColor(ZeroTheme.textWhite)
                    .padding(.horizontal, 12).frame(height: 33)
                    .background(ZeroTheme.bgInputActive)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(ZeroTheme.borderInner.opacity(0.65), lineWidth: 0.9))
                }
                .buttonStyle(ZeroScaleButtonStyle(scale: 0.97))

            } else if act.type.needsTextInput {
                let placeholder: String = {
                    switch act.type {
                    case .shakeError:  return "Lời báo lỗi..."
                    case .loadingFlow: return "Lời báo thành công..."
                    case .copyText:    return "Nội dung cần sao chép..."
                    default:           return "Nội dung thông báo..."
                    }
                }()
                let btnBg: Color = act.type == .shakeError ? ZeroTheme.red : (act.type == .loadingFlow ? ZeroTheme.green : ZeroTheme.amber)
                let btnFg: Color = act.type == .shakeError ? ZeroTheme.textWhite : ZeroTheme.bgOuter

                HStack(spacing: 6) {
                    TextField(placeholder, text: Binding(
                        get: { act.message },
                        set: { v in store.updateLiquidTabAction(barId: sel.id, tabIndex: safeIdx) { $0.message = v } }
                    ))
                    .font(.system(size: 11.2, weight: .semibold, design: .monospaced))
                    .foregroundColor(ZeroTheme.textWhite)
                    .padding(.horizontal, 9).frame(height: 32)
                    .background(ZeroTheme.bgInputActive)
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

                    Button(action: {
                        store.triggerLiquidTabAction(barId: sel.id, tabIndex: safeIdx)
                    }) {
                        Text("Thử")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundColor(btnFg)
                            .padding(.horizontal, 12).frame(height: 32)
                            .background(btnBg)
                            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                    }
                    .buttonStyle(ZeroScaleButtonStyle(scale: 0.95))
                }

            } else if act.type == .counterPlus {
                let curCnt = store.liveTabCounters["\(sel.id)_\(safeIdx)"] ?? 0
                HStack(spacing: 6) {
                    Button(action: {
                        store.triggerLiquidTabAction(barId: sel.id, tabIndex: safeIdx)
                    }) {
                        Text("Thử +1 (Hiện tại: \(curCnt))")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundColor(ZeroTheme.bgOuter)
                            .frame(maxWidth: .infinity).frame(height: 31)
                            .background(ZeroTheme.pink)
                            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                    }
                    .buttonStyle(ZeroScaleButtonStyle(scale: 0.96))

                    if curCnt > 0 {
                        Button(action: {
                            store.resetTabCounter(barId: sel.id, tabIndex: safeIdx)
                        }) {
                            Text("Về 0")
                                .font(.system(size: 9.8, weight: .bold, design: .monospaced))
                                .foregroundColor(ZeroTheme.textPrimary)
                                .padding(.horizontal, 12).frame(height: 31)
                                .background(ZeroTheme.bgInput)
                                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(ZeroTheme.hairline, lineWidth: 0.85))
                        }
                        .buttonStyle(.plain)
                    }
                }

            } else if act.type.targetsPiece {
                let targets = store.targetablePiecesForTabAction(excluding: sel.id)
                if targets.isEmpty {
                    Text("Thêm 1 khung khác lên màn hình để chọn đích.")
                        .font(.system(size: 9.3, design: .monospaced))
                        .foregroundColor(ZeroTheme.textMuted)
                } else {
                    HStack(spacing: 5) {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 5) {
                                ForEach(targets) { t in
                                    let on = (act.targetId == t.id)
                                    Button(action: {
                                        StudioHaptics.selection()
                                        store.updateLiquidTabAction(barId: sel.id, tabIndex: safeIdx) { $0.targetId = t.id }
                                    }) {
                                        HStack(spacing: 4) {
                                            Circle().fill(t.effectiveAccentColor).frame(width: 6.5, height: 6.5)
                                            Text(store.pieceDisplayName(t))
                                                .font(.system(size: 9.2, weight: on ? .bold : .medium, design: .monospaced))
                                                .lineLimit(1)
                                        }
                                        .foregroundColor(on ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                                        .padding(.horizontal, 9).frame(height: 27)
                                        .background(on ? ZeroTheme.cyan : ZeroTheme.bgOuter)
                                        .clipShape(Capsule())
                                        .overlay(Capsule().stroke(on ? ZeroTheme.cyan : ZeroTheme.hairline, lineWidth: 0.85))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        if !act.targetId.isEmpty {
                            Button(action: {
                                store.triggerLiquidTabAction(barId: sel.id, tabIndex: safeIdx)
                            }) {
                                Text("Thử")
                                    .font(.system(size: 9.4, weight: .bold, design: .monospaced))
                                    .foregroundColor(ZeroTheme.bgOuter)
                                    .padding(.horizontal, 9).frame(height: 27)
                                    .background(ZeroTheme.green)
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            // Row 5: Collapsible "Kính lỏng" toggle row
            Button(action: {
                StudioHaptics.selection()
                withAnimation(.spring(response: 0.26, dampingFraction: 0.84)) {
                    showLiquidGlassSettings.toggle()
                }
            }) {
                HStack(spacing: 6) {
                    Text("Kính lỏng · \(tabCount) nút · Phồng \(Int((sel.liquidStretch * 100).rounded()))%")
                        .font(.system(size: 9.6, weight: .semibold, design: .monospaced))
                        .foregroundColor(ZeroTheme.textPrimary)
                        .lineLimit(1)
                    Spacer()
                    Image(systemName: showLiquidGlassSettings ? "chevron.up" : "chevron.down")
                        .font(.system(size: 9.2, weight: .bold))
                        .foregroundColor(ZeroTheme.textMuted)
                }
                .padding(.horizontal, 11).frame(height: 31)
                .background(ZeroTheme.bgOuter)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(ZeroTheme.hairline, lineWidth: 0.85))
            }
            .buttonStyle(.plain)

            if showLiquidGlassSettings {
                VStack(alignment: .leading, spacing: 7) {
                    HStack(spacing: 5) {
                        HStack(spacing: 4) {
                            Button(action: { store.setLiquidTabCount(id: sel.id, count: tabCount - 1) }) {
                                Image(systemName: "minus")
                                    .font(.system(size: 9.5, weight: .bold))
                                    .foregroundColor(tabCount > 2 ? ZeroTheme.textWhite : ZeroTheme.textMuted)
                                    .frame(width: 24, height: 24)
                                    .background(ZeroTheme.bgInput)
                                    .clipShape(Circle())
                            }
                            .buttonStyle(.plain)
                            .disabled(tabCount <= 2)

                            Text("\(tabCount) nút")
                                .font(.system(size: 9.6, weight: .bold, design: .monospaced))
                                .foregroundColor(ZeroTheme.cyan)
                                .frame(minWidth: 38)

                            Button(action: { store.setLiquidTabCount(id: sel.id, count: tabCount + 1) }) {
                                Image(systemName: "plus")
                                    .font(.system(size: 9.5, weight: .bold))
                                    .foregroundColor(tabCount < 5 ? ZeroTheme.textWhite : ZeroTheme.textMuted)
                                    .frame(width: 24, height: 24)
                                    .background(ZeroTheme.bgInput)
                                    .clipShape(Circle())
                            }
                            .buttonStyle(.plain)
                            .disabled(tabCount >= 5)
                        }
                        .padding(.horizontal, 4).frame(height: 28)
                        .background(ZeroTheme.bgOuter)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(ZeroTheme.hairline, lineWidth: 0.85))

                        toggleChip(sel.liquidShowLabels ? "Hiện chữ" : "Chỉ icon", active: sel.liquidShowLabels, color: ZeroTheme.cyan) {
                            store.updatePiece(sel.id) { $0.liquidShowLabels.toggle() }
                        }

                        if tabCount >= 3 {
                            toggleChip("Nút tròn", active: sel.liquidDetachedRight, color: ZeroTheme.green) {
                                store.updatePiece(sel.id) { $0.liquidDetachedRight.toggle() }
                            }
                        }
                        Spacer(minLength: 0)
                    }

                    sizeSliderRow("Độ phồng", value: sel.liquidStretch * 100.0, range: 20...100, step: 2, tint: ZeroTheme.green) { v in
                        store.updatePiece(sel.id) { $0.liquidStretch = v / 100.0 }
                    }
                    sizeSliderRow("Độ nảy", value: sel.liquidBounce * 100.0, range: 20...100, step: 2, tint: ZeroTheme.cyan) { v in
                        store.updatePiece(sel.id) { $0.liquidBounce = v / 100.0 }
                    }
                    sizeSliderRow("Tối kính", value: sel.liquidDarkness * 100.0, range: 0...100, step: 2, tint: ZeroTheme.amber) { v in
                        store.updatePiece(sel.id) { $0.liquidDarkness = v / 100.0 }
                    }

                    Button(action: {
                        store.triggerLiquidGlassPreviewSweep(for: sel.id)
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: "drop.fill").font(.system(size: 10, weight: .bold))
                            Text("Trượt thử kính lỏng")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                        }
                        .foregroundColor(ZeroTheme.green)
                        .frame(maxWidth: .infinity).frame(height: 30)
                        .background(ZeroTheme.badgeGreenBg)
                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(ZeroTheme.green.opacity(0.5), lineWidth: 0.9))
                    }
                    .buttonStyle(ZeroScaleButtonStyle(scale: 0.96))
                }
                .padding(.top, 2)
                .transition(.opacity)
            }
        }
    }

    private func standardTouchCompartment(_ sel: CanvasPiece) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            // Phản hồi chạm (10 hiệu ứng sống ngay tại khung/icon/chữ)
            VStack(alignment: .leading, spacing: 4) {
                Text("Phản hồi")
                    .font(.system(size: 9.2, weight: .semibold, design: .monospaced))
                    .foregroundColor(ZeroTheme.textMuted)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 5) {
                        ForEach(StudioTapFeedback.allCases) { fb in
                            let on = (sel.tapFeedback == fb)
                            Button(action: {
                                store.updatePiece(sel.id) { $0.tapFeedback = fb }
                                if fb != .none {
                                    store.fireTapFeedback(key: sel.id, feedback: fb)
                                } else {
                                    StudioHaptics.selection()
                                }
                            }) {
                                Text(fb.title)
                                    .font(.system(size: 9.2, weight: on ? .bold : .medium, design: .monospaced))
                                    .foregroundColor(on ? ZeroTheme.cyan : ZeroTheme.textPrimary)
                                    .padding(.horizontal, 10).frame(height: 27)
                                    .background(on ? ZeroTheme.bgBtnPrimary : ZeroTheme.bgOuter)
                                    .clipShape(Capsule())
                                    .overlay(Capsule().stroke(on ? ZeroTheme.cyan.opacity(0.75) : ZeroTheme.hairline, lineWidth: 0.9))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            // Hành động chạm cho khung thường
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 5) {
                    ForEach(StudioTouchMode.allCases) { mode in
                        let on = sel.touchMode == mode
                        let activeBg: Color = {
                            switch mode {
                            case .off:         return ZeroTheme.bgBtnMuted
                            case .expand:      return ZeroTheme.green
                            case .openPage:    return ZeroTheme.cyan
                            case .morphMenu:   return ZeroTheme.purple
                            case .goBack:      return ZeroTheme.amber
                            case .liquidGlass: return ZeroTheme.green
                            }
                        }()
                        let activeFg: Color = (mode == .off || mode == .morphMenu) ? ZeroTheme.textWhite : ZeroTheme.bgOuter
                        let activeStroke: Color = (mode == .off) ? ZeroTheme.borderInner : activeBg

                        Button(action: {
                            store.setTouchMode(id: sel.id, mode: mode)
                        }) {
                            Text(mode.title)
                                .font(.system(size: 9.3, weight: on ? .bold : .semibold, design: .monospaced))
                                .lineLimit(1)
                                .foregroundColor(on ? activeFg : ZeroTheme.textPrimary)
                                .padding(.horizontal, 11).frame(height: 30)
                                .background(on ? activeBg : ZeroTheme.bgInput)
                                .clipShape(Capsule())
                                .overlay(Capsule().stroke(on ? activeStroke : ZeroTheme.hairline, lineWidth: 0.9))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            switch sel.touchMode {
            case .off:
                Text("Chạm vào khung không có hiệu ứng.")
                    .font(.system(size: 9.8, design: .monospaced))
                    .foregroundColor(ZeroTheme.textMuted)

            case .expand:
                if sel.pieceType != .frame {
                    Text("Chế độ Bung khung dùng cho các Khung. Chọn 1 khung rồi bật lại nhé.")
                        .font(.system(size: 9.8, design: .monospaced))
                        .foregroundColor(ZeroTheme.amber)
                } else {
                    // 3 directions: Bung xuống · Bung lên · Phóng to
                    HStack(spacing: 5) {
                        ForEach(StudioExpandDirection.allCases) { dir in
                            let on = sel.expandDirection == dir
                            Button(action: {
                                StudioHaptics.selection()
                                store.updatePiece(sel.id) { $0.expandDirection = dir }
                            }) {
                                Text(dir.title)
                                    .font(.system(size: 9.8, weight: on ? .bold : .medium, design: .monospaced))
                                    .foregroundColor(on ? ZeroTheme.cyan : ZeroTheme.textMuted)
                                    .frame(maxWidth: .infinity).frame(height: 28)
                                    .background(on ? ZeroTheme.bgBtnPrimary : ZeroTheme.bgOuter)
                                    .clipShape(Capsule())
                                    .overlay(Capsule().stroke(on ? ZeroTheme.cyan.opacity(0.65) : ZeroTheme.hairline, lineWidth: 0.9))
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    // 3 sibling push modes: Đẩy tụt · Ép co · Đè lên
                    HStack(spacing: 5) {
                        Text("Khung khác")
                            .font(.system(size: 9.5, weight: .semibold, design: .monospaced))
                            .foregroundColor(ZeroTheme.textMuted)
                            .frame(width: 66, alignment: .leading)
                        ForEach(StudioExpandPushMode.allCases) { pm in
                            let on = sel.expandPushMode == pm
                            Button(action: {
                                StudioHaptics.selection()
                                withAnimation(.spring(response: 0.30, dampingFraction: 0.88)) {
                                    store.updatePiece(sel.id) { $0.expandPushMode = pm }
                                }
                            }) {
                                Text(pm.title)
                                    .font(.system(size: 9.5, weight: on ? .bold : .medium, design: .monospaced))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.75)
                                    .foregroundColor(on ? ZeroTheme.green : ZeroTheme.textMuted)
                                    .frame(maxWidth: .infinity).frame(height: 27)
                                    .background(on ? ZeroTheme.badgeGreenBg : ZeroTheme.bgOuter)
                                    .clipShape(Capsule())
                                    .overlay(Capsule().stroke(on ? ZeroTheme.green.opacity(0.6) : ZeroTheme.hairline, lineWidth: 0.85))
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    // Slider: Cao lúc bung
                    let minExp = sel.height + 40.0
                    let maxExp = max(minExp + 240.0, Double(store.canvasSize.height) - 100.0)
                    let clampedVal = min(maxExp, max(minExp, sel.effectiveExpandHeight))
                    sizeSliderRow("Cao bung", value: clampedVal, range: minExp...maxExp, step: 4, tint: ZeroTheme.green) { v in
                        store.updatePiece(sel.id) { $0.expandHeight = v }
                    }

                    // Direct State 1 <-> State 2 Switcher (Add / Drop directly into State 2!)
                    let isCurrentlyExpanded = store.liveExpandedIds.contains(sel.id)
                    let state2Count = store.expandChildren(of: sel.id).count
                    HStack(spacing: 6) {
                        Button(action: {
                            store.setLiveExpanded(sel.id, expanded: false)
                        }) {
                            Text("Trạng thái 1 (Gọn)")
                                .font(.system(size: 9.8, weight: !isCurrentlyExpanded ? .bold : .semibold, design: .monospaced))
                                .foregroundColor(!isCurrentlyExpanded ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                                .frame(maxWidth: .infinity).frame(height: 32)
                                .background(!isCurrentlyExpanded ? ZeroTheme.cyan : ZeroTheme.bgInput)
                                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(!isCurrentlyExpanded ? ZeroTheme.cyan : ZeroTheme.hairline, lineWidth: 0.9))
                        }
                        .buttonStyle(.plain)

                        Button(action: {
                            store.setLiveExpanded(sel.id, expanded: true)
                        }) {
                            Text(state2Count > 0 ? "Trạng thái 2 (\(state2Count))" : "Trạng thái 2 (Bung)")
                                .font(.system(size: 9.8, weight: isCurrentlyExpanded ? .bold : .semibold, design: .monospaced))
                                .foregroundColor(isCurrentlyExpanded ? ZeroTheme.bgOuter : ZeroTheme.green)
                                .frame(maxWidth: .infinity).frame(height: 32)
                                .background(isCurrentlyExpanded ? ZeroTheme.green : ZeroTheme.badgeGreenBg)
                                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(ZeroTheme.green.opacity(0.6), lineWidth: 0.9))
                        }
                        .buttonStyle(.plain)
                    }

                    if isCurrentlyExpanded {
                        HStack(spacing: 6) {
                            Text("Đang mở TT2 · Bấm + / T hoặc kéo thả vào khung sẽ dính thẳng vào TT2")
                                .font(.system(size: 8.8, design: .monospaced))
                                .foregroundColor(ZeroTheme.textMuted)
                                .lineLimit(2)
                            Spacer(minLength: 2)
                            toggleChip("Gom đồ đè", active: false, color: ZeroTheme.cyan) {
                                store.adoptOverlappingIntoExpandFrame(sel.id)
                            }
                        }
                    }
                }

            case .openPage:
                if sel.parentId == nil {
                    VStack(alignment: .leading, spacing: 7) {
                        Text("Để mở trang ngay bên trong khung (giữ yên màn ngoài), ô này cần nằm trong 1 Khung to.")
                            .font(.system(size: 9.6, design: .monospaced))
                            .foregroundColor(ZeroTheme.amber)

                        if sel.frameRole != .scrollParent {
                            Button(action: {
                                store.wrapInNewContainerAndEnableOpenPage(pieceId: sel.id)
                            }) {
                                HStack(spacing: 5) {
                                    Image(systemName: "rectangle.inset.filled")
                                        .font(.system(size: 10.5, weight: .bold))
                                    Text("Tự bọc trong Khung to & Mở trang")
                                        .font(.system(size: 10.4, weight: .bold, design: .monospaced))
                                }
                                .foregroundColor(ZeroTheme.bgOuter)
                                .frame(maxWidth: .infinity).frame(height: 32)
                                .background(ZeroTheme.cyan)
                                .clipShape(Capsule())
                            }
                            .buttonStyle(ZeroScaleButtonStyle(scale: 0.96))
                        }
                    }
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 5) {
                            ForEach(StudioPageEffect.allCases) { eff in
                                let on = sel.pageEffect == eff
                                Button(action: {
                                    StudioHaptics.selection()
                                    store.updatePiece(sel.id) { $0.pageEffect = eff }
                                }) {
                                    Text(eff.title)
                                        .font(.system(size: 9.2, weight: on ? .bold : .medium, design: .monospaced))
                                        .foregroundColor(on ? ZeroTheme.cyan : ZeroTheme.textMuted)
                                        .padding(.horizontal, 10).frame(height: 27)
                                        .background(on ? ZeroTheme.bgBtnPrimary : ZeroTheme.bgOuter)
                                        .clipShape(Capsule())
                                        .overlay(Capsule().stroke(on ? ZeroTheme.cyan.opacity(0.65) : ZeroTheme.hairline, lineWidth: 0.85))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    // Page Name + Vào sửa →
                    HStack(spacing: 6) {
                        TextField("Tên trang con...", text: Binding(
                            get: { store.pageName(for: sel.targetPageId) },
                            set: { v in store.renameInnerPage(sel.targetPageId, to: v) }
                        ))
                        .font(.system(size: 11.2, weight: .semibold, design: .monospaced))
                        .foregroundColor(ZeroTheme.textWhite)
                        .padding(.horizontal, 9).frame(height: 32)
                        .background(ZeroTheme.bgInputActive)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                        Button(action: {
                            store.openInnerPage(for: sel)
                        }) {
                            HStack(spacing: 3.5) {
                                Text("Vào sửa")
                                Image(systemName: "arrow.right").font(.system(size: 9.5, weight: .bold))
                            }
                            .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                            .foregroundColor(ZeroTheme.bgOuter)
                            .padding(.horizontal, 11).frame(height: 32)
                            .background(ZeroTheme.cyan)
                            .clipShape(Capsule())
                        }
                        .buttonStyle(ZeroScaleButtonStyle(scale: 0.94))
                    }
                }

            case .morphMenu:
                VStack(alignment: .leading, spacing: 7) {
                    Text("Chạm nút này sẽ nở phồng giọt kính thành Menu từ đúng điểm chạm & hút ngược vào nút khi đóng.")
                        .font(.system(size: 9.3, design: .monospaced))
                        .foregroundColor(ZeroTheme.textMuted)

                    sizeSliderRow("Rộng menu", value: sel.morphMenuWidth, range: 160...340, step: 4, tint: ZeroTheme.cyan) { v in
                        store.updatePiece(sel.id) { $0.morphMenuWidth = v }
                    }
                    sizeSliderRow("Cao menu", value: sel.morphMenuHeight, range: 120...420, step: 4, tint: ZeroTheme.green) { v in
                        store.updatePiece(sel.id) { $0.morphMenuHeight = v }
                    }

                    HStack(spacing: 6) {
                        Button(action: {
                            showEditCompartment = false
                            isEditTabDrilledIn = false
                            isPanelOpen = false
                            store.openMorphMenu(for: sel, isEditing: true)
                        }) {
                            HStack(spacing: 5) {
                                Text("Vào sửa Menu")
                                Image(systemName: "arrow.right").font(.system(size: 9.5, weight: .bold))
                            }
                            .font(.system(size: 10.2, weight: .bold, design: .monospaced))
                            .foregroundColor(ZeroTheme.bgOuter)
                            .frame(maxWidth: .infinity).frame(height: 32)
                            .background(ZeroTheme.cyan)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                        .buttonStyle(ZeroScaleButtonStyle(scale: 0.96))

                        Button(action: {
                            isPanelOpen = false
                            store.openMorphMenu(for: sel, isEditing: false)
                        }) {
                            Text("Thử nở")
                                .font(.system(size: 10.2, weight: .bold, design: .monospaced))
                                .foregroundColor(ZeroTheme.green)
                                .padding(.horizontal, 14).frame(height: 32)
                                .background(ZeroTheme.badgeGreenBg)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(ZeroTheme.green.opacity(0.55), lineWidth: 0.9))
                        }
                        .buttonStyle(ZeroScaleButtonStyle(scale: 0.95))
                    }
                }

            case .goBack:
                Text("Chạm vào đây khi khóa / Xem sẽ lùi về trang trước trong Khung to (hoặc vuốt mép trái khung).")
                    .font(.system(size: 9.6, design: .monospaced))
                    .foregroundColor(ZeroTheme.textMuted)

            case .liquidGlass:
                if sel.pieceType != .frame {
                    Text("Chọn Khung vỏ ngoài để bật Kính lỏng — các Icon / Chữ nằm bên trong sẽ tự nhận hiệu ứng trượt!")
                        .font(.system(size: 9.6, design: .monospaced))
                        .foregroundColor(ZeroTheme.amber)
                } else {
                    if sel.frameKind == .liquidTabBar {
                        let tabCount = sel.liquidTabItems.count
                        HStack(spacing: 5) {
                            HStack(spacing: 4) {
                                Button(action: { store.setLiquidTabCount(id: sel.id, count: tabCount - 1) }) {
                                    Image(systemName: "minus")
                                        .font(.system(size: 9.5, weight: .bold))
                                        .foregroundColor(tabCount > 2 ? ZeroTheme.textWhite : ZeroTheme.textMuted)
                                        .frame(width: 24, height: 24)
                                        .background(ZeroTheme.bgInput)
                                        .clipShape(Circle())
                                }
                                .buttonStyle(.plain)
                                .disabled(tabCount <= 2)

                                Text("\(tabCount) nút")
                                    .font(.system(size: 9.6, weight: .bold, design: .monospaced))
                                    .foregroundColor(ZeroTheme.cyan)
                                    .frame(minWidth: 38)

                                Button(action: { store.setLiquidTabCount(id: sel.id, count: tabCount + 1) }) {
                                    Image(systemName: "plus")
                                        .font(.system(size: 9.5, weight: .bold))
                                        .foregroundColor(tabCount < 5 ? ZeroTheme.textWhite : ZeroTheme.textMuted)
                                        .frame(width: 24, height: 24)
                                        .background(ZeroTheme.bgInput)
                                        .clipShape(Circle())
                                }
                                .buttonStyle(.plain)
                                .disabled(tabCount >= 5)
                            }
                            .padding(.horizontal, 4).frame(height: 28)
                            .background(ZeroTheme.bgOuter)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(ZeroTheme.hairline, lineWidth: 0.85))

                            toggleChip(sel.liquidShowLabels ? "Hiện chữ" : "Chỉ icon", active: sel.liquidShowLabels, color: ZeroTheme.cyan) {
                                store.updatePiece(sel.id) { $0.liquidShowLabels.toggle() }
                            }

                            if tabCount >= 3 {
                                toggleChip("Nút tròn", active: sel.liquidDetachedRight, color: ZeroTheme.green) {
                                    store.updatePiece(sel.id) { $0.liquidDetachedRight.toggle() }
                                }
                            }
                            Spacer(minLength: 0)
                        }
                    } else {
                        let innerCount = store.liquidShellItems(for: sel).count
                        HStack(spacing: 6) {
                            Text(innerCount > 0 ? "Vỏ tự ghép · \(innerCount) mục" : "Thả Icon / Chữ vào khung này")
                                .font(.system(size: 9.4, weight: .semibold, design: .monospaced))
                                .foregroundColor(innerCount > 0 ? ZeroTheme.cyan : ZeroTheme.textMuted)
                                .lineLimit(1)
                            Spacer()
                            Button(action: {
                                store.distributeLiquidItemsHorizontally(in: sel.id)
                            }) {
                                HStack(spacing: 4) {
                                    Image(systemName: "align.horizontal.center.fill").font(.system(size: 9.5, weight: .bold))
                                    Text("Căn đều ngang")
                                        .font(.system(size: 9.4, weight: .bold, design: .monospaced))
                                }
                                .foregroundColor(ZeroTheme.bgOuter)
                                .padding(.horizontal, 10).frame(height: 27)
                                .background(ZeroTheme.cyan)
                                .clipShape(Capsule())
                            }
                            .buttonStyle(ZeroScaleButtonStyle(scale: 0.94))
                        }
                    }

                    sizeSliderRow("Độ phồng", value: sel.liquidStretch * 100.0, range: 20...100, step: 2, tint: ZeroTheme.green) { v in
                        store.updatePiece(sel.id) { $0.liquidStretch = v / 100.0 }
                    }
                    sizeSliderRow("Độ nảy", value: sel.liquidBounce * 100.0, range: 20...100, step: 2, tint: ZeroTheme.cyan) { v in
                        store.updatePiece(sel.id) { $0.liquidBounce = v / 100.0 }
                    }
                    sizeSliderRow("Tối kính", value: sel.liquidDarkness * 100.0, range: 0...100, step: 2, tint: ZeroTheme.amber) { v in
                        store.updatePiece(sel.id) { $0.liquidDarkness = v / 100.0 }
                    }

                    Button(action: {
                        store.triggerLiquidGlassPreviewSweep(for: sel.id)
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: "drop.fill").font(.system(size: 10.5, weight: .bold))
                            Text("Trượt thử kính lỏng · Haptic tạch tạch")
                                .font(.system(size: 10.2, weight: .bold, design: .monospaced))
                        }
                        .foregroundColor(ZeroTheme.green)
                        .frame(maxWidth: .infinity).frame(height: 33)
                        .background(ZeroTheme.badgeGreenBg)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(ZeroTheme.green.opacity(0.55), lineWidth: 1))
                    }
                    .buttonStyle(ZeroScaleButtonStyle(scale: 0.96))
                }
            }
        }
    }

    // MARK: - Fullscreen Exit Orb

    private func fullscreenExitOrb(geo: GeometryProxy) -> some View {
        let curPos = fullscreenOrbPos ?? CGPoint(x: geo.size.width - 28, y: max(96, min(geo.size.height - 96, geo.size.height * 0.78)))
        return ZStack {
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .fill(ZeroTheme.bgInner.opacity(isDraggingFullscreenOrb ? 0.95 : 0.82))
                .frame(width: 42, height: 42)
                .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous).stroke(ZeroTheme.borderInner.opacity(0.65), lineWidth: 1))
            Image(systemName: "pencil")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(ZeroTheme.textWhite)
        }
        .position(curPos)
        .gesture(
            DragGesture(minimumDistance: 0, coordinateSpace: .named("studio_main_canvas"))
                .onChanged { val in
                    let dist = hypot(val.translation.width, val.translation.height)
                    if dist > 5 || isDraggingFullscreenOrb {
                        isDraggingFullscreenOrb = true
                        let nx = max(26, min(geo.size.width - 26, val.location.x))
                        let ny = max(72, min(geo.size.height - 72, val.location.y))
                        fullscreenOrbPos = CGPoint(x: nx, y: ny)
                    }
                }
                .onEnded { val in
                    if isDraggingFullscreenOrb {
                        let snapX: CGFloat = (val.location.x < geo.size.width / 2.0) ? 28 : (geo.size.width - 28)
                        let snapY = max(72, min(geo.size.height - 72, val.location.y))
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            fullscreenOrbPos = CGPoint(x: snapX, y: snapY)
                            isDraggingFullscreenOrb = false
                        }
                    } else {
                        StudioHaptics.light()
                        withAnimation(.easeInOut(duration: 0.18)) {
                            store.isFullscreenPreview = false
                        }
                    }
                }
        )
        .zIndex(3000)
    }

    // MARK: - Small UI Helpers

    private func microBtn(_ icon: String, tint: Color = ZeroTheme.textPrimary, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(tint)
                .frame(width: 27, height: 27)
                .background(ZeroTheme.bgInput)
                .clipShape(Circle())
        }
        .buttonStyle(ZeroScaleButtonStyle())
    }

    private func toggleChip(_ title: String, active: Bool, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: {
            StudioHaptics.selection()
            action()
        }) {
            Text(title)
                .font(.system(size: 9.8, weight: active ? .bold : .semibold, design: .monospaced))
                .foregroundColor(active ? ZeroTheme.bgOuter : ZeroTheme.textPrimary)
                .padding(.horizontal, 10).frame(height: 27)
                .background(active ? color : ZeroTheme.bgInput)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(active ? color : ZeroTheme.hairline, lineWidth: 0.85))
        }
        .buttonStyle(.plain)
    }

    private func sizeSliderRow(_ label: String, value: Double, range: ClosedRange<Double>, step: Double = 2, tint: Color, onChange: @escaping (Double) -> Void) -> some View {
        HStack(spacing: 8) {
            Text(label)
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .foregroundColor(ZeroTheme.textMuted)
                .frame(width: 54, alignment: .leading)
            Slider(value: Binding(get: { value }, set: onChange), in: range, step: step).tint(tint)
            Text("\(Int(value))")
                .font(.system(size: 10, design: .monospaced))
                .monospacedDigit()
                .foregroundColor(tint)
                .frame(width: 30, alignment: .trailing)
        }
    }

}

// MARK: - 120Hz Custom Gradient Color & Brightness Slider (Zero Native ColorPicker Lag!)

private struct StudioGradientSlider: View {
    @Binding var value: Double
    let gradientColors: [Color]
    let thumbColor: Color

    var body: some View {
        GeometryReader { geo in
            let w = max(1, geo.size.width)
            let knobSize: CGFloat = 22
            let travel = max(1, w - knobSize)
            let clamped = max(0.0, min(1.0, value))
            let knobX = (knobSize / 2.0) + CGFloat(clamped) * travel

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: gradientColors,
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(height: 10)
                    .overlay(Capsule().stroke(Color.white.opacity(0.14), lineWidth: 0.7))

                Circle()
                    .fill(thumbColor)
                    .frame(width: knobSize, height: knobSize)
                    .overlay(Circle().stroke(Color.white, lineWidth: 2.5))
                    .shadow(color: thumbColor.opacity(0.65), radius: 5)
                    .position(x: knobX, y: geo.size.height / 2.0)
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { val in
                        let norm = Double((val.location.x - knobSize / 2.0) / travel)
                        value = max(0.0, min(1.0, norm))
                    }
            )
        }
        .frame(height: 24)
    }
}


// MARK: - Kiểu 1: Custom Shell Liquid Glass Overlay (Unclipped 3D Swell · Velocity Jelly · Rubber-Band!)

private struct CustomLiquidGlassShellOverlay: View {
    let shell: CanvasPiece
    let width: CGFloat
    let height: CGFloat
    let cornerRadius: CGFloat
    let isLive: Bool
    var onlyGestureLayer: Bool = false
    @Binding var isDragging: Bool
    @Binding var liveDragX: CGFloat?
    @Binding var hoverIndex: Int?
    @ObservedObject var store: CanvasStore

    @State private var lastDragX: CGFloat? = nil
    @State private var dragVelocityX: CGFloat = 0
    @State private var edgeRubberX: CGFloat = 0

    private var isGlassSwollen: Bool {
        isDragging || store.liveLiquidPulseIds.contains(shell.id)
    }

    private var springAnim: Animation {
        let b = max(0.2, min(1.0, shell.liquidBounce))
        return .spring(response: max(0.22, 0.38 - b * 0.12), dampingFraction: max(0.50, 0.86 - b * 0.32))
    }

    private func slotCentersAndWidths(items: [CanvasPiece]) -> [(cx: CGFloat, w: CGFloat)] {
        let padX: CGFloat = 6
        let usableW = max(24, width - padX * 2)
        if items.isEmpty {
            let count = 4
            let sw = usableW / CGFloat(count)
            return (0..<count).map { i in
                (padX + (CGFloat(i) + 0.5) * sw, max(36, sw - 4))
            }
        }
        let shellLeft = shell.x - shell.width / 2.0
        let avgSlot = usableW / CGFloat(max(1, items.count))
        return items.map { item in
            let localX: CGFloat = (item.parentId == shell.id)
                ? CGFloat(item.x)
                : CGFloat(item.x - shellLeft)
            let targetW = max(44, min(avgSlot - 2, max(CGFloat(item.width) + 22, avgSlot * 0.88)))
            let cx = max(padX + targetW / 2.0, min(width - padX - targetW / 2.0, localX))
            return (cx, targetW)
        }
    }

    private func nearestSlotIndex(for x: CGFloat, slots: [(cx: CGFloat, w: CGFloat)]) -> Int {
        guard !slots.isEmpty else { return 0 }
        var bestIdx = 0
        var bestDist = CGFloat.greatestFiniteMagnitude
        for (i, s) in slots.enumerated() {
            let d = abs(s.cx - x)
            if d < bestDist {
                bestDist = d
                bestIdx = i
            }
        }
        return bestIdx
    }

    var body: some View {
        let items = store.liquidShellItems(for: shell)
        let slots = slotCentersAndWidths(items: items)
        let selectedIdx = max(0, min(slots.count - 1, hoverIndex ?? (store.liveChipIndex[shell.id] ?? 0)))
        let activeSlot = slots[selectedIdx]
        let pillH = max(24, height - 10)
        let padX: CGFloat = 5
        let minCenter = padX + activeSlot.w / 2.0
        let maxCenter = max(minCenter, width - padX - activeSlot.w / 2.0)
        let dropletX = liveDragX.map { max(minCenter - 8, min(maxCenter + 8, $0)) } ?? activeSlot.cx
        let shape = StudioCornerRoundedShape(radius: min(cornerRadius, height / 2.0), corners: shell.edgeDock.uiRectCorners)

        ZStack {
            if !onlyGestureLayer {
                // Only the dark glass tint is clipped to the shell; the 3D droplet overflows cleanly!
                shape
                    .fill(
                        Color(red: 10/255, green: 13/255, blue: 19/255)
                            .opacity(shell.useCustomFill ? 0.0 : max(0.0, (shell.liquidDarkness - 0.5) * 0.55))
                    )
                    .clipShape(shape)
                    .allowsHitTesting(false)

                LiquidGlassDropletView(
                    width: activeSlot.w,
                    height: pillH,
                    cornerRadius: max(10, min(cornerRadius, height / 2.0) - 4),
                    accent: shell.effectiveAccentColor,
                    darkness: shell.liquidDarkness,
                    isTouching: isGlassSwollen,
                    stretch: shell.liquidStretch,
                    velocityX: dragVelocityX
                )
                .position(x: dropletX, y: height / 2.0)
                .animation(isDragging ? .interactiveSpring(response: 0.14, dampingFraction: 0.76) : springAnim, value: dropletX)
                .animation(springAnim, value: isGlassSwollen)
                .allowsHitTesting(false)
            }

            if isLive {
                Color.clear
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 0, coordinateSpace: .local)
                            .onChanged { val in
                                let lx = val.location.x
                                if !isDragging {
                                    isDragging = true
                                    lastDragX = lx
                                    dragVelocityX = 0
                                } else if let prev = lastDragX {
                                    let rawV = lx - prev
                                    dragVelocityX = dragVelocityX * 0.55 + rawV * 0.45
                                    lastDragX = lx
                                }

                                let effectiveX: CGFloat
                                if lx < minCenter {
                                    let excess = minCenter - lx
                                    let damped = -11.0 * (1.0 - exp(-excess / 75.0))
                                    edgeRubberX = damped
                                    effectiveX = minCenter + damped * 0.55
                                } else if lx > maxCenter {
                                    let excess = lx - maxCenter
                                    let damped = 11.0 * (1.0 - exp(-excess / 75.0))
                                    edgeRubberX = damped
                                    effectiveX = maxCenter + damped * 0.55
                                } else {
                                    edgeRubberX = 0
                                    effectiveX = lx
                                }
                                liveDragX = effectiveX
                                store.liveLiquidLensX[shell.id] = effectiveX
                                store.liveLiquidLensRadius[shell.id] = max(36.0, activeSlot.w * 0.78)

                                let idx = nearestSlotIndex(for: lx, slots: slots)
                                if (hoverIndex ?? (store.liveChipIndex[shell.id] ?? 0)) != idx {
                                    hoverIndex = idx
                                    StudioHaptics.selection()
                                    withAnimation(springAnim) {
                                        store.liveChipIndex[shell.id] = idx
                                    }
                                }
                            }
                            .onEnded { val in
                                let idx = nearestSlotIndex(for: val.location.x, slots: slots)
                                let prev = store.liveChipIndex[shell.id] ?? 0
                                if prev != idx {
                                    StudioHaptics.selection()
                                    withAnimation(springAnim) {
                                        store.liveChipIndex[shell.id] = idx
                                    }
                                }
                                store.liveLiquidLensX.removeValue(forKey: shell.id)
                                store.liveLiquidLensRadius.removeValue(forKey: shell.id)
                                withAnimation(springAnim) {
                                    isDragging = false
                                    liveDragX = nil
                                    lastDragX = nil
                                    dragVelocityX = 0
                                    edgeRubberX = 0
                                    hoverIndex = nil
                                }
                                if idx < items.count {
                                    let hit = items[idx]
                                    if hit.touchMode == .openPage || hit.touchMode == .goBack || hit.touchMode == .expand {
                                        store.handleLiveTap(on: hit)
                                    }
                                }
                            }
                    )
            }
        }
        .frame(width: width, height: height)
        .offset(x: edgeRubberX * 0.35)
        .animation(isDragging ? .interactiveSpring(response: 0.16, dampingFraction: 0.80) : springAnim, value: edgeRubberX)
    }
}


// MARK: - Interactive Overlay Stage (Morph Menu Từ Đúng Nút · Lướt Nối Đuôi Bậc Thang · Không Vỏ Hộp!)

private struct StudioTabOverlayStageView: View {
    let ov: StudioTabOverlay
    let canvasSize: CGSize
    let isCanvasLocked: Bool
    let highlightedSlotId: String?
    @Binding var showEditCompartment: Bool
    @ObservedObject var store: CanvasStore

    @State private var isPresented: Bool = false
    @State private var isDismissing: Bool = false

    private var isEditingMode: Bool {
        ov.isEditing && !store.isFullscreenPreview
    }

    private var hideShellVisual: Bool {
        ov.hideShell && !isEditingMode && ov.kind != .morphMenu
    }

    private var boxSize: CGSize {
        store.overlayBoxSize(for: ov)
    }

    private var morphTargetCenter: CGPoint {
        let bw = boxSize.width
        let bh = boxSize.height
        let anc = ov.anchorPoint ?? CGPoint(x: canvasSize.width / 2.0, y: canvasSize.height * 0.48)

        let desiredX: CGFloat
        if anc.x > canvasSize.width * 0.62 {
            desiredX = anc.x + ov.sourceSize.width / 2.0 - bw / 2.0
        } else if anc.x < canvasSize.width * 0.38 {
            desiredX = anc.x - ov.sourceSize.width / 2.0 + bw / 2.0
        } else {
            desiredX = anc.x
        }
        let cx = max(bw / 2.0 + 12.0, min(canvasSize.width - bw / 2.0 - 12.0, desiredX))

        let desiredY: CGFloat
        if anc.y < canvasSize.height * 0.46 {
            desiredY = anc.y + ov.sourceSize.height / 2.0 + bh / 2.0 + 10.0
        } else {
            desiredY = anc.y - ov.sourceSize.height / 2.0 - bh / 2.0 - 10.0
        }
        let cy = max(bh / 2.0 + 62.0, min(canvasSize.height - bh / 2.0 - 34.0, desiredY))
        return CGPoint(x: cx, y: cy)
    }

    private func triggerAnimatedDismiss() {
        guard !isDismissing else { return }
        if !isEditingMode && (ov.kind == .morphMenu || ov.effect.isStagger) {
            isDismissing = true
            StudioHaptics.light()
            withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) {
                isPresented = false
            }
            let waitNs: UInt64 = ov.kind == .morphMenu ? 240_000_000 : 220_000_000
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: waitNs)
                if store.activeOverlay?.pageId == ov.pageId {
                    store.exitTabScope()
                }
            }
        } else {
            store.exitTabScope()
        }
    }

    var body: some View {
        let items = store.activeOverlayPieces
        let ySorted = items.sorted { $0.y < $1.y }
        let orderMap = Dictionary(uniqueKeysWithValues: ySorted.enumerated().map { ($0.element.id, $0.offset) })
        let cardTransition = makeInnerPageTransition(effect: ov.effect, isBack: false)

        if ov.kind == .morphMenu {
            morphMenuBody(items: items, orderMap: orderMap)
                .onAppear {
                    if isEditingMode {
                        isPresented = true
                    } else {
                        withAnimation(.spring(response: 0.38, dampingFraction: 0.78)) {
                            isPresented = true
                        }
                    }
                }
        } else {
            standardOverlayBody(items: items, orderMap: orderMap, cardTransition: cardTransition)
                .onAppear {
                    if isEditingMode || !ov.effect.isStagger {
                        isPresented = true
                    } else {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.025) {
                            isPresented = true
                        }
                    }
                }
        }
    }

    // MARK: - iOS 26 Morph Menu From Exact Button Anchor!

    private func morphMenuBody(items: [CanvasPiece], orderMap: [String: Int]) -> some View {
        let bw = boxSize.width
        let bh = boxSize.height
        let anc = ov.anchorPoint ?? CGPoint(x: canvasSize.width / 2.0, y: canvasSize.height * 0.48)
        let target = morphTargetCenter
        let startSX = max(0.14, min(0.55, ov.sourceSize.width / max(1, bw)))
        let startSY = max(0.14, min(0.55, ov.sourceSize.height / max(1, bh)))
        let curCenter = isPresented ? target : anc
        let curSX: CGFloat = isPresented ? 1.0 : startSX
        let curSY: CGFloat = isPresented ? 1.0 : startSY
        let cardR: CGFloat = isPresented ? 24.0 : 34.0
        let morphShape = RoundedRectangle(cornerRadius: cardR, style: .continuous)

        return ZStack(alignment: .topLeading) {
            Color.black.opacity(isPresented ? (isEditingMode ? 0.34 : 0.24) : 0.0)
                .ignoresSafeArea()
                .onTapGesture {
                    store.dismissKeyboard()
                    if isEditingMode && store.selectedId != nil {
                        store.selectedId = nil
                        showEditCompartment = false
                    } else {
                        triggerAnimatedDismiss()
                    }
                }
                .animation(.easeOut(duration: 0.22), value: isPresented)

            ZStack(alignment: .topLeading) {
                morphShape
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 28/255, green: 32/255, blue: 42/255).opacity(0.95),
                                Color(red: 18/255, green: 21/255, blue: 29/255).opacity(0.97)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        morphShape.strokeBorder(
                            LinearGradient(
                                colors: [
                                    isEditingMode ? ZeroTheme.green.opacity(0.75) : Color.white.opacity(0.32),
                                    Color.white.opacity(0.08),
                                    Color.white.opacity(0.16)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: isEditingMode ? 1.3 : 1.0
                        )
                    )
                    .shadow(color: Color.black.opacity(isPresented ? 0.52 : 0.15), radius: isPresented ? 24 : 6, y: isPresented ? 10 : 2)

                ZStack(alignment: .topLeading) {
                    if items.isEmpty && !store.isFullscreenPreview {
                        VStack(spacing: 5) {
                            Image(systemName: "ellipsis.circle.fill")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(ZeroTheme.cyan.opacity(0.72))
                            Text("Menu biến hình · Bấm + hoặc T thêm mục")
                                .font(.system(size: 9.4, design: .monospaced))
                                .foregroundColor(ZeroTheme.textMuted)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 12)
                        }
                        .position(x: bw / 2.0, y: bh * 0.52)
                        .allowsHitTesting(false)
                    }

                    ForEach(items) { child in
                        LiveCanvasPieceView(
                            piece: child,
                            maxContainerWidth: Double(bw) - 14.0,
                            isSelected: isEditingMode && store.selectedId == child.id,
                            isMovementLocked: !isEditingMode || isCanvasLocked || child.isLocked,
                            isFullscreen: !isEditingMode,
                            isCanvasLocked: !isEditingMode || isCanvasLocked,
                            highlightedSlotId: highlightedSlotId,
                            store: store,
                            onSelect: {
                                if isEditingMode && store.selectedId != child.id {
                                    StudioHaptics.soft()
                                    store.selectedId = child.id
                                }
                            },
                            onDragGuides: { _, _ in },
                            onCommitPosition: { nx, ny in
                                store.commitPosition(id: child.id, x: nx, y: ny)
                            }
                        )
                        .modifier(StudioStaggerItemModifier(
                            effect: ov.effect,
                            orderIndex: orderMap[child.id] ?? 0,
                            isVisible: isPresented,
                            totalCount: items.count
                        ))
                    }
                }
                .opacity(isPresented ? 1.0 : 0.0)
                .animation(.easeOut(duration: isPresented ? 0.22 : 0.12).delay(isPresented ? 0.08 : 0.0), value: isPresented)
            }
            .frame(width: bw, height: bh)
            .clipShape(morphShape)
            .overlay(alignment: .top) {
                if isEditingMode {
                    HStack(spacing: 5) {
                        Text("Menu: \(ov.title)")
                            .font(.system(size: 9.2, weight: .bold, design: .monospaced))
                            .foregroundColor(ZeroTheme.bgOuter)
                            .lineLimit(1)
                    }
                    .padding(.horizontal, 9).padding(.vertical, 3.5)
                    .background(ZeroTheme.green)
                    .clipShape(Capsule())
                    .offset(y: -14)
                    .allowsHitTesting(false)
                }
            }
            .scaleEffect(x: curSX, y: curSY, anchor: .center)
            .opacity(isPresented ? 1.0 : 0.12)
            .position(x: curCenter.x, y: curCenter.y)
            .animation(.spring(response: 0.36, dampingFraction: 0.78), value: isPresented)
        }
        .frame(width: canvasSize.width, height: canvasSize.height)
    }

    // MARK: - Standard Overlays (BottomSheet · Dialog · SideDrawer · PopoverMenu + Transparent Shell & Stagger!)

    private func standardOverlayBody(items: [CanvasPiece], orderMap: [String: Int], cardTransition: AnyTransition) -> some View {
        let box = boxSize
        let stageAlign: Alignment = {
            switch ov.kind {
            case .bottomSheet: return .bottom
            case .dialog:      return .center
            case .sideDrawer:  return .leading
            case .popoverMenu: return .bottom
            case .morphMenu:   return .center
            }
        }()
        let cardShape: StudioCornerRoundedShape = {
            switch ov.kind {
            case .bottomSheet:
                return StudioCornerRoundedShape(radius: 24, corners: [.topLeft, .topRight])
            case .sideDrawer:
                return StudioCornerRoundedShape(radius: 22, corners: [.topRight, .bottomRight])
            case .dialog, .popoverMenu, .morphMenu:
                return StudioCornerRoundedShape(radius: 20, corners: .allCorners)
            }
        }()
        let emptyIcon: String = {
            switch ov.kind {
            case .bottomSheet: return "rectangle.bottomhalf.inset.filled"
            case .dialog:      return "macwindow"
            case .sideDrawer:  return "sidebar.left"
            case .popoverMenu: return "rectangle.grid.1x2.fill"
            case .morphMenu:   return "ellipsis.circle.fill"
            }
        }()

        return ZStack(alignment: stageAlign) {
            Color.black.opacity(hideShellVisual ? (isPresented ? 0.18 : 0.0) : (ov.kind == .popoverMenu ? 0.28 : (ov.kind == .dialog ? 0.56 : 0.46)))
                .ignoresSafeArea()
                .onTapGesture {
                    store.dismissKeyboard()
                    if isEditingMode {
                        if store.selectedId != nil {
                            store.selectedId = nil
                            showEditCompartment = false
                        } else {
                            triggerAnimatedDismiss()
                        }
                    } else {
                        triggerAnimatedDismiss()
                    }
                }
                .animation(.easeOut(duration: 0.20), value: isPresented)

            ZStack(alignment: .topLeading) {
                if !hideShellVisual {
                    cardShape
                        .fill(ZeroTheme.bgInner.opacity(0.97))
                        .overlay(
                            cardShape.strokeBorder(
                                isEditingMode ? ZeroTheme.green.opacity(0.55) : ZeroTheme.borderOuter.opacity(0.85),
                                lineWidth: isEditingMode ? 1.3 : 1.0
                            )
                        )
                        .shadow(color: Color.black.opacity(0.55), radius: 22, y: ov.kind == .bottomSheet ? -6 : 10)

                    VStack(spacing: 4) {
                        if ov.kind == .bottomSheet {
                            Capsule()
                                .fill(ZeroTheme.borderInner.opacity(0.85))
                                .frame(width: 36, height: 4)
                                .padding(.top, 9)
                        }
                        HStack {
                            Text(ov.title)
                                .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                                .foregroundColor(ZeroTheme.textPrimary)
                            if ov.hideShell && isEditingMode {
                                Text("Trong suốt")
                                    .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                                    .foregroundColor(ZeroTheme.green)
                                    .padding(.horizontal, 6).padding(.vertical, 2)
                                    .background(ZeroTheme.badgeGreenBg)
                                    .clipShape(Capsule())
                            }
                            Spacer()
                            Button(action: { triggerAnimatedDismiss() }) {
                                Image(systemName: "xmark")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(ZeroTheme.textMuted)
                                    .frame(width: 24, height: 24)
                                    .background(ZeroTheme.bgInput)
                                    .clipShape(Circle())
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 14)
                        .padding(.top, ov.kind == .sideDrawer ? 54 : (ov.kind == .bottomSheet ? 2 : 12))
                        Spacer()
                    }
                    .frame(width: box.width, height: box.height)
                    .allowsHitTesting(!isEditingMode || store.selectedId == nil)
                }

                if items.isEmpty && !store.isFullscreenPreview {
                    VStack(spacing: 5) {
                        Image(systemName: emptyIcon)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(ZeroTheme.cyan.opacity(0.65))
                        Text("Bấm + hoặc T để thêm vào \(ov.title)")
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundColor(ZeroTheme.textMuted)
                    }
                    .position(x: box.width / 2.0, y: box.height * 0.54)
                    .allowsHitTesting(false)
                }

                ForEach(items) { child in
                    LiveCanvasPieceView(
                        piece: child,
                        maxContainerWidth: Double(box.width) - 16.0,
                        isSelected: isEditingMode && store.selectedId == child.id,
                        isMovementLocked: !isEditingMode || isCanvasLocked || child.isLocked,
                        isFullscreen: !isEditingMode,
                        isCanvasLocked: !isEditingMode || isCanvasLocked,
                        highlightedSlotId: highlightedSlotId,
                        store: store,
                        onSelect: {
                            if isEditingMode && store.selectedId != child.id {
                                StudioHaptics.soft()
                                store.selectedId = child.id
                            }
                        },
                        onDragGuides: { _, _ in },
                        onCommitPosition: { nx, ny in
                            store.commitPosition(id: child.id, x: nx, y: ny)
                        }
                    )
                    .modifier(StudioStaggerItemModifier(
                        effect: ov.effect,
                        orderIndex: orderMap[child.id] ?? 0,
                        isVisible: isPresented,
                        totalCount: items.count
                    ))
                }
            }
            .frame(width: box.width, height: box.height)
            .modifier(OverlayOptionalClipModifier(shouldClip: !hideShellVisual, shape: cardShape))
            .padding(.bottom, ov.kind == .popoverMenu ? 94 : 0)
            .transition(cardTransition)
        }
        .frame(width: canvasSize.width, height: canvasSize.height)
    }
}

private struct OverlayOptionalClipModifier: ViewModifier {
    let shouldClip: Bool
    let shape: StudioCornerRoundedShape

    func body(content: Content) -> some View {
        if shouldClip {
            content.clipShape(shape)
        } else {
            content
        }
    }
}

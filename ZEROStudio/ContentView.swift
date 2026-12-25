import SwiftUI

private struct StudioScrollOffsetKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

// MARK: - Silky 120Hz Zero-Lag Draggable Piece (Edit Mode — ZERO Outer Wrapper Box!)

struct DraggableCanvasPieceView: View {
    let piece: CanvasPiece
    let theme: StudioThemePack
    let globalRadius: Double
    let globalBorder: StudioBorderStyle
    let globalSurface: StudioSurfaceStyle
    let isSelected: Bool
    let isLocked: Bool
    let onSelect: () -> Void
    let onCommitDrag: (CGSize) -> Void

    @State private var dragDelta: CGSize = .zero
    @State private var isDragging: Bool = false

    var body: some View {
        CanvasPieceBodyView(
            piece: piece,
            theme: theme,
            globalRadius: globalRadius,
            globalBorder: globalBorder,
            globalSurface: globalSurface,
            isPreviewMode: false
        )
        .opacity(piece.isHiddenByDefault ? 0.45 : 1.0)
        .scaleEffect(isDragging ? 1.04 : 1.0)
        .shadow(
            color: isDragging ? theme.accent.opacity(0.32) : (isSelected ? theme.accent.opacity(0.22) : .clear),
            radius: isDragging ? 12 : (isSelected ? 7 : 0)
        )
        .contentShape(Rectangle())
        .position(
            x: CGFloat(piece.x) + dragDelta.width,
            y: CGFloat(piece.y) + dragDelta.height
        )
        .zIndex(Double(piece.zIndex) + (isDragging ? 1000 : 0))
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { val in
                    if isLocked {
                        if !isDragging {
                            isDragging = true
                            onSelect()
                        }
                        return
                    }
                    if !isDragging {
                        isDragging = true
                        onSelect()
                    }
                    dragDelta = val.translation
                }
                .onEnded { val in
                    let finalDelta = val.translation
                    dragDelta = .zero
                    isDragging = false
                    if !isLocked && (abs(finalDelta.width) > 0.5 || abs(finalDelta.height) > 0.5) {
                        onCommitDrag(finalDelta)
                    }
                }
        )
    }
}

// MARK: - Live Tactile Interactive Piece (Full-Screen Preview Mode!)

struct InteractivePreviewPieceView: View {
    let pageId: String
    let resolvedPiece: CanvasPiece
    let rawPiece: CanvasPiece
    var yOffset: Double = 0
    @ObservedObject var store: CanvasStore

    var body: some View {
        let isSelfInteractiveControl = (rawPiece.pieceType == .frame && (rawPiece.kind == .numPadGrid || rawPiece.kind == .pinCodeRow)) && !rawPiece.isDisabled
        let isLiveControl = isSelfInteractiveControl || (rawPiece.isLiveControlFrame && rawPiece.tapAction == .none && !rawPiece.isDisabled)
        let delegatedRadio = (rawPiece.isInteractive || isLiveControl) ? nil : store.linkedRadioPiece(for: rawPiece, onPageId: pageId)
        let useButton = (rawPiece.isInteractive && !isLiveControl) || (delegatedRadio != nil)
        let blocksBackgroundTap = isLiveControl || (rawPiece.pieceType == .frame && (rawPiece.pinMode != .none || rawPiece.kind == .headerBar || rawPiece.kind == .tabBarFlush || rawPiece.kind == .dockCenterFAB || rawPiece.kind == .floatingDock))

        let pieceBody = CanvasPieceBodyView(
            piece: resolvedPiece,
            theme: store.theme,
            globalRadius: store.globalRadius,
            globalBorder: store.globalBorder,
            globalSurface: store.globalSurface,
            isPreviewMode: true,
            previewStartDate: store.previewEnteredAt,
            segmentIndex: store.previewSegmentIndex[rawPiece.id] ?? 0,
            onSelectSegment: { idx in
                StudioHaptics.selection()
                withAnimation(.easeInOut(duration: 0.16)) {
                    store.previewSegmentIndex[rawPiece.id] = idx
                }
            },
            sliderValue: store.previewSliderValue[rawPiece.id] ?? 0.54,
            onChangeSlider: { val in
                store.previewSliderValue[rawPiece.id] = val
            },
            stepperValue: store.previewStepperValue[rawPiece.id] ?? 1,
            onStepChange: { delta in
                StudioHaptics.selection()
                let cur = store.previewStepperValue[rawPiece.id] ?? 1
                store.previewStepperValue[rawPiece.id] = max(0, min(99, cur + delta))
            },
            inputText: store.previewInputText[rawPiece.id] ?? "",
            onChangeInput: { txt in
                store.previewInputText[rawPiece.id] = txt
            },
            pinCount: store.currentPinCount(pageId: pageId, pieceId: rawPiece.id),
            onTapPin: {
                store.handleNumPadKey("1", onPageId: pageId, sourcePiece: rawPiece)
            },
            onNumPadKey: { key in
                store.handleNumPadKey(key, onPageId: pageId, sourcePiece: rawPiece)
            }
        )

        let shakeCount = store.previewShakeCounts[rawPiece.id] ?? 0
        let hasErrBorder = store.previewErrorBorderIds.contains(rawPiece.id)
        let errColor = Color(studioHex: store.theme.isLight ? "#E11D48" : "#F8525E")

        Group {
            if useButton {
                Button(action: {
                    if let radioTarget = delegatedRadio {
                        store.handlePreviewTap(radioTarget, onPageId: pageId)
                    } else {
                        store.handlePreviewTap(rawPiece, onPageId: pageId)
                    }
                }) {
                    pieceBody.contentShape(Rectangle())
                }
                .buttonStyle(StudioTapScaleStyle(scale: delegatedRadio != nil ? 0.97 : 0.94))
            } else {
                pieceBody
                    .allowsHitTesting(blocksBackgroundTap)
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: resolvedPiece.effectiveRadius(global: store.globalRadius), style: .continuous)
                .stroke(errColor, lineWidth: hasErrBorder ? 1.8 : 0)
                .animation(.easeOut(duration: 0.2), value: hasErrBorder)
        )
        .modifier(StudioShakeEffect(animatableData: CGFloat(shakeCount)))
        .animation(.easeInOut(duration: 0.36), value: shakeCount)
        .position(x: CGFloat(resolvedPiece.x), y: CGFloat(resolvedPiece.y + yOffset))
        .zIndex(Double(resolvedPiece.zIndex))
    }
}

enum SelectedPopoverTab {
    case none
    case adjust
    case action
}

// MARK: - Main Minimalist Canvas Screen + Full-Screen Live Preview

struct ContentView: View {
    @StateObject private var store = CanvasStore()
    @State private var showVault: Bool = false
    @State private var showPagesSheet: Bool = false
    @State private var activePopover: SelectedPopoverTab = .none
    @State private var showClearAlert: Bool = false
    @State private var isCanvasLocked: Bool = false
    @State private var isFullScreenEdit: Bool = true
    @State private var showEditAssistiveMenu: Bool = false
    @State private var assistivePos: CGPoint? = nil
    @State private var isDraggingAssistive: Bool = false
    @State private var edgeSwipeX: CGFloat = 0
    @State private var sheetDragY: CGFloat = 0
    @State private var pullOffset: CGFloat = 0
    @State private var isRefreshing: Bool = false

    var body: some View {
        ZStack {
            store.effectiveBg.ignoresSafeArea()

            if store.isPreviewMode {
                fullScreenPreviewView
                    .transition(.opacity)
            } else {
                editModeView
                    .transition(.opacity)
            }

            // Crisp Minimal Toast (Works in both Edit & Live Preview!)
            if let toast = store.toastText {
                VStack {
                    Text(toast)
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .foregroundColor(store.theme.primaryText)
                        .padding(.horizontal, 13).padding(.vertical, 7)
                        .background(store.theme.elevated.opacity(0.95))
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(store.theme.accent.opacity(0.45), lineWidth: 0.9))
                        .shadow(color: Color.black.opacity(0.35), radius: 10, y: 4)
                        .padding(.top, store.isPreviewMode ? 14 : 54)
                    Spacer()
                }
                .allowsHitTesting(false)
                .transition(.opacity)
            }
        }
        .environment(\.colorScheme, store.theme.isLight ? .light : .dark)
        .preferredColorScheme((store.isPreviewMode || isFullScreenEdit) ? (topBleedAppearance(for: store.isPreviewMode ? store.activePreviewPage : store.currentPage).forceDarkStatusBar ? .dark : .light) : (store.theme.isLight ? .light : .dark))
        .sheet(isPresented: $showVault) {
            VaultSheet(store: store)
        }
        .sheet(isPresented: $showPagesSheet) {
            PagesSheet(store: store)
        }
        .confirmationDialog("Xóa khung trên màn hình?", isPresented: $showClearAlert, titleVisibility: .visible) {
            Button("Xóa sạch trang hiện tại", role: .destructive) { store.clearCurrentPage() }
            if store.pages.count > 1 {
                Button("Xóa toàn bộ dự án (\(store.pages.count) trang)", role: .destructive) { store.clearAllPages() }
            }
            Button("Hủy", role: .cancel) {}
        }
    }

    // =========================================================================
    // MARK: - FULL-SCREEN LIVE INTERACTIVE PREVIEW MODE ("Xem")
    // =========================================================================

    private var activePreviewTransition: AnyTransition {
        switch store.previewNavDirection {
        case .push:
            return .asymmetric(
                insertion: .move(edge: .trailing),
                removal: .opacity.combined(with: .offset(x: -56))
            )
        case .pop:
            return .asymmetric(
                insertion: .opacity.combined(with: .offset(x: -56)),
                removal: .move(edge: .trailing)
            )
        case .tab:
            return .opacity
        }
    }

    private func triggerPullRefresh() {
        guard !isRefreshing else { return }
        StudioHaptics.medium()
        withAnimation(.easeOut(duration: 0.18)) {
            isRefreshing = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) {
            StudioHaptics.soft()
            withAnimation(.spring(response: 0.30, dampingFraction: 0.82)) {
                isRefreshing = false
            }
        }
    }

    private func topBleedAppearance(for page: StudioPage) -> (color: Color, forceDarkStatusBar: Bool, useSunkenOverscroll: Bool) {
        let hasCustomBg = !store.customBgHex.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        if hasCustomBg || page.pieces.isEmpty {
            return (store.effectiveBg, !store.theme.isLight, false)
        }
        let hasTopHeader = page.pieces.contains { p in
            p.pinMode == .top && p.pieceType == .frame && p.kind == .headerBar
        }
        if page.topSafeAreaAccent && hasTopHeader {
            return (store.theme.headerTopColor, true, false)
        }
        let hasCinemaLiveStage = page.pieces.contains { p in
            p.pieceType == .frame && p.kind == .tallContainer && p.customRadius == 0 && p.customBorder == .none && p.customSurface == .sunken
        }
        if hasCinemaLiveStage {
            return (Color(studioHex: "#151926"), true, false)
        }
        let hasTopFullSunken = page.pieces.contains { p in
            p.pieceType == .frame && (p.kind == .mapCanvas || p.kind == .media16x9) && (p.y - p.height / 2.0) <= 4.0 && p.width >= 300
        }
        if hasTopFullSunken {
            return (store.theme.sunken, !store.theme.isLight, true)
        }
        return (store.effectiveBg, !store.theme.isLight, false)
    }

    @ViewBuilder
    private func renderedScreenCanvas(page: StudioPage, geo: GeometryProxy, isInteractivePage: Bool) -> some View {
        let topBleedInfo = topBleedAppearance(for: page)
        let topBleedColor = topBleedInfo.color
        let allSorted = page.pieces.sorted { $0.zIndex < $1.zIndex }
        let normalPieces = allSorted.filter { $0.pinMode == .none }
        let pinnedPieces = allSorted.filter { $0.pinMode != .none }
        let dockCut: CGFloat = page.bottomSafeAreaSurface ? 53 : 0
        let scrollViewportH = max(200, geo.size.height - dockCut)
        let isScrollable = page.contentHeight > 0
        let resolvedContentH = max(CGFloat(page.contentHeight), scrollViewportH + 2)
        let bottomShift = (page.builtHeight > 100) ? (Double(geo.size.height) - page.builtHeight) : 0.0
        let pinnedHeaderBottom = pinnedPieces
            .filter { $0.pinMode == .top && $0.pieceType == .frame && $0.kind == .headerBar }
            .map { $0.y + $0.height / 2.0 }
            .max() ?? (page.topSafeAreaAccent ? 54.0 : 0.0)

        ZStack(alignment: .topLeading) {
            store.theme.bg

            if isScrollable {
                ScrollView(.vertical, showsIndicators: false) {
                    ZStack(alignment: .topLeading) {
                        if isInteractivePage {
                            GeometryReader { proxy in
                                Color.clear.preference(
                                    key: StudioScrollOffsetKey.self,
                                    value: proxy.frame(in: .named("studio_preview_scroll")).minY
                                )
                            }
                            .frame(height: 0)
                        }

                        if page.topOverscrollAccent || topBleedInfo.useSunkenOverscroll {
                            Rectangle()
                                .fill(topBleedColor)
                                .frame(width: geo.size.width, height: 520)
                                .position(x: geo.size.width / 2.0, y: -200)
                                .allowsHitTesting(false)
                        }

                        previewBodyLayer(
                            pieces: normalPieces,
                            pageId: page.id,
                            canvasWidth: geo.size.width,
                            canvasHeight: resolvedContentH
                        )
                    }
                    .frame(width: geo.size.width, height: resolvedContentH)
                }
                .coordinateSpace(name: "studio_preview_scroll")
                .onPreferenceChange(StudioScrollOffsetKey.self) { val in
                    guard isInteractivePage else { return }
                    pullOffset = max(0, val)
                    if val > 58 && !isRefreshing {
                        triggerPullRefresh()
                    }
                }
                .frame(width: geo.size.width, height: scrollViewportH)
                .clipped()

                if isInteractivePage && (pullOffset > 14 || isRefreshing) {
                    let progress = min(1.0, Double(max(0, pullOffset - 14)) / 42.0)
                    let spinnerColor: Color = page.topOverscrollAccent ? .white : store.theme.accent
                    let spinnerY: CGFloat = page.topOverscrollAccent ? 60 : (pinnedHeaderBottom > 0 ? CGFloat(pinnedHeaderBottom) + 8 : 20)
                    HStack {
                        Spacer()
                        Group {
                            if isRefreshing {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: spinnerColor))
                                    .scaleEffect(0.88)
                            } else {
                                Image(systemName: "arrow.clockwise")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(spinnerColor)
                                    .rotationEffect(.degrees(Double(pullOffset) * 3.6))
                                    .scaleEffect(0.70 + 0.30 * progress)
                            }
                        }
                        .frame(width: 28, height: 28)
                        .background((page.topOverscrollAccent ? Color.black.opacity(0.18) : store.theme.card.opacity(0.92)))
                        .clipShape(Circle())
                        .shadow(color: Color.black.opacity(0.12), radius: 4, y: 2)
                        .opacity(isRefreshing ? 1.0 : progress)
                        Spacer()
                    }
                    .padding(.top, spinnerY + (isRefreshing ? 4 : min(18, pullOffset * 0.25)))
                    .allowsHitTesting(false)
                    .zIndex(1450)
                }
            } else {
                previewBodyLayer(
                    pieces: normalPieces,
                    pageId: page.id,
                    canvasWidth: geo.size.width,
                    canvasHeight: geo.size.height
                )
            }

            if page.bottomSafeAreaSurface {
                VStack(spacing: 0) {
                    Spacer(minLength: 0)
                    store.theme.card
                        .frame(width: geo.size.width, height: 48)
                        .offset(y: 48)
                }
                .frame(width: geo.size.width, height: geo.size.height)
                .allowsHitTesting(false)
                .zIndex(1180)
            }

            ForEach(pinnedPieces) { rawPiece in
                if store.isPieceVisibleInPreview(rawPiece) {
                    let resolved = store.resolvedPieceForPreview(rawPiece, onPageId: page.id)
                    let yShift = (rawPiece.pinMode == .bottom) ? bottomShift : 0.0
                    InteractivePreviewPieceView(
                        pageId: page.id,
                        resolvedPiece: resolved,
                        rawPiece: rawPiece,
                        yOffset: yShift,
                        store: store
                    )
                    .zIndex(Double(rawPiece.zIndex) + 1200)
                }
            }
        }
        .frame(width: geo.size.width, height: geo.size.height)
        .clipped()
    }

    private var fullScreenPreviewView: some View {
        let activePage = store.activePreviewPage
        let topBleedInfo = topBleedAppearance(for: activePage)

        return ZStack {
            store.effectiveBg.ignoresSafeArea()

            VStack(spacing: 0) {
                topBleedInfo.color
                    .frame(height: 110)
                Spacer(minLength: 0)
            }
            .ignoresSafeArea(edges: .top)
            .allowsHitTesting(false)

            if (activePage.bottomSafeAreaSurface && activePage.pieces.contains(where: { $0.pinMode == .bottom })) || store.activePreviewSheet != nil {
                VStack(spacing: 0) {
                    Spacer(minLength: 0)
                    store.theme.card
                        .frame(height: 64)
                }
                .ignoresSafeArea(edges: .bottom)
                .allowsHitTesting(false)
            }

            GeometryReader { geo in
                ZStack(alignment: .bottom) {
                    if edgeSwipeX > 1, let prevPage = store.previousPreviewPage {
                        let swipeRatio = min(1.0, Double(edgeSwipeX / max(1, geo.size.width)))
                        ZStack {
                            renderedScreenCanvas(page: prevPage, geo: geo, isInteractivePage: false)
                            Color.black.opacity(0.18 * (1.0 - swipeRatio))
                        }
                        .offset(x: -44 * (1.0 - CGFloat(swipeRatio)))
                        .allowsHitTesting(false)
                        .zIndex(900)
                    }

                    renderedScreenCanvas(page: activePage, geo: geo, isInteractivePage: true)
                        .id(activePage.id)
                        .offset(x: edgeSwipeX)
                        .shadow(color: edgeSwipeX > 1 ? Color.black.opacity(0.24) : .clear, radius: 14, x: -4, y: 0)
                        .transition(activePreviewTransition)
                        .zIndex(1000)

                    if !store.previewNavStack.isEmpty && store.activePreviewSheet == nil && store.previewAlert == nil {
                        HStack(spacing: 0) {
                            Color.clear
                                .frame(width: 22, height: geo.size.height)
                                .contentShape(Rectangle())
                                .gesture(
                                    DragGesture(minimumDistance: 6)
                                        .onChanged { val in
                                            edgeSwipeX = max(0, val.translation.width)
                                        }
                                        .onEnded { val in
                                            if val.translation.width > 74 || val.predictedEndTranslation.width > 135 {
                                                edgeSwipeX = 0
                                                store.popPreviewPage()
                                            } else {
                                                withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) {
                                                    edgeSwipeX = 0
                                                }
                                            }
                                        }
                                )
                            Spacer(minLength: 0)
                        }
                        .zIndex(1600)
                    }

                    if let sheetPage = store.activePreviewSheet {
                        let shH = min(geo.size.height - 44, CGFloat(sheetPage.sheetHeight))
                        let dimOpacity = max(0.0, 0.50 * (1.0 - Double(max(0, sheetDragY) / max(180, shH))))

                        Color.black.opacity(dimOpacity)
                            .ignoresSafeArea()
                            .onTapGesture {
                                sheetDragY = 0
                                store.dismissTopPreviewSheet()
                            }
                            .transition(.opacity)
                            .zIndex(2000)

                        ZStack(alignment: .topLeading) {
                            StudioCornerRoundedShape(radius: 22, corners: [.topLeft, .topRight])
                                .fill(store.theme.card)
                                .shadow(color: Color.black.opacity(0.28), radius: 18, y: -4)

                            HStack {
                                Spacer()
                                Capsule()
                                    .fill(store.theme.mutedText.opacity(0.38))
                                    .frame(width: 40, height: 4.5)
                                    .padding(.top, 9)
                                Spacer()
                            }
                            .allowsHitTesting(false)

                            ForEach(sheetPage.pieces.sorted { $0.zIndex < $1.zIndex }) { rawPiece in
                                if store.isPieceVisibleInPreview(rawPiece) {
                                    let resolved = store.resolvedPieceForPreview(rawPiece, onPageId: sheetPage.id)
                                    InteractivePreviewPieceView(
                                        pageId: sheetPage.id,
                                        resolvedPiece: resolved,
                                        rawPiece: rawPiece,
                                        store: store
                                    )
                                }
                            }
                        }
                        .id(sheetPage.id)
                        .frame(width: geo.size.width, height: shH)
                        .clipped()
                        .offset(y: sheetDragY)
                        .simultaneousGesture(
                            DragGesture(minimumDistance: 12)
                                .onChanged { val in
                                    guard abs(val.translation.height) > abs(val.translation.width) else { return }
                                    let dy = val.translation.height
                                    sheetDragY = dy >= 0 ? dy : dy * 0.16
                                }
                                .onEnded { val in
                                    if val.translation.height > 82 || val.predictedEndTranslation.height > 150 {
                                        sheetDragY = 0
                                        store.dismissTopPreviewSheet()
                                    } else {
                                        withAnimation(.spring(response: 0.28, dampingFraction: 0.78)) {
                                            sheetDragY = 0
                                        }
                                    }
                                }
                        )
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .zIndex(2001)
                    }

                    if let alert = store.previewAlert {
                        let alertToneColor: Color = alert.isError
                            ? Color(studioHex: store.theme.isLight ? "#E11D48" : "#F8525E")
                            : store.theme.accent
                        let alertBtnText: Color = alert.isError ? .white : store.theme.accentText

                        ZStack {
                            Color.black.opacity(0.55)
                                .ignoresSafeArea()
                                .onTapGesture { store.dismissPreviewAlert() }

                            VStack(spacing: 14) {
                                ZStack {
                                    Circle()
                                        .fill(alertToneColor.opacity(0.14))
                                        .frame(width: 54, height: 54)
                                    Image(systemName: alert.iconSymbol)
                                        .font(.system(size: 26, weight: .semibold))
                                        .foregroundColor(alertToneColor)
                                }

                                VStack(spacing: 6) {
                                    Text(alert.title)
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundColor(store.theme.primaryText)
                                        .multilineTextAlignment(.center)
                                    Text(alert.message)
                                        .font(.system(size: 12.5))
                                        .foregroundColor(store.theme.mutedText)
                                        .multilineTextAlignment(.center)
                                }

                                HStack(spacing: 10) {
                                    Button(action: { store.dismissPreviewAlert() }) {
                                        Text(alert.cancelLabel)
                                            .font(.system(size: 13, weight: .semibold))
                                            .foregroundColor(store.theme.primaryText)
                                            .frame(maxWidth: .infinity).frame(height: 40)
                                            .background(store.theme.sunken)
                                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(store.theme.border, lineWidth: 0.9))
                                    }
                                    .buttonStyle(StudioTapScaleStyle())

                                    Button(action: { store.confirmPreviewAlert() }) {
                                        Text(alert.confirmLabel)
                                            .font(.system(size: 13, weight: .bold))
                                            .foregroundColor(alertBtnText)
                                            .frame(maxWidth: .infinity).frame(height: 40)
                                            .background(alertToneColor)
                                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    }
                                    .buttonStyle(StudioTapScaleStyle())
                                }
                            }
                            .padding(18)
                            .frame(maxWidth: 308)
                            .background(store.theme.card)
                            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(alert.isError ? alertToneColor.opacity(0.45) : store.theme.border, lineWidth: 1))
                            .shadow(color: Color.black.opacity(0.45), radius: 24, y: 8)
                        }
                        .frame(width: geo.size.width, height: geo.size.height)
                        .transition(.opacity.combined(with: .scale(scale: 0.92)))
                        .zIndex(2500)
                    }

                    // Native iOS Frosted Loading HUD Overlay ("Đang Xử Lý...")
                    if let loading = store.previewLoading {
                        ZStack {
                            Color.black.opacity(0.32)
                                .ignoresSafeArea()

                            VStack(spacing: 12) {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: store.theme.accent))
                                    .scaleEffect(1.25)
                                Text(loading.title)
                                    .font(.system(size: 12.5, weight: .semibold))
                                    .foregroundColor(store.theme.primaryText)
                                    .multilineTextAlignment(.center)
                            }
                            .padding(.horizontal, 22)
                            .padding(.vertical, 18)
                            .frame(minWidth: 150)
                            .background(store.theme.card.opacity(0.96))
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(store.theme.border, lineWidth: 0.9))
                            .shadow(color: Color.black.opacity(0.28), radius: 18, y: 6)
                        }
                        .frame(width: geo.size.width, height: geo.size.height)
                        .transition(.opacity.combined(with: .scale(scale: 0.94)))
                        .zIndex(2650)
                    }

                    // Native iOS Top Push Notification Banner (Swipe Up to Dismiss · Tap to Open!)
                    if let push = store.previewPushBanner {
                        let pTint = push.tone.color(theme: store.theme)
                        VStack {
                            Button(action: { store.tapPushBanner() }) {
                                HStack(spacing: 11) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .fill(pTint.opacity(0.16))
                                            .frame(width: 38, height: 38)
                                        Image(systemName: push.iconSymbol)
                                            .font(.system(size: 17, weight: .bold))
                                            .foregroundColor(pTint)
                                    }

                                    VStack(alignment: .leading, spacing: 2) {
                                        HStack {
                                            Text(push.appLabel)
                                                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                                .foregroundColor(store.theme.mutedText)
                                            Spacer()
                                            Text("Bây giờ")
                                                .font(.system(size: 10, weight: .medium))
                                                .foregroundColor(store.theme.mutedText)
                                        }
                                        Text(push.title)
                                            .font(.system(size: 13, weight: .bold))
                                            .foregroundColor(store.theme.primaryText)
                                            .lineLimit(1)
                                        Text(push.message)
                                            .font(.system(size: 11.5, weight: .regular))
                                            .foregroundColor(store.theme.mutedText)
                                            .lineLimit(2)
                                    }
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(store.theme.card.opacity(0.97))
                                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                                        .stroke(store.theme.border.opacity(0.9), lineWidth: 0.9)
                                )
                                .shadow(color: Color.black.opacity(0.24), radius: 14, y: 6)
                            }
                            .buttonStyle(StudioTapScaleStyle(scale: 0.98))
                            .gesture(
                                DragGesture(minimumDistance: 10)
                                    .onEnded { val in
                                        if val.translation.height < -24 {
                                            store.dismissPushBanner()
                                        }
                                    }
                            )
                            .padding(.horizontal, 12)
                            .padding(.top, 8)
                            Spacer()
                        }
                        .frame(width: geo.size.width, height: geo.size.height)
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .zIndex(2800)
                    }

                    let curPos = assistivePos ?? CGPoint(x: geo.size.width - 31, y: max(110, min(geo.size.height - 110, geo.size.height * 0.74)))
                    ZStack {
                        RoundedRectangle(cornerRadius: 15, style: .continuous)
                            .fill(Color.black.opacity(isDraggingAssistive ? 0.78 : 0.56))
                            .frame(width: 48, height: 48)
                            .overlay(
                                RoundedRectangle(cornerRadius: 15, style: .continuous)
                                    .stroke(Color.white.opacity(isDraggingAssistive ? 0.45 : 0.24), lineWidth: 1.0)
                            )
                            .shadow(color: Color.black.opacity(0.32), radius: 10, y: 3)

                        Circle()
                            .fill(Color.white.opacity(0.16))
                            .frame(width: 32, height: 32)
                            .overlay(Circle().stroke(Color.white.opacity(0.35), lineWidth: 1.0))

                        Image(systemName: "pencil")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .scaleEffect(isDraggingAssistive ? 1.08 : 1.0)
                    .opacity(isDraggingAssistive ? 1.0 : 0.80)
                    .contentShape(Rectangle())
                    .position(curPos)
                    .onTapGesture {
                        StudioHaptics.medium()
                        store.exitPreview()
                    }
                    .gesture(
                        DragGesture(minimumDistance: 6)
                            .onChanged { val in
                                if !isDraggingAssistive {
                                    StudioHaptics.light()
                                    isDraggingAssistive = true
                                }
                                let nx = max(28, min(geo.size.width - 28, val.location.x))
                                let ny = max(84, min(geo.size.height - 84, val.location.y))
                                assistivePos = CGPoint(x: nx, y: ny)
                            }
                            .onEnded { val in
                                let snapX: CGFloat = (val.location.x < geo.size.width / 2.0) ? 31 : (geo.size.width - 31)
                                let snapY = max(84, min(geo.size.height - 84, val.location.y))
                                withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) {
                                    assistivePos = CGPoint(x: snapX, y: snapY)
                                    isDraggingAssistive = false
                                }
                            }
                    )
                    .zIndex(3000)
                }
                .onAppear { store.canvasSize = geo.size }
                .onChange(of: geo.size) { newSize in store.canvasSize = newSize }
                .onChange(of: store.previewPageId) { _ in
                    edgeSwipeX = 0
                    pullOffset = 0
                    isRefreshing = false
                }
                .onChange(of: store.previewSheetStack) { _ in
                    sheetDragY = 0
                }
            }
        }
    }

    private func resolvedStaticPreviewPiece(_ rawPiece: CanvasPiece, onPageId pageId: String, canvasHeight: CGFloat) -> CanvasPiece {
        var resolved = store.resolvedPieceForPreview(rawPiece, onPageId: pageId)
        if resolved.pieceType == .frame && resolved.kind == .securityVaultPanel {
            let pageBuilt = store.pages.first(where: { $0.id == pageId })?.builtHeight ?? 0
            let extraH = (pageBuilt > 100) ? max(0, Double(canvasHeight) - pageBuilt) : 0
            if extraH > 1 {
                resolved.height += extraH
                resolved.y += extraH / 2.0
            }
        }
        return resolved
    }

    @ViewBuilder
    private func previewBodyLayer(
        pieces: [CanvasPiece],
        pageId: String,
        canvasWidth: CGFloat,
        canvasHeight: CGFloat
    ) -> some View {
        let staticPieces = pieces.filter { $0.hScrollGroup.isEmpty }
        let groupIds: [String] = {
            var seen = Set<String>()
            var ordered: [String] = []
            for p in pieces where !p.hScrollGroup.isEmpty {
                if !seen.contains(p.hScrollGroup) {
                    seen.insert(p.hScrollGroup)
                    ordered.append(p.hScrollGroup)
                }
            }
            return ordered
        }()

        ZStack(alignment: .topLeading) {
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture { store.dismissKeyboard() }

            ForEach(staticPieces) { rawPiece in
                if store.isPieceVisibleInPreview(rawPiece) {
                    let resolved = resolvedStaticPreviewPiece(rawPiece, onPageId: pageId, canvasHeight: canvasHeight)
                    InteractivePreviewPieceView(
                        pageId: pageId,
                        resolvedPiece: resolved,
                        rawPiece: rawPiece,
                        store: store
                    )
                    .transition(.opacity.combined(with: .scale(scale: 0.94)))
                }
            }

            ForEach(groupIds, id: \.self) { gid in
                let grp = pieces.filter { $0.hScrollGroup == gid }.sorted { $0.zIndex < $1.zIndex }
                if !grp.isEmpty {
                    let minY = (grp.map { $0.y - $0.height / 2.0 }.min() ?? 0) - 8.0
                    let maxY = (grp.map { $0.y + $0.height / 2.0 }.max() ?? 60) + 8.0
                    let stripH = max(24.0, maxY - minY)
                    let maxX = (grp.map { $0.x + $0.width / 2.0 }.max() ?? Double(canvasWidth)) + 16.0
                    let contentW = max(Double(canvasWidth), maxX)
                    let stripZ = Double(grp.map(\.zIndex).min() ?? 50)

                    ScrollView(.horizontal, showsIndicators: false) {
                        ZStack(alignment: .topLeading) {
                            Color.clear
                            ForEach(grp) { rawPiece in
                                if store.isPieceVisibleInPreview(rawPiece) {
                                    let resolved = store.resolvedPieceForPreview(rawPiece, onPageId: pageId)
                                    InteractivePreviewPieceView(
                                        pageId: pageId,
                                        resolvedPiece: resolved,
                                        rawPiece: rawPiece,
                                        yOffset: -minY,
                                        store: store
                                    )
                                }
                            }
                        }
                        .frame(width: CGFloat(contentW), height: CGFloat(stripH))
                    }
                    .frame(width: canvasWidth, height: CGFloat(stripH))
                    .position(x: canvasWidth / 2.0, y: CGFloat(minY + stripH / 2.0))
                    .zIndex(stripZ)
                }
            }
        }
        .frame(width: canvasWidth, height: canvasHeight)
    }

    // =========================================================================
    // MARK: - CLEAN EDIT MODE
    // =========================================================================

    private var editModeView: some View {
        let topBleedInfo = topBleedAppearance(for: store.currentPage)
        return ZStack {
            if isFullScreenEdit {
                store.effectiveBg.ignoresSafeArea()
                VStack(spacing: 0) {
                    topBleedInfo.color
                        .frame(height: 110)
                    Spacer(minLength: 0)
                }
                .ignoresSafeArea(edges: .top)
                .allowsHitTesting(false)

                if store.currentPage.bottomSafeAreaSurface && store.currentPage.pieces.contains(where: { $0.pinMode == .bottom }) {
                    VStack(spacing: 0) {
                        Spacer(minLength: 0)
                        store.theme.card
                            .frame(height: 64)
                    }
                    .ignoresSafeArea(edges: .bottom)
                    .allowsHitTesting(false)
                }
            }

            VStack(spacing: 0) {
                if !isFullScreenEdit {
                    topBar
                }

                GeometryReader { geo in
                    let bottomShift: Double = {
                        guard isFullScreenEdit, store.currentPage.builtHeight > 100 else { return 0 }
                        return max(0, Double(geo.size.height) - store.currentPage.builtHeight)
                    }()

                    ZStack(alignment: store.currentPage.kind == .sheet ? .bottom : .topLeading) {
                        Color.clear
                            .contentShape(Rectangle())
                            .onTapGesture {
                                withAnimation(.easeOut(duration: 0.14)) {
                                    if store.selectedId != nil {
                                        store.selectedId = nil
                                        activePopover = .none
                                    }
                                    showEditAssistiveMenu = false
                                }
                            }

                        if store.currentPage.kind == .sheet {
                            let shH = min(geo.size.height - 20, CGFloat(store.currentPage.sheetHeight))
                            ZStack(alignment: .topLeading) {
                                RoundedRectangle(cornerRadius: 24, style: .continuous)
                                    .fill(store.theme.card.opacity(0.55))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                                            .stroke(store.theme.accent.opacity(0.45), style: StrokeStyle(lineWidth: 1.2, dash: [6, 4]))
                                    )
                                HStack {
                                    Spacer()
                                    Capsule().fill(store.theme.mutedText.opacity(0.45)).frame(width: 38, height: 4.5).padding(.top, 9)
                                    Spacer()
                                }
                                .allowsHitTesting(false)

                                ForEach(store.sortedPieces) { piece in
                                    draggableItem(piece, yShift: 0)
                                }
                            }
                            .frame(width: geo.size.width, height: shH)
                            .clipped()
                        } else if store.pieces.isEmpty {
                            emptyHint
                        } else if store.currentPage.contentHeight > Double(geo.size.height) + 12 {
                            let pinnedTop = store.sortedPieces.filter { $0.pinMode == .top }
                            let pinnedBottom = store.sortedPieces.filter { $0.pinMode == .bottom }
                            let scrollingPieces = store.sortedPieces.filter { $0.pinMode == .none }

                            ZStack(alignment: .topLeading) {
                                ScrollView(.vertical, showsIndicators: false) {
                                    ZStack(alignment: .topLeading) {
                                        Color.clear
                                            .contentShape(Rectangle())
                                            .onTapGesture {
                                                withAnimation(.easeOut(duration: 0.14)) {
                                                    store.selectedId = nil
                                                    activePopover = .none
                                                    showEditAssistiveMenu = false
                                                }
                                            }
                                        ForEach(isFullScreenEdit ? scrollingPieces : store.sortedPieces) { piece in
                                            draggableItem(piece, yShift: 0)
                                        }
                                    }
                                    .frame(width: geo.size.width, height: CGFloat(store.currentPage.contentHeight))
                                }
                                .frame(width: geo.size.width, height: geo.size.height)

                                if isFullScreenEdit {
                                    ForEach(pinnedTop) { piece in
                                        draggableItem(piece, yShift: 0)
                                    }
                                    ForEach(pinnedBottom) { piece in
                                        draggableItem(piece, yShift: bottomShift)
                                    }
                                }
                            }
                            .frame(width: geo.size.width, height: geo.size.height)
                        } else {
                            ForEach(store.sortedPieces) { piece in
                                draggableItem(piece, yShift: (isFullScreenEdit && piece.pinMode == .bottom) ? bottomShift : 0)
                            }
                        }

                        if isFullScreenEdit {
                            editFullScreenAssistiveLayer(geo: geo)
                        }
                    }
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .onAppear { store.canvasSize = geo.size }
                    .onChange(of: geo.size) { newSize in store.canvasSize = newSize }
                }
            }

            if let sel = store.selectedPiece {
                VStack(spacing: 8) {
                    Spacer()
                    if activePopover == .adjust {
                        compactAdjustPopover(sel)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    } else if activePopover == .action {
                        compactActionPopover(sel)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    selectedMicroBar(sel)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
    }

    @ViewBuilder
    private func editFullScreenAssistiveLayer(geo: GeometryProxy) -> some View {
        let curPos = assistivePos ?? CGPoint(x: geo.size.width - 31, y: max(110, min(geo.size.height - 110, geo.size.height * 0.74)))

        if showEditAssistiveMenu {
            VStack {
                HStack(spacing: 6) {
                    editQuickChip(icon: "square.grid.2x2.fill", title: "Kho", active: false) {
                        showEditAssistiveMenu = false
                        showVault = true
                    }
                    editQuickChip(icon: "doc.on.doc.fill", title: "Trang", active: false) {
                        showEditAssistiveMenu = false
                        showPagesSheet = true
                    }
                    editQuickChip(icon: isCanvasLocked ? "lock.fill" : "lock.open", title: isCanvasLocked ? "Mở" : "Khóa", active: isCanvasLocked) {
                        isCanvasLocked.toggle()
                        store.showToast(isCanvasLocked ? "🔒 Đã khóa vị trí" : "🔓 Đã mở khóa kéo thả")
                    }
                    editQuickChip(icon: "eye.fill", title: "Xem", active: false) {
                        showEditAssistiveMenu = false
                        store.enterPreview()
                    }
                    editQuickChip(icon: "arrow.down.right.and.arrow.up.left", title: "Thu", active: false) {
                        showEditAssistiveMenu = false
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                            isFullScreenEdit = false
                        }
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(Color.black.opacity(0.84))
                .clipShape(Capsule())
                .overlay(Capsule().stroke(Color.white.opacity(0.22), lineWidth: 0.9))
                .shadow(color: Color.black.opacity(0.35), radius: 12, y: 4)
                .padding(.top, 10)
                Spacer()
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .transition(.move(edge: .top).combined(with: .opacity))
            .zIndex(2900)
        }

        ZStack {
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .fill(Color.black.opacity(isDraggingAssistive || showEditAssistiveMenu ? 0.82 : 0.58))
                .frame(width: 48, height: 48)
                .overlay(
                    RoundedRectangle(cornerRadius: 15, style: .continuous)
                        .stroke((showEditAssistiveMenu ? store.theme.accent : Color.white).opacity(0.42), lineWidth: 1.0)
                )
                .shadow(color: Color.black.opacity(0.32), radius: 10, y: 3)

            Circle()
                .fill(Color.white.opacity(0.16))
                .frame(width: 32, height: 32)
                .overlay(Circle().stroke(Color.white.opacity(0.35), lineWidth: 1.0))

            Image(systemName: showEditAssistiveMenu ? "xmark" : "slider.horizontal.3")
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(.white)
        }
        .scaleEffect(isDraggingAssistive ? 1.08 : 1.0)
        .opacity(isDraggingAssistive || showEditAssistiveMenu ? 1.0 : 0.82)
        .contentShape(Rectangle())
        .position(curPos)
        .onTapGesture {
            StudioHaptics.medium()
            withAnimation(.spring(response: 0.26, dampingFraction: 0.82)) {
                showEditAssistiveMenu.toggle()
            }
        }
        .gesture(
            DragGesture(minimumDistance: 6)
                .onChanged { val in
                    if !isDraggingAssistive {
                        StudioHaptics.light()
                        isDraggingAssistive = true
                    }
                    let nx = max(28, min(geo.size.width - 28, val.location.x))
                    let ny = max(84, min(geo.size.height - 84, val.location.y))
                    assistivePos = CGPoint(x: nx, y: ny)
                }
                .onEnded { val in
                    let snapX: CGFloat = (val.location.x < geo.size.width / 2.0) ? 31 : (geo.size.width - 31)
                    let snapY = max(84, min(geo.size.height - 84, val.location.y))
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) {
                        assistivePos = CGPoint(x: snapX, y: snapY)
                        isDraggingAssistive = false
                    }
                }
        )
        .zIndex(3000)
    }

    private func editQuickChip(icon: String, title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: {
            StudioHaptics.selection()
            action()
        }) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 10.5, weight: .bold))
                Text(title)
                    .font(.system(size: 10.5, weight: .bold))
            }
            .foregroundColor(active ? Color(studioHex: "#080A0E") : .white)
            .padding(.horizontal, 9)
            .frame(height: 30)
            .background(active ? Color(studioHex: "#F8C040") : Color.white.opacity(0.14))
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private func draggableItem(_ piece: CanvasPiece, yShift: Double) -> some View {
        var displayPiece = piece
        if abs(yShift) > 0.1 {
            displayPiece.y += yShift
        }
        return DraggableCanvasPieceView(
            piece: displayPiece,
            theme: store.theme,
            globalRadius: store.globalRadius,
            globalBorder: store.globalBorder,
            globalSurface: store.globalSurface,
            isSelected: store.selectedId == piece.id,
            isLocked: isCanvasLocked || piece.isLocked,
            onSelect: {
                if store.selectedId != piece.id {
                    StudioHaptics.soft()
                    store.selectedId = piece.id
                }
            },
            onCommitDrag: { delta in
                store.commitPosition(id: piece.id, dx: Double(delta.width), dy: Double(delta.height))
            }
        )
    }

    // MARK: - Minimal Top Bar (Page Switcher · Trash · "Xem" · "Kho")

    private var topBar: some View {
        HStack(spacing: 7) {
            Button(action: {
                StudioHaptics.light()
                showPagesSheet = true
            }) {
                HStack(spacing: 6) {
                    Circle()
                        .fill(store.currentPage.kind == .sheet ? store.theme.second : store.theme.accent)
                        .frame(width: 7.5, height: 7.5)
                    Text(store.pages.count > 1 ? store.currentPage.name : "ZERO STUDIO")
                        .font(.system(size: 11.8, weight: .bold, design: .monospaced))
                        .foregroundColor(store.theme.primaryText)
                        .lineLimit(1)
                    if store.pages.count > 1 {
                        Text("\(store.pages.count)")
                            .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                            .foregroundColor(store.theme.mutedText)
                            .padding(.horizontal, 5).padding(.vertical, 1.5)
                            .background(store.theme.card)
                            .clipShape(Capsule())
                    }
                    Image(systemName: "chevron.down")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundColor(store.theme.mutedText)
                }
            }
            .buttonStyle(.plain)

            Spacer()

            Button(action: {
                StudioHaptics.medium()
                showEditAssistiveMenu = false
                withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                    isFullScreenEdit = true
                }
                let wInt = Int(round(UIScreen.main.bounds.width))
                let hInt = Int(round(UIScreen.main.bounds.height))
                store.showToast("⤢ Sửa Full Tràn Viền · Máy \(wInt)×\(hInt)")
            }) {
                Image(systemName: "arrow.up.left.and.arrow.down.right")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(store.theme.accent)
                    .frame(width: 31, height: 31)
                    .background(store.theme.card)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(store.theme.accent.opacity(0.45), lineWidth: 0.9))
            }
            .buttonStyle(StudioTapScaleStyle())

            if !store.pieces.isEmpty {
                Button(action: {
                    StudioHaptics.medium()
                    isCanvasLocked.toggle()
                    store.showToast(isCanvasLocked ? "🔒 Đã khóa vị trí — chạm chọn không bị xê dịch" : "🔓 Đã mở khóa kéo thả tự do")
                }) {
                    Image(systemName: isCanvasLocked ? "lock.fill" : "lock.open")
                        .font(.system(size: 11.5, weight: .bold))
                        .foregroundColor(isCanvasLocked ? Color(studioHex: "#080A0E") : store.theme.mutedText)
                        .frame(width: 31, height: 31)
                        .background(isCanvasLocked ? Color(studioHex: "#F8C040") : store.theme.card)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(isCanvasLocked ? Color(studioHex: "#F8C040") : store.theme.border, lineWidth: 0.9))
                }
                .buttonStyle(StudioTapScaleStyle())
            }

            if !store.pieces.isEmpty || store.pages.count > 1 {
                Button(action: {
                    StudioHaptics.light()
                    showClearAlert = true
                }) {
                    Image(systemName: "trash")
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundColor(store.theme.mutedText)
                        .frame(width: 31, height: 31)
                        .background(store.theme.card)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(store.theme.border, lineWidth: 0.9))
                }
                .buttonStyle(StudioTapScaleStyle())
            }

            Button(action: { store.enterPreview() }) {
                HStack(spacing: 4) {
                    Image(systemName: "eye.fill")
                        .font(.system(size: 10.5, weight: .bold))
                    Text("Xem")
                        .font(.system(size: 12, weight: .bold))
                }
                .foregroundColor(store.theme.primaryText)
                .padding(.horizontal, 12).frame(height: 32)
                .background(store.theme.card)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(store.theme.border, lineWidth: 1))
            }
            .buttonStyle(StudioTapScaleStyle())

            Button(action: {
                StudioHaptics.light()
                showVault = true
            }) {
                HStack(spacing: 5) {
                    Image(systemName: "square.grid.2x2.fill")
                        .font(.system(size: 11, weight: .bold))
                    Text("Kho")
                        .font(.system(size: 12.2, weight: .bold))
                }
                .foregroundColor(store.theme.accentText)
                .padding(.horizontal, 13).frame(height: 32)
                .background(store.theme.accent)
                .clipShape(Capsule())
            }
            .buttonStyle(StudioTapScaleStyle())
        }
        .padding(.horizontal, 14)
        .padding(.top, 10)
        .padding(.bottom, 8)
    }

    // MARK: - Clean Minimal Empty Hint

    private var emptyHint: some View {
        VStack(spacing: 14) {
            Button(action: {
                StudioHaptics.medium()
                showVault = true
            }) {
                HStack(spacing: 8) {
                    Image(systemName: "plus")
                        .font(.system(size: 14, weight: .bold))
                    Text("Mở Kho")
                        .font(.system(size: 14.5, weight: .bold))
                }
                .foregroundColor(store.theme.accentText)
                .padding(.horizontal, 24).frame(height: 46)
                .background(store.theme.accent)
                .clipShape(Capsule())
            }
            .buttonStyle(StudioTapScaleStyle())

            Text("79 Khung · 300+ Icon · 650+ Nhãn · Tự Tạo Vô Hạn · Dựng App 1-1")
                .font(.system(size: 12))
                .foregroundColor(store.theme.mutedText)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Ultra-Slim Bottom Pill

    private func selectedMicroBar(_ sel: CanvasPiece) -> some View {
        let hasAction = sel.tapAction != .none

        return HStack(spacing: 5) {
            Text(sel.displayTitle)
                .font(.system(size: 10.5, weight: .semibold))
                .foregroundColor(store.theme.primaryText)
                .lineLimit(1)
                .padding(.leading, 5)

            Spacer(minLength: 2)

            Button(action: {
                StudioHaptics.selection()
                withAnimation(.spring(response: 0.24, dampingFraction: 0.82)) {
                    activePopover = (activePopover == .adjust) ? .none : .adjust
                }
            }) {
                HStack(spacing: 3) {
                    Image(systemName: sel.pieceType == .badge ? "pencil" : "slider.horizontal.3")
                        .font(.system(size: 9.8, weight: .bold))
                    Text("Sửa")
                        .font(.system(size: 10, weight: .bold))
                }
                .foregroundColor(activePopover == .adjust ? store.theme.accentText : store.theme.accent)
                .padding(.horizontal, 8.5).frame(height: 28)
                .background(activePopover == .adjust ? store.theme.accent : store.theme.sunken)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(store.theme.accent.opacity(0.45), lineWidth: 0.8))
            }
            .buttonStyle(.plain)

            Button(action: {
                StudioHaptics.selection()
                withAnimation(.spring(response: 0.24, dampingFraction: 0.82)) {
                    activePopover = (activePopover == .action) ? .none : .action
                }
            }) {
                HStack(spacing: 3) {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 9.5, weight: .bold))
                    Text("Bấm")
                        .font(.system(size: 10, weight: .bold))
                }
                .foregroundColor((activePopover == .action || hasAction) ? store.theme.secondText : store.theme.mutedText)
                .padding(.horizontal, 8.5).frame(height: 28)
                .background((activePopover == .action || hasAction) ? store.theme.second : store.theme.sunken)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(store.theme.second.opacity(0.45), lineWidth: 0.8))
            }
            .buttonStyle(.plain)

            Button(action: {
                store.togglePieceLock(sel.id)
            }) {
                Image(systemName: sel.isLocked ? "lock.fill" : "lock.open")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(sel.isLocked ? Color(studioHex: "#080A0E") : store.theme.primaryText)
                    .frame(width: 27, height: 27)
                    .background(sel.isLocked ? Color(studioHex: "#F8C040") : store.theme.sunken)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(sel.isLocked ? Color(studioHex: "#F8C040") : store.theme.border.opacity(0.8), lineWidth: 0.8))
            }
            .buttonStyle(.plain)

            microIconBtn("square.3.layers.3d.top.filled") { store.bringToFront(sel.id) }
            microIconBtn("plus.square.on.square") { store.duplicate(sel.id) }
            microIconBtn("trash", tint: Color(studioHex: "#F8525E")) {
                activePopover = .none
                store.delete(sel.id)
            }
        }
        .padding(.horizontal, 7).padding(.vertical, 6)
        .background(store.theme.card.opacity(0.95))
        .clipShape(Capsule())
        .overlay(Capsule().stroke(store.theme.border, lineWidth: 1))
        .shadow(color: Color.black.opacity(store.theme.isLight ? 0.12 : 0.45), radius: 12, y: 4)
        .padding(.horizontal, 12)
        .padding(.bottom, 10)
    }

    private func microIconBtn(_ icon: String, tint: Color? = nil, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(tint ?? store.theme.primaryText)
                .frame(width: 27, height: 27)
                .background(store.theme.sunken)
                .clipShape(Circle())
        }
        .buttonStyle(StudioTapScaleStyle())
    }

    // MARK: - Inline Popover 1: Size, Text, Style, Tone, Motion & Disabled State

    private func compactAdjustPopover(_ sel: CanvasPiece) -> some View {
        let maxW = Double(max(320, store.canvasSize.width) - 8)

        return VStack(spacing: 9) {
            if sel.pieceType == .badge {
                if let fx = sel.fxBadge {
                    HStack(spacing: 8) {
                        TextField("Gõ chữ nhãn động...", text: Binding(
                            get: { fx.text },
                            set: { v in
                                store.updatePiece(sel.id) {
                                    $0.badgeText = v
                                    $0.fxBadge?.text = v
                                }
                            }
                        ))
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(store.theme.primaryText)
                        .padding(.horizontal, 11).frame(height: 34)
                        .background(store.theme.sunken)
                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(store.theme.accent.opacity(0.5), lineWidth: 0.9))
                    }

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 5) {
                            ForEach(ZeroBadgeShape.allCases) { sh in
                                let on = fx.shape == sh
                                Button(sh.title) {
                                    StudioHaptics.selection()
                                    store.updatePiece(sel.id) { $0.fxBadge?.shape = sh }
                                }
                                .font(.system(size: 10, weight: on ? .bold : .medium))
                                .foregroundColor(on ? store.theme.accentText : store.theme.primaryText)
                                .padding(.horizontal, 9).frame(height: 26)
                                .background(on ? store.theme.accent : store.theme.sunken)
                                .clipShape(Capsule())
                            }
                        }
                    }

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 5) {
                            ForEach(ZeroBadgeAnim.allCases) { an in
                                let on = fx.anim == an
                                Button(an.title) {
                                    StudioHaptics.selection()
                                    store.updatePiece(sel.id) { $0.fxBadge?.anim = an }
                                }
                                .font(.system(size: 10, weight: on ? .bold : .medium))
                                .foregroundColor(on ? store.theme.secondText : store.theme.primaryText)
                                .padding(.horizontal, 9).frame(height: 26)
                                .background(on ? store.theme.second : store.theme.sunken)
                                .clipShape(Capsule())
                            }
                        }
                    }

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(ZeroBadgePalette.swatches, id: \.hex) { sw in
                                let on = fx.primaryHex.uppercased() == sw.hex.uppercased()
                                Button(action: {
                                    StudioHaptics.selection()
                                    store.updatePiece(sel.id) { $0.fxBadge?.primaryHex = sw.hex }
                                }) {
                                    Circle()
                                        .fill(Color(zeroHex: sw.hex))
                                        .frame(width: 22, height: 22)
                                        .overlay(Circle().stroke(on ? Color.white : store.theme.border, lineWidth: on ? 2.2 : 0.8))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                } else {
                    HStack(spacing: 8) {
                        TextField("Gõ chữ nhãn...", text: Binding(
                            get: { sel.badgeText },
                            set: { v in store.updatePiece(sel.id) { $0.badgeText = v } }
                        ))
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(store.theme.primaryText)
                        .padding(.horizontal, 11).frame(height: 34)
                        .background(store.theme.sunken)
                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(store.theme.accent.opacity(0.5), lineWidth: 0.9))
                    }

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 5) {
                            ForEach(StudioBadgeStyle.allCases) { st in
                                let on = sel.badgeStyle == st
                                Button(st.title) {
                                    StudioHaptics.selection()
                                    store.updatePiece(sel.id) {
                                        $0.badgeStyle = st
                                        if st == .counterDot && $0.width > 42 {
                                            $0.width = 24; $0.height = 20
                                        }
                                    }
                                }
                                .font(.system(size: 10, weight: on ? .bold : .medium))
                                .foregroundColor(on ? store.theme.accentText : store.theme.primaryText)
                                .padding(.horizontal, 9).frame(height: 26)
                                .background(on ? store.theme.accent : store.theme.sunken)
                                .clipShape(Capsule())
                            }
                        }
                    }

                    toneRow(selected: sel.semanticTone) { tone in
                        store.updatePiece(sel.id) { $0.semanticTone = tone }
                    }

                    motionRow(for: sel, options: [.none, .pulse, .spin])
                }

                HStack(spacing: 10) {
                    Text("Rộng").font(.system(size: 10.5, weight: .semibold, design: .monospaced)).foregroundColor(store.theme.mutedText).frame(width: 34, alignment: .leading)
                    Slider(
                        value: Binding(get: { sel.width }, set: { store.setSize(id: sel.id, width: $0, height: sel.height) }),
                        in: Double(sel.minSize.width)...280, step: 2
                    ).tint(store.theme.accent)
                    Text("\(Int(sel.width))").font(.system(size: 10, design: .monospaced)).foregroundColor(store.theme.accent).frame(width: 30, alignment: .trailing)
                }

                HStack(spacing: 10) {
                    Text("Cao").font(.system(size: 10.5, weight: .semibold, design: .monospaced)).foregroundColor(store.theme.mutedText).frame(width: 34, alignment: .leading)
                    Slider(
                        value: Binding(get: { sel.height }, set: { store.setSize(id: sel.id, width: sel.width, height: $0) }),
                        in: Double(sel.minSize.height)...50, step: 1
                    ).tint(store.theme.second)
                    Text("\(Int(sel.height))").font(.system(size: 10, design: .monospaced)).foregroundColor(store.theme.second).frame(width: 30, alignment: .trailing)
                }

            } else if sel.pieceType == .icon {
                HStack(spacing: 10) {
                    Text("Cỡ").font(.system(size: 10.5, weight: .semibold, design: .monospaced)).foregroundColor(store.theme.mutedText).frame(width: 24, alignment: .leading)
                    Slider(
                        value: Binding(get: { sel.width }, set: { store.setSize(id: sel.id, width: $0, height: $0) }),
                        in: 14...96, step: 2
                    ).tint(store.theme.accent)
                    Text("\(Int(sel.width))").font(.system(size: 10, design: .monospaced)).foregroundColor(store.theme.accent).frame(width: 28, alignment: .trailing)
                }

                toneRow(selected: sel.semanticTone) { tone in
                    store.updatePiece(sel.id) { $0.semanticTone = tone }
                }

                motionRow(for: sel, options: [.none, .spin, .pulse])

            } else {
                HStack(spacing: 10) {
                    Text("Rộng").font(.system(size: 10.5, weight: .semibold, design: .monospaced)).foregroundColor(store.theme.mutedText).frame(width: 34, alignment: .leading)
                    Slider(
                        value: Binding(get: { sel.width }, set: { store.setSize(id: sel.id, width: $0, height: sel.height) }),
                        in: Double(sel.minSize.width)...maxW, step: 2
                    ).tint(store.theme.accent)
                    Text("\(Int(sel.width))").font(.system(size: 10, design: .monospaced)).foregroundColor(store.theme.accent).frame(width: 30, alignment: .trailing)
                }

                HStack(spacing: 10) {
                    Text("Cao").font(.system(size: 10.5, weight: .semibold, design: .monospaced)).foregroundColor(store.theme.mutedText).frame(width: 34, alignment: .leading)
                    Slider(
                        value: Binding(get: { sel.height }, set: { store.setSize(id: sel.id, width: sel.width, height: $0) }),
                        in: Double(sel.minSize.height)...560, step: 2
                    ).tint(store.theme.second)
                    Text("\(Int(sel.height))").font(.system(size: 10, design: .monospaced)).foregroundColor(store.theme.second).frame(width: 30, alignment: .trailing)
                }

                HStack(spacing: 10) {
                    Text("Bo").font(.system(size: 10.5, weight: .semibold, design: .monospaced)).foregroundColor(store.theme.mutedText).frame(width: 34, alignment: .leading)
                    Slider(
                        value: Binding(
                            get: { Double(sel.effectiveRadius(global: store.globalRadius)) },
                            set: { v in store.updatePiece(sel.id) { $0.customRadius = v } }
                        ),
                        in: 0...32, step: 1
                    ).tint(store.theme.accent)
                    Text("\(Int(sel.effectiveRadius(global: store.globalRadius)))").font(.system(size: 10, design: .monospaced)).foregroundColor(store.theme.primaryText).frame(width: 30, alignment: .trailing)
                }

                if sel.kind == .progressThin || sel.kind == .progressCard || sel.kind == .pulseDot || sel.kind == .statusPill {
                    motionRow(for: sel, options: (sel.kind == .progressThin || sel.kind == .progressCard) ? [.none, .progressRun] : [.none, .pulse])
                }

                HStack(spacing: 6) {
                    Button(action: {
                        StudioHaptics.selection()
                        store.updatePiece(sel.id) { $0.accentOn.toggle() }
                    }) {
                        Text(sel.accentOn ? "Nhấn: BẬT" : "Nhấn: TẮT")
                            .font(.system(size: 10.2, weight: .bold))
                            .foregroundColor(sel.accentOn ? store.theme.accentText : store.theme.primaryText)
                            .padding(.horizontal, 9).frame(height: 27)
                            .background(sel.accentOn ? store.theme.accent : store.theme.sunken)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)

                    Button(action: { store.sendToBack(sel.id) }) {
                        Text("Xuống dưới")
                            .font(.system(size: 10.2, weight: .semibold))
                            .foregroundColor(store.theme.primaryText)
                            .padding(.horizontal, 9).frame(height: 27)
                            .background(store.theme.sunken)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)

                    disabledTogglePill(sel)
                    Spacer()

                    Button("Đóng") {
                        withAnimation(.easeOut(duration: 0.16)) { activePopover = .none }
                    }
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(store.theme.mutedText)
                }
            }

            if sel.pieceType != .frame {
                HStack {
                    disabledTogglePill(sel)
                    Spacer()
                    Button("Đóng") {
                        withAnimation(.easeOut(duration: 0.16)) { activePopover = .none }
                    }
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(store.theme.mutedText)
                }
            }
        }
        .padding(12)
        .background(store.theme.card.opacity(0.96))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(store.theme.border, lineWidth: 1))
        .padding(.horizontal, 12)
    }

    private func disabledTogglePill(_ sel: CanvasPiece) -> some View {
        Button(action: {
            StudioHaptics.selection()
            store.updatePiece(sel.id) { $0.isDisabled.toggle() }
        }) {
            HStack(spacing: 4) {
                Image(systemName: sel.isDisabled ? "nosign" : "checkmark.circle")
                    .font(.system(size: 9.5, weight: .bold))
                Text(sel.isDisabled ? "Đã mờ" : "Bình thường")
                    .font(.system(size: 10, weight: .semibold))
            }
            .foregroundColor(sel.isDisabled ? .white : store.theme.mutedText)
            .padding(.horizontal, 9).frame(height: 26)
            .background(sel.isDisabled ? Color(studioHex: "#F8525E") : store.theme.sunken)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private func motionRow(for sel: CanvasPiece, options: [StudioMotionEffect]) -> some View {
        HStack(spacing: 6) {
            Text("Động").font(.system(size: 10, weight: .semibold, design: .monospaced)).foregroundColor(store.theme.mutedText)
            ForEach(options) { eff in
                let on = sel.motionEffect == eff
                Button(action: {
                    StudioHaptics.selection()
                    store.updatePiece(sel.id) { $0.motionEffect = eff }
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: eff.icon).font(.system(size: 9.5, weight: .bold))
                        Text(eff.title).font(.system(size: 10, weight: on ? .bold : .medium))
                    }
                    .foregroundColor(on ? store.theme.secondText : store.theme.primaryText)
                    .padding(.horizontal, 9).frame(height: 26)
                    .background(on ? store.theme.second : store.theme.sunken)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
            Spacer(minLength: 0)
        }
    }

    // MARK: - Inline Popover 2: "Khi bấm" Interactive Wiring (FULL Manual Icon/Tone/Text/Alert Support!)

    private func compactActionPopover(_ sel: CanvasPiece) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                Text("KHI BẤM Ở CHẾ ĐỘ XEM")
                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                    .foregroundColor(store.theme.second)
                Spacer()
                Button("Đóng") {
                    withAnimation(.easeOut(duration: 0.16)) { activePopover = .none }
                }
                .font(.system(size: 10.5, weight: .semibold))
                .foregroundColor(store.theme.mutedText)
            }

            // Action Type Pills (Includes new "Hộp Thoại" Alert!)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 5) {
                    ForEach(StudioTapActionType.allCases) { act in
                        let on = sel.tapAction == act
                        Button(action: {
                            StudioHaptics.selection()
                            store.updatePiece(sel.id) {
                                $0.tapAction = act
                                if act == .toggleState && $0.pieceType == .icon && $0.altSymbol.isEmpty {
                                    $0.altSymbol = StudioIconCatalog.oppositeSymbol(for: $0.iconSymbol)
                                }
                            }
                        }) {
                            HStack(spacing: 4) {
                                Image(systemName: act.icon).font(.system(size: 9.5, weight: .bold))
                                Text(act.title).font(.system(size: 10, weight: on ? .bold : .medium))
                            }
                            .foregroundColor(on ? store.theme.secondText : store.theme.primaryText)
                            .padding(.horizontal, 9).frame(height: 27)
                            .background(on ? store.theme.second : store.theme.sunken)
                            .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            // Target Picker: Chuyển Trang / Mở Bảng
            if sel.tapAction == .navigatePage || sel.tapAction == .openSheet {
                let wantSheet = (sel.tapAction == .openSheet)
                let candidates = wantSheet ? store.sheetPages : store.screenPages

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(candidates) { pg in
                            let on = sel.targetPageId == pg.id
                            Button(pg.name) {
                                StudioHaptics.selection()
                                store.updatePiece(sel.id) { $0.targetPageId = pg.id }
                            }
                            .font(.system(size: 10.5, weight: on ? .bold : .medium))
                            .foregroundColor(on ? store.theme.accentText : store.theme.primaryText)
                            .padding(.horizontal, 10).frame(height: 28)
                            .background(on ? store.theme.accent : store.theme.sunken)
                            .clipShape(Capsule())
                        }

                        Button(action: {
                            let newPg = store.addPage(kind: wantSheet ? .sheet : .screen, switchToIt: false)
                            store.updatePiece(sel.id) { $0.targetPageId = newPg.id }
                        }) {
                            HStack(spacing: 3) {
                                Image(systemName: "plus").font(.system(size: 9.5, weight: .bold))
                                Text(wantSheet ? "Tạo bảng" : "Tạo trang").font(.system(size: 10.2, weight: .bold))
                            }
                            .foregroundColor(store.theme.accent)
                            .padding(.horizontal, 10).frame(height: 28)
                            .background(store.theme.accent.opacity(0.14))
                            .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            // Target Picker: Hộp Thoại · Lỗi Chặn · Banner Đẩy · Đang Xử Lý
            if sel.tapAction == .openAlert || sel.tapAction == .showErrorAlert || sel.tapAction == .showPushBanner || sel.tapAction == .showLoadingThen {
                let titleHint: String = {
                    switch sel.tapAction {
                    case .showErrorAlert:  return "Tiêu đề lỗi (vd: Số dư không đủ)..."
                    case .showPushBanner:  return "Tiêu đề Banner đẩy (vd: Nhận +500K)..."
                    case .showLoadingThen: return "Chữ đang tải (vd: Đang xác thực...)..."
                    default:               return "Tiêu đề hộp thoại (vd: Xác nhận xóa?)..."
                    }
                }()
                let bodyHint: String = {
                    switch sel.tapAction {
                    case .showErrorAlert:  return "Nội dung báo lỗi chi tiết..."
                    case .showPushBanner:  return "Nội dung thông báo trượt trên cùng..."
                    case .showLoadingThen: return "Thông báo nhỏ sau khi tải xong (tùy chọn)..."
                    default:               return "Nội dung thông báo trong hộp thoại..."
                    }
                }()

                TextField(titleHint, text: Binding(
                    get: { sel.altText },
                    set: { v in store.updatePiece(sel.id) { $0.altText = v } }
                ))
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(store.theme.primaryText)
                .padding(.horizontal, 10).frame(height: 32)
                .background(store.theme.sunken)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                TextField(bodyHint, text: Binding(
                    get: { sel.actionToast },
                    set: { v in store.updatePiece(sel.id) { $0.actionToast = v } }
                ))
                .font(.system(size: 11.5))
                .foregroundColor(store.theme.primaryText)
                .padding(.horizontal, 10).frame(height: 32)
                .background(store.theme.sunken)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                if sel.tapAction == .showPushBanner || sel.tapAction == .showLoadingThen || sel.tapAction == .showErrorAlert {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            Button("Không chuyển") {
                                StudioHaptics.selection()
                                store.updatePiece(sel.id) { $0.targetPageId = "" }
                            }
                            .font(.system(size: 10, weight: sel.targetPageId.isEmpty ? .bold : .medium))
                            .foregroundColor(sel.targetPageId.isEmpty ? store.theme.accentText : store.theme.primaryText)
                            .padding(.horizontal, 9).frame(height: 26)
                            .background(sel.targetPageId.isEmpty ? store.theme.accent : store.theme.sunken)
                            .clipShape(Capsule())

                            ForEach(store.pages) { pg in
                                let on = sel.targetPageId == pg.id
                                Button(pg.name) {
                                    StudioHaptics.selection()
                                    store.updatePiece(sel.id) { $0.targetPageId = pg.id }
                                }
                                .font(.system(size: 10, weight: on ? .bold : .medium))
                                .foregroundColor(on ? store.theme.accentText : store.theme.primaryText)
                                .padding(.horizontal, 9).frame(height: 26)
                                .background(on ? store.theme.accent : store.theme.sunken)
                                .clipShape(Capsule())
                            }
                        }
                    }
                }
            }

            // Target Picker: Hiện / Ẩn Ô hoặc Chọn Ô Bị Rung Lắc Báo Lỗi
            if sel.tapAction == .toggleVisibility || sel.tapAction == .triggerShakeError {
                let others = store.pieces.filter { $0.id != sel.id }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(others) { other in
                            let on = sel.targetPieceId == other.id
                            Button(other.displayTitle) {
                                StudioHaptics.selection()
                                store.updatePiece(sel.id) { $0.targetPieceId = other.id }
                            }
                            .font(.system(size: 10.2, weight: on ? .bold : .medium))
                            .foregroundColor(on ? store.theme.accentText : store.theme.primaryText)
                            .padding(.horizontal, 10).frame(height: 27)
                            .background(on ? store.theme.accent : store.theme.sunken)
                            .clipShape(Capsule())
                        }
                    }
                }
            }

            // FULL Manual Toggle State Controls for ICON (Alt Symbol + Alt Color!) & BADGE (Alt Text + Alt Color!)
            if sel.tapAction == .toggleState {
                if sel.pieceType == .icon {
                    let suggested = StudioIconCatalog.oppositeSymbol(for: sel.iconSymbol)
                    let symList = [suggested] + StudioIconCatalog.quickAltSymbols.filter { $0 != suggested }
                    VStack(alignment: .leading, spacing: 6) {
                        Text("ĐỔI SANG ICON & MÀU NÀO KHI BẤM:")
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .foregroundColor(store.theme.mutedText)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 6) {
                                ForEach(symList, id: \.self) { sym in
                                    let on = sel.altSymbol == sym
                                    Button(action: {
                                        StudioHaptics.selection()
                                        store.updatePiece(sel.id) { $0.altSymbol = sym }
                                    }) {
                                        Image(systemName: sym)
                                            .font(.system(size: 15, weight: .semibold))
                                            .foregroundColor(on ? store.theme.accentText : store.theme.primaryText)
                                            .frame(width: 32, height: 32)
                                            .background(on ? store.theme.accent : store.theme.sunken)
                                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        toneRow(selected: sel.altTone ?? sel.semanticTone) { tone in
                            store.updatePiece(sel.id) { $0.altTone = tone }
                        }
                    }
                } else if sel.pieceType == .badge {
                    TextField("Chữ khi đổi trạng thái (vd: Đang Follow ✓)...", text: Binding(
                        get: { sel.altText },
                        set: { v in store.updatePiece(sel.id) { $0.altText = v } }
                    ))
                    .font(.system(size: 12))
                    .foregroundColor(store.theme.primaryText)
                    .padding(.horizontal, 10).frame(height: 32)
                    .background(store.theme.sunken)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                    toneRow(selected: sel.altTone ?? sel.semanticTone) { tone in
                        store.updatePiece(sel.id) { $0.altTone = tone }
                    }
                }
            }

            if sel.tapAction != .none && sel.tapAction != .openAlert && sel.tapAction != .showErrorAlert && sel.tapAction != .showPushBanner && sel.tapAction != .showLoadingThen {
                TextField("Thông báo hiện ra khi bấm (tùy chọn)...", text: Binding(
                    get: { sel.actionToast },
                    set: { v in store.updatePiece(sel.id) { $0.actionToast = v } }
                ))
                .font(.system(size: 11.5))
                .foregroundColor(store.theme.primaryText)
                .padding(.horizontal, 10).frame(height: 32)
                .background(store.theme.sunken)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }

            // Hidden By Default & Disabled Pills
            HStack(spacing: 7) {
                Button(action: {
                    StudioHaptics.selection()
                    store.updatePiece(sel.id) { $0.isHiddenByDefault.toggle() }
                }) {
                    HStack(spacing: 5) {
                        Image(systemName: sel.isHiddenByDefault ? "eye.slash.fill" : "eye.fill")
                            .font(.system(size: 10, weight: .bold))
                        Text(sel.isHiddenByDefault ? "Ẩn lúc đầu" : "Hiện sẵn")
                            .font(.system(size: 10, weight: .semibold))
                    }
                    .foregroundColor(sel.isHiddenByDefault ? store.theme.accentText : store.theme.mutedText)
                    .padding(.horizontal, 10).frame(height: 26)
                    .background(sel.isHiddenByDefault ? store.theme.accent : store.theme.sunken)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)

                disabledTogglePill(sel)
                Spacer()
            }
        }
        .padding(12)
        .background(store.theme.card.opacity(0.96))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(store.theme.second.opacity(0.45), lineWidth: 1))
        .padding(.horizontal, 12)
    }

    private func toneRow(selected: StudioSemanticTone, onPick: @escaping (StudioSemanticTone) -> Void) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(StudioSemanticTone.allCases) { tone in
                    let on = selected == tone
                    Button(action: {
                        StudioHaptics.selection()
                        onPick(tone)
                    }) {
                        HStack(spacing: 4) {
                            Circle()
                                .fill(tone.color(theme: store.theme))
                                .frame(width: 8.5, height: 8.5)
                            Text(tone.title)
                                .font(.system(size: 10, weight: on ? .bold : .medium))
                                .foregroundColor(on ? store.theme.accentText : store.theme.primaryText)
                        }
                        .padding(.horizontal, 9).frame(height: 26)
                        .background(on ? store.theme.accent : store.theme.sunken)
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

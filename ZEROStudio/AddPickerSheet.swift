import SwiftUI

private enum AddMainTab: String, CaseIterable, Identifiable {
    case frames  = "Khung"
    case widgets = "Động"
    case icons   = "Icon"
    case badges  = "Nhãn"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .frames:  return "square.grid.2x2.fill"
        case .widgets: return "switch.2"
        case .icons:   return "sparkles"
        case .badges:  return "tag.fill"
        }
    }

    var countLabel: String {
        switch self {
        case .frames:  return "21"
        case .widgets: return "\(StudioWidgetKind.allCases.count)"
        case .icons:   return "\(StudioIconCatalog.allIcons.count)"
        case .badges:  return "\(StudioBadgeCatalog.allBadges.count + ZeroBadgeCatalog.all.count)"
        }
    }
}

private enum BadgeSubTab: String, CaseIterable, Identifiable {
    case classic = "Nhãn Tĩnh"
    case fx      = "Nhãn Động FX"
    case custom  = "Tự Tạo"

    var id: String { rawValue }
}

struct AddPickerSheet: View {
    @ObservedObject var store: CanvasStore
    @Environment(\.dismiss) private var dismiss

    @State private var mainTab: AddMainTab = .frames
    @State private var widgetGroup: StudioWidgetGroup = .switches

    // Icon tab state
    @State private var iconGroup: StudioIconGroup = .admin
    @State private var iconSearch: String = ""

    // Badge tab state
    @State private var badgeSubTab: BadgeSubTab = .classic
    @State private var staticGroup: StudioBadgeGroup = .admin
    @State private var staticSearch: String = ""

    @State private var fxCategory: ZeroBadgeCategory = .vip
    @State private var fxVipSeriesId: String = "vip_gold"
    @State private var fxSearch: String = ""

    // Custom badge creator state (18 clean swatches)
    @State private var customText: String = "VIP PRO"
    @State private var customIcon: String = "crown.fill"
    @State private var customSymbolInput: String = ""
    @State private var customShape: ZeroBadgeShape = .gradient
    @State private var customAnim: ZeroBadgeAnim = .starFlare
    @State private var customPrimaryHex: String = "#FFD700"
    @State private var customSecondaryHex: String = "#FF6B00"
    @State private var editingCustomId: String? = nil

    var body: some View {
        NavigationView {
            ZStack {
                ZeroTheme.bgOuter.ignoresSafeArea()

                VStack(spacing: 0) {
                    mainTabBar
                        .padding(.horizontal, 12)
                        .padding(.top, 8)
                        .padding(.bottom, 10)

                    Rectangle().fill(ZeroTheme.hairline).frame(height: 1)

                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 14) {
                            switch mainTab {
                            case .frames:  framesTabContent
                            case .widgets: widgetsTabContent
                            case .icons:   iconsTabContent
                            case .badges:  badgesTabContent
                            }
                        }
                        .padding(12)
                        .padding(.bottom, 26)
                    }
                    .scrollDismissesKeyboard(.interactively)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    HStack(spacing: 6) {
                        Circle().fill(ZeroTheme.cyan).frame(width: 7.5, height: 7.5)
                        Text("THÊM THÀNH PHẦN")
                            .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                            .foregroundColor(ZeroTheme.textWhite)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 10) {
                        Button(action: {
                            store.addText()
                            dismiss()
                        }) {
                            HStack(spacing: 4) {
                                Image(systemName: "textformat")
                                    .font(.system(size: 11, weight: .bold))
                                Text("Text")
                                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                            }
                            .foregroundColor(ZeroTheme.green)
                            .padding(.horizontal, 8).padding(.vertical, 4)
                            .background(ZeroTheme.badgeGreenBg)
                            .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)

                        Button("Xong") {
                            StudioHaptics.light()
                            dismiss()
                        }
                        .font(.system(size: 12.5, weight: .bold, design: .monospaced))
                        .foregroundColor(ZeroTheme.cyan)
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Top 3 Main Tabs (Khung · Icon · Nhãn)

    private var mainTabBar: some View {
        HStack(spacing: 5) {
            ForEach(AddMainTab.allCases) { tab in
                let active = mainTab == tab
                Button(action: {
                    StudioHaptics.selection()
                    withAnimation(.easeOut(duration: 0.16)) { mainTab = tab }
                }) {
                    VStack(spacing: 2) {
                        HStack(spacing: 3.5) {
                            Image(systemName: tab.icon)
                                .font(.system(size: 10.2, weight: .bold))
                            Text(tab.rawValue)
                                .font(.system(size: 11, weight: active ? .bold : .semibold, design: .monospaced))
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                        Text(tab.countLabel)
                            .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                            .foregroundColor(active ? ZeroTheme.cyan : ZeroTheme.textMuted)
                    }
                    .foregroundColor(active ? ZeroTheme.cyan : ZeroTheme.textPrimary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 40)
                    .background(active ? ZeroTheme.bgBtnPrimary : ZeroTheme.bgInner)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(active ? ZeroTheme.cyan.opacity(0.65) : ZeroTheme.hairline, lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    // =========================================================================
    // MARK: - TAB 1: EXACTLY 15 CORE FRAMES (3 GROUPS)
    // =========================================================================

    private var framesTabContent: some View {
        VStack(alignment: .leading, spacing: 14) {
            // MARK: - PHỤ KIỆN ĐÚC SẴN APPLE · IPHONE 18 (KÍNH LỎNG & TRÀN VIỀN)
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    Image(systemName: "apple.logo")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(ZeroTheme.cyan)
                    Text("PHỤ KIỆN KÍNH LỎNG · IPHONE 18 (6)")
                        .font(.system(size: 10.2, weight: .bold, design: .monospaced))
                        .foregroundColor(ZeroTheme.cyan)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(StudioAppleAccessoryPreset.allCases) { acc in
                            Button(action: {
                                store.addAppleAccessory(acc)
                                dismiss()
                            }) {
                                HStack(spacing: 7) {
                                    Image(systemName: acc.icon)
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundColor(acc.accent)
                                        .frame(width: 26, height: 26)
                                        .background(.ultraThinMaterial)
                                        .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                                    VStack(alignment: .leading, spacing: 1.5) {
                                        Text(acc.title)
                                            .font(.system(size: 10, weight: .bold, design: .rounded))
                                            .foregroundColor(.white)
                                        Text(acc.subtitle)
                                            .font(.system(size: 8.6, design: .monospaced))
                                            .foregroundColor(ZeroTheme.textMuted)
                                    }
                                }
                                .padding(.horizontal, 10).padding(.vertical, 8)
                                .background(
                                    StudioSurfaceBackground(style: store.workspaceStyle, accent: acc.accent, radius: 12)
                                )
                            }
                            .buttonStyle(ZeroScaleButtonStyle(scale: 0.95))
                        }
                    }
                }
            }

            Rectangle().fill(ZeroTheme.hairline).frame(height: 1)

            // MARK: - 6 SEPARATED COLOR-CODED CATEGORY ITEMS (EACH WITH ITS OWN SUB-TAB!)
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    Image(systemName: "rectangle.stack.fill.badge.plus")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(ZeroTheme.green)
                    Text("Ô DANH MỤC TÁCH MÀU (CÓ SẴN TAB CON)")
                        .font(.system(size: 10.2, weight: .bold, design: .monospaced))
                        .foregroundColor(ZeroTheme.green)
                }

                Text("Mỗi ô tách riêng theo màu & tự có viên màu nối sẵn Tab con. Bấm viên màu ở góc để nhảy qua sửa ngay.")
                    .font(.system(size: 9.8, design: .monospaced))
                    .foregroundColor(ZeroTheme.textMuted)

                LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                    ForEach(StudioColorCategoryPreset.allCases) { preset in
                        let col = preset.tone.color
                        Button(action: {
                            store.addColorCategory(preset)
                            dismiss()
                        }) {
                            VStack(alignment: .leading, spacing: 7) {
                                ZStack(alignment: .topTrailing) {
                                    HStack(spacing: 8) {
                                        if preset == .topExpand {
                                            VStack(spacing: 4) {
                                                HStack(spacing: 4) {
                                                    Circle().fill(col).frame(width: 6, height: 6)
                                                    RoundedRectangle(cornerRadius: 2).fill(ZeroTheme.borderInner.opacity(0.6)).frame(width: 44, height: 5)
                                                    Spacer()
                                                }
                                                Capsule().fill(ZeroTheme.borderInner.opacity(0.5)).frame(width: 24, height: 2.5)
                                            }
                                            .padding(.horizontal, 8)
                                        } else {
                                            RoundedRectangle(cornerRadius: 2)
                                                .fill(col)
                                                .frame(width: 3.5, height: 22)
                                                .padding(.leading, 8)
                                            Spacer()
                                        }
                                    }
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 36)
                                    .background(ZeroTheme.bgOuter)
                                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                                            .stroke(col.opacity(0.45), lineWidth: 1)
                                    )

                                    Text("→ \(preset.pillLabel)")
                                        .font(.system(size: 8.2, weight: .bold, design: .monospaced))
                                        .foregroundColor(preset.tone.onSolidText)
                                        .padding(.horizontal, 6).padding(.vertical, 2)
                                        .background(col)
                                        .clipShape(Capsule())
                                        .offset(x: -4, y: -5)
                                }
                                .padding(.top, 5)

                                HStack(spacing: 4) {
                                    Text(preset.title)
                                        .font(.system(size: 9.8, weight: .bold, design: .monospaced))
                                        .foregroundColor(ZeroTheme.textWhite)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.75)
                                    Spacer(minLength: 2)
                                    Image(systemName: "plus.circle.fill")
                                        .font(.system(size: 13))
                                        .foregroundColor(col)
                                }
                            }
                            .padding(8)
                            .background(ZeroTheme.bgInner)
                            .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).stroke(col.opacity(0.32), lineWidth: 1))
                        }
                        .buttonStyle(ZeroScaleButtonStyle(scale: 0.95))
                    }
                }
            }

            Rectangle().fill(ZeroTheme.hairline).frame(height: 1)

            Button(action: {
                StudioHaptics.selection()
                store.spawnEmptyShellByDefault.toggle()
            }) {
                HStack(spacing: 8) {
                    Image(systemName: store.spawnEmptyShellByDefault ? "checkmark.square.fill" : "square")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(store.spawnEmptyShellByDefault ? ZeroTheme.green : ZeroTheme.textMuted)
                    Text("Thả khung vỏ trống (không chữ sẵn)")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundColor(ZeroTheme.textWhite)
                    Spacer()
                    Text(store.spawnEmptyShellByDefault ? "BẬT" : "TẮT")
                        .font(.system(size: 9.8, weight: .bold, design: .monospaced))
                        .foregroundColor(store.spawnEmptyShellByDefault ? ZeroTheme.bgOuter : ZeroTheme.textMuted)
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(store.spawnEmptyShellByDefault ? ZeroTheme.green : ZeroTheme.bgInput)
                        .clipShape(Capsule())
                }
                .padding(.horizontal, 11).frame(height: 38)
                .background(ZeroTheme.bgInner)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(store.spawnEmptyShellByDefault ? ZeroTheme.green.opacity(0.5) : ZeroTheme.hairline, lineWidth: 1))
            }
            .buttonStyle(.plain)

            ForEach(StudioFrameGroup.allCases) { group in
                let kinds = StudioFrameKind.allCases.filter { $0.group == group }
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 6) {
                        Image(systemName: group.icon)
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(ZeroTheme.cyan)
                        Text(group.title.uppercased())
                            .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                            .foregroundColor(ZeroTheme.cyan)
                    }

                    VStack(spacing: 8) {
                        ForEach(kinds) { kind in
                            framePreviewCard(kind)
                        }
                    }
                }
            }
        }
    }

    private func framePreviewCard(_ kind: StudioFrameKind) -> some View {
        let previewPiece = CanvasPiece(
            pieceType: .frame,
            frameKind: kind,
            x: 0, y: 0,
            width: min(320, Double(kind.defaultSize.width)),
            height: min(kind == .sectionContainer ? 104 : 84, Double(kind.defaultSize.height)),
            zIndex: 1,
            cornerRadius: kind.defaultRadius,
            titleText: kind.defaultTitleText,
            subText: kind.defaultSubText,
            tone: kind.defaultTone,
            isToggledOn: true
        )

        return Button(action: {
            store.addFrame(kind)
            dismiss()
        }) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 7) {
                    Text(kind.code)
                        .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                        .foregroundColor(ZeroTheme.cyan)
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .background(ZeroTheme.badgeCyanBg)
                        .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))

                    VStack(alignment: .leading, spacing: 1) {
                        Text(kind.title)
                            .font(.system(size: 12.2, weight: .bold, design: .monospaced))
                            .foregroundColor(ZeroTheme.textWhite)
                        Text(kind.subtitle)
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundColor(ZeroTheme.textMuted)
                            .lineLimit(1)
                    }

                    Spacer(minLength: 4)

                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 17))
                        .foregroundColor(ZeroTheme.green)
                }

                // Crisp live scaled preview of the frame
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(ZeroTheme.bgOuter)
                    PureFramePieceView(piece: previewPiece, isPreviewMode: false)
                        .scaleEffect(kind == .actionButton ? 0.92 : 0.86)
                        .allowsHitTesting(false)
                }
                .frame(maxWidth: .infinity)
                .frame(height: kind == .dividerLine ? 32 : (kind == .statusStrip2Tier || kind == .sectionContainer || kind == .multiTextArea || kind == .statMetricCard || kind == .emptyStateCard ? 92 : 66))
                .clipped()
            }
            .padding(10)
            .background(ZeroTheme.bgInner)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(ZeroTheme.hairline, lineWidth: 1))
        }
        .buttonStyle(ZeroScaleButtonStyle())
    }

    // =========================================================================
    // MARK: - TAB 2: LIVE INTERACTIVE WIDGETS (8 SWITCHES · 10 LOADERS · 8 STATUS DOTS)
    // =========================================================================

    private var widgetsTabContent: some View {
        let items = StudioWidgetKind.allCases.filter { $0.group == widgetGroup }

        return VStack(alignment: .leading, spacing: 11) {
            HStack(spacing: 6) {
                ForEach(StudioWidgetGroup.allCases) { grp in
                    let on = widgetGroup == grp
                    let cnt = StudioWidgetKind.allCases.filter { $0.group == grp }.count
                    Button(action: {
                        StudioHaptics.selection()
                        withAnimation(.easeOut(duration: 0.16)) { widgetGroup = grp }
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: grp.icon).font(.system(size: 10, weight: .bold))
                            Text("\(grp.title) (\(cnt))")
                                .font(.system(size: 10.2, weight: on ? .bold : .medium, design: .monospaced))
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                        }
                        .foregroundColor(on ? ZeroTheme.green : ZeroTheme.textPrimary)
                        .frame(maxWidth: .infinity).frame(height: 32)
                        .background(on ? ZeroTheme.badgeGreenBg : ZeroTheme.bgInner)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .stroke(on ? ZeroTheme.green.opacity(0.55) : ZeroTheme.hairline, lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }

            Text(widgetGroupHint)
                .font(.system(size: 10, design: .monospaced))
                .foregroundColor(ZeroTheme.textMuted)

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                ForEach(items) { kind in
                    let sz = previewWidgetSize(for: kind)
                    Button(action: {
                        store.addWidget(kind)
                        dismiss()
                    }) {
                        VStack(spacing: 8) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 9, style: .continuous)
                                    .fill(ZeroTheme.bgOuter)
                                LiveWidgetPieceView(
                                    kind: kind,
                                    width: sz.width,
                                    height: sz.height,
                                    tone: kind.defaultTone,
                                    isOn: true,
                                    titleText: kind.defaultTitleText,
                                    isPreviewMode: false
                                )
                                .allowsHitTesting(false)
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .clipped()

                            HStack(spacing: 4) {
                                Text(kind.title)
                                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                                    .foregroundColor(ZeroTheme.textWhite)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.76)
                                Spacer(minLength: 2)
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 13))
                                    .foregroundColor(ZeroTheme.green)
                            }
                        }
                        .padding(8)
                        .background(ZeroTheme.bgInner)
                        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).stroke(ZeroTheme.hairline, lineWidth: 1))
                    }
                    .buttonStyle(ZeroScaleButtonStyle(scale: 0.95))
                }
            }
        }
    }

    private var widgetGroupHint: String {
        switch widgetGroup {
        case .switches:   return "Chạm để thả · Ở chế độ Xem bấm bật/tắt sống nảy lò xo chuẩn Apple."
        case .loaders:    return "Chạy động mượt 60fps · Bấm vào ở chế độ Xem để Tạm dừng / Chạy lại."
        case .statusDots: return "Chấm động báo trạng thái Server · Bấm ở chế độ Xem để đảo ONLINE ↔ OFFLINE."
        }
    }

    private func previewWidgetSize(for kind: StudioWidgetKind) -> CGSize {
        let def = kind.defaultSize
        return CGSize(width: min(136, def.width), height: min(44, def.height))
    }

    // =========================================================================
    // MARK: - TAB 2: COMPLETE ICON VAULT (270+ SF SYMBOLS · 8 GROUPS)
    // =========================================================================

    private var filteredIcons: [StudioIconPreset] {
        let q = iconSearch.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !q.isEmpty {
            return StudioIconCatalog.allIcons.filter {
                $0.title.lowercased().contains(q) || $0.symbol.lowercased().contains(q)
            }
        }
        return StudioIconCatalog.icons(in: iconGroup)
    }

    private var iconsTabContent: some View {
        VStack(alignment: .leading, spacing: 10) {
            searchInputBox(placeholder: "Tìm trong \(StudioIconCatalog.allIcons.count) icon...", text: $iconSearch)

            if iconSearch.isEmpty {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 4), spacing: 6) {
                    ForEach(StudioIconGroup.allCases) { grp in
                        let on = iconGroup == grp
                        Button(action: {
                            StudioHaptics.selection()
                            iconGroup = grp
                        }) {
                            Text(grp.shortTitle)
                                .font(.system(size: 10, weight: on ? .bold : .medium, design: .monospaced))
                                .foregroundColor(on ? ZeroTheme.cyan : ZeroTheme.textMuted)
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                                .frame(maxWidth: .infinity).frame(height: 29)
                                .background(on ? ZeroTheme.bgBtnPrimary : ZeroTheme.bgInner)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(on ? ZeroTheme.cyan.opacity(0.6) : ZeroTheme.hairline, lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            let list = filteredIcons
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 7), count: 4), spacing: 7) {
                ForEach(list) { preset in
                    Button(action: {
                        store.addIcon(preset)
                        dismiss()
                    }) {
                        VStack(spacing: 6) {
                            Image(systemName: preset.symbol)
                                .font(.system(size: 21, weight: .semibold))
                                .foregroundColor(preset.tone.color)
                                .frame(height: 28)
                            Text(preset.title)
                                .font(.system(size: 9.2, weight: .medium, design: .monospaced))
                                .foregroundColor(ZeroTheme.textPrimary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.72)
                        }
                        .padding(.horizontal, 4)
                        .padding(.vertical, 9)
                        .frame(maxWidth: .infinity)
                        .background(ZeroTheme.bgInner)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(ZeroTheme.hairline, lineWidth: 1))
                    }
                    .buttonStyle(ZeroScaleButtonStyle(scale: 0.94))
                }
            }
        }
    }

    // =========================================================================
    // MARK: - TAB 3: COMPLETE BADGE VAULT (STATIC 266 + FX 405 + CUSTOM)
    // =========================================================================

    private var badgesTabContent: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                ForEach(BadgeSubTab.allCases) { st in
                    let on = badgeSubTab == st
                    Button(action: {
                        StudioHaptics.selection()
                        badgeSubTab = st
                    }) {
                        Text(st.rawValue)
                            .font(.system(size: 10.8, weight: on ? .bold : .medium, design: .monospaced))
                            .foregroundColor(on ? ZeroTheme.green : ZeroTheme.textMuted)
                            .frame(maxWidth: .infinity).frame(height: 31)
                            .background(on ? ZeroTheme.badgeGreenBg : ZeroTheme.bgInner)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(on ? ZeroTheme.green.opacity(0.55) : ZeroTheme.hairline, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
            }

            switch badgeSubTab {
            case .classic: staticBadgesSection
            case .fx:      fxBadgesSection
            case .custom:  customBadgeCreatorSection
            }
        }
    }

    private var filteredStaticBadges: [StudioBadgePreset] {
        let q = staticSearch.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !q.isEmpty {
            return StudioBadgeCatalog.allBadges.filter { $0.text.lowercased().contains(q) }
        }
        return StudioBadgeCatalog.badges(in: staticGroup)
    }

    private var staticBadgesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            searchInputBox(placeholder: "Tìm trong \(StudioBadgeCatalog.allBadges.count) nhãn tĩnh...", text: $staticSearch)

            if staticSearch.isEmpty {
                HStack(spacing: 5) {
                    ForEach(StudioBadgeGroup.allCases) { grp in
                        let on = staticGroup == grp
                        Button(action: {
                            StudioHaptics.selection()
                            staticGroup = grp
                        }) {
                            Text(grp.shortTitle)
                                .font(.system(size: 9.8, weight: on ? .bold : .medium, design: .monospaced))
                                .foregroundColor(on ? ZeroTheme.cyan : ZeroTheme.textMuted)
                                .lineLimit(1).minimumScaleFactor(0.75)
                                .frame(maxWidth: .infinity).frame(height: 28)
                                .background(on ? ZeroTheme.bgBtnPrimary : ZeroTheme.bgInner)
                                .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 7, style: .continuous).stroke(on ? ZeroTheme.cyan.opacity(0.6) : ZeroTheme.hairline, lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                ForEach(filteredStaticBadges) { preset in
                    let pw: CGFloat = preset.style == .counterDot
                        ? (preset.text.count <= 1 ? 24 : (preset.text.count == 2 ? 30 : 38))
                        : (preset.style == .starRating ? 114 : (preset.style == .countdown ? 92 : min(142, max(62, CGFloat(preset.text.count) * 8.2 + 34))))

                    Button(action: {
                        store.addStaticBadge(preset)
                        dismiss()
                    }) {
                        VStack(spacing: 6) {
                            PureBadgePieceView(
                                text: preset.text,
                                style: preset.style,
                                symbol: preset.symbol,
                                tone: preset.tone,
                                width: pw,
                                height: preset.style == .counterDot ? 22 : 27
                            )
                            Text(preset.style.title)
                                .font(.system(size: 9, design: .monospaced))
                                .foregroundColor(ZeroTheme.textMuted)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 62)
                        .background(ZeroTheme.bgInner)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(ZeroTheme.hairline, lineWidth: 1))
                    }
                    .buttonStyle(ZeroScaleButtonStyle(scale: 0.95))
                }
            }
        }
    }

    private var filteredFxBadges: [ZeroBadgeSpec] {
        let q = fxSearch.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !q.isEmpty {
            return ZeroBadgeCatalog.all.filter {
                $0.name.lowercased().contains(q) || $0.text.lowercased().contains(q)
            }
        }
        if fxCategory == .vip {
            return ZeroBadgeCatalog.vipBadges(in: fxVipSeriesId)
        }
        return ZeroBadgeCatalog.badges(in: fxCategory)
    }

    private var fxBadgesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            searchInputBox(placeholder: "Tìm trong \(ZeroBadgeCatalog.all.count) nhãn động FX...", text: $fxSearch)

            if fxSearch.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(ZeroBadgeCategory.allCases) { cat in
                            let on = fxCategory == cat
                            Button(action: {
                                StudioHaptics.selection()
                                fxCategory = cat
                            }) {
                                HStack(spacing: 4) {
                                    Image(systemName: cat.icon).font(.system(size: 10))
                                    Text(cat.rawValue)
                                        .font(.system(size: 10.2, weight: on ? .bold : .medium, design: .monospaced))
                                }
                                .foregroundColor(on ? ZeroTheme.gold : ZeroTheme.textPrimary)
                                .padding(.horizontal, 9).frame(height: 29)
                                .background(on ? ZeroTheme.badgeAmberBg : ZeroTheme.bgInner)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(on ? ZeroTheme.gold.opacity(0.65) : ZeroTheme.hairline, lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                if fxCategory == .vip {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(ZeroBadgeCatalog.vipSeriesList) { series in
                                let on = fxVipSeriesId == series.id
                                Button(action: {
                                    StudioHaptics.selection()
                                    fxVipSeriesId = series.id
                                }) {
                                    HStack(spacing: 4) {
                                        Image(systemName: series.icon).font(.system(size: 10))
                                        Text(series.name)
                                            .font(.system(size: 10, weight: on ? .bold : .medium, design: .monospaced))
                                    }
                                    .foregroundColor(on ? ZeroTheme.cyan : ZeroTheme.textMuted)
                                    .padding(.horizontal, 9).frame(height: 27)
                                    .background(on ? ZeroTheme.bgBtnPrimary : ZeroTheme.bgInput)
                                    .clipShape(Capsule())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                ForEach(filteredFxBadges) { spec in
                    Button(action: {
                        store.addFxBadge(spec)
                        dismiss()
                    }) {
                        VStack(spacing: 7) {
                            ZeroBadgeView(spec: spec, compact: false, animated: true)
                                .frame(height: 28)
                            Text(spec.name)
                                .font(.system(size: 9.2, design: .monospaced))
                                .foregroundColor(ZeroTheme.textMuted)
                                .lineLimit(1)
                        }
                        .padding(.horizontal, 6).padding(.vertical, 10)
                        .frame(maxWidth: .infinity)
                        .background(ZeroTheme.bgInner)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(ZeroTheme.hairline, lineWidth: 1))
                    }
                    .buttonStyle(ZeroScaleButtonStyle(scale: 0.95))
                }
            }
        }
    }

    // MARK: - Custom Badge Creator (Unlimited)

    private var draftCustomSpec: ZeroBadgeSpec {
        let effIcon = customSymbolInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? customIcon
            : customSymbolInput.trimmingCharacters(in: .whitespacesAndNewlines)
        let clean = customText.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalText = (customShape == .iconOnly) ? "" : (clean.isEmpty ? "NHÃN MỚI" : clean)
        return ZeroBadgeSpec(
            id: editingCustomId ?? "custom_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))",
            name: clean.isEmpty ? "Nhãn Tự Tạo" : clean,
            category: .vip,
            text: finalText,
            icon: effIcon,
            primaryHex: customPrimaryHex,
            secondaryHex: customSecondaryHex,
            anim: customAnim,
            shape: customShape
        )
    }

    private var customBadgeCreatorSection: some View {
        VStack(alignment: .leading, spacing: 11) {
            // Live Preview Stage
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(ZeroTheme.bgInner)
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color(zeroHex: customPrimaryHex).opacity(0.5), lineWidth: 1))
                VStack(spacing: 7) {
                    ZeroBadgeView(spec: draftCustomSpec, compact: false, animated: true, targetHeight: 34)
                        .id("\(customAnim.rawValue)_\(customShape.rawValue)_\(customPrimaryHex)_\(customSecondaryHex)")
                    Text("\(customShape.title.uppercased()) · \(customAnim.title.uppercased())")
                        .font(.system(size: 8.8, weight: .bold, design: .monospaced))
                        .foregroundColor(ZeroTheme.textMuted)
                }
            }
            .frame(maxWidth: .infinity).frame(height: 86)

            TextField("Gõ chữ nhãn bất kỳ...", text: $customText)
                .font(.system(size: 12.5, weight: .bold, design: .monospaced))
                .foregroundColor(ZeroTheme.textWhite)
                .padding(.horizontal, 10).frame(height: 36)
                .background(ZeroTheme.bgInputActive)
                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(ZeroTheme.hairline, lineWidth: 1))

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 5) {
                    ForEach(ZeroBadgePalette.quickIcons, id: \.symbol) { item in
                        let on = customSymbolInput.isEmpty && customIcon == item.symbol
                        Button(action: {
                            StudioHaptics.selection()
                            customSymbolInput = ""
                            customIcon = item.symbol
                        }) {
                            Group {
                                if item.symbol.isEmpty {
                                    Text("Không").font(.system(size: 9.8, weight: .bold, design: .monospaced))
                                } else {
                                    Image(systemName: item.symbol).font(.system(size: 12, weight: .semibold))
                                }
                            }
                            .foregroundColor(on ? ZeroTheme.cyan : ZeroTheme.textPrimary)
                            .padding(.horizontal, 9).frame(height: 29)
                            .background(on ? ZeroTheme.bgBtnPrimary : ZeroTheme.bgInner)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 5) {
                    ForEach(ZeroBadgeShape.allCases) { sh in
                        let on = customShape == sh
                        Button(sh.title) {
                            StudioHaptics.selection()
                            customShape = sh
                        }
                        .font(.system(size: 10, weight: on ? .bold : .medium, design: .monospaced))
                        .foregroundColor(on ? ZeroTheme.cyan : ZeroTheme.textPrimary)
                        .padding(.horizontal, 10).frame(height: 27)
                        .background(on ? ZeroTheme.bgBtnPrimary : ZeroTheme.bgInner)
                        .clipShape(Capsule())
                    }
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 5) {
                    ForEach(ZeroBadgeAnim.allCases) { an in
                        let on = customAnim == an
                        Button(an.title) {
                            StudioHaptics.selection()
                            customAnim = an
                        }
                        .font(.system(size: 10, weight: on ? .bold : .medium, design: .monospaced))
                        .foregroundColor(on ? ZeroTheme.green : ZeroTheme.textPrimary)
                        .padding(.horizontal, 10).frame(height: 27)
                        .background(on ? ZeroTheme.badgeGreenBg : ZeroTheme.bgInner)
                        .clipShape(Capsule())
                    }
                }
            }

            swatchRow(label: "Chính", selected: $customPrimaryHex)
            swatchRow(label: "Phụ", selected: $customSecondaryHex)

            HStack(spacing: 8) {
                Button(action: {
                    store.saveCustomBadge(draftCustomSpec)
                    editingCustomId = nil
                }) {
                    Text(editingCustomId != nil ? "Cập Nhật Kho" : "Lưu Kho Riêng")
                        .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                        .foregroundColor(ZeroTheme.cyan)
                        .frame(maxWidth: .infinity).frame(height: 38)
                        .background(ZeroTheme.bgBtnPrimary)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(ZeroScaleButtonStyle())

                Button(action: {
                    store.addFxBadge(draftCustomSpec)
                    dismiss()
                }) {
                    Text("Thả Lên Màn")
                        .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                        .foregroundColor(ZeroTheme.green)
                        .frame(maxWidth: .infinity).frame(height: 38)
                        .background(ZeroTheme.badgeGreenBg)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(ZeroScaleButtonStyle())
            }

            if !store.customBadges.isEmpty {
                Text("KHO NHÃN RIÊNG (\(store.customBadges.count))")
                    .font(.system(size: 9.8, weight: .bold, design: .monospaced))
                    .foregroundColor(ZeroTheme.textMuted)
                    .padding(.top, 4)

                LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                    ForEach(store.customBadges) { saved in
                        VStack(spacing: 6) {
                            Button(action: {
                                store.addFxBadge(saved)
                                dismiss()
                            }) {
                                ZeroBadgeView(spec: saved, compact: false, animated: true)
                                    .frame(maxWidth: .infinity).frame(height: 44)
                                    .background(ZeroTheme.bgOuter)
                                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            }
                            .buttonStyle(ZeroScaleButtonStyle(scale: 0.95))

                            HStack {
                                Text(saved.anim.title)
                                    .font(.system(size: 9, design: .monospaced))
                                    .foregroundColor(ZeroTheme.textMuted)
                                Spacer()
                                Button(action: {
                                    editingCustomId = saved.id
                                    customText = saved.text
                                    customIcon = saved.icon
                                    customShape = saved.shape
                                    customAnim = saved.anim
                                    customPrimaryHex = saved.primaryHex
                                    customSecondaryHex = saved.secondaryHex
                                }) {
                                    Image(systemName: "pencil").font(.system(size: 10)).foregroundColor(ZeroTheme.cyan)
                                }.buttonStyle(.plain)
                                Button(action: { store.deleteCustomBadge(saved.id) }) {
                                    Image(systemName: "trash").font(.system(size: 10)).foregroundColor(ZeroTheme.red)
                                }.buttonStyle(.plain)
                            }
                        }
                        .padding(8)
                        .background(ZeroTheme.bgInner)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(ZeroTheme.hairline, lineWidth: 1))
                    }
                }
            }
        }
    }

    private func swatchRow(label: String, selected: Binding<String>) -> some View {
        HStack(spacing: 6) {
            Text(label)
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .foregroundColor(ZeroTheme.textMuted)
                .frame(width: 38, alignment: .leading)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(ZeroBadgePalette.swatches, id: \.hex) { sw in
                        let on = selected.wrappedValue.uppercased() == sw.hex.uppercased()
                        Button(action: {
                            StudioHaptics.selection()
                            selected.wrappedValue = sw.hex
                        }) {
                            Circle()
                                .fill(Color(zeroHex: sw.hex))
                                .frame(width: 22, height: 22)
                                .overlay(Circle().stroke(on ? Color.white : ZeroTheme.hairline, lineWidth: on ? 2.2 : 0.8))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func searchInputBox(placeholder: String, text: Binding<String>) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 11.5))
                .foregroundColor(ZeroTheme.textMuted)
            TextField(placeholder, text: text)
                .font(.system(size: 12, design: .monospaced))
                .foregroundColor(ZeroTheme.textWhite)
                .tint(ZeroTheme.cyan)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)
            if !text.wrappedValue.isEmpty {
                Button(action: { text.wrappedValue = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 12.5))
                        .foregroundColor(ZeroTheme.textMuted)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 10).frame(height: 36)
        .background(ZeroTheme.bgInner)
        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(ZeroTheme.hairline, lineWidth: 1))
    }
}

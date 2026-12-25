import SwiftUI

enum VaultMainTab: String, CaseIterable, Identifiable {
    case frames      = "frames"
    case icons       = "icons"
    case badges      = "badges"
    case fxBadges    = "fx_badges"
    case backgrounds = "backgrounds"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .frames:      return "Khung"
        case .icons:       return "Icon"
        case .badges:      return "Nhãn"
        case .fxBadges:    return "Động"
        case .backgrounds: return "Nền"
        }
    }

    var icon: String {
        switch self {
        case .frames:      return "square.grid.2x2.fill"
        case .icons:       return "sparkles"
        case .badges:      return "tag.fill"
        case .fxBadges:    return "flame.fill"
        case .backgrounds: return "photo.fill"
        }
    }
}

enum VaultFilter: String, CaseIterable, Identifiable {
    case recommended = "recommended"
    case all         = "all"
    case large       = "large"
    case medium      = "medium"
    case small       = "small"
    case sets        = "sets"

    var id: String { rawValue }

    func title(for theme: StudioThemePack) -> String {
        switch self {
        case .recommended: return "★ \(theme.badge)"
        case .all:         return "Tất cả (\(StudioPieceKind.allCases.count))"
        case .large:       return "Lớn (\(StudioPieceKind.allCases.filter { $0.category == .large }.count))"
        case .medium:      return "Vừa (\(StudioPieceKind.allCases.filter { $0.category == .medium }.count))"
        case .small:       return "Nhỏ (\(StudioPieceKind.allCases.filter { $0.category == .small }.count))"
        case .sets:        return "Cụm (\(StudioSeparateSet.allCases.count))"
        }
    }
}

struct VaultSheet: View {
    @ObservedObject var store: CanvasStore
    @Environment(\.dismiss) private var dismiss

    @State private var mainTab: VaultMainTab = .frames
    @State private var frameFilter: VaultFilter = .recommended
    @State private var iconGroup: StudioIconGroup = .recommended
    @State private var badgeGroup: StudioBadgeGroup = .recommended
    @State private var fxDomain: ZeroBadgeDomain = .serviceSale
    @State private var fxSubSeries: String = ""
    @State private var fxSearchText: String = ""
    @State private var bgGroupFilter: StudioThemeGroup? = nil
    @State private var bgSearchText: String = ""
    @State private var showStyleTools: Bool = false
    @State private var showThemePicker: Bool = false
    @State private var showTemplateConfirm: Bool = false

    private var visibleKinds: [StudioPieceKind] {
        switch frameFilter {
        case .recommended: return StudioPieceKind.recommended(for: store.theme)
        case .all:         return StudioPieceKind.allCases
        case .large:       return StudioPieceKind.allCases.filter { $0.category == .large }
        case .medium:      return StudioPieceKind.allCases.filter { $0.category == .medium }
        case .small:       return StudioPieceKind.allCases.filter { $0.category == .small }
        case .sets:        return []
        }
    }

    private var visibleIcons: [StudioIconPreset] {
        StudioIconCatalog.icons(in: iconGroup, for: store.theme)
    }

    private var visibleBadges: [StudioBadgePreset] {
        StudioBadgeCatalog.badges(in: badgeGroup, for: store.theme)
    }

    private var visibleFxBadges: [ZeroBadgeSpec] {
        let q = fxSearchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !q.isEmpty {
            let pool = store.customBadges + ZeroBadgeCatalog.all
            return pool.filter {
                $0.text.lowercased().contains(q)
                    || $0.name.lowercased().contains(q)
                    || $0.category.rawValue.lowercased().contains(q)
                    || ZeroBadgeCatalog.domain(of: $0).shortTitle.lowercased().contains(q)
            }
        }
        return ZeroBadgeCatalog.badges(in: fxDomain, subSeriesId: fxSubSeries)
    }

    var body: some View {
        NavigationView {
            ZStack {
                store.theme.bg.ignoresSafeArea()

                VStack(spacing: 0) {
                    headerControls
                    Divider().background(store.theme.border.opacity(0.6))

                    ScrollView(showsIndicators: false) {
                        Group {
                            switch mainTab {
                            case .frames:   framesContent
                            case .icons:    iconsContent
                            case .badges:      basicBadgesContent
                            case .fxBadges:    fxBadgesTabContent
                            case .backgrounds: backgroundsContent
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.top, 12)
                        .padding(.bottom, 30)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    HStack(spacing: 6) {
                        Circle().fill(store.theme.accent).frame(width: 7, height: 7)
                        Text(navTitle)
                            .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                            .foregroundColor(store.theme.primaryText)
                            .lineLimit(1)
                            .fixedSize(horizontal: true, vertical: false)
                    }
                    .fixedSize(horizontal: true, vertical: false)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        StudioHaptics.light()
                        dismiss()
                    }) {
                        HStack(spacing: 5) {
                            Text("Xong").font(.system(size: 13, weight: .bold))
                            if !store.pieces.isEmpty {
                                Text("\(store.pieces.count)")
                                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                                    .foregroundColor(store.theme.accentText)
                                    .padding(.horizontal, 6).padding(.vertical, 2)
                                    .background(store.theme.accent)
                                    .clipShape(Capsule())
                            }
                        }
                        .foregroundColor(store.theme.accent)
                    }
                }
            }
        }
        .preferredColorScheme(store.theme.isLight ? .light : .dark)
        .sheet(isPresented: $showThemePicker) {
            ThemePickerSheet(store: store)
        }
        .confirmationDialog(
            "Dựng trọn bộ App \(store.theme.name)?",
            isPresented: $showTemplateConfirm,
            titleVisibility: .visible
        ) {
            Button("Dựng App & Chạy Thử Ngay", role: .destructive) {
                dismiss()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                    store.applyAppBlueprint(for: store.theme, openPreviewImmediately: true)
                }
            }
            Button("Dựng App & Vào Chế Độ Sửa") {
                store.applyAppBlueprint(for: store.theme, openPreviewImmediately: false)
                dismiss()
            }
            Button("Hủy", role: .cancel) {}
        } message: {
            Text("Dựng đủ nhiều trang & bảng trượt liên kết sẵn để bấm chạy thử từ đầu đến cuối — toàn bộ phần tử đều tách rời sửa được.")
        }
    }

    private var navTitle: String {
        switch mainTab {
        case .frames:   return "KHO KHUNG (\(StudioPieceKind.allCases.count + StudioSeparateSet.allCases.count))"
        case .icons:    return "KHO ICON (255+)"
        case .badges:   return "KHO NHÃN (205+)"
        case .fxBadges:    return "NHÃN ĐỘNG (\(ZeroBadgeCatalog.all.count + store.customBadges.count)+)"
        case .backgrounds: return "PHÔNG NỀN (103)"
        }
    }

    // MARK: - Top Controls: 100-Style Selector + Dựng Mẫu + 3 Separate Tabs (Khung / Icon / Nhãn)

    private var headerControls: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 8) {
                Button(action: {
                    StudioHaptics.light()
                    showThemePicker = true
                }) {
                    HStack(spacing: 7) {
                        HStack(spacing: 3) {
                            Circle().fill(store.theme.accent).frame(width: 8, height: 8)
                            Circle().fill(store.theme.second).frame(width: 8, height: 8)
                        }
                        Text(store.theme.name)
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(store.theme.primaryText)
                            .lineLimit(1)
                        Spacer(minLength: 2)
                        Text("100 kiểu")
                            .font(.system(size: 10, weight: .semibold, design: .monospaced))
                            .foregroundColor(store.theme.accent)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(store.theme.accent)
                    }
                    .padding(.horizontal, 11)
                    .frame(maxWidth: .infinity)
                    .frame(height: 36)
                    .background(store.theme.card)
                    .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).stroke(store.theme.accent.opacity(0.45), lineWidth: 1))
                }
                .buttonStyle(StudioTapScaleStyle())

                Button(action: {
                    StudioHaptics.medium()
                    if store.pieces.isEmpty && store.pages.count <= 1 {
                        dismiss()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                            store.applyAppBlueprint(for: store.theme, openPreviewImmediately: true)
                        }
                    } else {
                        showTemplateConfirm = true
                    }
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "wand.and.stars")
                            .font(.system(size: 11, weight: .bold))
                        Text("Dựng Mẫu")
                            .font(.system(size: 11.2, weight: .bold))
                            .lineLimit(1)
                    }
                    .foregroundColor(store.theme.accentText)
                    .padding(.horizontal, 12)
                    .frame(height: 36)
                    .background(store.theme.accent)
                    .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                }
                .buttonStyle(StudioTapScaleStyle())
            }
            .padding(.horizontal, 14)

            // Strictly Separated 3 Main Tabs (Khung · Icon · Nhãn)
            HStack(spacing: 4) {
                ForEach(VaultMainTab.allCases) { tab in
                    let on = mainTab == tab
                    Button(action: {
                        StudioHaptics.selection()
                        withAnimation(.easeInOut(duration: 0.16)) { mainTab = tab }
                    }) {
                        HStack(spacing: 3.5) {
                            Image(systemName: tab.icon)
                                .font(.system(size: 10, weight: .bold))
                            Text(tab.title)
                                .font(.system(size: 11.2, weight: on ? .bold : .medium))
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                        .foregroundColor(on ? store.theme.accentText : store.theme.mutedText)
                        .frame(maxWidth: .infinity)
                        .frame(height: 32)
                        .background(on ? store.theme.accent : Color.clear)
                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(3)
            .background(store.theme.sunken)
            .clipShape(RoundedRectangle(cornerRadius: 11.5, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 11.5, style: .continuous).stroke(store.theme.border, lineWidth: 0.9))
            .padding(.horizontal, 14)

            switch mainTab {
            case .frames:
                frameSubHeader
            case .icons:
                iconGroupGrid
            case .badges:
                badgeGroupGrid
            case .fxBadges:
                fxDomainSubHeader
            case .backgrounds:
                backgroundsSubHeader
            }
        }
        .padding(.vertical, 10)
    }

    // MARK: - Sub-Header for Tab 1: KHUNG (Includes ★ Gợi ý + Cross-App Filters!)

    private var frameSubHeader: some View {
        let cols = [
            GridItem(.flexible(), spacing: 6),
            GridItem(.flexible(), spacing: 6),
            GridItem(.flexible(), spacing: 6)
        ]

        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                radiusChip("Vuông", 0)
                radiusChip("Bo Nhẹ", 8)
                radiusChip("Chuẩn", 16)
                radiusChip("Mềm", 26)
                Spacer(minLength: 2)
                Button(action: {
                    StudioHaptics.selection()
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.82)) {
                        showStyleTools.toggle()
                    }
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "slider.horizontal.3").font(.system(size: 10, weight: .bold))
                        Text("Viền").font(.system(size: 10.5, weight: .bold))
                    }
                    .foregroundColor(showStyleTools ? store.theme.accentText : store.theme.accent)
                    .padding(.horizontal, 10).frame(height: 27)
                    .background(showStyleTools ? store.theme.accent : store.theme.card)
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(store.theme.accent.opacity(0.45), lineWidth: 0.9))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 14)

            if showStyleTools {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("GÓC BO CHUNG").font(.system(size: 9.5, weight: .bold, design: .monospaced)).foregroundColor(store.theme.mutedText)
                        Spacer()
                        Text("\(Int(store.globalRadius)) pt").font(.system(size: 10, weight: .bold, design: .monospaced)).foregroundColor(store.theme.accent)
                    }
                    Slider(
                        value: Binding(get: { store.globalRadius }, set: { store.setGlobalRadius($0) }),
                        in: 0...32, step: 1
                    ).tint(store.theme.accent)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(StudioBorderStyle.allCases) { b in
                                let on = store.globalBorder == b
                                Button(b.title) { store.setGlobalBorder(b) }
                                    .font(.system(size: 10, weight: on ? .bold : .medium))
                                    .foregroundColor(on ? store.theme.accentText : store.theme.primaryText)
                                    .padding(.horizontal, 9).frame(height: 26)
                                    .background(on ? store.theme.accent : store.theme.sunken)
                                    .clipShape(Capsule())
                            }
                        }
                    }

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(StudioSurfaceStyle.allCases) { s in
                                let on = store.globalSurface == s
                                Button(s.title) { store.setGlobalSurface(s) }
                                    .font(.system(size: 10, weight: on ? .bold : .medium))
                                    .foregroundColor(on ? store.theme.secondText : store.theme.primaryText)
                                    .padding(.horizontal, 9).frame(height: 26)
                                    .background(on ? store.theme.second : store.theme.sunken)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }
                .padding(11)
                .background(store.theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous).stroke(store.theme.border, lineWidth: 1))
                .padding(.horizontal, 14)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }

            LazyVGrid(columns: cols, spacing: 6) {
                ForEach(VaultFilter.allCases) { f in
                    let on = frameFilter == f
                    Button(action: {
                        StudioHaptics.selection()
                        frameFilter = f
                    }) {
                        Text(f.title(for: store.theme))
                            .font(.system(size: 10, weight: on ? .bold : .medium))
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                            .foregroundColor(on ? store.theme.accentText : store.theme.mutedText)
                            .frame(maxWidth: .infinity)
                            .frame(height: 28)
                            .padding(.horizontal, 4)
                            .background(on ? store.theme.accent : store.theme.card)
                            .clipShape(RoundedRectangle(cornerRadius: 8.5, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 8.5, style: .continuous).stroke(on ? store.theme.accent : store.theme.border, lineWidth: 0.9))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 14)
        }
    }

    // MARK: - Sub-Header for Tab 2: ICON

    private var iconGroupGrid: some View {
        let cols = [
            GridItem(.flexible(), spacing: 6),
            GridItem(.flexible(), spacing: 6),
            GridItem(.flexible(), spacing: 6)
        ]
        return LazyVGrid(columns: cols, spacing: 6) {
            ForEach(StudioIconGroup.allCases) { grp in
                let on = iconGroup == grp
                Button(action: {
                    StudioHaptics.selection()
                    iconGroup = grp
                }) {
                    Text(grp == .recommended ? "★ \(store.theme.badge)" : grp.shortTitle)
                        .font(.system(size: 10, weight: on ? .bold : .medium))
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)
                        .foregroundColor(on ? store.theme.accentText : store.theme.mutedText)
                        .frame(maxWidth: .infinity)
                        .frame(height: 28)
                        .padding(.horizontal, 4)
                        .background(on ? store.theme.accent : store.theme.card)
                        .clipShape(RoundedRectangle(cornerRadius: 8.5, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 8.5, style: .continuous).stroke(on ? store.theme.accent : store.theme.border, lineWidth: 0.9))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
    }

    // MARK: - Sub-Header for Tab 3: NHÃN CƠ BẢN

    private var badgeGroupGrid: some View {
        let cols = [
            GridItem(.flexible(), spacing: 6),
            GridItem(.flexible(), spacing: 6),
            GridItem(.flexible(), spacing: 6)
        ]
        return LazyVGrid(columns: cols, spacing: 6) {
            ForEach(StudioBadgeGroup.allCases) { grp in
                let on = badgeGroup == grp
                Button(action: {
                    StudioHaptics.selection()
                    badgeGroup = grp
                }) {
                    Text(grp == .recommended ? "★ \(store.theme.badge)" : grp.shortTitle)
                        .font(.system(size: 10.2, weight: on ? .bold : .medium))
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)
                        .foregroundColor(on ? store.theme.accentText : store.theme.mutedText)
                        .frame(maxWidth: .infinity)
                        .frame(height: 28)
                        .padding(.horizontal, 4)
                        .background(on ? store.theme.accent : store.theme.card)
                        .clipShape(RoundedRectangle(cornerRadius: 8.5, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 8.5, style: .continuous).stroke(on ? store.theme.accent : store.theme.border, lineWidth: 0.9))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
    }

    // MARK: - Sub-Header for Tab 4: NHÃN ĐỘNG 400+ PHÂN LOẠI THEO LĨNH VỰC + TỰ TẠO

    private var fxDomainSubHeader: some View {
        let cols = [
            GridItem(.flexible(), spacing: 6),
            GridItem(.flexible(), spacing: 6),
            GridItem(.flexible(), spacing: 6)
        ]
        let subIds = fxDomain.subSeriesIds
        return VStack(spacing: 7) {
            // Ô tìm nhanh trong 403+ nhãn động & nhãn tự tạo
            HStack(spacing: 7) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(store.theme.mutedText)
                TextField("Tìm nhãn (Dịch vụ, Game, VIP, Sale, Admin, Tích V...)", text: $fxSearchText)
                    .font(.system(size: 11.2))
                    .foregroundColor(store.theme.primaryText)
                    .autocorrectionDisabled(true)
                if !fxSearchText.isEmpty {
                    Button(action: { fxSearchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 13))
                            .foregroundColor(store.theme.mutedText)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 10)
            .frame(height: 33)
            .background(store.theme.sunken)
            .clipShape(RoundedRectangle(cornerRadius: 9.5, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 9.5, style: .continuous).stroke(store.theme.border, lineWidth: 0.85))
            .padding(.horizontal, 14)

            if fxSearchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                // Lưới 3×3 Phân Loại Rõ Từng Ngành + Nút + Tự Tạo
                LazyVGrid(columns: cols, spacing: 6) {
                    ForEach(ZeroBadgeDomain.allCases) { dom in
                        let on = fxDomain == dom
                        let isCreator = dom == .creator
                        let activeBg = isCreator ? store.theme.second : store.theme.accent
                        let activeFg = isCreator ? store.theme.secondText : store.theme.accentText
                        let labelText: String = {
                            if isCreator && !store.customBadges.isEmpty {
                                return "+ Tạo (\(store.customBadges.count))"
                            }
                            return dom.shortTitle
                        }()
                        Button(action: {
                            StudioHaptics.selection()
                            withAnimation(.easeInOut(duration: 0.14)) {
                                fxDomain = dom
                                fxSubSeries = ""
                            }
                        }) {
                            HStack(spacing: 3.5) {
                                Image(systemName: dom.icon)
                                    .font(.system(size: 9.2, weight: .bold))
                                Text(labelText)
                                    .font(.system(size: 9.8, weight: on ? .bold : .semibold))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.74)
                            }
                            .foregroundColor(on ? activeFg : (isCreator ? store.theme.second : store.theme.primaryText))
                            .frame(maxWidth: .infinity)
                            .frame(height: 29)
                            .padding(.horizontal, 4)
                            .background(on ? activeBg : store.theme.card)
                            .clipShape(RoundedRectangle(cornerRadius: 8.5, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8.5, style: .continuous)
                                    .stroke(on ? activeBg : (isCreator ? store.theme.second.opacity(0.5) : store.theme.border), lineWidth: 0.9)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 14)

                // Thanh lọc bộ con (chỉ hiện trong Game · BXH và VIP · Hạng để chọn nhanh từng bộ 10 bậc!)
                if !subIds.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            let allOn = fxSubSeries.isEmpty
                            Button(action: {
                                StudioHaptics.selection()
                                fxSubSeries = ""
                            }) {
                                Text("Tất cả (\(ZeroBadgeCatalog.badges(in: fxDomain).count))")
                                    .font(.system(size: 9.8, weight: allOn ? .bold : .medium))
                                    .foregroundColor(allOn ? store.theme.secondText : store.theme.primaryText)
                                    .padding(.horizontal, 10).frame(height: 26)
                                    .background(allOn ? store.theme.second : store.theme.card)
                                    .clipShape(Capsule())
                                    .overlay(Capsule().stroke(allOn ? store.theme.second : store.theme.border, lineWidth: 0.85))
                            }
                            .buttonStyle(.plain)

                            ForEach(subIds, id: \.self) { sid in
                                if let info = ZeroBadgeCatalog.seriesInfo(for: sid) {
                                    let on = fxSubSeries == sid
                                    Button(action: {
                                        StudioHaptics.selection()
                                        fxSubSeries = sid
                                    }) {
                                        HStack(spacing: 4) {
                                            Image(systemName: info.icon).font(.system(size: 9.5, weight: .bold))
                                            Text(info.name).font(.system(size: 9.8, weight: on ? .bold : .medium))
                                        }
                                        .foregroundColor(on ? store.theme.secondText : store.theme.primaryText)
                                        .padding(.horizontal, 10).frame(height: 26)
                                        .background(on ? store.theme.second : store.theme.card)
                                        .clipShape(Capsule())
                                        .overlay(Capsule().stroke(on ? store.theme.second : store.theme.border, lineWidth: 0.85))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }

                            let otherCount = ZeroBadgeCatalog.badges(in: fxDomain, subSeriesId: "_other").count
                            if otherCount > 0 {
                                let othOn = fxSubSeries == "_other"
                                Button(action: {
                                    StudioHaptics.selection()
                                    fxSubSeries = "_other"
                                }) {
                                    Text("Lẻ khác (\(otherCount))")
                                        .font(.system(size: 9.8, weight: othOn ? .bold : .medium))
                                        .foregroundColor(othOn ? store.theme.secondText : store.theme.primaryText)
                                        .padding(.horizontal, 10).frame(height: 26)
                                        .background(othOn ? store.theme.second : store.theme.card)
                                        .clipShape(Capsule())
                                        .overlay(Capsule().stroke(othOn ? store.theme.second : store.theme.border, lineWidth: 0.85))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 14)
                    }
                }
            }
        }
    }


    // MARK: - Sub-Header & Content for Tab 5: PHÔNG NỀN TỔNG HỢP (ZERO ADMIN XÁM + 100 APP!)

    private var visibleBgPacks: [StudioThemePack] {
        let base = bgGroupFilter.map { StudioThemeCatalog.packs(in: $0) } ?? StudioThemeCatalog.all
        let q = bgSearchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if q.isEmpty { return base }
        return base.filter {
            $0.name.lowercased().contains(q)
                || $0.badge.lowercased().contains(q)
                || $0.bgHex.lowercased().contains(q)
        }
    }

    private var backgroundsSubHeader: some View {
        let cols = [
            GridItem(.flexible(), spacing: 5),
            GridItem(.flexible(), spacing: 5),
            GridItem(.flexible(), spacing: 5),
            GridItem(.flexible(), spacing: 5)
        ]
        return VStack(spacing: 7) {
            HStack(spacing: 7) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(store.theme.mutedText)
                TextField("Tìm nền trong 100 app (Admin, MoMo, Binance...)", text: $bgSearchText)
                    .font(.system(size: 11.2))
                    .foregroundColor(store.theme.primaryText)
                    .autocorrectionDisabled(true)
                if !bgSearchText.isEmpty {
                    Button(action: { bgSearchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 13))
                            .foregroundColor(store.theme.mutedText)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 10)
            .frame(height: 33)
            .background(store.theme.sunken)
            .clipShape(RoundedRectangle(cornerRadius: 9.5, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 9.5, style: .continuous).stroke(store.theme.border, lineWidth: 0.85))
            .padding(.horizontal, 14)

            LazyVGrid(columns: cols, spacing: 5) {
                bgFilterPill(nil, title: "Tất cả")
                ForEach(StudioThemeGroup.allCases) { grp in
                    bgFilterPill(grp, title: grp.shortTitle)
                }
            }
            .padding(.horizontal, 14)
        }
    }

    private func bgFilterPill(_ grp: StudioThemeGroup?, title: String) -> some View {
        let on = bgGroupFilter == grp
        return Button(action: {
            StudioHaptics.selection()
            bgGroupFilter = grp
        }) {
            Text(title)
                .font(.system(size: 9.8, weight: on ? .bold : .medium))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .foregroundColor(on ? store.theme.accentText : store.theme.mutedText)
                .frame(maxWidth: .infinity)
                .frame(height: 27)
                .background(on ? store.theme.accent : store.theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(on ? store.theme.accent : store.theme.border, lineWidth: 0.85))
        }
        .buttonStyle(.plain)
    }

    private var backgroundsContent: some View {
        let adminGrays: [(name: String, hex: String, note: String)] = [
            ("ZERO Admin Xám Đen", "#14171F", "Nền chuẩn ZERO ADMIN v5.4"),
            ("ZERO Admin Xám Nhám", "#1A1E26", "Xám đậm dễ nhìn nổi viền"),
            ("ZERO Admin Đen Sâu", "#0C0E12", "Obsidian Dark gốc")
        ]
        return VStack(alignment: .leading, spacing: 11) {
            HStack {
                Text("NỀN XÁM CHUẨN ZERO ADMIN v5.4")
                    .font(.system(size: 9.2, weight: .bold, design: .monospaced))
                    .foregroundColor(store.theme.mutedText)
                Spacer()
                if !store.customBgHex.isEmpty {
                    Button("Về nền Theme") {
                        store.resetCustomBackground()
                    }
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(store.theme.accent)
                }
            }

            HStack(spacing: 8) {
                ForEach(adminGrays, id: \.hex) { ag in
                    let on = store.customBgHex.uppercased() == ag.hex.uppercased()
                    Button(action: {
                        store.setCustomBackground(hex: ag.hex, name: ag.name)
                    }) {
                        VStack(alignment: .leading, spacing: 6) {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(Color(studioHex: ag.hex))
                                .frame(height: 44)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .stroke(on ? store.theme.accent : Color.white.opacity(0.18), lineWidth: on ? 1.8 : 0.9)
                                )
                                .overlay(
                                    Text(ag.hex)
                                        .font(.system(size: 8.8, weight: .bold, design: .monospaced))
                                        .foregroundColor(Color.white.opacity(0.72))
                                )
                            Text(ag.name)
                                .font(.system(size: 9.8, weight: .bold))
                                .foregroundColor(store.theme.primaryText)
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                        }
                        .padding(7)
                        .frame(maxWidth: .infinity)
                        .background(store.theme.card.opacity(0.75))
                        .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous).stroke(on ? store.theme.accent : store.theme.border, lineWidth: on ? 1.4 : 0.9))
                    }
                    .buttonStyle(StudioTapScaleStyle(scale: 0.95))
                }
            }

            Text("PHÔNG NỀN TỔNG HỢP CỦA 100 APP (\(visibleBgPacks.count))")
                .font(.system(size: 9.2, weight: .bold, design: .monospaced))
                .foregroundColor(store.theme.mutedText)
                .padding(.top, 2)

            LazyVGrid(
                columns: [GridItem(.flexible(), spacing: 9), GridItem(.flexible(), spacing: 9)],
                spacing: 9
            ) {
                ForEach(visibleBgPacks) { pack in
                    let on = store.customBgHex.uppercased() == pack.bgHex.uppercased() && store.customBgName == pack.name
                    Button(action: {
                        store.setCustomBackground(hex: pack.bgHex, name: pack.name)
                    }) {
                        HStack(spacing: 9) {
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .fill(pack.bg)
                                .frame(width: 40, height: 40)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                                        .stroke(pack.accent.opacity(0.65), lineWidth: 1.0)
                                )
                                .overlay(
                                    Circle()
                                        .fill(pack.accent)
                                        .frame(width: 9, height: 9)
                                )

                            VStack(alignment: .leading, spacing: 2.5) {
                                Text(pack.name)
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(store.theme.primaryText)
                                    .lineLimit(1)
                                Text(pack.bgHex)
                                    .font(.system(size: 9.2, design: .monospaced))
                                    .foregroundColor(store.theme.mutedText)
                            }
                            Spacer(minLength: 2)
                            if on {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 14))
                                    .foregroundColor(store.theme.accent)
                            }
                        }
                        .padding(8)
                        .background(store.theme.card.opacity(0.75))
                        .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 13, style: .continuous)
                                .stroke(on ? store.theme.accent : store.theme.border.opacity(0.85), lineWidth: on ? 1.5 : 0.9)
                        )
                    }
                    .buttonStyle(StudioTapScaleStyle(scale: 0.95))
                }
            }
        }
    }

    private func radiusChip(_ title: String, _ val: Double) -> some View {
        let on = abs(store.globalRadius - val) < 1.5
        return Button(action: {
            StudioHaptics.selection()
            withAnimation(.easeInOut(duration: 0.16)) { store.setGlobalRadius(val) }
        }) {
            Text(title)
                .font(.system(size: 10, weight: on ? .bold : .medium))
                .foregroundColor(on ? store.theme.bg : store.theme.mutedText)
                .padding(.horizontal, 9).frame(height: 27)
                .background(on ? store.theme.primaryText : store.theme.card)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(on ? store.theme.primaryText : store.theme.border, lineWidth: 0.8))
        }
        .buttonStyle(.plain)
    }

    // MARK: - TAB 1 CONTENT: KHUNG

    private var framesContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            if frameFilter == .recommended {
                Text("KHUNG GỢI Ý CHO \(store.theme.name.uppercased()) · CHẠM TẤT CẢ ĐỂ DÙNG CHÉO")
                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                    .foregroundColor(store.theme.mutedText)
            }

            if frameFilter == .sets {
                setsGrid
            }

            if !visibleKinds.isEmpty {
                LazyVGrid(
                    columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)],
                    spacing: 10
                ) {
                    ForEach(visibleKinds) { kind in
                        pieceTile(kind)
                    }
                }
            }

            if frameFilter == .all {
                Text("CỤM XẾP SẴN (TÁCH TỪNG Ô RỜI · KHÔNG VIỀN BỌC)")
                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                    .foregroundColor(store.theme.mutedText)
                    .padding(.top, 8)
                setsGrid
            }
        }
    }

    // MARK: - TAB 2 CONTENT: ICON

    private var iconsContent: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(iconGroup == .recommended ? "ICON GỢI Ý CHO \(store.theme.name.uppercased())" : "CHẠM ĐỂ THẢ ICON RỜI LÊN MÀN HÌNH")
                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                .foregroundColor(store.theme.mutedText)

            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 9),
                    GridItem(.flexible(), spacing: 9),
                    GridItem(.flexible(), spacing: 9)
                ],
                spacing: 9
            ) {
                ForEach(visibleIcons) { preset in
                    Button(action: {
                        store.addIcon(preset)
                    }) {
                        VStack(spacing: 7) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 11, style: .continuous)
                                    .fill(store.theme.bg.opacity(0.75))
                                Image(systemName: preset.symbol)
                                    .font(.system(size: 24, weight: .semibold))
                                    .foregroundColor(preset.tone.color(theme: store.theme))
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)

                            Text(preset.title)
                                .font(.system(size: 10.2, weight: .medium))
                                .foregroundColor(store.theme.primaryText)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                        .padding(8)
                        .background(store.theme.card.opacity(0.75))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(store.theme.border.opacity(0.85), lineWidth: 0.9))
                    }
                    .buttonStyle(StudioTapScaleStyle(scale: 0.94))
                }
            }
        }
    }

    // MARK: - TAB 4 CONTENT: 400+ NHÃN ĐỘNG PHÂN LOẠI + TỰ TẠO VÔ HẠN

    @ViewBuilder
    private var fxBadgesTabContent: some View {
        if fxSearchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && fxDomain == .creator {
            CustomBadgeCreatorView(store: store)
        } else {
            fx405BadgesContent
        }
    }

    private var fx405BadgesContent: some View {
        let isSearching = !fxSearchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(isSearching
                     ? "KẾT QUẢ TÌM KIẾM (\(visibleFxBadges.count) NHÃN)"
                     : "\(fxDomain.fullHeading) (\(visibleFxBadges.count))")
                    .font(.system(size: 9.0, weight: .bold, design: .monospaced))
                    .foregroundColor(store.theme.mutedText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Spacer(minLength: 4)
                Button(action: {
                    StudioHaptics.selection()
                    fxSearchText = ""
                    withAnimation(.easeInOut(duration: 0.16)) { fxDomain = .creator }
                }) {
                    Text("+ Tự Tạo")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(store.theme.second)
                }
                .buttonStyle(.plain)
            }

            if visibleFxBadges.isEmpty {
                Text("Không tìm thấy nhãn nào khớp '\(fxSearchText)' — bấm '+ Tự Tạo' để tự gõ tạo nhãn mới ngay!")
                    .font(.system(size: 11.5))
                    .foregroundColor(store.theme.mutedText)
                    .padding(16)
                    .frame(maxWidth: .infinity)
                    .background(store.theme.card.opacity(0.65))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            } else {
                LazyVGrid(
                    columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)],
                    spacing: 10
                ) {
                    ForEach(visibleFxBadges) { spec in
                        Button(action: {
                            store.addFxBadge(spec)
                        }) {
                            VStack(spacing: 8) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                                        .fill(Color(studioHex: "#0C0F16"))
                                    ZeroBadgeView(spec: spec, compact: false, animated: true)
                                        .padding(.horizontal, 6)
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)

                                HStack(spacing: 4) {
                                    Text(spec.name)
                                        .font(.system(size: 9.8, weight: .medium))
                                        .foregroundColor(store.theme.primaryText)
                                        .lineLimit(1)
                                    Spacer(minLength: 2)
                                    Text(spec.anim.title)
                                        .font(.system(size: 8.5, design: .monospaced))
                                        .foregroundColor(store.theme.mutedText)
                                        .lineLimit(1)
                                    Image(systemName: "plus.circle.fill")
                                        .font(.system(size: 12.5))
                                        .foregroundColor(store.theme.accent)
                                }
                            }
                            .padding(8)
                            .background(store.theme.card.opacity(0.75))
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(store.theme.border.opacity(0.85), lineWidth: 0.9))
                        }
                        .buttonStyle(StudioTapScaleStyle(scale: 0.95))
                    }
                }
            }
        }
    }

    // MARK: - TAB 3 CONTENT: NHÃN CƠ BẢN

    private var basicBadgesContent: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(badgeGroup == .recommended ? "NHÃN GỢI Ý CHO \(store.theme.name.uppercased()) · KHÔNG SỐ GIẢ" : "CHẠM THẢ NHÃN RỜI · SỬA ĐƯỢC CHỮ & MÀU")
                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                .foregroundColor(store.theme.mutedText)

            LazyVGrid(
                columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)],
                spacing: 10
            ) {
                ForEach(visibleBadges) { preset in
                    Button(action: {
                        store.addBadge(preset)
                    }) {
                        VStack(spacing: 8) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 11, style: .continuous)
                                    .fill(store.theme.bg.opacity(0.75))
                                PureBadgePieceView(
                                    text: preset.text,
                                    style: preset.style,
                                    symbol: preset.symbol,
                                    tone: preset.tone,
                                    theme: store.theme,
                                    width: preset.style == .counterDot
                                        ? (preset.text.count <= 1 ? 22 : (preset.text.count == 2 ? 30 : 38))
                                        : (preset.style == .starRating ? 124 : (preset.style == .countdown ? 92 : min(132, max(62, CGFloat(preset.text.count) * 8.2 + 34)))),
                                    height: preset.style == .counterDot ? 22 : 28
                                )
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)

                            HStack {
                                Text(preset.style.title)
                                    .font(.system(size: 9.5, design: .monospaced))
                                    .foregroundColor(store.theme.mutedText)
                                Spacer()
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 13))
                                    .foregroundColor(store.theme.accent)
                            }
                        }
                        .padding(9)
                        .background(store.theme.card.opacity(0.75))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(store.theme.border.opacity(0.85), lineWidth: 0.9))
                    }
                    .buttonStyle(StudioTapScaleStyle(scale: 0.95))
                }
            }
        }
    }

    // MARK: - Individual Frame Tile & 6 Separate Sets

    private func pieceTile(_ kind: StudioPieceKind) -> some View {
        let sz = kind.defaultSize
        let scale = min(1.0, min(124.0 / sz.width, 58.0 / sz.height))
        let pw = max(20, sz.width * scale)
        let ph = max(10, sz.height * scale)
        let count = store.pieces.filter { $0.pieceType == .frame && $0.kind == kind }.count

        return Button(action: {
            store.addPiece(kind)
        }) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 4) {
                    Text(kind.code)
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundColor(store.theme.accent)
                    Text(kind.title)
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundColor(store.theme.primaryText)
                        .lineLimit(1)
                    Spacer(minLength: 2)
                    if count > 0 {
                        Text("×\(count)")
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .foregroundColor(store.theme.secondText)
                            .padding(.horizontal, 5).padding(.vertical, 1.5)
                            .background(store.theme.second)
                            .clipShape(Capsule())
                    } else {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 13.5))
                            .foregroundColor(store.theme.accent.opacity(0.85))
                    }
                }

                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(store.theme.bg.opacity(0.75))
                    PurePieceView(
                        kind: kind,
                        theme: store.theme,
                        width: pw,
                        height: ph,
                        radius: CGFloat(kind.category == .small ? min(store.globalRadius, 14) : store.globalRadius) * max(0.55, scale),
                        border: store.globalBorder,
                        surface: store.globalSurface,
                        accentOn: kind.defaultAccent,
                        isToggledOn: true
                    )
                }
                .frame(maxWidth: .infinity)
                .frame(height: 76)
            }
            .padding(10)
            .background(store.theme.card.opacity(0.70))
            .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .stroke(count > 0 ? store.theme.second.opacity(0.55) : store.theme.border.opacity(0.85), lineWidth: 1)
            )
        }
        .buttonStyle(StudioTapScaleStyle(scale: 0.95))
    }

    private var setsGrid: some View {
        LazyVGrid(
            columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)],
            spacing: 10
        ) {
            ForEach(StudioSeparateSet.allCases) { set in
                Button(action: {
                    store.addSeparateSet(set)
                }) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(set.title)
                                .font(.system(size: 11.2, weight: .semibold))
                                .foregroundColor(store.theme.primaryText)
                                .lineLimit(1)
                            Spacer(minLength: 2)
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 13.5))
                                .foregroundColor(store.theme.second)
                        }
                        setMiniIcon(set)
                            .frame(maxWidth: .infinity)
                            .frame(height: 62)
                            .padding(8)
                            .background(store.theme.bg.opacity(0.75))
                            .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                    }
                    .padding(10)
                    .background(store.theme.card.opacity(0.70))
                    .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(store.theme.border.opacity(0.85), lineWidth: 1))
                }
                .buttonStyle(StudioTapScaleStyle(scale: 0.95))
            }
        }
    }

    @ViewBuilder
    private func setMiniIcon(_ set: StudioSeparateSet) -> some View {
        let cell = RoundedRectangle(cornerRadius: 5, style: .continuous)
        switch set {
        case .grid2x2:
            VStack(spacing: 4) {
                HStack(spacing: 4) { miniBox(cell); miniBox(cell) }
                HStack(spacing: 4) { miniBox(cell); miniBox(cell) }
            }
        case .pair1x2:
            HStack(spacing: 4) { miniBox(cell); miniBox(cell) }
        case .cols1x3:
            HStack(spacing: 4) { miniBox(cell); miniBox(cell); miniBox(cell) }
        case .shortcuts1x4:
            HStack(spacing: 4) { miniBox(cell); miniBox(cell); miniBox(cell); miniBox(cell) }
        case .bentoAsym:
            HStack(spacing: 4) {
                miniBox(cell)
                VStack(spacing: 4) { miniBox(cell); miniBox(cell) }
            }
        case .dualButtons:
            HStack(spacing: 5) {
                RoundedRectangle(cornerRadius: 6, style: .continuous).fill(store.theme.accent).frame(height: 22)
                miniBox(cell).frame(width: 44, height: 22)
            }
        }
    }

    private func miniBox(_ shape: RoundedRectangle) -> some View {
        shape
            .fill(store.theme.card)
            .overlay(shape.stroke(store.theme.border, lineWidth: 0.9))
    }
}

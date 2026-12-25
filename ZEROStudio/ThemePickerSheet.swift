import SwiftUI

enum ThemeToneFilter: String, CaseIterable, Identifiable {
    case all   = "all"
    case dark  = "dark"
    case light = "light"

    var id: String { rawValue }
    var title: String {
        switch self {
        case .all:   return "Tất cả"
        case .dark:  return "Nền Tối"
        case .light: return "Nền Sáng"
        }
    }
}

struct ThemePickerSheet: View {
    @ObservedObject var store: CanvasStore
    @Environment(\.dismiss) private var dismiss

    @State private var selectedGroup: StudioThemeGroup? = nil
    @State private var toneFilter: ThemeToneFilter = .all
    @State private var searchText: String = ""

    private var visiblePacks: [StudioThemePack] {
        let base: [StudioThemePack] = {
            if let grp = selectedGroup {
                return StudioThemeCatalog.packs(in: grp)
            }
            return StudioThemeCatalog.all
        }()

        let toneFiltered: [StudioThemePack] = {
            switch toneFilter {
            case .all:   return base
            case .dark:  return base.filter { !$0.isLight }
            case .light: return base.filter { $0.isLight }
            }
        }()

        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return toneFiltered }
        return toneFiltered.filter {
            $0.name.lowercased().contains(q) ||
            $0.badge.lowercased().contains(q) ||
            $0.subtitle.lowercased().contains(q)
        }
    }

    var body: some View {
        NavigationView {
            ZStack {
                store.theme.bg.ignoresSafeArea()

                VStack(spacing: 0) {
                    VStack(spacing: 8) {
                        searchAndToneBar
                        groupFilterGrid
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)

                    Divider().background(store.theme.border.opacity(0.6))

                    if visiblePacks.isEmpty {
                        VStack(spacing: 8) {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 22, weight: .light))
                                .foregroundColor(store.theme.mutedText)
                            Text("Không tìm thấy phong cách phù hợp")
                                .font(.system(size: 12.5))
                                .foregroundColor(store.theme.mutedText)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        ScrollView(showsIndicators: false) {
                            LazyVGrid(
                                columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)],
                                spacing: 10
                            ) {
                                ForEach(visiblePacks) { pack in
                                    themeSwatchCard(pack)
                                }
                            }
                            .padding(.horizontal, 14)
                            .padding(.top, 12)
                            .padding(.bottom, 30)
                        }
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    HStack(spacing: 6) {
                        Circle().fill(store.theme.accent).frame(width: 7.5, height: 7.5)
                        Text("100 PHONG CÁCH")
                            .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                            .foregroundColor(store.theme.primaryText)
                            .lineLimit(1)
                            .fixedSize(horizontal: true, vertical: false)
                    }
                    .fixedSize(horizontal: true, vertical: false)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 10) {
                        Button(action: {
                            StudioHaptics.medium()
                            dismiss()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) {
                                store.applyAppBlueprint(for: store.theme, openPreviewImmediately: true)
                            }
                        }) {
                            HStack(spacing: 3) {
                                Image(systemName: "wand.and.stars")
                                    .font(.system(size: 10, weight: .bold))
                                Text("Dựng")
                                    .font(.system(size: 11.5, weight: .bold))
                            }
                            .foregroundColor(store.theme.accentText)
                            .padding(.horizontal, 9).frame(height: 27)
                            .background(store.theme.accent)
                            .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)

                        Button("Xong") {
                            StudioHaptics.light()
                            dismiss()
                        }
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(store.theme.accent)
                    }
                }
            }
        }
        .preferredColorScheme(store.theme.isLight ? .light : .dark)
    }

    // MARK: - Compact Search + Dark/Light Quick Switch

    private var searchAndToneBar: some View {
        HStack(spacing: 7) {
            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundColor(store.theme.mutedText)
                TextField("Tìm: Shopee, Binance, TikTok...", text: $searchText)
                    .font(.system(size: 12))
                    .foregroundColor(store.theme.primaryText)
                    .autocorrectionDisabled(true)
                if !searchText.isEmpty {
                    Button(action: { searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 13))
                            .foregroundColor(store.theme.mutedText)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 10)
            .frame(height: 33)
            .background(store.theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(store.theme.border, lineWidth: 0.9))

            // 1-Tap Dark/Light Filter Cycle
            Button(action: {
                StudioHaptics.selection()
                switch toneFilter {
                case .all:   toneFilter = .dark
                case .dark:  toneFilter = .light
                case .light: toneFilter = .all
                }
            }) {
                HStack(spacing: 4) {
                    Image(systemName: toneFilter == .light ? "sun.max.fill" : (toneFilter == .dark ? "moon.fill" : "circle.lefthalf.filled"))
                        .font(.system(size: 10.5, weight: .bold))
                    Text(toneFilter.title)
                        .font(.system(size: 10.5, weight: .bold))
                        .lineLimit(1)
                }
                .foregroundColor(toneFilter == .all ? store.theme.mutedText : store.theme.accentText)
                .padding(.horizontal, 10)
                .frame(height: 33)
                .background(toneFilter == .all ? store.theme.card : store.theme.accent)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(toneFilter == .all ? store.theme.border : store.theme.accent, lineWidth: 0.9)
                )
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Exact 4×2 Wrapped Group Grid (All 8 Buttons Visible — Zero Swiping!)

    private var groupFilterGrid: some View {
        let cols = [
            GridItem(.flexible(), spacing: 6),
            GridItem(.flexible(), spacing: 6),
            GridItem(.flexible(), spacing: 6),
            GridItem(.flexible(), spacing: 6)
        ]

        return LazyVGrid(columns: cols, spacing: 6) {
            groupBtn(nil, title: "Tất cả", count: StudioThemeCatalog.all.count)
            ForEach(StudioThemeGroup.allCases) { grp in
                groupBtn(grp, title: grp.shortTitle, count: StudioThemeCatalog.packs(in: grp).count)
            }
        }
    }

    private func groupBtn(_ grp: StudioThemeGroup?, title: String, count: Int) -> some View {
        let on = selectedGroup == grp
        return Button(action: {
            StudioHaptics.selection()
            withAnimation(.easeInOut(duration: 0.16)) { selectedGroup = grp }
        }) {
            HStack(spacing: 3) {
                Text(title)
                    .font(.system(size: 10.2, weight: on ? .bold : .medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Text("\(count)")
                    .font(.system(size: 8.8, weight: .bold, design: .monospaced))
                    .opacity(0.75)
            }
            .foregroundColor(on ? store.theme.accentText : store.theme.mutedText)
            .frame(maxWidth: .infinity)
            .frame(height: 29)
            .padding(.horizontal, 4)
            .background(on ? store.theme.accent : store.theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 8.5, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 8.5, style: .continuous)
                    .stroke(on ? store.theme.accent : store.theme.border, lineWidth: 0.9)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Live Visual Mini-App Swatch Card

    private func themeSwatchCard(_ pack: StudioThemePack) -> some View {
        let on = store.themeId == pack.id
        let rMini = CGFloat(min(10, max(2, pack.defaultRadius * 0.45)))

        return Button(action: {
            store.selectTheme(pack)
        }) {
            VStack(alignment: .leading, spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .fill(pack.bg)
                        .overlay(
                            RoundedRectangle(cornerRadius: 11, style: .continuous)
                                .stroke(pack.border.opacity(0.75), lineWidth: 0.8)
                        )

                    VStack(spacing: 5) {
                        RoundedRectangle(cornerRadius: rMini, style: .continuous)
                            .fill(pack.card)
                            .overlay(
                                RoundedRectangle(cornerRadius: rMini, style: .continuous)
                                    .stroke(pack.defaultBorder == .glow ? pack.accent : pack.border, lineWidth: pack.defaultBorder == .bold ? 1.5 : 0.8)
                            )
                            .overlay(
                                HStack(spacing: 5) {
                                    Circle().fill(pack.second).frame(width: 6, height: 6)
                                    Capsule().fill(pack.primaryText.opacity(0.65)).frame(width: 40, height: 5)
                                    Spacer()
                                    Capsule().fill(pack.accent).frame(width: 24, height: 10)
                                }
                                .padding(.horizontal, 8)
                            )
                            .frame(height: 24)

                        HStack(spacing: 5) {
                            RoundedRectangle(cornerRadius: max(2, rMini * 0.8), style: .continuous)
                                .fill(pack.card)
                                .overlay(
                                    RoundedRectangle(cornerRadius: max(2, rMini * 0.8), style: .continuous)
                                        .stroke(pack.border, lineWidth: 0.7)
                                )
                                .frame(height: 20)
                            RoundedRectangle(cornerRadius: max(2, rMini * 0.8), style: .continuous)
                                .fill(pack.sunken)
                                .overlay(
                                    RoundedRectangle(cornerRadius: max(2, rMini * 0.8), style: .continuous)
                                        .stroke(pack.border, lineWidth: 0.7)
                                )
                                .frame(height: 20)
                            RoundedRectangle(cornerRadius: max(2, rMini * 0.8), style: .continuous)
                                .fill(pack.accent)
                                .frame(width: 28, height: 20)
                        }
                    }
                    .padding(7)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 64)

                HStack(spacing: 5) {
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 4) {
                            Text(pack.name)
                                .font(.system(size: 11.8, weight: .bold))
                                .foregroundColor(store.theme.primaryText)
                                .lineLimit(1)
                            Text(pack.badge)
                                .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                                .foregroundColor(pack.accentText)
                                .padding(.horizontal, 4.5)
                                .padding(.vertical, 1.5)
                                .background(pack.accent)
                                .clipShape(Capsule())
                        }
                        Text(pack.subtitle)
                            .font(.system(size: 9.4))
                            .foregroundColor(store.theme.mutedText)
                            .lineLimit(1)
                    }
                    Spacer(minLength: 2)
                    if on {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 16))
                            .foregroundColor(pack.accent)
                    }
                }
            }
            .padding(9)
            .background(on ? pack.accent.opacity(store.theme.isLight ? 0.10 : 0.14) : store.theme.card.opacity(0.8))
            .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .stroke(on ? pack.accent : store.theme.border.opacity(0.85), lineWidth: on ? 1.6 : 1)
            )
        }
        .buttonStyle(StudioTapScaleStyle(scale: 0.96))
    }
}

import SwiftUI

// MARK: - 1. Global Theme & Geometry Style Sheet

struct StudioGlobalStyleSheet: View {
    @ObservedObject var store: StudioWorkspaceStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            ZStack {
                store.theme.bg.ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        ForEach(StudioThemeGroup.allCases) { grp in
                            sectionBlock(grp.title) {
                                VStack(spacing: 8) {
                                    ForEach(StudioThemeCatalog.packs(in: grp)) { pack in
                                        let on = store.themeId == pack.id
                                        Button(action: { store.selectTheme(pack) }) {
                                            HStack(spacing: 11) {
                                                // Mini 2-Tone Live Theme Swatch
                                                ZStack {
                                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                                        .fill(pack.bg)
                                                        .frame(width: 44, height: 44)
                                                        .overlay(
                                                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                                                .stroke(on ? pack.accent : pack.border, lineWidth: on ? 1.8 : 1.1)
                                                        )
                                                    VStack(spacing: 4) {
                                                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                                                            .fill(pack.card)
                                                            .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous).stroke(pack.border, lineWidth: 0.7))
                                                            .frame(width: 28, height: 14)
                                                        HStack(spacing: 4) {
                                                            Circle().fill(pack.accent).frame(width: 8, height: 8)
                                                            Circle().fill(pack.second).frame(width: 8, height: 8)
                                                        }
                                                    }
                                                }

                                                VStack(alignment: .leading, spacing: 3) {
                                                    HStack(spacing: 6) {
                                                        Text(pack.name)
                                                            .font(.system(size: 13.8, weight: .semibold))
                                                            .foregroundColor(store.theme.primaryText)
                                                        Text(pack.badge)
                                                            .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                                                            .foregroundColor(pack.accentText)
                                                            .padding(.horizontal, 5.5)
                                                            .padding(.vertical, 2)
                                                            .background(pack.accent)
                                                            .clipShape(Capsule())
                                                    }
                                                    Text(pack.subtitle)
                                                        .font(.system(size: 11))
                                                        .foregroundColor(store.theme.mutedText)
                                                        .lineLimit(1)
                                                }
                                                Spacer()
                                                if on {
                                                    Image(systemName: "checkmark.circle.fill")
                                                        .font(.system(size: 18))
                                                        .foregroundColor(pack.accent)
                                                }
                                            }
                                            .padding(10)
                                            .background(on ? pack.accent.opacity(store.theme.isLight ? 0.10 : 0.14) : store.theme.card)
                                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                                    .stroke(on ? pack.accent : store.theme.border, lineWidth: on ? 1.5 : 1)
                                            )
                                        }
                                        .buttonStyle(StudioTapScaleStyle())
                                    }
                                }
                            }
                        }

                        sectionBlock("GÓC BO TOÀN APP (\(Int(store.globalRadius)) PT)") {
                            VStack(spacing: 12) {
                                HStack(spacing: 8) {
                                    radiusPill("Vuông", 0)
                                    radiusPill("Bo Nhẹ", 8)
                                    radiusPill("Chuẩn", 18)
                                    radiusPill("Bo Mềm", 28)
                                }
                                Slider(
                                    value: Binding(get: { store.globalRadius }, set: { store.setGlobalRadius($0) }),
                                    in: 0...32, step: 1
                                )
                                .tint(store.theme.accent)
                            }
                            .padding(14)
                            .background(store.theme.card)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(store.theme.border, lineWidth: 1))
                        }

                        sectionBlock("KIỂU VIỀN KHUNG") {
                            LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                                ForEach(StudioBorderStyle.allCases) { b in
                                    let on = store.globalBorder == b
                                    Button(action: { store.setGlobalBorder(b) }) {
                                        Text(b.title)
                                            .font(.system(size: 12.5, weight: on ? .bold : .medium))
                                            .foregroundColor(on ? store.theme.accentText : store.theme.primaryText)
                                            .frame(maxWidth: .infinity).frame(height: 38)
                                            .background(on ? store.theme.accent : store.theme.card)
                                            .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                                            .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).stroke(on ? store.theme.accent : store.theme.border, lineWidth: 1))
                                    }
                                    .buttonStyle(StudioTapScaleStyle())
                                }
                            }
                        }

                        sectionBlock("BỀ MẶT THẺ") {
                            LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                                ForEach(StudioSurfaceStyle.allCases) { s in
                                    let on = store.globalSurface == s
                                    Button(action: { store.setGlobalSurface(s) }) {
                                        Text(s.title)
                                            .font(.system(size: 12.5, weight: on ? .bold : .medium))
                                            .foregroundColor(on ? store.theme.accentText : store.theme.primaryText)
                                            .frame(maxWidth: .infinity).frame(height: 38)
                                            .background(on ? store.theme.accent : store.theme.card)
                                            .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                                            .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).stroke(on ? store.theme.accent : store.theme.border, lineWidth: 1))
                                    }
                                    .buttonStyle(StudioTapScaleStyle())
                                }
                            }
                        }

                        sectionBlock("NAM CHÂM HÚT THẲNG HÀNG") {
                            Button(action: { store.toggleSnap() }) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Tự hút lề & tâm khung")
                                            .font(.system(size: 13.5, weight: .semibold)).foregroundColor(store.theme.primaryText)
                                        Text("Hiện tia căn hàng khi kéo ô nhỏ vào khung to")
                                            .font(.system(size: 11)).foregroundColor(store.theme.mutedText)
                                    }
                                    Spacer()
                                    Text(store.snapEnabled ? "BẬT" : "TẮT")
                                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                                        .foregroundColor(store.snapEnabled ? store.theme.secondText : store.theme.mutedText)
                                        .padding(.horizontal, 12).frame(height: 28)
                                        .background(store.snapEnabled ? store.theme.second : store.theme.sunken)
                                        .clipShape(Capsule())
                                }
                                .padding(13)
                                .background(store.theme.card)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(store.theme.border, lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(16)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("Phong Cách Toàn App")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Xong") { dismiss() }.foregroundColor(store.theme.accent)
                }
            }
        }
        .preferredColorScheme(store.theme.isLight ? .light : .dark)
    }

    private func sectionBlock<C: View>(_ title: String, @ViewBuilder content: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundColor(store.theme.mutedText)
            content()
        }
    }

    private func radiusPill(_ title: String, _ val: Double) -> some View {
        let on = abs(store.globalRadius - val) < 1.5
        return Button(action: {
            StudioHaptics.selection()
            withAnimation(.easeInOut(duration: 0.18)) { store.setGlobalRadius(val) }
        }) {
            Text(title)
                .font(.system(size: 11.5, weight: on ? .bold : .medium))
                .foregroundColor(on ? store.theme.bg : store.theme.primaryText)
                .frame(maxWidth: .infinity).frame(height: 32)
                .background(on ? store.theme.primaryText : store.theme.sunken)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 2. Unified Item Inspector Sheet (For ANY Large Frame OR Small Box!)

struct StudioItemInspectorSheet: View {
    @ObservedObject var store: StudioWorkspaceStore
    let itemId: String
    let onOpenTextEditor: () -> Void
    @Environment(\.dismiss) private var dismiss

    private var item: StudioCanvasItem? {
        store.items.first(where: { $0.id == itemId })
    }

    var body: some View {
        NavigationView {
            ZStack {
                store.theme.bg.ignoresSafeArea()
                if let it = item {
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 16) {
                            // Top Action Row (Layer Up / Layer Down / Duplicate / Lock / Delete)
                            HStack(spacing: 7) {
                                actionBtn("Lên trên", icon: "square.3.layers.3d.top.filled") {
                                    store.bringToFront(itemId)
                                }
                                actionBtn("Xuống dưới", icon: "square.3.layers.3d.bottom.filled") {
                                    store.sendToBack(itemId)
                                }
                                actionBtn("Nhân đôi", icon: "plus.square.on.square") {
                                    store.duplicateItem(itemId)
                                }
                                actionBtn(it.isLocked ? "Mở khóa" : "Khóa", icon: it.isLocked ? "lock.fill" : "lock.open", tint: it.isLocked ? store.theme.accent : nil) {
                                    StudioHaptics.selection()
                                    store.updateItem(itemId) { $0.isLocked.toggle() }
                                }
                                actionBtn("Xóa", icon: "trash", tint: Color(studioHex: "#F8525E")) {
                                    store.deleteItem(itemId)
                                    dismiss()
                                }
                            }

                            // Prominent Full Text Editor Button (Works for BOTH 24 Large Frames & 38 Small Boxes!)
                            Button(action: {
                                StudioHaptics.light()
                                dismiss()
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
                                    onOpenTextEditor()
                                }
                            }) {
                                HStack(spacing: 10) {
                                    Image(systemName: "textformat.abc")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundColor(store.theme.accentText)
                                        .frame(width: 34, height: 34)
                                        .background(store.theme.accent)
                                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(it.hasAnyText ? "Sửa Chữ, Cỡ & Màu Chữ" : "Thêm Chữ Vào Khung Này")
                                            .font(.system(size: 13.5, weight: .bold))
                                            .foregroundColor(store.theme.primaryText)
                                        Text(it.itemType == .frame && (it.frameKind?.hasMultiCellText ?? false)
                                             ? "Gõ chữ riêng cho từng ô con · Chỉnh font, cỡ, màu"
                                             : "Sửa dòng chính/phụ · Hoặc thả thêm lớp chữ tự do")
                                            .font(.system(size: 11))
                                            .foregroundColor(store.theme.mutedText)
                                            .lineLimit(1)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(store.theme.accent)
                                }
                                .padding(11)
                                .background(store.theme.card)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(store.theme.accent.opacity(0.55), lineWidth: 1.1))
                            }
                            .buttonStyle(StudioTapScaleStyle())

                            // Quick Horizontal Align & 4-Way Precision Nudge
                            VStack(alignment: .leading, spacing: 10) {
                                Text("CĂN HÀNG & DỊCH CHUYỂN TINH CHỈNH")
                                    .font(.system(size: 9.8, weight: .bold, design: .monospaced))
                                    .foregroundColor(store.theme.mutedText)

                                HStack(spacing: 7) {
                                    alignPill("Căn Trái", icon: "align.horizontal.left") { store.alignSelectedHorizontal(0) }
                                    alignPill("Căn Giữa", icon: "align.horizontal.center") { store.alignSelectedHorizontal(1) }
                                    alignPill("Căn Phải", icon: "align.horizontal.right") { store.alignSelectedHorizontal(2) }
                                }

                                HStack(spacing: 8) {
                                    nudgeBtn("arrow.left",  dx: -4, dy: 0)
                                    nudgeBtn("arrow.up",    dx: 0,  dy: -4)
                                    nudgeBtn("arrow.down",  dx: 0,  dy: 4)
                                    nudgeBtn("arrow.right", dx: 4,  dy: 0)
                                }
                            }
                            .padding(13)
                            .background(store.theme.card)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(store.theme.border, lineWidth: 1))

                            // Exact Width & Height Sliders
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Text("KÍCH THƯỚC (KÉO GÓC PHẢI ĐỂ CO GIÃN NHANH)")
                                        .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                        .foregroundColor(store.theme.mutedText)
                                    Spacer()
                                    Text("\(Int(it.width)) × \(Int(it.height))")
                                        .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                                        .foregroundColor(store.theme.accent)
                                }

                                HStack(spacing: 10) {
                                    Text("W").font(.system(size: 11, weight: .bold, design: .monospaced)).foregroundColor(store.theme.mutedText).frame(width: 16)
                                    Slider(
                                        value: Binding(
                                            get: { it.width },
                                            set: { v in store.setItemSize(itemId, size: CGSize(width: v, height: it.height), persist: true) }
                                        ),
                                        in: Double(it.minWidth)...Double(max(320, store.canvasSize.width) - 16),
                                        step: 2
                                    )
                                    .tint(store.theme.accent)
                                }

                                HStack(spacing: 10) {
                                    Text("H").font(.system(size: 11, weight: .bold, design: .monospaced)).foregroundColor(store.theme.mutedText).frame(width: 16)
                                    Slider(
                                        value: Binding(
                                            get: { it.height },
                                            set: { v in store.setItemSize(itemId, size: CGSize(width: it.width, height: v), persist: true) }
                                        ),
                                        in: Double(it.minHeight)...420,
                                        step: 2
                                    )
                                    .tint(store.theme.second)
                                }
                            }
                            .padding(13)
                            .background(store.theme.card)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(store.theme.border, lineWidth: 1))

                            // Optional Text, Icon & Accent Highlight (For Small Boxes)
                            if it.itemType == .atom {
                                VStack(alignment: .leading, spacing: 10) {
                                    HStack {
                                        Text("CHỮ & ICON TÙY CHỌN (ĐỂ TRỐNG = KHUNG SẠCH)")
                                            .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                                            .foregroundColor(store.theme.mutedText)
                                        Spacer()
                                        Button(action: {
                                            StudioHaptics.selection()
                                            store.updateItem(itemId) { $0.accentHighlight.toggle() }
                                        }) {
                                            Text(it.accentHighlight ? "Màu Nhấn: BẬT" : "Màu Nhấn: TẮT")
                                                .font(.system(size: 10, weight: .bold))
                                                .foregroundColor(it.accentHighlight ? store.theme.accentText : store.theme.accent)
                                                .padding(.horizontal, 9).frame(height: 24)
                                                .background(it.accentHighlight ? store.theme.accent : store.theme.sunken)
                                                .clipShape(Capsule())
                                        }
                                        .buttonStyle(.plain)
                                    }

                                    HStack(spacing: 8) {
                                        TextField("Gõ chữ tùy chọn (vd: VIP 3, + Nạp)...", text: Binding(
                                            get: { it.customLabel },
                                            set: { v in store.updateItem(itemId) { $0.customLabel = v } }
                                        ))
                                        .font(.system(size: 13))
                                        .foregroundColor(store.theme.primaryText)
                                        .padding(.horizontal, 12).frame(height: 38)
                                        .background(store.theme.sunken)
                                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(store.theme.border, lineWidth: 1))

                                        if !it.customLabel.isEmpty {
                                            Button(action: { store.updateItem(itemId) { $0.customLabel = "" } }) {
                                                Image(systemName: "xmark.circle.fill").foregroundColor(store.theme.mutedText)
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }

                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack(spacing: 6) {
                                            ForEach(StudioAtomIconCatalog.quickIcons, id: \.self) { sym in
                                                let on = it.customIcon == sym
                                                Button(action: {
                                                    StudioHaptics.selection()
                                                    store.updateItem(itemId) { $0.customIcon = sym }
                                                }) {
                                                    Group {
                                                        if sym.isEmpty {
                                                            Text("Mặc định").font(.system(size: 10, weight: .semibold)).padding(.horizontal, 8)
                                                        } else if sym == "none" {
                                                            Text("Ẩn icon").font(.system(size: 10, weight: .semibold)).padding(.horizontal, 8)
                                                        } else {
                                                            Image(systemName: sym).font(.system(size: 13, weight: .semibold)).frame(width: 34)
                                                        }
                                                    }
                                                    .foregroundColor(on ? store.theme.accentText : store.theme.primaryText)
                                                    .frame(height: 32)
                                                    .background(on ? store.theme.accent : store.theme.sunken)
                                                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                                                    .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(on ? store.theme.accent : store.theme.border, lineWidth: 0.9))
                                                }
                                                .buttonStyle(.plain)
                                            }
                                        }
                                    }

                                    if it.atomKind == .switchToggle {
                                        Button(action: { store.toggleSwitch(itemId) }) {
                                            HStack {
                                                Text("Trạng thái công tắc").font(.system(size: 12.5, weight: .semibold)).foregroundColor(store.theme.primaryText)
                                                Spacer()
                                                Text(it.isToggledOn ? "ĐANG BẬT" : "ĐANG TẮT")
                                                    .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                                                    .foregroundColor(it.isToggledOn ? store.theme.second : store.theme.mutedText)
                                            }
                                            .padding(10)
                                            .background(store.theme.sunken)
                                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                                .padding(13)
                                .background(store.theme.card)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(store.theme.border, lineWidth: 1))
                            }

                            // Per-Item Corner Radius, Border, Surface
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Text("GÓC BO, VIỀN & BỀ MẶT RIÊNG")
                                        .font(.system(size: 9.8, weight: .bold, design: .monospaced))
                                        .foregroundColor(store.theme.mutedText)
                                    Spacer()
                                    if it.customRadius != nil || it.customBorder != nil || it.customSurface != nil {
                                        Button("Về theo bộ chung") {
                                            StudioHaptics.selection()
                                            store.updateItem(itemId) {
                                                $0.customRadius = nil; $0.customBorder = nil; $0.customSurface = nil
                                            }
                                        }
                                        .font(.system(size: 10.5, weight: .semibold))
                                        .foregroundColor(store.theme.second)
                                    }
                                }

                                HStack(spacing: 10) {
                                    Text("\(Int(it.effectiveRadius(global: store.globalRadius)))pt")
                                        .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                                        .foregroundColor(store.theme.accent)
                                        .frame(width: 34, alignment: .leading)
                                    Slider(
                                        value: Binding(
                                            get: { Double(it.effectiveRadius(global: store.globalRadius)) },
                                            set: { v in store.updateItem(itemId) { $0.customRadius = v } }
                                        ),
                                        in: 0...32, step: 1
                                    )
                                    .tint(store.theme.accent)
                                }

                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 6) {
                                        ForEach(StudioBorderStyle.allCases) { b in
                                            let on = it.effectiveBorder(global: store.globalBorder) == b
                                            Button(b.title) {
                                                StudioHaptics.selection()
                                                store.updateItem(itemId) { $0.customBorder = b }
                                            }
                                            .font(.system(size: 11, weight: on ? .bold : .medium))
                                            .foregroundColor(on ? store.theme.accentText : store.theme.primaryText)
                                            .padding(.horizontal, 10).frame(height: 30)
                                            .background(on ? store.theme.accent : store.theme.sunken)
                                            .clipShape(Capsule())
                                        }
                                    }
                                }

                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 6) {
                                        ForEach(StudioSurfaceStyle.allCases) { s in
                                            let on = it.effectiveSurface(global: store.globalSurface) == s
                                            Button(s.title) {
                                                StudioHaptics.selection()
                                                store.updateItem(itemId) { $0.customSurface = s }
                                            }
                                            .font(.system(size: 11, weight: on ? .bold : .medium))
                                            .foregroundColor(on ? store.theme.secondText : store.theme.primaryText)
                                            .padding(.horizontal, 10).frame(height: 30)
                                            .background(on ? store.theme.second : store.theme.sunken)
                                            .clipShape(Capsule())
                                        }
                                    }
                                }
                            }
                            .padding(13)
                            .background(store.theme.card)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(store.theme.border, lineWidth: 1))
                        }
                        .padding(16)
                        .padding(.bottom, 24)
                    }
                }
            }
            .navigationTitle(item?.displayTitle ?? "Chỉnh Khung")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Xong") { dismiss() }.foregroundColor(store.theme.accent)
                }
            }
        }
        .preferredColorScheme(store.theme.isLight ? .light : .dark)
    }

    private func actionBtn(_ title: String, icon: String, tint: Color? = nil, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon).font(.system(size: 13, weight: .semibold))
                Text(title).font(.system(size: 9.5, weight: .medium)).lineLimit(1)
            }
            .foregroundColor(tint ?? store.theme.primaryText)
            .frame(maxWidth: .infinity).frame(height: 50)
            .background(store.theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).stroke(store.theme.border, lineWidth: 1))
        }
        .buttonStyle(StudioTapScaleStyle())
    }

    private func alignPill(_ title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: icon).font(.system(size: 11))
                Text(title).font(.system(size: 11, weight: .semibold)).lineLimit(1)
            }
            .foregroundColor(store.theme.primaryText)
            .frame(maxWidth: .infinity).frame(height: 32)
            .background(store.theme.sunken)
            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(store.theme.border, lineWidth: 0.9))
        }
        .buttonStyle(StudioTapScaleStyle())
    }

    private func nudgeBtn(_ icon: String, dx: CGFloat, dy: CGFloat) -> some View {
        Button(action: { store.nudgeItem(itemId, dx: dx, dy: dy) }) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(store.theme.accent)
                .frame(maxWidth: .infinity).frame(height: 34)
                .background(store.theme.sunken)
                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(store.theme.border, lineWidth: 0.9))
        }
        .buttonStyle(StudioTapScaleStyle())
    }
}

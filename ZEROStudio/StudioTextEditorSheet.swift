import SwiftUI

struct StudioTextEditorSheet: View {
    @ObservedObject var store: StudioWorkspaceStore
    @State var currentItemId: String
    @Environment(\.dismiss) private var dismiss

    @FocusState private var isPrimaryFocused: Bool

    init(store: StudioWorkspaceStore, itemId: String) {
        self.store = store
        _currentItemId = State(initialValue: itemId)
    }

    private var item: StudioCanvasItem? {
        store.items.first(where: { $0.id == currentItemId })
    }

    private var isMultiCellFrame: Bool {
        guard let it = item, it.itemType == .frame, let fk = it.frameKind else { return false }
        return fk.hasMultiCellText
    }

    private var primaryPlaceholder: String {
        guard let it = item else { return "Nhập chữ..." }
        if it.itemType == .atom {
            switch it.atomKind {
            case .bigNumber, .metricHeroSlot: return "Nhập con số (vd: 2.950.000đ)..."
            case .kvRowSlot:                  return "Nhãn bên trái (vd: Máy chủ)..."
            case .statusDotPill:              return "Trạng thái (vd: ONLINE · 28ms)..."
            case .vipBadge:                   return "Hạng (vd: VIP 3)..."
            case .countBubble:                return "Số đếm (vd: 42)..."
            default:                          return "Nhập nội dung chữ..."
            }
        }
        return "Tiêu đề chính trong khung..."
    }

    private var subtitlePlaceholder: String {
        guard let it = item else { return "Dòng phụ..." }
        if it.itemType == .atom {
            switch it.atomKind {
            case .bigNumber, .metricHeroSlot, .metricTile:
                return "Nhãn nhỏ phía trên (vd: Doanh thu hôm nay)..."
            case .kvRowSlot:
                return "Giá trị bên phải (vd: 28ms)..."
            case .progressThin:
                return "Số % bên phải (vd: 64%)..."
            default:
                return "Dòng phụ (tùy chọn)..."
            }
        }
        if it.frameKind == .topBar { return "Nhãn nút góc phải (vd: + Mới)..." }
        if it.frameKind == .progressBar { return "Chỉ số bên phải (vd: 62%)..." }
        return "Dòng mô tả phụ (tùy chọn)..."
    }

    private var showSubtitleField: Bool {
        guard let it = item else { return false }
        if isMultiCellFrame { return false }
        if it.itemType == .atom {
            switch it.atomKind {
            case .freeText, .bigNumber, .metricHeroSlot, .metricTile, .titleBarSlot,
                 .kvRowSlot, .progressThin, .subCardBox, .subSquareTile, .chevronRowMini, .alertStripMini:
                return true
            default:
                return false
            }
        }
        switch it.frameKind {
        case .heroCard, .mediumBanner, .containerBox, .media16x9, .singleRow, .richRow,
             .progressBar, .topBar, .sheetCard:
            return true
        default:
            return false
        }
    }

    var body: some View {
        NavigationView {
            ZStack {
                store.theme.bg.ignoresSafeArea()
                if let it = item {
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 16) {
                            livePreviewBox(it)

                            if isMultiCellFrame, let fk = it.frameKind {
                                multiCellInputsSection(it, slots: fk.cellSlotNames)
                            } else {
                                singleTextInputsSection(it)
                            }

                            // Quick Add Independent Floating Text inside Large Frame!
                            if it.itemType == .frame {
                                addFloatingTextInsideFrameBar(frameId: it.id)
                            }

                            quickSnippetsSection(it)
                            typographyControlsSection(it)

                            if it.hasAnyText {
                                Button(action: {
                                    StudioHaptics.light()
                                    store.updateItem(currentItemId) {
                                        $0.customLabel = ""
                                        $0.customSubtitle = ""
                                        $0.cellLabels = []
                                    }
                                }) {
                                    HStack(spacing: 6) {
                                        Image(systemName: "eraser.fill").font(.system(size: 12))
                                        Text("Xóa hết chữ (về khung trống)").font(.system(size: 12, weight: .semibold))
                                    }
                                    .foregroundColor(Color(studioHex: "#F8525E"))
                                    .frame(maxWidth: .infinity).frame(height: 40)
                                    .background(store.theme.card)
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Color(studioHex: "#F8525E").opacity(0.35), lineWidth: 1))
                                }
                                .buttonStyle(StudioTapScaleStyle())
                            }
                        }
                        .padding(16)
                        .padding(.bottom, 28)
                    }
                }
            }
            .navigationTitle("Sửa Chữ · \(item?.displayTitle ?? "")")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    if let it = item, !it.textConfig.isDefaultFormatting {
                        Button("Đặt lại kiểu") {
                            StudioHaptics.selection()
                            store.updateItem(currentItemId) { $0.textConfig = StudioTextConfig() }
                        }
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundColor(store.theme.mutedText)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Xong") {
                        StudioHaptics.light()
                        dismiss()
                    }
                    .font(.system(size: 13.5, weight: .bold))
                    .foregroundColor(store.theme.accent)
                }
            }
            .onAppear {
                if !isMultiCellFrame {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                        isPrimaryFocused = true
                    }
                }
            }
        }
        .preferredColorScheme(store.theme.isLight ? .light : .dark)
    }

    // MARK: - Live Scaled Preview

    private func livePreviewBox(_ it: StudioCanvasItem) -> some View {
        let previewMaxW: CGFloat = 290
        let previewMaxH: CGFloat = 136
        let iw = max(24, CGFloat(it.width))
        let ih = max(24, CGFloat(it.height))
        let sc = min(1.0, min(previewMaxW / iw, previewMaxH / ih))

        return ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(store.theme.sunken)
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(store.theme.border, lineWidth: 1))

            StudioCanvasItemBodyView(
                item: it,
                theme: store.theme,
                globalRadius: store.globalRadius,
                globalBorder: store.globalBorder,
                globalSurface: store.globalSurface
            )
            .scaleEffect(sc)
            .frame(width: iw * sc, height: ih * sc)
            .padding(12)
        }
        .frame(maxWidth: .infinity)
        .frame(height: max(84, min(152, ih * sc + 26)))
    }

    // MARK: - Single-Surface Text Inputs (Primary + Optional Subtitle)

    private func singleTextInputsSection(_ it: StudioCanvasItem) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("NỘI DUNG CHỮ")
                .font(.system(size: 9.8, weight: .bold, design: .monospaced))
                .foregroundColor(store.theme.mutedText)

            HStack(spacing: 8) {
                TextField(primaryPlaceholder, text: Binding(
                    get: { it.customLabel },
                    set: { v in store.updateItem(currentItemId) { $0.customLabel = v } }
                ))
                .focused($isPrimaryFocused)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(store.theme.primaryText)
                .padding(.horizontal, 12).frame(height: 42)
                .background(store.theme.sunken)
                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).stroke(store.theme.accent.opacity(0.6), lineWidth: 1.1))

                if !it.customLabel.isEmpty {
                    Button(action: {
                        store.updateItem(currentItemId) { $0.customLabel = "" }
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 18))
                            .foregroundColor(store.theme.mutedText)
                    }
                    .buttonStyle(.plain)
                }
            }

            if showSubtitleField {
                HStack(spacing: 8) {
                    TextField(subtitlePlaceholder, text: Binding(
                        get: { it.customSubtitle },
                        set: { v in store.updateItem(currentItemId) { $0.customSubtitle = v } }
                    ))
                    .font(.system(size: 13))
                    .foregroundColor(store.theme.primaryText)
                    .padding(.horizontal, 12).frame(height: 38)
                    .background(store.theme.sunken)
                    .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).stroke(store.theme.border, lineWidth: 1))

                    if !it.customSubtitle.isEmpty {
                        Button(action: {
                            store.updateItem(currentItemId) { $0.customSubtitle = "" }
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 17))
                                .foregroundColor(store.theme.mutedText)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(13)
        .background(store.theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(store.theme.border, lineWidth: 1))
    }

    // MARK: - Multi-Cell Inputs (Lưới 2×2, 3 Cột, Cặp Nút, Dock, Thanh Mục...)

    private func multiCellInputsSection(_ it: StudioCanvasItem, slots: [String]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("SỬA CHỮ RIÊNG TỪNG Ô CON (\(slots.count) Ô)")
                .font(.system(size: 9.8, weight: .bold, design: .monospaced))
                .foregroundColor(store.theme.accent)

            ForEach(Array(slots.enumerated()), id: \.offset) { idx, slotTitle in
                HStack(spacing: 8) {
                    Text("\(idx + 1)")
                        .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                        .foregroundColor(store.theme.accentText)
                        .frame(width: 24, height: 24)
                        .background(store.theme.accent)
                        .clipShape(Circle())

                    TextField(slotTitle, text: Binding(
                        get: { it.cellLabel(at: idx) },
                        set: { v in store.setCellLabel(itemId: currentItemId, index: idx, value: v) }
                    ))
                    .font(.system(size: 13.5, weight: .medium))
                    .foregroundColor(store.theme.primaryText)
                    .padding(.horizontal, 11).frame(height: 38)
                    .background(store.theme.sunken)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(store.theme.border, lineWidth: 1))

                    if !it.cellLabel(at: idx).isEmpty {
                        Button(action: { store.setCellLabel(itemId: currentItemId, index: idx, value: "") }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 16))
                                .foregroundColor(store.theme.mutedText)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(13)
        .background(store.theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(store.theme.accent.opacity(0.4), lineWidth: 1))
    }

    // MARK: - Spawn New Independent Floating Text / KPI Inside This Large Frame

    private func addFloatingTextInsideFrameBar(frameId: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("HOẶC THẢ THÊM LỚP CHỮ TỰ DO VÀO KHUNG NÀY")
                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                .foregroundColor(store.theme.second)

            HStack(spacing: 8) {
                Button(action: {
                    let newId = store.addFreeText(label: "Tiêu đề mới", isBigNumber: false, intoFrameId: frameId)
                    currentItemId = newId
                    isPrimaryFocused = true
                }) {
                    HStack(spacing: 5) {
                        Image(systemName: "textformat.alt").font(.system(size: 12, weight: .bold))
                        Text("+ Thêm Chữ Mới").font(.system(size: 12, weight: .bold))
                    }
                    .foregroundColor(store.theme.secondText)
                    .frame(maxWidth: .infinity).frame(height: 38)
                    .background(store.theme.second)
                    .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                }
                .buttonStyle(StudioTapScaleStyle())

                Button(action: {
                    let newId = store.addFreeText(label: "2.950.000đ", isBigNumber: true, intoFrameId: frameId)
                    currentItemId = newId
                    isPrimaryFocused = true
                }) {
                    HStack(spacing: 5) {
                        Image(systemName: "number").font(.system(size: 12, weight: .bold))
                        Text("+ Số Lớn KPI").font(.system(size: 12, weight: .bold))
                    }
                    .foregroundColor(store.theme.primaryText)
                    .frame(maxWidth: .infinity).frame(height: 38)
                    .background(store.theme.sunken)
                    .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).stroke(store.theme.second.opacity(0.55), lineWidth: 1))
                }
                .buttonStyle(StudioTapScaleStyle())
            }
        }
        .padding(12)
        .background(store.theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(store.theme.second.opacity(0.35), lineWidth: 1))
    }

    // MARK: - Quick 1-Tap Text Snippets

    private func quickSnippetsSection(_ it: StudioCanvasItem) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            Text("CHÈN NHANH CHỮ MẪU")
                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                .foregroundColor(store.theme.mutedText)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(StudioQuickTextSnippets.all, id: \.self) { snip in
                        Button(action: {
                            StudioHaptics.selection()
                            if isMultiCellFrame, let fk = it.frameKind {
                                let count = fk.cellSlotNames.count
                                let emptyIdx = (0..<count).first(where: { it.cellLabel(at: $0).isEmpty }) ?? 0
                                store.setCellLabel(itemId: currentItemId, index: emptyIdx, value: snip)
                            } else {
                                store.updateItem(currentItemId) { $0.customLabel = snip }
                            }
                        }) {
                            Text(snip)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(store.theme.primaryText)
                                .padding(.horizontal, 10).frame(height: 28)
                                .background(store.theme.card)
                                .clipShape(Capsule())
                                .overlay(Capsule().stroke(store.theme.border, lineWidth: 0.9))
                        }
                        .buttonStyle(StudioTapScaleStyle())
                    }
                }
            }
        }
    }

    // MARK: - Complete Typography Controls (Size, Design, Weight, Alignment, Uppercase, Tracking, Color)

    private func typographyControlsSection(_ it: StudioCanvasItem) -> some View {
        let cfg = it.textConfig
        let currentSize = cfg.fontSize ?? 14

        return VStack(alignment: .leading, spacing: 14) {
            Text("ĐỊNH DẠNG CHỮ (CỠ · FONT · CĂN LỀ · MÀU)")
                .font(.system(size: 9.8, weight: .bold, design: .monospaced))
                .foregroundColor(store.theme.mutedText)

            // 1. Font Size Stepper + Slider
            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    Text("Cỡ chữ")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(store.theme.primaryText)
                    Spacer()
                    Button("A-") {
                        StudioHaptics.selection()
                        let next = max(9, currentSize - 2)
                        store.updateItem(currentItemId) { $0.textConfig.fontSize = next }
                    }
                    .font(.system(size: 11.5, weight: .bold))
                    .foregroundColor(store.theme.primaryText)
                    .frame(width: 34, height: 28)
                    .background(store.theme.sunken)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                    Button(cfg.fontSize == nil ? "Auto" : "\(Int(currentSize))pt") {
                        StudioHaptics.selection()
                        store.updateItem(currentItemId) { $0.textConfig.fontSize = nil }
                    }
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundColor(cfg.fontSize == nil ? store.theme.accentText : store.theme.accent)
                    .padding(.horizontal, 10).frame(height: 28)
                    .background(cfg.fontSize == nil ? store.theme.accent : store.theme.sunken)
                    .clipShape(Capsule())

                    Button("A+") {
                        StudioHaptics.selection()
                        let next = min(44, currentSize + 2)
                        store.updateItem(currentItemId) { $0.textConfig.fontSize = next }
                    }
                    .font(.system(size: 11.5, weight: .bold))
                    .foregroundColor(store.theme.primaryText)
                    .frame(width: 34, height: 28)
                    .background(store.theme.sunken)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }

                Slider(
                    value: Binding(
                        get: { currentSize },
                        set: { v in store.updateItem(currentItemId) { $0.textConfig.fontSize = v } }
                    ),
                    in: 9...44, step: 1
                )
                .tint(store.theme.accent)
            }

            // 2. Font Design
            HStack(spacing: 6) {
                ForEach(StudioFontDesign.allCases) { ds in
                    let on = cfg.fontDesign == ds
                    Button(action: {
                        StudioHaptics.selection()
                        store.updateItem(currentItemId) { $0.textConfig.fontDesign = ds }
                    }) {
                        Text(ds.title)
                            .font(.system(size: 11.5, weight: on ? .bold : .medium, design: ds.swiftUIDesign))
                            .foregroundColor(on ? store.theme.accentText : store.theme.primaryText)
                            .frame(maxWidth: .infinity).frame(height: 32)
                            .background(on ? store.theme.accent : store.theme.sunken)
                            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(on ? store.theme.accent : store.theme.border, lineWidth: 0.9))
                    }
                    .buttonStyle(.plain)
                }
            }

            // 3. Font Weight
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(StudioFontWeight.allCases) { wt in
                        let on = cfg.fontWeight == wt
                        Button(action: {
                            StudioHaptics.selection()
                            store.updateItem(currentItemId) { $0.textConfig.fontWeight = wt }
                        }) {
                            Text(wt.title)
                                .font(.system(size: 11.5, weight: wt.swiftUIWeight))
                                .foregroundColor(on ? store.theme.accentText : store.theme.primaryText)
                                .padding(.horizontal, 11).frame(height: 30)
                                .background(on ? store.theme.accent : store.theme.sunken)
                                .clipShape(Capsule())
                                .overlay(Capsule().stroke(on ? store.theme.accent : store.theme.border, lineWidth: 0.9))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            // 4. Alignment + Uppercase AA
            HStack(spacing: 7) {
                ForEach(StudioTextAlign.allCases) { al in
                    let on = cfg.alignment == al
                    Button(action: {
                        StudioHaptics.selection()
                        store.updateItem(currentItemId) { $0.textConfig.alignment = al }
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: al.icon).font(.system(size: 11.5, weight: .semibold))
                            Text(al.title).font(.system(size: 11, weight: on ? .bold : .medium))
                        }
                        .foregroundColor(on ? store.theme.accentText : store.theme.primaryText)
                        .frame(maxWidth: .infinity).frame(height: 32)
                        .background(on ? store.theme.accent : store.theme.sunken)
                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(on ? store.theme.accent : store.theme.border, lineWidth: 0.9))
                    }
                    .buttonStyle(.plain)
                }

                Button(action: {
                    StudioHaptics.selection()
                    store.updateItem(currentItemId) { $0.textConfig.isUppercase.toggle() }
                }) {
                    Text("AA")
                        .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                        .foregroundColor(cfg.isUppercase ? store.theme.secondText : store.theme.primaryText)
                        .frame(width: 46, height: 32)
                        .background(cfg.isUppercase ? store.theme.second : store.theme.sunken)
                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(cfg.isUppercase ? store.theme.second : store.theme.border, lineWidth: 0.9))
                }
                .buttonStyle(.plain)
            }

            // 5. Text Color Presets + Native ColorPicker
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Màu chữ")
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundColor(store.theme.primaryText)
                    Spacer()
                    ColorPicker(
                        "Tự chọn màu",
                        selection: Binding(
                            get: { Color(studioHex: cfg.customColorHex) },
                            set: { col in
                                store.updateItem(currentItemId) {
                                    $0.textConfig.colorPreset = .custom
                                    $0.textConfig.customColorHex = col.studioToHexString()
                                }
                            }
                        ),
                        supportsOpacity: false
                    )
                    .labelsHidden()
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(StudioTextColorPreset.allCases.filter { $0 != .custom }) { cp in
                            let on = cfg.colorPreset == cp
                            Button(action: {
                                StudioHaptics.selection()
                                store.updateItem(currentItemId) { $0.textConfig.colorPreset = cp }
                            }) {
                                HStack(spacing: 5) {
                                    Circle()
                                        .fill(swatchColor(cp))
                                        .frame(width: 9, height: 9)
                                        .overlay(Circle().stroke(store.theme.border, lineWidth: 0.7))
                                    Text(cp.title)
                                        .font(.system(size: 11, weight: on ? .bold : .medium))
                                        .foregroundColor(on ? store.theme.accentText : store.theme.primaryText)
                                }
                                .padding(.horizontal, 10).frame(height: 30)
                                .background(on ? store.theme.accent : store.theme.sunken)
                                .clipShape(Capsule())
                                .overlay(Capsule().stroke(on ? store.theme.accent : store.theme.border, lineWidth: 0.9))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            // 6. Letter Spacing
            HStack(spacing: 10) {
                Text("Giãn chữ")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(store.theme.mutedText)
                Slider(
                    value: Binding(
                        get: { cfg.letterSpacing },
                        set: { v in store.updateItem(currentItemId) { $0.textConfig.letterSpacing = v } }
                    ),
                    in: 0...4, step: 0.25
                )
                .tint(store.theme.second)
                Text(String(format: "%.1f", cfg.letterSpacing))
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(store.theme.accent)
                    .frame(width: 26, alignment: .trailing)
            }
        }
        .padding(13)
        .background(store.theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(store.theme.border, lineWidth: 1))
    }

    private func swatchColor(_ cp: StudioTextColorPreset) -> Color {
        switch cp {
        case .auto:    return store.theme.accent.opacity(0.75)
        case .primary: return store.theme.primaryText
        case .accent:  return store.theme.accent
        case .second:  return store.theme.second
        case .muted:   return store.theme.mutedText
        case .gold:    return Color(studioHex: "#F8C040")
        case .danger:  return Color(studioHex: "#F8525E")
        case .custom:  return store.theme.accent
        }
    }
}

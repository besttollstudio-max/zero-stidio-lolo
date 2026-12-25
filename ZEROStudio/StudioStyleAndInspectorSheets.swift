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
                        sectionBlock("BỘ PHONG CÁCH ĐỒNG BỘ (5 KIỂU)") {
                            VStack(spacing: 8) {
                                ForEach(StudioThemeCatalog.all) { pack in
                                    let on = store.themeId == pack.id
                                    Button(action: { store.selectTheme(pack) }) {
                                        HStack(spacing: 12) {
                                            ZStack {
                                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                                    .fill(pack.card)
                                                    .frame(width: 40, height: 40)
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                                            .stroke(pack.accent, lineWidth: 1.5)
                                                    )
                                                Circle().fill(pack.accent).frame(width: 12, height: 12)
                                            }
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(pack.name).font(.system(size: 14, weight: .semibold)).foregroundColor(.white)
                                                Text(pack.subtitle).font(.system(size: 11.5)).foregroundColor(store.theme.mutedText)
                                            }
                                            Spacer()
                                            if on {
                                                Image(systemName: "checkmark.circle.fill")
                                                    .font(.system(size: 18))
                                                    .foregroundColor(pack.accent)
                                            }
                                        }
                                        .padding(11)
                                        .background(on ? pack.accent.opacity(0.12) : store.theme.card)
                                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                                .stroke(on ? pack.accent : store.theme.border, lineWidth: on ? 1.4 : 1)
                                        )
                                    }
                                    .buttonStyle(StudioTapScaleStyle())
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
                                    in: 0...32,
                                    step: 1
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
                                            .foregroundColor(on ? .black : .white)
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
                                            .foregroundColor(on ? .black : .white)
                                            .frame(maxWidth: .infinity).frame(height: 38)
                                            .background(on ? store.theme.accent : store.theme.card)
                                            .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                                            .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).stroke(on ? store.theme.accent : store.theme.border, lineWidth: 1))
                                    }
                                    .buttonStyle(StudioTapScaleStyle())
                                }
                            }
                        }

                        sectionBlock("ĐỘ THOÁNG GIỮA CÁC KHUNG") {
                            HStack(spacing: 8) {
                                ForEach(StudioGapStyle.allCases) { g in
                                    let on = store.gapStyle == g
                                    Button(action: { store.setGapStyle(g) }) {
                                        Text(g.title)
                                            .font(.system(size: 12.5, weight: on ? .bold : .medium))
                                            .foregroundColor(on ? .black : .white)
                                            .frame(maxWidth: .infinity).frame(height: 38)
                                            .background(on ? store.theme.accent : store.theme.card)
                                            .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                                            .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).stroke(on ? store.theme.accent : store.theme.border, lineWidth: 1))
                                    }
                                    .buttonStyle(StudioTapScaleStyle())
                                }
                            }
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
        .preferredColorScheme(.dark)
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
                .foregroundColor(on ? .black : .white)
                .frame(maxWidth: .infinity).frame(height: 32)
                .background(on ? Color.white : store.theme.sunken)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 2. Large / Container Frame Inspector Sheet

struct StudioFrameInspectorSheet: View {
    @ObservedObject var store: StudioWorkspaceStore
    let frameId: String
    let onOpenAtomVault: () -> Void
    let onEditAtom: (String) -> Void
    @Environment(\.dismiss) private var dismiss

    private var frame: StudioCanvasFrame? {
        store.frames.first(where: { $0.id == frameId })
    }

    private var frameIndex: Int? {
        store.frames.firstIndex(where: { $0.id == frameId })
    }

    var body: some View {
        NavigationView {
            ZStack {
                store.theme.bg.ignoresSafeArea()
                if let item = frame {
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 18) {
                            // Top Bar Actions (Up / Down / Duplicate / Delete)
                            HStack(spacing: 8) {
                                let idx = frameIndex ?? 0
                                actionTile("Lên", icon: "arrow.up", disabled: idx == 0) {
                                    store.moveFrame(frameId, offset: -1)
                                }
                                actionTile("Xuống", icon: "arrow.down", disabled: idx >= store.frames.count - 1) {
                                    store.moveFrame(frameId, offset: 1)
                                }
                                actionTile("Nhân đôi", icon: "plus.square.on.square", disabled: false) {
                                    store.duplicateFrame(frameId)
                                }
                                actionTile("Xóa", icon: "trash", tint: Color(studioHex: "#F8525E"), disabled: false) {
                                    store.deleteFrame(frameId)
                                    dismiss()
                                }
                            }

                            // Container Atom Management Section (if container frame!)
                            if item.kind.canContainAtoms {
                                VStack(alignment: .leading, spacing: 10) {
                                    HStack {
                                        Text("Ô NHỎ BÊN TRONG (\(item.children.count))")
                                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                                            .foregroundColor(store.theme.second)
                                        Spacer()
                                        Button(action: {
                                            dismiss()
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
                                                onOpenAtomVault()
                                            }
                                        }) {
                                            HStack(spacing: 4) {
                                                Image(systemName: "plus").font(.system(size: 10, weight: .bold))
                                                Text("Thêm Ô Nhỏ").font(.system(size: 11, weight: .bold))
                                            }
                                            .foregroundColor(.black)
                                            .padding(.horizontal, 11).frame(height: 28)
                                            .background(store.theme.accent)
                                            .clipShape(Capsule())
                                        }
                                        .buttonStyle(.plain)
                                    }

                                    // Inner Layout Switcher
                                    HStack(spacing: 6) {
                                        ForEach(StudioInnerLayout.allCases) { lay in
                                            let on = item.innerLayout == lay
                                            Button(action: {
                                                StudioHaptics.selection()
                                                withAnimation(.easeInOut(duration: 0.18)) {
                                                    store.updateFrame(frameId) { $0.innerLayout = lay }
                                                }
                                            }) {
                                                HStack(spacing: 4) {
                                                    Image(systemName: lay.icon).font(.system(size: 10))
                                                    Text(lay.title).font(.system(size: 10.5, weight: on ? .bold : .medium)).lineLimit(1)
                                                }
                                                .foregroundColor(on ? .black : .white)
                                                .frame(maxWidth: .infinity).frame(height: 32)
                                                .background(on ? store.theme.second : store.theme.sunken)
                                                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                                                .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(on ? store.theme.second : store.theme.border, lineWidth: 0.9))
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }

                                    // Inner Padding & Spacing Sliders
                                    HStack(spacing: 12) {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("Đệm lề: \(Int(item.innerPadding))pt")
                                                .font(.system(size: 9.5, design: .monospaced))
                                                .foregroundColor(store.theme.mutedText)
                                            Slider(
                                                value: Binding(
                                                    get: { item.innerPadding },
                                                    set: { v in store.updateFrame(frameId) { $0.innerPadding = v } }
                                                ),
                                                in: 0...28, step: 2
                                            ).tint(store.theme.second)
                                        }
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("Khoảng cách: \(Int(item.innerSpacing))pt")
                                                .font(.system(size: 9.5, design: .monospaced))
                                                .foregroundColor(store.theme.mutedText)
                                            Slider(
                                                value: Binding(
                                                    get: { item.innerSpacing },
                                                    set: { v in store.updateFrame(frameId) { $0.innerSpacing = v } }
                                                ),
                                                in: 4...20, step: 1
                                            ).tint(store.theme.second)
                                        }
                                    }

                                    // List of Child Atoms inside this Container
                                    if !item.children.isEmpty {
                                        VStack(spacing: 6) {
                                            ForEach(Array(item.children.enumerated()), id: \.element.id) { cIdx, child in
                                                HStack(spacing: 8) {
                                                    Text("\(cIdx + 1)")
                                                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                                                        .foregroundColor(store.theme.accent)
                                                        .frame(width: 20)
                                                    VStack(alignment: .leading, spacing: 1) {
                                                        Text(child.customLabel.isEmpty ? child.kind.title : "\(child.kind.title) · \(child.customLabel)")
                                                            .font(.system(size: 12, weight: .semibold))
                                                            .foregroundColor(.white)
                                                            .lineLimit(1)
                                                        Text("\(child.widthMode.title) · Cỡ \(child.sizeScale.title)")
                                                            .font(.system(size: 9.5, design: .monospaced))
                                                            .foregroundColor(store.theme.mutedText)
                                                    }
                                                    Spacer()
                                                    Button(action: {
                                                        dismiss()
                                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
                                                            onEditAtom(child.id)
                                                        }
                                                    }) {
                                                        Image(systemName: "slider.horizontal.3")
                                                            .font(.system(size: 12))
                                                            .foregroundColor(store.theme.accent)
                                                            .frame(width: 28, height: 28)
                                                            .background(store.theme.sunken)
                                                            .clipShape(Circle())
                                                    }
                                                    .buttonStyle(.plain)

                                                    Button(action: { store.deleteAtom(frameId: frameId, atomId: child.id) }) {
                                                        Image(systemName: "xmark")
                                                            .font(.system(size: 10.5, weight: .bold))
                                                            .foregroundColor(Color(studioHex: "#F8525E"))
                                                            .frame(width: 28, height: 28)
                                                            .background(store.theme.sunken)
                                                            .clipShape(Circle())
                                                    }
                                                    .buttonStyle(.plain)
                                                }
                                                .padding(.horizontal, 10).padding(.vertical, 8)
                                                .background(store.theme.sunken.opacity(0.75))
                                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                            }
                                        }
                                    }
                                }
                                .padding(13)
                                .background(store.theme.card)
                                .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(store.theme.second.opacity(0.35), lineWidth: 1))
                            }

                            if item.kind != .freeTray {
                                // Height Scale
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("CHIỀU CAO TỐI THIỂU")
                                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                                        .foregroundColor(store.theme.mutedText)
                                    HStack(spacing: 8) {
                                        ForEach(StudioHeightScale.allCases) { hs in
                                            let on = item.heightScale == hs
                                            Button(action: {
                                                StudioHaptics.selection()
                                                withAnimation(.easeInOut(duration: 0.18)) {
                                                    store.updateFrame(frameId) { $0.heightScale = hs }
                                                }
                                            }) {
                                                Text(hs.title)
                                                    .font(.system(size: 12.5, weight: on ? .bold : .medium))
                                                    .foregroundColor(on ? .black : .white)
                                                    .frame(maxWidth: .infinity).frame(height: 36)
                                                    .background(on ? store.theme.accent : store.theme.card)
                                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(on ? store.theme.accent : store.theme.border, lineWidth: 1))
                                            }
                                            .buttonStyle(StudioTapScaleStyle())
                                        }
                                    }
                                }

                                // Per-Frame Radius, Border, Surface
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        Text("GÓC BO RIÊNG")
                                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                                            .foregroundColor(store.theme.mutedText)
                                        Spacer()
                                        if item.customRadius != nil || item.customBorder != nil || item.customSurface != nil {
                                            Button("Về theo bộ chung") {
                                                StudioHaptics.selection()
                                                store.updateFrame(frameId) {
                                                    $0.customRadius = nil; $0.customBorder = nil; $0.customSurface = nil
                                                }
                                            }
                                            .font(.system(size: 10.5, weight: .semibold))
                                            .foregroundColor(store.theme.second)
                                        } else {
                                            Text("\(Int(store.globalRadius)) pt (Chung)")
                                                .font(.system(size: 10, design: .monospaced))
                                                .foregroundColor(store.theme.accent)
                                        }
                                    }
                                    Slider(
                                        value: Binding(
                                            get: { item.customRadius ?? store.globalRadius },
                                            set: { val in store.updateFrame(frameId) { $0.customRadius = val } }
                                        ),
                                        in: 0...32, step: 1
                                    )
                                    .tint(store.theme.accent)
                                }
                                .padding(13)
                                .background(store.theme.card)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(store.theme.border, lineWidth: 1))

                                VStack(alignment: .leading, spacing: 8) {
                                    Text("VIỀN RIÊNG")
                                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                                        .foregroundColor(store.theme.mutedText)
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack(spacing: 8) {
                                            ForEach(StudioBorderStyle.allCases) { b in
                                                let on = item.effectiveBorder(global: store.globalBorder) == b
                                                Button(b.title) {
                                                    StudioHaptics.selection()
                                                    store.updateFrame(frameId) { $0.customBorder = b }
                                                }
                                                .font(.system(size: 12, weight: on ? .bold : .medium))
                                                .foregroundColor(on ? .black : .white)
                                                .padding(.horizontal, 12).frame(height: 34)
                                                .background(on ? store.theme.accent : store.theme.card)
                                                .clipShape(Capsule())
                                                .overlay(Capsule().stroke(on ? store.theme.accent : store.theme.border, lineWidth: 1))
                                            }
                                        }
                                    }
                                }

                                VStack(alignment: .leading, spacing: 8) {
                                    Text("BỀ MẶT RIÊNG")
                                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                                        .foregroundColor(store.theme.mutedText)
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack(spacing: 8) {
                                            ForEach(StudioSurfaceStyle.allCases) { s in
                                                let on = item.effectiveSurface(global: store.globalSurface) == s
                                                Button(s.title) {
                                                    StudioHaptics.selection()
                                                    store.updateFrame(frameId) { $0.customSurface = s }
                                                }
                                                .font(.system(size: 12, weight: on ? .bold : .medium))
                                                .foregroundColor(on ? .black : .white)
                                                .padding(.horizontal, 12).frame(height: 34)
                                                .background(on ? store.theme.accent : store.theme.card)
                                                .clipShape(Capsule())
                                                .overlay(Capsule().stroke(on ? store.theme.accent : store.theme.border, lineWidth: 1))
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        .padding(16)
                        .padding(.bottom, 24)
                    }
                }
            }
            .navigationTitle(frame?.kind.title ?? "Chỉnh Khung")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Xong") { dismiss() }.foregroundColor(store.theme.accent)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func actionTile(_ title: String, icon: String, tint: Color? = nil, disabled: Bool, action: @escaping () -> Void) -> some View {
        let fg = disabled ? store.theme.mutedText.opacity(0.35) : (tint ?? .white)
        return Button(action: action) {
            VStack(spacing: 5) {
                Image(systemName: icon).font(.system(size: 14, weight: .semibold))
                Text(title).font(.system(size: 10.5, weight: .medium))
            }
            .foregroundColor(fg)
            .frame(maxWidth: .infinity).frame(height: 54)
            .background(store.theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(store.theme.border, lineWidth: 1))
        }
        .disabled(disabled)
        .buttonStyle(StudioTapScaleStyle())
    }
}

// MARK: - 3. Single Small Atom Inspector Sheet (Customize Any Individual Small Component!)

struct StudioAtomInspectorSheet: View {
    @ObservedObject var store: StudioWorkspaceStore
    let frameId: String
    let atomId: String
    @Environment(\.dismiss) private var dismiss

    private var parentFrame: StudioCanvasFrame? {
        store.frames.first(where: { $0.id == frameId })
    }

    private var atom: StudioChildAtom? {
        parentFrame?.children.first(where: { $0.id == atomId })
    }

    private var atomIndex: Int {
        parentFrame?.children.firstIndex(where: { $0.id == atomId }) ?? 0
    }

    var body: some View {
        NavigationView {
            ZStack {
                store.theme.bg.ignoresSafeArea()
                if let a = atom, let pf = parentFrame {
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 18) {
                            // Live Preview of This Atom
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("\(a.kind.numberCode) · \(a.kind.title.uppercased())")
                                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                                        .foregroundColor(store.theme.accent)
                                    Spacer()
                                    if a.customRadius != nil || a.customBorder != nil || a.customSurface != nil {
                                        Button("Về theo bộ chung") {
                                            StudioHaptics.selection()
                                            store.updateAtom(frameId: frameId, atomId: atomId) {
                                                $0.customRadius = nil; $0.customBorder = nil; $0.customSurface = nil
                                            }
                                        }
                                        .font(.system(size: 10.5, weight: .semibold))
                                        .foregroundColor(store.theme.second)
                                    }
                                }

                                ZStack {
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .fill(store.theme.sunken)
                                        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(store.theme.border, lineWidth: 1))
                                    StudioAtomView(
                                        atom: a,
                                        theme: store.theme,
                                        globalRadius: store.globalRadius,
                                        globalBorder: store.globalBorder,
                                        globalSurface: store.globalSurface
                                    )
                                    .padding(16)
                                }
                                .frame(maxWidth: .infinity)
                                .frame(minHeight: 88)
                            }

                            // Reorder / Duplicate / Delete Bar
                            HStack(spacing: 8) {
                                miniAction("Trái/Lên", icon: "arrow.left", disabled: atomIndex == 0) {
                                    store.moveAtom(frameId: frameId, atomId: atomId, offset: -1)
                                }
                                miniAction("Phải/Xuống", icon: "arrow.right", disabled: atomIndex >= pf.children.count - 1) {
                                    store.moveAtom(frameId: frameId, atomId: atomId, offset: 1)
                                }
                                miniAction("Nhân đôi", icon: "plus.square.on.square", disabled: false) {
                                    store.duplicateAtom(frameId: frameId, atomId: atomId)
                                }
                                miniAction("Xóa", icon: "trash", tint: Color(studioHex: "#F8525E"), disabled: false) {
                                    store.deleteAtom(frameId: frameId, atomId: atomId)
                                    dismiss()
                                }
                            }

                            // Width Mode (Auto / 1/3 / Half / Full)
                            VStack(alignment: .leading, spacing: 8) {
                                Text("CHIỀU RỘNG Ô NHỎ")
                                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                                    .foregroundColor(store.theme.mutedText)
                                HStack(spacing: 7) {
                                    ForEach(StudioAtomWidthMode.allCases) { wm in
                                        let on = a.widthMode == wm
                                        Button(action: {
                                            StudioHaptics.selection()
                                            withAnimation(.easeInOut(duration: 0.16)) {
                                                store.updateAtom(frameId: frameId, atomId: atomId) { $0.widthMode = wm }
                                            }
                                        }) {
                                            Text(wm.title)
                                                .font(.system(size: 12, weight: on ? .bold : .medium))
                                                .foregroundColor(on ? .black : .white)
                                                .frame(maxWidth: .infinity).frame(height: 36)
                                                .background(on ? store.theme.accent : store.theme.card)
                                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(on ? store.theme.accent : store.theme.border, lineWidth: 1))
                                        }
                                        .buttonStyle(StudioTapScaleStyle())
                                    }
                                }
                            }

                            // Size Scale + Accent Highlight Toggle
                            HStack(spacing: 10) {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("KÍCH CỠ")
                                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                                        .foregroundColor(store.theme.mutedText)
                                    HStack(spacing: 6) {
                                        ForEach(StudioAtomSizeScale.allCases) { sc in
                                            let on = a.sizeScale == sc
                                            Button(sc.title) {
                                                StudioHaptics.selection()
                                                store.updateAtom(frameId: frameId, atomId: atomId) { $0.sizeScale = sc }
                                            }
                                            .font(.system(size: 11.5, weight: on ? .bold : .medium))
                                            .foregroundColor(on ? .black : .white)
                                            .frame(maxWidth: .infinity).frame(height: 34)
                                            .background(on ? store.theme.accent : store.theme.card)
                                            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                                            .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(on ? store.theme.accent : store.theme.border, lineWidth: 1))
                                        }
                                    }
                                }

                                VStack(alignment: .leading, spacing: 8) {
                                    Text("MÀU NHẤN")
                                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                                        .foregroundColor(store.theme.mutedText)
                                    Button(action: {
                                        StudioHaptics.selection()
                                        store.updateAtom(frameId: frameId, atomId: atomId) { $0.accentHighlight.toggle() }
                                    }) {
                                        HStack(spacing: 5) {
                                            Circle()
                                                .fill(a.accentHighlight ? Color.black : store.theme.accent)
                                                .frame(width: 8, height: 8)
                                            Text(a.accentHighlight ? "Đang Bật" : "Tắt")
                                                .font(.system(size: 11.5, weight: .bold))
                                        }
                                        .foregroundColor(a.accentHighlight ? .black : .white)
                                        .frame(width: 96, height: 34)
                                        .background(a.accentHighlight ? store.theme.accent : store.theme.card)
                                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                                        .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(store.theme.accent.opacity(0.6), lineWidth: 1))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }

                            // Switch state toggle if this atom is a switchToggle
                            if a.kind == .switchToggle {
                                Button(action: { store.toggleAtomSwitch(frameId: frameId, atomId: atomId) }) {
                                    HStack {
                                        Text("Trạng thái công tắc")
                                            .font(.system(size: 13, weight: .semibold)).foregroundColor(.white)
                                        Spacer()
                                        Text(a.isToggledOn ? "ĐANG BẬT" : "ĐANG TẮT")
                                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                                            .foregroundColor(a.isToggledOn ? store.theme.second : store.theme.mutedText)
                                    }
                                    .padding(13)
                                    .background(store.theme.card)
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(store.theme.border, lineWidth: 1))
                                }
                                .buttonStyle(.plain)
                            }

                            // Optional Short Label + Optional Quick Icon (Leave blank for pure minimal wireframe!)
                            VStack(alignment: .leading, spacing: 10) {
                                Text("CHỮ & ICON (ĐỂ TRỐNG = KHUNG TINH KHIẾT)")
                                    .font(.system(size: 9.8, weight: .bold, design: .monospaced))
                                    .foregroundColor(store.theme.mutedText)

                                HStack(spacing: 8) {
                                    TextField("Gõ chữ tùy chọn (vd: ONLINE, + Nạp)...", text: Binding(
                                        get: { a.customLabel },
                                        set: { v in store.updateAtom(frameId: frameId, atomId: atomId) { $0.customLabel = v } }
                                    ))
                                    .font(.system(size: 13))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 12).frame(height: 38)
                                    .background(store.theme.sunken)
                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(store.theme.border, lineWidth: 1))

                                    if !a.customLabel.isEmpty {
                                        Button(action: {
                                            store.updateAtom(frameId: frameId, atomId: atomId) { $0.customLabel = "" }
                                        }) {
                                            Image(systemName: "xmark.circle.fill")
                                                .foregroundColor(store.theme.mutedText)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }

                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 7) {
                                        ForEach(StudioAtomIconCatalog.quickIcons, id: \.self) { sym in
                                            let on = a.customIcon == sym
                                            Button(action: {
                                                StudioHaptics.selection()
                                                store.updateAtom(frameId: frameId, atomId: atomId) { $0.customIcon = sym }
                                            }) {
                                                Group {
                                                    if sym.isEmpty {
                                                        Text("Mặc định")
                                                            .font(.system(size: 10, weight: .semibold))
                                                            .padding(.horizontal, 8)
                                                    } else {
                                                        Image(systemName: sym)
                                                            .font(.system(size: 13, weight: .semibold))
                                                            .frame(width: 34)
                                                    }
                                                }
                                                .foregroundColor(on ? .black : .white)
                                                .frame(height: 34)
                                                .background(on ? store.theme.accent : store.theme.sunken)
                                                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                                                .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(on ? store.theme.accent : store.theme.border, lineWidth: 0.9))
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                }
                            }
                            .padding(13)
                            .background(store.theme.card)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(store.theme.border, lineWidth: 1))

                            // Per-Atom Corner Radius & Border
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("GÓC BO RIÊNG Ô NHỎ")
                                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                                        .foregroundColor(store.theme.mutedText)
                                    Spacer()
                                    Text("\(Int(a.customRadius ?? min(store.globalRadius, 14))) pt")
                                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                                        .foregroundColor(store.theme.accent)
                                }
                                Slider(
                                    value: Binding(
                                        get: { a.customRadius ?? min(store.globalRadius, 14) },
                                        set: { val in store.updateAtom(frameId: frameId, atomId: atomId) { $0.customRadius = val } }
                                    ),
                                    in: 0...28, step: 1
                                )
                                .tint(store.theme.accent)

                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 6) {
                                        ForEach(StudioBorderStyle.allCases) { b in
                                            let on = (a.customBorder ?? store.globalBorder) == b
                                            Button(b.title) {
                                                StudioHaptics.selection()
                                                store.updateAtom(frameId: frameId, atomId: atomId) { $0.customBorder = b }
                                            }
                                            .font(.system(size: 11, weight: on ? .bold : .medium))
                                            .foregroundColor(on ? .black : .white)
                                            .padding(.horizontal, 10).frame(height: 30)
                                            .background(on ? store.theme.accent : store.theme.sunken)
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
            .navigationTitle("Chỉnh Ô Nhỏ")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Xong") { dismiss() }.foregroundColor(store.theme.accent)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func miniAction(_ title: String, icon: String, tint: Color? = nil, disabled: Bool, action: @escaping () -> Void) -> some View {
        let fg = disabled ? store.theme.mutedText.opacity(0.35) : (tint ?? .white)
        return Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon).font(.system(size: 13, weight: .semibold))
                Text(title).font(.system(size: 10, weight: .medium)).lineLimit(1)
            }
            .foregroundColor(fg)
            .frame(maxWidth: .infinity).frame(height: 50)
            .background(store.theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(store.theme.border, lineWidth: 1))
        }
        .disabled(disabled)
        .buttonStyle(StudioTapScaleStyle())
    }
}

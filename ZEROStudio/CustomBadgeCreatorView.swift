import SwiftUI

struct CustomBadgeCreatorView: View {
    @ObservedObject var store: CanvasStore

    @State private var badgeText: String = "VIP PRO"
    @State private var badgeIcon: String = "crown.fill"
    @State private var customSymbolText: String = ""
    @State private var shape: ZeroBadgeShape = .gradient
    @State private var anim: ZeroBadgeAnim = .starFlare
    @State private var primaryHex: String = "#FFD700"
    @State private var secondaryHex: String = "#FF6B00"
    @State private var editingCustomId: String? = nil

    private var effectiveIcon: String {
        let custom = customSymbolText.trimmingCharacters(in: .whitespacesAndNewlines)
        return custom.isEmpty ? badgeIcon : custom
    }

    private var draftSpec: ZeroBadgeSpec {
        let cleanText = badgeText.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalText = (shape == .iconOnly) ? "" : (cleanText.isEmpty ? "NHÃN MỚI" : cleanText)
        let displayName = cleanText.isEmpty ? (effectiveIcon.isEmpty ? "Nhãn Tự Tạo" : effectiveIcon) : cleanText
        return ZeroBadgeSpec(
            id: editingCustomId ?? "custom_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))",
            name: displayName,
            category: .vip,
            text: finalText,
            icon: effectiveIcon,
            primaryHex: primaryHex,
            secondaryHex: secondaryHex,
            anim: anim,
            shape: shape
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 1. LIVE ANIMATED PREVIEW STAGE (60FPS)
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(studioHex: "#0B0E14"), Color(studioHex: "#151B28")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Color(zeroHex: primaryHex).opacity(0.45), lineWidth: 1.0)
                    )

                VStack(spacing: 8) {
                    ZeroBadgeView(spec: draftSpec, compact: false, animated: true, targetHeight: 34)
                        .id("\(draftSpec.anim.rawValue)_\(draftSpec.shape.rawValue)_\(draftSpec.primaryHex)_\(draftSpec.secondaryHex)")
                    Text("XEM TRỰC TIẾP · \(shape.title.uppercased()) · \(anim.title.uppercased())")
                        .font(.system(size: 8.8, weight: .bold, design: .monospaced))
                        .foregroundColor(Color.white.opacity(0.55))
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 92)

            // 2. NHẬP CHỮ NHÃN BẤT KỲ (VÔ HẠN!)
            VStack(alignment: .leading, spacing: 5) {
                sectionHeader("CHỮ TRÊN NHÃN (GÕ BẤT KỲ)")
                HStack(spacing: 8) {
                    TextField("Nhập chữ nhãn (vd: TOP 1, SERVER VIP, +500K)...", text: $badgeText)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(store.theme.primaryText)
                        .padding(.horizontal, 11)
                        .frame(height: 38)
                        .background(store.theme.sunken)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(store.theme.accent.opacity(0.45), lineWidth: 0.9))

                    if !badgeText.isEmpty {
                        Button(action: {
                            StudioHaptics.light()
                            badgeText = ""
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 16))
                                .foregroundColor(store.theme.mutedText)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            // 3. CHỌN ICON KÈM NHÃN
            VStack(alignment: .leading, spacing: 5) {
                sectionHeader("ICON KÈM NHÃN (42 MẪU + GÕ SF SYMBOL)")
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(ZeroBadgePalette.quickIcons, id: \.symbol) { item in
                            let on = customSymbolText.isEmpty && badgeIcon == item.symbol
                            Button(action: {
                                StudioHaptics.selection()
                                customSymbolText = ""
                                badgeIcon = item.symbol
                            }) {
                                HStack(spacing: 4) {
                                    if item.symbol.isEmpty {
                                        Text("Không")
                                            .font(.system(size: 10, weight: on ? .bold : .medium))
                                    } else {
                                        Image(systemName: item.symbol)
                                            .font(.system(size: 12, weight: .semibold))
                                    }
                                }
                                .foregroundColor(on ? store.theme.accentText : store.theme.primaryText)
                                .padding(.horizontal, item.symbol.isEmpty ? 10 : 9)
                                .frame(height: 30)
                                .background(on ? store.theme.accent : store.theme.card)
                                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(on ? store.theme.accent : store.theme.border, lineWidth: 0.9))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                TextField("Hoặc gõ tên SF Symbol khác (vd: star.circle.fill)...", text: $customSymbolText)
                    .font(.system(size: 11.5, design: .monospaced))
                    .foregroundColor(store.theme.primaryText)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled(true)
                    .padding(.horizontal, 10)
                    .frame(height: 32)
                    .background(store.theme.sunken)
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(store.theme.border, lineWidth: 0.8))
            }

            // 4. 7 KIỂU DÁNG KHUNG NHÃN
            VStack(alignment: .leading, spacing: 5) {
                sectionHeader("KIỂU DÁNG (7 KIỂU)")
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(ZeroBadgeShape.allCases) { sh in
                            let on = shape == sh
                            Button(sh.title) {
                                StudioHaptics.selection()
                                shape = sh
                            }
                            .font(.system(size: 10.5, weight: on ? .bold : .medium))
                            .foregroundColor(on ? store.theme.accentText : store.theme.primaryText)
                            .padding(.horizontal, 11).frame(height: 29)
                            .background(on ? store.theme.accent : store.theme.card)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(on ? store.theme.accent : store.theme.border, lineWidth: 0.9))
                        }
                    }
                }
            }

            // 5. 12 HIỆU ỨNG ĐỘNG GPU
            VStack(alignment: .leading, spacing: 5) {
                sectionHeader("HIỆU ỨNG ĐỘNG (12 KIỂU)")
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(ZeroBadgeAnim.allCases) { an in
                            let on = anim == an
                            Button(an.title) {
                                StudioHaptics.selection()
                                anim = an
                            }
                            .font(.system(size: 10.5, weight: on ? .bold : .medium))
                            .foregroundColor(on ? store.theme.secondText : store.theme.primaryText)
                            .padding(.horizontal, 11).frame(height: 29)
                            .background(on ? store.theme.second : store.theme.card)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(on ? store.theme.second : store.theme.border, lineWidth: 0.9))
                        }
                    }
                }
            }

            // 6. BẢNG MÀU CHÍNH & MÀU PHỤ (18 MÀU · KHÔNG DÙNG COLORPICKER!)
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    sectionHeader("MÀU CHÍNH & MÀU PHỤ")
                    Spacer()
                    Button(action: {
                        StudioHaptics.selection()
                        let tmp = primaryHex
                        primaryHex = secondaryHex
                        secondaryHex = tmp
                    }) {
                        HStack(spacing: 3) {
                            Image(systemName: "arrow.left.arrow.right")
                                .font(.system(size: 9.5, weight: .bold))
                            Text("Đảo màu")
                                .font(.system(size: 10, weight: .semibold))
                        }
                        .foregroundColor(store.theme.accent)
                    }
                    .buttonStyle(.plain)
                }

                colorSwatchRow(label: "Chính", selectedHex: $primaryHex)
                colorSwatchRow(label: "Phụ", selectedHex: $secondaryHex)
            }

            // 7. 2 NÚT HÀNH ĐỘNG CHÍNH: LƯU VÔ HẠN & THẢ NGAY LÊN MÀN HÌNH
            HStack(spacing: 8) {
                Button(action: {
                    let specToSave = ZeroBadgeSpec(
                        id: editingCustomId ?? "custom_\(Int(Date().timeIntervalSince1970))_\(Int.random(in: 1000...9999))",
                        name: draftSpec.name,
                        category: .vip,
                        text: draftSpec.text,
                        icon: draftSpec.icon,
                        primaryHex: draftSpec.primaryHex,
                        secondaryHex: draftSpec.secondaryHex,
                        anim: draftSpec.anim,
                        shape: draftSpec.shape
                    )
                    store.saveCustomBadge(specToSave)
                    editingCustomId = nil
                }) {
                    HStack(spacing: 5) {
                        Image(systemName: "tray.and.arrow.down.fill")
                            .font(.system(size: 11.5, weight: .bold))
                        Text(editingCustomId != nil ? "Cập Nhật Kho" : "Lưu Kho Riêng")
                            .font(.system(size: 11.5, weight: .bold))
                    }
                    .foregroundColor(store.theme.primaryText)
                    .frame(maxWidth: .infinity)
                    .frame(height: 40)
                    .background(store.theme.card)
                    .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).stroke(store.theme.accent.opacity(0.6), lineWidth: 1))
                }
                .buttonStyle(StudioTapScaleStyle())

                Button(action: {
                    store.addFxBadge(draftSpec)
                }) {
                    HStack(spacing: 5) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 12.5, weight: .bold))
                        Text("Thả Lên Màn Hình")
                            .font(.system(size: 11.8, weight: .bold))
                    }
                    .foregroundColor(store.theme.accentText)
                    .frame(maxWidth: .infinity)
                    .frame(height: 40)
                    .background(store.theme.accent)
                    .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                }
                .buttonStyle(StudioTapScaleStyle())
            }

            // 8. KHO NHÃN TỰ TẠO ĐÃ LƯU (KHÔNG GIỚI HẠN SỐ LƯỢNG!)
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    sectionHeader("KHO NHÃN TỰ TẠO CỦA BẠN (\(store.customBadges.count))")
                    Spacer()
                    if editingCustomId != nil {
                        Button("Tạo mới") {
                            editingCustomId = nil
                        }
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(store.theme.accent)
                    }
                }

                if store.customBadges.isEmpty {
                    Text("Chưa lưu nhãn riêng nào — bấm 'Lưu Kho Riêng' để tạo bộ sưu tập nhãn vô hạn dùng chung mọi app!")
                        .font(.system(size: 11))
                        .foregroundColor(store.theme.mutedText)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .background(store.theme.card.opacity(0.6))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(store.theme.border.opacity(0.7), lineWidth: 0.9))
                } else {
                    LazyVGrid(
                        columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)],
                        spacing: 10
                    ) {
                        ForEach(store.customBadges) { saved in
                            VStack(spacing: 8) {
                                Button(action: {
                                    store.addFxBadge(saved)
                                }) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .fill(Color(studioHex: "#0E121B"))
                                        ZeroBadgeView(spec: saved, compact: false, animated: true)
                                            .padding(.horizontal, 6)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 52)
                                }
                                .buttonStyle(StudioTapScaleStyle(scale: 0.95))

                                HStack(spacing: 6) {
                                    Text(saved.anim.title)
                                        .font(.system(size: 9.2, design: .monospaced))
                                        .foregroundColor(store.theme.mutedText)
                                        .lineLimit(1)
                                    Spacer(minLength: 2)
                                    Button(action: {
                                        StudioHaptics.selection()
                                        editingCustomId = saved.id
                                        badgeText = saved.text
                                        badgeIcon = saved.icon
                                        customSymbolText = ""
                                        shape = saved.shape
                                        anim = saved.anim
                                        primaryHex = saved.primaryHex
                                        secondaryHex = saved.secondaryHex
                                    }) {
                                        Image(systemName: "pencil")
                                            .font(.system(size: 10.5, weight: .bold))
                                            .foregroundColor(store.theme.accent)
                                            .frame(width: 22, height: 22)
                                            .background(store.theme.sunken)
                                            .clipShape(Circle())
                                    }
                                    .buttonStyle(.plain)

                                    Button(action: {
                                        if editingCustomId == saved.id { editingCustomId = nil }
                                        store.deleteCustomBadge(saved.id)
                                    }) {
                                        Image(systemName: "trash")
                                            .font(.system(size: 10, weight: .bold))
                                            .foregroundColor(Color(studioHex: "#F8525E"))
                                            .frame(width: 22, height: 22)
                                            .background(store.theme.sunken)
                                            .clipShape(Circle())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(8)
                            .background(store.theme.card.opacity(0.75))
                            .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous).stroke(editingCustomId == saved.id ? store.theme.accent : store.theme.border.opacity(0.85), lineWidth: editingCustomId == saved.id ? 1.4 : 0.9))
                        }
                    }
                }
            }
            .padding(.top, 4)
        }
    }

    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 9.2, weight: .bold, design: .monospaced))
            .foregroundColor(store.theme.mutedText)
    }

    private func colorSwatchRow(label: String, selectedHex: Binding<String>) -> some View {
        HStack(spacing: 7) {
            Text(label)
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .foregroundColor(store.theme.mutedText)
                .frame(width: 36, alignment: .leading)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(ZeroBadgePalette.swatches, id: \.hex) { sw in
                        let on = selectedHex.wrappedValue.uppercased() == sw.hex.uppercased()
                        Button(action: {
                            StudioHaptics.selection()
                            selectedHex.wrappedValue = sw.hex
                        }) {
                            Circle()
                                .fill(Color(zeroHex: sw.hex))
                                .frame(width: 24, height: 24)
                                .overlay(
                                    Circle()
                                        .stroke(on ? Color.white : store.theme.border, lineWidth: on ? 2.4 : 0.8)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }
}

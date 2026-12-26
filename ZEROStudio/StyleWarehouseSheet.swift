import SwiftUI

struct StyleWarehouseSheet: View {
    @ObservedObject var store: CanvasStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            ZStack {
                StudioBackdropView(theme: store.backdropTheme)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {

                        // 1. LIVE HERO PREVIEW CARD
                        liveStylePreviewBanner

                        // 2. 8 APPLE & IPHONE 18 STYLES
                        VStack(alignment: .leading, spacing: 9) {
                            sectionHeader(
                                icon: "sparkles",
                                title: "KHO PHONG CÁCH APPLE · IPHONE 18 (8)",
                                color: ZeroTheme.cyan
                            )
                            Text("Đổi trọn chất liệu kính lỏng, viền sáng, công tắc, nhãn dán, icon & chữ chuẩn Apple.")
                                .font(.system(size: 10, design: .monospaced))
                                .foregroundColor(ZeroTheme.textMuted)

                            LazyVGrid(columns: [GridItem(.flexible(), spacing: 9), GridItem(.flexible(), spacing: 9)], spacing: 9) {
                                ForEach(StudioSurfaceStyle.allCases) { st in
                                    styleCard(st)
                                }
                            }
                        }

                        Rectangle().fill(ZeroTheme.hairline).frame(height: 1)

                        // 3. APPLE TOUCH, DRAG & SWIPE PHYSICS ("HIỆU ỨNG CHẠM · KÉO · VUỐT IPHONE")
                        VStack(alignment: .leading, spacing: 9) {
                            sectionHeader(
                                icon: "hand.draw.fill",
                                title: "HIỆU ỨNG CHẠM · KÉO · VUỐT IPHONE (4)",
                                color: ZeroTheme.amber
                            )
                            Text("Áp dụng cho chạm nhún gợn sáng kính lỏng, nâng nghiêng 3D khi kéo & vuốt cạnh trái để trở về Tab.")
                                .font(.system(size: 10, design: .monospaced))
                                .foregroundColor(ZeroTheme.textMuted)

                            LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                                ForEach(StudioTouchFXMode.allCases) { mode in
                                    let on = store.touchFXMode == mode
                                    Button(action: {
                                        store.setTouchFXMode(mode)
                                    }) {
                                        HStack(spacing: 8) {
                                            Image(systemName: mode.icon)
                                                .font(.system(size: 13, weight: .bold))
                                                .foregroundColor(on ? ZeroTheme.bgOuter : ZeroTheme.amber)
                                                .frame(width: 28, height: 28)
                                                .background(on ? ZeroTheme.green : ZeroTheme.bgOuter.opacity(0.7))
                                                .clipShape(Circle())
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(mode.title)
                                                    .font(.system(size: 10.4, weight: .bold, design: .rounded))
                                                    .foregroundColor(.white)
                                                    .lineLimit(1)
                                                Text(mode.subtitle)
                                                    .font(.system(size: 8.4, design: .monospaced))
                                                    .foregroundColor(ZeroTheme.textMuted)
                                                    .lineLimit(2)
                                            }
                                            Spacer(minLength: 0)
                                        }
                                        .padding(9)
                                        .background(
                                            StudioSurfaceBackground(style: store.workspaceStyle, accent: on ? ZeroTheme.green : ZeroTheme.amber, radius: 13)
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 13, style: .continuous)
                                                .stroke(on ? ZeroTheme.green : Color.clear, lineWidth: 1.4)
                                        )
                                    }
                                    .buttonStyle(ZeroScaleButtonStyle(scale: 0.95))
                                }
                            }
                        }

                        Rectangle().fill(ZeroTheme.hairline).frame(height: 1)

                        // 4. 6 AMBIENT BACKDROPS
                        VStack(alignment: .leading, spacing: 9) {
                            sectionHeader(
                                icon: "circle.hexagongrid.fill",
                                title: "NỀN KHÔNG GIAN (TĂNG ĐỘ KÍNH LỎNG)",
                                color: ZeroTheme.green
                            )
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(StudioBackdropTheme.allCases) { bg in
                                        let on = store.backdropTheme == bg
                                        Button(action: {
                                            store.setBackdropTheme(bg)
                                        }) {
                                            VStack(spacing: 5) {
                                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                                    .fill(
                                                        LinearGradient(
                                                            colors: bg.swatchColors,
                                                            startPoint: .topLeading,
                                                            endPoint: .bottomTrailing
                                                        )
                                                    )
                                                    .frame(width: 64, height: 42)
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                                            .stroke(on ? ZeroTheme.green : Color.white.opacity(0.22), lineWidth: on ? 1.8 : 0.9)
                                                    )
                                                    .overlay(
                                                        Image(systemName: on ? "checkmark.circle.fill" : "")
                                                            .font(.system(size: 13, weight: .bold))
                                                            .foregroundColor(ZeroTheme.green)
                                                    )
                                                Text(bg.title)
                                                    .font(.system(size: 9.6, weight: on ? .bold : .medium, design: .monospaced))
                                                    .foregroundColor(on ? ZeroTheme.green : ZeroTheme.textPrimary)
                                            }
                                        }
                                        .buttonStyle(ZeroScaleButtonStyle(scale: 0.94))
                                    }
                                }
                            }
                        }

                        Rectangle().fill(ZeroTheme.hairline).frame(height: 1)

                        // 5. 6 READY-TO-DROP IPHONE 18 ACCESSORIES
                        VStack(alignment: .leading, spacing: 9) {
                            sectionHeader(
                                icon: "iphone.gen3",
                                title: "PHỤ KIỆN ĐÚC SẴN KIỂU IPHONE 18 (6)",
                                color: ZeroTheme.purple
                            )
                            Text("Thả thẳng thanh Dock dính đáy tràn viền, Header kính dính đỉnh, Dynamic Island hay ô Control Center.")
                                .font(.system(size: 10, design: .monospaced))
                                .foregroundColor(ZeroTheme.textMuted)

                            LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                                ForEach(StudioAppleAccessoryPreset.allCases) { acc in
                                    Button(action: {
                                        store.addAppleAccessory(acc)
                                        dismiss()
                                    }) {
                                        HStack(spacing: 8) {
                                            ZStack {
                                                RoundedRectangle(cornerRadius: 9, style: .continuous)
                                                    .fill(.ultraThinMaterial)
                                                    .frame(width: 34, height: 34)
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                                                            .stroke(acc.accent.opacity(0.55), lineWidth: 1)
                                                    )
                                                Image(systemName: acc.icon)
                                                    .font(.system(size: 14, weight: .semibold))
                                                    .foregroundColor(acc.accent)
                                            }
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(acc.title)
                                                    .font(.system(size: 10.2, weight: .bold, design: .rounded))
                                                    .foregroundColor(ZeroTheme.textWhite)
                                                    .lineLimit(1)
                                                    .minimumScaleFactor(0.8)
                                                Text(acc.subtitle)
                                                    .font(.system(size: 8.8, design: .monospaced))
                                                    .foregroundColor(ZeroTheme.textMuted)
                                                    .lineLimit(2)
                                            }
                                            Spacer(minLength: 0)
                                        }
                                        .padding(9)
                                        .background(
                                            StudioSurfaceBackground(
                                                style: store.workspaceStyle,
                                                accent: acc.accent,
                                                radius: 13
                                            )
                                        )
                                    }
                                    .buttonStyle(ZeroScaleButtonStyle(scale: 0.95))
                                }
                            }
                        }
                    }
                    .padding(14)
                    .padding(.bottom, 28)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    HStack(spacing: 6) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(store.workspaceStyle.previewAccent)
                        Text("KHO PHONG CÁCH")
                            .font(.system(size: 11.8, weight: .bold, design: .monospaced))
                            .foregroundColor(ZeroTheme.textWhite)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Xong") { dismiss() }
                        .font(.system(size: 12.5, weight: .bold, design: .rounded))
                        .foregroundColor(ZeroTheme.cyan)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private var liveStylePreviewBanner: some View {
        let st = store.workspaceStyle
        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .frame(width: 40, height: 40)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(Color.white.opacity(0.45), lineWidth: 1)
                        )
                    Image(systemName: "apple.logo")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                }

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(st.title)
                            .font(.system(size: 14, weight: .bold, design: st.prefersRoundedFont ? .rounded : .monospaced))
                            .foregroundColor(.white)
                        Text(st.badgeTag)
                            .font(.system(size: 8.8, weight: .bold, design: .monospaced))
                            .foregroundColor(ZeroTheme.bgOuter)
                            .padding(.horizontal, 6).padding(.vertical, 2)
                            .background(st.previewAccent)
                            .clipShape(Capsule())
                    }
                    Text(st.subtitle)
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(Color.white.opacity(0.75))
                        .lineLimit(1)
                }
                Spacer()
            }

            HStack(spacing: 8) {
                ZStack(alignment: .trailing) {
                    Capsule()
                        .fill(ZeroTheme.green.opacity(st.isGlassFamily ? 0.78 : 1.0))
                        .frame(width: 42, height: 24)
                        .overlay(Capsule().stroke(Color.white.opacity(st.isGlassFamily ? 0.45 : 0.0), lineWidth: 0.9))
                    Circle()
                        .fill(Color.white)
                        .frame(width: 20, height: 20)
                        .shadow(color: Color.black.opacity(0.25), radius: 2, y: 1)
                        .padding(2)
                }

                HStack(spacing: 4) {
                    Circle().fill(ZeroTheme.green).frame(width: 6, height: 6)
                    Text(store.touchFXMode.title)
                        .font(.system(size: 9.8, weight: .bold, design: st.prefersRoundedFont ? .rounded : .monospaced))
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 9).frame(height: 24)
                .background(
                    Capsule()
                        .fill(.ultraThinMaterial)
                        .overlay(Capsule().stroke(Color.white.opacity(st.isGlassFamily ? 0.45 : 0.16), lineWidth: 0.9))
                )

                Spacer()

                Button("Nền chuẩn") {
                    store.setBackdropTheme(st.recommendedBackdrop)
                }
                .font(.system(size: 9.2, weight: .bold, design: .monospaced))
                .foregroundColor(st.previewAccent)
                .padding(.horizontal, 8).frame(height: 24)
                .background(Color.white.opacity(0.10))
                .clipShape(Capsule())
            }
        }
        .padding(13)
        .background(
            StudioSurfaceBackground(
                style: st,
                accent: st.previewAccent,
                radius: 18,
                isEmphasized: true
            )
        )
    }

    private func styleCard(_ st: StudioSurfaceStyle) -> some View {
        let on = store.workspaceStyle == st
        return Button(action: {
            store.setWorkspaceStyle(st)
        }) {
            VStack(alignment: .leading, spacing: 8) {
                ZStack {
                    LinearGradient(
                        colors: st.recommendedBackdrop.swatchColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .frame(height: 54)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    HStack(spacing: 7) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(Color.clear)
                                .frame(width: 28, height: 28)
                                .background(
                                    StudioSurfaceBackground(style: st, accent: st.previewAccent, radius: 8)
                                )
                            Image(systemName: "sparkles")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(st.previewAccent)
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            Capsule().fill(Color.white.opacity(0.82)).frame(width: 54, height: 5)
                            Capsule().fill(st.previewAccent.opacity(0.7)).frame(width: 34, height: 4)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(7)
                    .background(
                        StudioSurfaceBackground(style: st, accent: st.previewAccent, radius: 11)
                    )
                    .padding(.horizontal, 8)
                }

                HStack(spacing: 4) {
                    Text(st.title)
                        .font(.system(size: 11.2, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    Spacer(minLength: 2)
                    Text(st.badgeTag)
                        .font(.system(size: 8.2, weight: .bold, design: .monospaced))
                        .foregroundColor(on ? ZeroTheme.bgOuter : st.previewAccent)
                        .padding(.horizontal, 5.5).padding(.vertical, 2)
                        .background(on ? ZeroTheme.green : st.previewAccent.opacity(0.18))
                        .clipShape(Capsule())
                }

                Text(st.subtitle)
                    .font(.system(size: 8.8, design: .monospaced))
                    .foregroundColor(ZeroTheme.textMuted)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
            .padding(9)
            .background(ZeroTheme.bgInner.opacity(0.78))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(on ? ZeroTheme.green : Color.white.opacity(0.14), lineWidth: on ? 1.7 : 0.9)
            )
        }
        .buttonStyle(ZeroScaleButtonStyle(scale: 0.96))
    }

    private func sectionHeader(icon: String, title: String, color: Color) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(color)
            Text(title)
                .font(.system(size: 10.2, weight: .bold, design: .monospaced))
                .foregroundColor(color)
        }
    }
}

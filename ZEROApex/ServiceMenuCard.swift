import SwiftUI

struct ServiceMenuCard: View {
    @ObservedObject var vm: DashboardViewModel
    let onSyncTap: () -> Void

    private let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]

    var body: some View {
        VStack(spacing: 12) {
            // Thanh truy cập nhanh đơn đang chạy nền (nếu có)
            if let running = vm.latestRunningOrder {
                activeOrderMiniBanner(running)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }

            if let plat = vm.activePlatform {
                serviceItemsView(platform: plat)
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .move(edge: .trailing)),
                        removal: .opacity
                    ))
            } else {
                platformGridView
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .move(edge: .leading)),
                        removal: .opacity
                    ))
            }

            Rectangle()
                .fill(ZeroTheme.hairline)
                .frame(height: 1)

            if let toast = vm.toast {
                ZeroToastBanner(toast: toast)
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
            } else {
                Text(vm.activePlatform == nil ? "Chọn nền tảng để xem danh sách dịch vụ" : "Chạm gói dịch vụ để mở Form đặt đơn")
                    .font(.system(size: 11.5, design: .monospaced))
                    .foregroundColor(ZeroTheme.textMuted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                    .frame(maxWidth: .infinity, alignment: .center)
            }
        }
        .padding(14)
        .background(ZeroTheme.bgInner)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(ZeroTheme.borderInner.opacity(0.65), lineWidth: 1)
        )
    }

    private func activeOrderMiniBanner(_ order: ClientOrder) -> some View {
        let accent = order.state == .running ? ZeroTheme.cyan : ZeroTheme.amber
        let bg = order.state == .running ? ZeroTheme.badgeCyanBg : ZeroTheme.badgeAmberBg

        return Button(action: {
            vm.openOrderRun(orderId: order.id)
        }) {
            VStack(spacing: 6) {
                HStack(spacing: 8) {
                    LivePulseDot(color: accent)

                    Text("#\(order.id)")
                        .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                        .foregroundColor(accent)

                    Text(order.itemName)
                        .font(.system(size: 11.5, weight: .medium, design: .monospaced))
                        .foregroundColor(ZeroTheme.textPrimary)
                        .lineLimit(1)
                        .truncationMode(.tail)

                    Spacer(minLength: 4)

                    Text("\(order.done)/\(order.qty)")
                        .font(.system(size: 11.5, weight: .semibold, design: .monospaced))
                        .monospacedDigit()
                        .foregroundColor(ZeroTheme.textWhite)

                    Image(systemName: "chevron.right")
                        .font(.system(size: 10.5, weight: .bold))
                        .foregroundColor(accent)
                }

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(ZeroTheme.barTrack.opacity(0.55))
                        Capsule()
                            .fill(accent)
                            .frame(width: max(6, geo.size.width * CGFloat(order.progress)))
                            .animation(.spring(response: 0.35, dampingFraction: 0.85), value: order.progress)
                    }
                }
                .frame(height: 3)
            }
            .padding(.horizontal, 11)
            .padding(.vertical, 9)
            .background(bg.opacity(0.75))
            .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .stroke(accent.opacity(0.45), lineWidth: 1)
            )
        }
        .buttonStyle(ZeroScaleButtonStyle())
    }

    private var platformGridView: some View {
        VStack(spacing: 12) {
            HStack {
                Text("MENU DỊCH VỤ")
                    .font(.system(size: 12.5, weight: .semibold, design: .monospaced))
                    .foregroundColor(ZeroTheme.textMuted)

                Spacer()

                Button(action: onSyncTap) {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 11, weight: .semibold))
                        Text("Làm mới")
                            .font(.system(size: 11.5, design: .monospaced))
                    }
                    .foregroundColor(ZeroTheme.textMuted)
                }
                .buttonStyle(.plain)
            }

            Rectangle()
                .fill(ZeroTheme.hairline)
                .frame(height: 1)

            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(vm.services) { plat in
                    Button(action: { vm.openPlatform(plat) }) {
                        HStack(spacing: 8) {
                            RoundedRectangle(cornerRadius: 2, style: .continuous)
                                .fill(plat.enabled ? ZeroTheme.cyan : ZeroTheme.amber)
                                .frame(width: 3, height: 18)

                            Text(plat.name)
                                .font(.system(size: 13.5, weight: .medium, design: .monospaced))
                                .foregroundColor(plat.enabled ? ZeroTheme.textPrimary : ZeroTheme.textMuted)
                                .lineLimit(1)
                                .minimumScaleFactor(0.85)

                            Spacer(minLength: 4)

                            if !plat.enabled {
                                Text("Đóng")
                                    .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                                    .foregroundColor(ZeroTheme.amber)
                            } else {
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundColor(ZeroTheme.textMuted)
                            }
                        }
                        .padding(.horizontal, 10)
                        .frame(height: 44)
                        .background(ZeroTheme.bgInput)
                        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 11, style: .continuous)
                                .stroke(ZeroTheme.hairline, lineWidth: 1)
                        )
                    }
                    .buttonStyle(ZeroScaleButtonStyle())
                }
            }
        }
    }

    private func serviceItemsView(platform: ServicePlatform) -> some View {
        VStack(spacing: 10) {
            HStack {
                Text("DỊCH VỤ · \(platform.name.uppercased())")
                    .font(.system(size: 12.5, weight: .bold, design: .monospaced))
                    .foregroundColor(ZeroTheme.cyan)
                    .lineLimit(1)

                Spacer(minLength: 8)

                Button(action: { vm.backToMenu() }) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 11, weight: .semibold))
                        Text("Quay lại")
                            .font(.system(size: 12, weight: .medium, design: .monospaced))
                    }
                    .foregroundColor(ZeroTheme.textMuted)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(ZeroTheme.bgInput)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                .buttonStyle(.plain)
            }

            Rectangle()
                .fill(ZeroTheme.hairline)
                .frame(height: 1)

            if platform.items.isEmpty {
                Text("○ Hiện chưa có gói dịch vụ nào")
                    .font(.system(size: 12.5, design: .monospaced))
                    .foregroundColor(ZeroTheme.textMuted)
                    .padding(.vertical, 20)
            } else {
                VStack(spacing: 8) {
                    ForEach(platform.items) { item in
                        let isOn = platform.enabled && item.enabled
                        let itemMeta = ServiceMetaCatalog.meta(for: item.id)

                        Button(action: {
                            vm.openOrderForm(platform: platform, item: item)
                        }) {
                            HStack(spacing: 10) {
                                RoundedRectangle(cornerRadius: 2, style: .continuous)
                                    .fill(isOn ? ZeroTheme.cyan.opacity(0.8) : ZeroTheme.amber)
                                    .frame(width: 2.5, height: 20)

                                Text(item.name)
                                    .font(.system(size: 13.5, weight: .medium, design: .monospaced))
                                    .foregroundColor(isOn ? ZeroTheme.textPrimary : ZeroTheme.textMuted)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.85)

                                Spacer(minLength: 6)

                                if isOn {
                                    HStack(spacing: 6) {
                                        Text("\(itemMeta.unitPrice)đ")
                                            .font(.system(size: 11, weight: .medium, design: .monospaced))
                                            .monospacedDigit()
                                            .foregroundColor(ZeroTheme.gold.opacity(0.9))
                                        Image(systemName: "chevron.right")
                                            .font(.system(size: 11, weight: .semibold))
                                            .foregroundColor(ZeroTheme.cyan)
                                    }
                                } else {
                                    Text("Bảo trì")
                                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                        .foregroundColor(ZeroTheme.amber)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 3)
                                        .background(ZeroTheme.badgeAmberBg)
                                        .clipShape(Capsule())
                                }
                            }
                            .padding(.horizontal, 11)
                            .frame(height: 44)
                            .background(ZeroTheme.bgInput)
                            .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 11, style: .continuous)
                                    .stroke(ZeroTheme.hairline, lineWidth: 1)
                            )
                        }
                        .buttonStyle(ZeroScaleButtonStyle())
                    }
                }
            }
        }
    }
}

struct ZeroScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.975 : 1.0)
            .opacity(configuration.isPressed ? 0.88 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

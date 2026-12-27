import SwiftUI

/// Card 2: Khung Trạng Thái 2 tầng — chạm để mở / thu gọn CHI TIẾT SERVER.
/// Luôn hiển thị đầy đủ 5 nhãn ONL | TK | ĐƠN | DV | THƯ; chỉ số thật chỉ hiện khi đã cấu hình máy chủ.
struct ZeroStatusCardView: View {
    @ObservedObject var store: ZeroAdminStore

    private static let clockFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "HH:mm:ss"
        return df
    }()

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1.0)) { timeline in
            let timeStr = Self.clockFormatter.string(from: timeline.date)

            VStack(spacing: 0) {
                // Tầng 1: Trạng thái server + phiên bản · (ping thật nếu có) · đồng hồ realtime
                HStack(spacing: 8) {
                    if store.isSyncing {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: ZeroTheme.textMuted))
                            .scaleEffect(0.68)
                            .frame(width: 12, height: 12)
                    } else {
                        Circle()
                            .fill(store.statusColor)
                            .frame(width: 7, height: 7)
                            .shadow(
                                color: store.connectionState == .online ? ZeroTheme.green.opacity(0.55) : .clear,
                                radius: 4
                            )
                    }

                    Text(store.statusLabel)
                        .font(.system(size: 11.5, weight: .semibold, design: .monospaced))
                        .tracking(0.6)
                        .foregroundColor(store.isConfigured ? ZeroTheme.textPrimary : ZeroTheme.textMuted)
                        .lineLimit(1)

                    Spacer(minLength: 4)

                    HStack(spacing: 5) {
                        Text(store.appVersion)
                            .foregroundColor(ZeroTheme.cyan)
                        if let ping = store.pingMs, store.isConfigured {
                            Text("·")
                                .foregroundColor(ZeroTheme.textMuted)
                            Text("\(ping)ms")
                                .foregroundColor(ZeroTheme.green)
                        }
                        Text("·")
                            .foregroundColor(ZeroTheme.textMuted)
                        Text(timeStr)
                            .foregroundColor(ZeroTheme.textMuted)
                    }
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .lineLimit(1)
                }
                .padding(.horizontal, 12)
                .padding(.top, 10)
                .padding(.bottom, 9)

                Rectangle()
                    .fill(ZeroTheme.hairline)
                    .frame(height: 1)

                // Tầng 2: Luôn hiển thị 5 nhãn ONL | TK | ĐƠN | DV | THƯ (không gắn số giả khi chưa cấu hình)
                HStack(spacing: 0) {
                    metricCell(
                        label: "ONL",
                        value: store.isConfigured ? store.onlineCount.map(String.init) : nil,
                        valueColor: ZeroTheme.cyan
                    )
                    verticalDivider
                    metricCell(
                        label: "TK",
                        value: store.isConfigured ? store.accountCount.map(String.init) : nil,
                        valueColor: ZeroTheme.textPrimary
                    )
                    verticalDivider
                    metricCell(
                        label: "ĐƠN",
                        value: store.isConfigured ? store.activeOrdersCount.map(String.init) : nil,
                        valueColor: ZeroTheme.cyan
                    )
                    verticalDivider
                    metricCell(
                        label: "DV",
                        value: store.isConfigured ? serviceRatioText : nil,
                        valueColor: ZeroTheme.amber
                    )
                    verticalDivider
                    metricCell(
                        label: "THƯ",
                        value: store.isConfigured ? store.unreadMailCount.map(String.init) : nil,
                        valueColor: ZeroTheme.textPrimary
                    )
                }
                .padding(.top, 9)
                .padding(.bottom, 6)
                .padding(.horizontal, 4)

                // Thanh nắm mảnh gợi ý chạm mở / cuộn CHI TIẾT SERVER
                Capsule()
                    .fill(store.isDetailExpanded ? ZeroTheme.cyan.opacity(0.6) : ZeroTheme.borderCard)
                    .frame(width: 28, height: 2.5)
                    .padding(.bottom, 6)
            }
            .background(ZeroTheme.bgInner)
            .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .strokeBorder(
                        store.isDetailExpanded ? ZeroTheme.cyan.opacity(0.45) : ZeroTheme.borderCard,
                        lineWidth: 1
                    )
            )
            .contentShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
            .onTapGesture {
                ZeroHaptics.light()
                withAnimation(.spring(response: 0.36, dampingFraction: 0.84)) {
                    store.isDetailExpanded.toggle()
                }
            }
        }
    }

    private var serviceRatioText: String? {
        guard let enabled = store.serviceEnabledCount,
              let total = store.serviceTotalCount else {
            return nil
        }
        return "\(enabled)/\(total)"
    }

    private var verticalDivider: some View {
        Rectangle()
            .fill(ZeroTheme.hairline)
            .frame(width: 1, height: 13)
    }

    private func metricCell(label: String, value: String?, valueColor: Color) -> some View {
        HStack(spacing: 4) {
            Text(label)
                .font(.system(size: 10.5, weight: .regular, design: .monospaced))
                .foregroundColor(ZeroTheme.textMuted)
            if let v = value {
                Text(v)
                    .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                    .foregroundColor(valueColor)
            }
        }
        .frame(maxWidth: .infinity)
        .lineLimit(1)
        .minimumScaleFactor(0.8)
    }
}

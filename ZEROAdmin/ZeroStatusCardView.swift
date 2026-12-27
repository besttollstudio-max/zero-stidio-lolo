import SwiftUI

/// Card 2: Khung Trạng Thái 2 tầng — chạm để mở / thu gọn CHI TIẾT SERVER.
/// Khi chưa cấu hình máy chủ, tuyệt đối không hiển thị các chỉ số giả của server.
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
                // Tầng 1: Đèn trạng thái + Phiên bản · (Ping nếu có) · Đồng hồ realtime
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

                    Text(rightStatusMeta(timeString: timeStr))
                        .font(.system(size: 11, weight: .regular, design: .monospaced))
                        .foregroundColor(ZeroTheme.textMuted)
                        .lineLimit(1)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)

                // Tầng 2: Chỉ hiện các chỉ số thật khi server đã cấu hình & đồng bộ
                if store.isConfigured {
                    Rectangle()
                        .fill(ZeroTheme.hairline)
                        .frame(height: 1)

                    HStack(spacing: 0) {
                        metricCell(label: "ONL", value: store.onlineCount.map(String.init))
                        verticalDivider
                        metricCell(label: "TK", value: store.accountCount.map(String.init))
                        verticalDivider
                        metricCell(label: "ĐƠN", value: store.activeOrdersCount.map(String.init))
                        verticalDivider
                        metricCell(label: "DV", value: serviceRatioText)
                        verticalDivider
                        metricCell(label: "THƯ", value: store.unreadMailCount.map(String.init))
                    }
                    .padding(.vertical, 9)
                    .padding(.horizontal, 4)
                }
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
                withAnimation(.easeInOut(duration: 0.22)) {
                    store.isDetailExpanded.toggle()
                }
            }
        }
    }

    private func rightStatusMeta(timeString: String) -> String {
        if let ping = store.pingMs, store.isConfigured {
            return "\(store.appVersion) · \(ping)ms · \(timeString)"
        }
        return "\(store.appVersion) · \(timeString)"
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
            .frame(width: 1, height: 14)
    }

    private func metricCell(label: String, value: String?) -> some View {
        HStack(spacing: 4) {
            Text(label)
                .font(.system(size: 10.5, weight: .regular, design: .monospaced))
                .foregroundColor(ZeroTheme.textMuted)
            if let v = value {
                Text(v)
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundColor(ZeroTheme.textPrimary)
            }
        }
        .frame(maxWidth: .infinity)
        .lineLimit(1)
        .minimumScaleFactor(0.8)
    }
}

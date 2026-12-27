import SwiftUI

/// Card 3 (Chế độ chi tiết): Bảng CHI TIẾT SERVER bọc gọn trong thẻ card viền bo góc
struct ZeroServerDetailView: View {
    @ObservedObject var store: ZeroAdminStore
    @State private var showClearConfirm: Bool = false

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 8) {
                Text("CHI TIẾT SERVER")
                    .font(.system(size: 11.5, weight: .semibold, design: .monospaced))
                    .tracking(0.8)
                    .foregroundColor(ZeroTheme.textMuted)

                Spacer()

                Button {
                    ZeroHaptics.light()
                    store.isDeleteLocked.toggle()
                    store.showToast(store.isDeleteLocked ? "Đã khóa nút xóa Keychain" : "Đã mở khóa nút xóa Keychain")
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: store.isDeleteLocked ? "lock.fill" : "lock.open")
                            .font(.system(size: 10, weight: .medium))
                        Text(store.isDeleteLocked ? "Khóa" : "Mở")
                            .font(.system(size: 11, weight: .medium, design: .monospaced))
                    }
                    .foregroundColor(store.isDeleteLocked ? ZeroTheme.textSecondary : ZeroTheme.amber)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(ZeroTheme.bgRow)
                    .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .strokeBorder(
                                store.isDeleteLocked ? ZeroTheme.borderRow : ZeroTheme.amber.opacity(0.45),
                                lineWidth: 1
                            )
                    )
                }
                .buttonStyle(.plain)

                Button {
                    ZeroHaptics.light()
                    withAnimation(.easeInOut(duration: 0.22)) {
                        store.isDetailExpanded = false
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.up")
                            .font(.system(size: 10, weight: .semibold))
                        Text("Gọn")
                            .font(.system(size: 11, weight: .medium, design: .monospaced))
                    }
                    .foregroundColor(ZeroTheme.textSecondary)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(ZeroTheme.bgRow)
                    .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .strokeBorder(ZeroTheme.borderRow, lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
            }

            VStack(spacing: 11) {
                detailRow(
                    label: "Máy chủ",
                    value: store.displayServerHost,
                    isMuted: !store.isConfigured
                )
                detailRow(
                    label: "Cơ sở dữ liệu",
                    value: store.databaseName ?? "—",
                    isMuted: store.databaseName == nil
                )
                detailRow(
                    label: "Uptime",
                    value: store.uptimeText ?? "—",
                    isMuted: store.uptimeText == nil
                )
                detailRow(
                    label: "Mã thiết bị",
                    value: store.deviceID,
                    isMuted: false
                )
            }
            .padding(12)
            .background(ZeroTheme.bgRow)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(ZeroTheme.borderRow, lineWidth: 1)
            )

            Button {
                if store.isDeleteLocked {
                    ZeroHaptics.warning()
                    store.showToast("Bấm nút Khóa ở trên để mở khóa trước khi xóa")
                } else {
                    ZeroHaptics.light()
                    showClearConfirm = true
                }
            } label: {
                HStack(spacing: 7) {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                        .font(.system(size: 12, weight: .medium))
                    Text("Đăng xuất & Xóa khóa Keychain")
                        .font(.system(size: 12, weight: .medium, design: .monospaced))
                }
                .foregroundColor(store.isDeleteLocked ? ZeroTheme.red.opacity(0.60) : ZeroTheme.red)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 11)
                .background(ZeroTheme.badgeRedBg.opacity(store.isDeleteLocked ? 0.65 : 1.0))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(
                            ZeroTheme.borderRed.opacity(store.isDeleteLocked ? 0.55 : 0.95),
                            lineWidth: 1
                        )
                )
            }
            .buttonStyle(.plain)

            Spacer(minLength: 0)
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(ZeroTheme.bgInner)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(ZeroTheme.borderCard, lineWidth: 1)
        )
        .alert("Xóa toàn bộ khóa Keychain?", isPresented: $showClearConfirm) {
            Button("Hủy", role: .cancel) {}
            Button("Xóa sạch", role: .destructive) {
                store.clearKeychainVault()
            }
        } message: {
            Text("Thao tác này sẽ xóa URL máy chủ, Admin Key và HMAC Secret đang lưu cục bộ trên iPhone.")
        }
    }

    private func detailRow(label: String, value: String, isMuted: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(label)
                .font(.system(size: 11.5, weight: .regular, design: .monospaced))
                .foregroundColor(ZeroTheme.textMuted)
                .lineLimit(1)

            Spacer(minLength: 8)

            Text(value)
                .font(.system(size: 11.5, weight: .medium, design: .monospaced))
                .foregroundColor(isMuted ? ZeroTheme.textMuted : ZeroTheme.textPrimary)
                .lineLimit(1)
                .truncationMode(.middle)
        }
    }
}

import SwiftUI

/// Khu QUẢN LÝ SERVER — hiển thị 7 mục cốt lõi (chưa mở màn hình con ở bước này)
struct ZeroServerMenuSectionView: View {
    @ObservedObject var store: ZeroAdminStore

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Text("QUẢN LÝ SERVER")
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .tracking(0.8)
                    .foregroundColor(ZeroTheme.textMuted)

                Spacer()

                Button {
                    store.triggerSync()
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 11, weight: .medium))
                            .rotationEffect(.degrees(store.isSyncing ? 360 : 0))
                            .animation(
                                store.isSyncing
                                    ? .linear(duration: 0.7).repeatForever(autoreverses: false)
                                    : .default,
                                value: store.isSyncing
                            )
                        Text("Đồng bộ")
                            .font(.system(size: 11.5, weight: .medium, design: .monospaced))
                    }
                    .foregroundColor(ZeroTheme.textMuted)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 2)

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 8) {
                    ForEach(store.modules) { item in
                        Button {
                            ZeroHaptics.light()
                            store.showToast("\(item.title) · Chưa mở mục con")
                        } label: {
                            HStack(spacing: 12) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .fill(item.iconBg)
                                        .frame(width: 30, height: 30)
                                    Image(systemName: item.systemIcon)
                                        .font(.system(size: 13.5, weight: .medium))
                                        .foregroundColor(item.iconColor)
                                }

                                Text(item.title)
                                    .font(.system(size: 13.5, weight: .medium, design: .monospaced))
                                    .foregroundColor(ZeroTheme.textPrimary)
                                    .lineLimit(1)

                                Spacer(minLength: 8)

                                Image(systemName: "chevron.right")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundColor(ZeroTheme.textMuted.opacity(0.65))
                            }
                            .padding(.horizontal, 11)
                            .padding(.vertical, 10)
                            .background(ZeroTheme.bgRow)
                            .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 11, style: .continuous)
                                    .strokeBorder(ZeroTheme.borderRow, lineWidth: 1)
                            )
                            .contentShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                        }
                        .buttonStyle(ZeroRowPressStyle())
                    }
                }
                .padding(.bottom, 12)
            }
        }
    }
}

private struct ZeroRowPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.985 : 1.0)
            .opacity(configuration.isPressed ? 0.86 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

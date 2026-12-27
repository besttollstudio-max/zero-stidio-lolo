import SwiftUI

/// Card 3: Khu QUẢN LÝ SERVER bọc trong thẻ card viền bo góc + vạch dọc màu bên trái mỗi dòng giống hệt mẫu
struct ZeroServerMenuSectionView: View {
    @ObservedObject var store: ZeroAdminStore

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Text("QUẢN LÝ SERVER")
                    .font(.system(size: 11.5, weight: .semibold, design: .monospaced))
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
                VStack(spacing: 7) {
                    ForEach(store.modules) { item in
                        Button {
                            ZeroHaptics.light()
                            store.showToast("\(item.title) · Chưa mở mục con")
                        } label: {
                            HStack(spacing: 10) {
                                // Vạch dọc màu nhấn sát mép trái giống mẫu
                                RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                                    .fill(item.accentColor)
                                    .frame(width: 2.5, height: 18)

                                Image(systemName: item.systemIcon)
                                    .font(.system(size: 13.5, weight: .medium))
                                    .foregroundColor(item.accentColor)
                                    .frame(width: 20, alignment: .center)

                                Text(item.title)
                                    .font(.system(size: 13, weight: .medium, design: .monospaced))
                                    .foregroundColor(ZeroTheme.textPrimary)
                                    .lineLimit(1)

                                Spacer(minLength: 8)

                                Image(systemName: "chevron.right")
                                    .font(.system(size: 10.5, weight: .semibold))
                                    .foregroundColor(ZeroTheme.textMuted.opacity(0.7))
                            }
                            .padding(.horizontal, 11)
                            .padding(.vertical, 11)
                            .background(ZeroTheme.bgRow)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .strokeBorder(ZeroTheme.borderRow, lineWidth: 1)
                            )
                            .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                        .buttonStyle(ZeroRowPressStyle())
                    }
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(ZeroTheme.bgInner)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(ZeroTheme.borderCard, lineWidth: 1)
        )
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

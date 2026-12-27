import SwiftUI

struct ContentView: View {
    @StateObject private var store = ZeroAdminStore()

    var body: some View {
        ZStack {
            ZeroTheme.bgOuter
                .ignoresSafeArea()

            // Khung viền bo góc lớn ôm trọn toàn bộ màn hình giống mẫu video
            VStack(spacing: 12) {
                ZeroLogoCardView()

                ZeroStatusCardView(store: store)

                if store.isDetailExpanded {
                    ZeroServerDetailView(store: store)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                } else {
                    ZeroServerMenuSectionView(store: store)
                        .transition(.opacity)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(ZeroTheme.bgOuter)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(ZeroTheme.borderOuter, lineWidth: 1)
            )
            .padding(.horizontal, 10)
            .padding(.top, 6)
            .padding(.bottom, 8)

            // Nhãn thông báo gọn nổi đáy màn hình
            if let message = store.toastMessage {
                VStack {
                    Spacer()
                    Text(message)
                        .font(.system(size: 11.5, weight: .medium, design: .monospaced))
                        .foregroundColor(ZeroTheme.textPrimary)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(ZeroTheme.bgInput)
                        .clipShape(Capsule())
                        .overlay(
                            Capsule()
                                .strokeBorder(ZeroTheme.borderCard, lineWidth: 1)
                        )
                        .shadow(color: Color.black.opacity(0.45), radius: 10, y: 4)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 22)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .allowsHitTesting(false)
            }
        }
        .preferredColorScheme(.dark)
    }
}

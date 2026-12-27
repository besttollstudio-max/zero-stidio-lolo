import SwiftUI

struct ContentView: View {
    @StateObject private var store = ZeroAdminStore()

    var body: some View {
        ZStack {
            ZeroTheme.bgOuter
                .ignoresSafeArea()

            // Khung viền bo góc lớn tràn sát mép màn hình chuẩn iPhone
            VStack(spacing: 10) {
                ZeroLogoCardView()

                ZeroStatusCardView(store: store)

                // Khu chuyển cảnh có cắt viền gọn:
                // - Mở CHI TIẾT SERVER: trượt từ trên xuống (.top)
                // - Cuộn gọn lại: QUẢN LÝ SERVER trượt từ trái sang phải (.leading) xuất hiện lại giống hệt video
                ZStack {
                    if store.isDetailExpanded {
                        ZeroServerDetailView(store: store)
                            .zIndex(2)
                            .transition(
                                .asymmetric(
                                    insertion: .move(edge: .top).combined(with: .opacity),
                                    removal: .move(edge: .top).combined(with: .opacity)
                                )
                            )
                    } else {
                        ZeroServerMenuSectionView(store: store)
                            .zIndex(1)
                            .transition(
                                .asymmetric(
                                    insertion: .move(edge: .leading).combined(with: .opacity),
                                    removal: .move(edge: .bottom).combined(with: .opacity)
                                )
                            )
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipped()
                .animation(.spring(response: 0.36, dampingFraction: 0.84), value: store.isDetailExpanded)
            }
            .padding(10)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(ZeroTheme.bgOuter)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(ZeroTheme.borderOuter, lineWidth: 1)
            )
            .padding(.horizontal, 8)
            .padding(.top, 4)
            .padding(.bottom, 6)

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

import SwiftUI

struct ContentView: View {
    var body: some View {
        ZStack(alignment: .top) {
            ZeroTheme.bgOuter
                .ignoresSafeArea()

            VStack(spacing: 12) {
                // Bước 1: Card 1 — Logo ZERO (nền tối sạch, chưa có cấu hình sẵn)
                ZeroLogoCardView()

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 14)
            .padding(.top, 10)
            .padding(.bottom, 16)
        }
        .preferredColorScheme(.dark)
    }
}

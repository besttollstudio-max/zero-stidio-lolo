import SwiftUI

struct ProfileCompactCard: View {
    @ObservedObject var vm: DashboardViewModel
    let onSyncTap: () -> Void
    let onSettingsTap: () -> Void

    @State private var pulse = false

    var body: some View {
        VStack(spacing: 11) {
            // Dòng 1: Đèn online + @username + Nút [ ≡ Cài đặt ]
            HStack(spacing: 10) {
                HStack(spacing: 8) {
                    Circle()
                        .fill(ZeroTheme.green)
                        .frame(width: 8.5, height: 8.5)
                        .shadow(color: ZeroTheme.green.opacity(pulse ? 0.85 : 0.25), radius: pulse ? 5 : 2)
                        .scaleEffect(pulse ? 1.12 : 0.92)

                    Text(displayIdentity)
                        .font(.system(size: 14, weight: .semibold, design: .monospaced))
                        .foregroundColor(ZeroTheme.textWhite)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }

                Spacer(minLength: 6)

                Button(action: onSettingsTap) {
                    HStack(spacing: 5) {
                        Image(systemName: "line.3.horizontal")
                            .font(.system(size: 11.5, weight: .semibold))
                            .foregroundColor(ZeroTheme.cyan)
                        Text("Cài đặt")
                            .font(.system(size: 12, weight: .medium, design: .monospaced))
                            .foregroundColor(ZeroTheme.textWhite)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(ZeroTheme.bgBtnMuted)
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                            .stroke(ZeroTheme.hairline, lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
            }

            Rectangle()
                .fill(ZeroTheme.hairline)
                .frame(height: 1)

            // Dòng 2: Số dư & Tổng nạp
            HStack(spacing: 8) {
                HStack(spacing: 4) {
                    Text("Số dư:")
                        .foregroundColor(ZeroTheme.textMuted)
                    Text(ZeroMoney.format(vm.profile.balance))
                        .fontWeight(.semibold)
                        .monospacedDigit()
                        .foregroundColor(vm.profile.balance > 0 ? ZeroTheme.gold : ZeroTheme.textMuted)
                }

                Spacer(minLength: 6)

                HStack(spacing: 4) {
                    Text("Tổng nạp:")
                        .foregroundColor(ZeroTheme.textMuted)
                    Text(ZeroMoney.format(vm.profile.totalTopup, compact: true))
                        .monospacedDigit()
                        .foregroundColor(ZeroTheme.textPrimary)
                }
            }
            .font(.system(size: 12.5, design: .monospaced))

            // Dòng 3: Đơn chạy (chạm mở nhanh đơn đang chạy) & Nút đồng bộ phiên bản/ping
            HStack(spacing: 8) {
                Button(action: {
                    vm.openLatestOrderIfAvailable()
                }) {
                    HStack(spacing: 4) {
                        Text("Đơn chạy:")
                            .foregroundColor(ZeroTheme.textMuted)
                        Text("\(vm.displayOrdersRunning)")
                            .fontWeight(.semibold)
                            .monospacedDigit()
                            .foregroundColor(vm.displayOrdersRunning > 0 ? ZeroTheme.cyan : ZeroTheme.textPrimary)
                        Text("/\(vm.displayOrdersTotal)")
                            .monospacedDigit()
                            .foregroundColor(ZeroTheme.textMuted)
                        if !vm.clientOrders.isEmpty {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 9.5, weight: .bold))
                                .foregroundColor(ZeroTheme.cyan)
                        }
                    }
                    .font(.system(size: 12.5, design: .monospaced))
                }
                .buttonStyle(.plain)
                .disabled(vm.clientOrders.isEmpty)

                Spacer(minLength: 6)

                Button(action: onSyncTap) {
                    HStack(spacing: 5) {
                        if vm.isSyncing {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: ZeroTheme.cyan))
                                .scaleEffect(0.62)
                                .frame(width: 12, height: 12)
                        }
                        Text("v\(vm.serverVersion)")
                            .foregroundColor(ZeroTheme.cyan)
                        Text("·")
                            .foregroundColor(ZeroTheme.textMuted)
                        Text(vm.pingMs != nil ? "\(vm.pingMs!)ms" : "LIVE")
                            .monospacedDigit()
                            .foregroundColor(ZeroTheme.green)
                    }
                    .font(.system(size: 11.5, weight: .medium, design: .monospaced))
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(ZeroTheme.bgInput)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(14)
        .background(ZeroTheme.bgInner)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(ZeroTheme.borderInner.opacity(0.65), lineWidth: 1)
        )
        .onAppear {
            withAnimation(.easeInOut(duration: 1.15).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }

    private var displayIdentity: String {
        let dn = vm.profile.displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        let un = vm.profile.username
        if !dn.isEmpty && dn.lowercased() != un.lowercased() {
            return "\(dn) (@\(un))"
        }
        return "@\(un)"
    }
}

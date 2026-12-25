import SwiftUI

struct ServerStatusCard: View {
    @ObservedObject var vm: ServerStatusViewModel
    @State private var pulse = false
    @State private var spin = false

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 10) {
                HStack(spacing: 8) {
                    Circle()
                        .fill(statusColor)
                        .frame(width: 9, height: 9)
                        .shadow(color: statusColor.opacity(pulse ? 0.85 : 0.25), radius: pulse ? 6 : 2)
                        .scaleEffect(pulse ? 1.15 : 0.92)

                    Text(statusTitle)
                        .font(.system(size: 14, weight: .semibold, design: .monospaced))
                        .foregroundColor(statusColor)
                }

                Spacer(minLength: 8)

                HStack(spacing: 6) {
                    Text("v\(ServerStatusViewModel.clientVersion)")
                        .foregroundColor(ZeroTheme.cyan)
                    if let ms = vm.pingMs {
                        Text("·")
                            .foregroundColor(ZeroTheme.textMuted)
                        Text("\(ms)ms")
                            .foregroundColor(ZeroTheme.green)
                    }
                }
                .font(.system(size: 12, weight: .medium, design: .monospaced))
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(ZeroTheme.bgInput)
                .clipShape(Capsule())
            }

            HStack(spacing: 10) {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(ZeroTheme.barTrack.opacity(0.6))
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [statusColor.opacity(0.75), statusColor],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: max(8, geo.size.width * CGFloat(vm.progress)))
                            .animation(.spring(response: 0.42, dampingFraction: 0.85), value: vm.progress)
                    }
                }
                .frame(height: 6)

                Text("\(Int(round(vm.progress * 100)))%")
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .foregroundColor(statusColor)
                    .frame(width: 40, alignment: .trailing)
            }

            Rectangle()
                .fill(ZeroTheme.hairline)
                .frame(height: 1)

            VStack(spacing: 11) {
                ForEach(vm.steps) { step in
                    HStack(spacing: 10) {
                        stepIcon(for: step.state)
                            .frame(width: 18, height: 18)

                        Text(step.label)
                            .font(.system(size: 13.5, weight: step.state == .running ? .semibold : .regular, design: .monospaced))
                            .foregroundColor(stepLabelColor(step.state))

                        Spacer(minLength: 8)

                        Text(step.info)
                            .font(.system(size: 12.5, weight: .medium, design: .monospaced))
                            .foregroundColor(stepInfoColor(step.state))
                            .lineLimit(1)
                    }
                }
            }

            if !vm.detailMessage.isEmpty {
                HStack(spacing: 8) {
                    Image(systemName: vm.phase == .maintenance ? "exclamationmark.triangle.fill" : "wifi.slash")
                        .font(.system(size: 12))
                    Text(vm.detailMessage)
                        .font(.system(size: 12, weight: .medium, design: .monospaced))
                        .lineLimit(2)
                }
                .foregroundColor(vm.phase == .maintenance ? ZeroTheme.red : ZeroTheme.amber)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(vm.phase == .maintenance ? ZeroTheme.badgeRedBg : ZeroTheme.badgeAmberBg)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }

            Rectangle()
                .fill(ZeroTheme.hairline)
                .frame(height: 1)

            HStack(spacing: 10) {
                Text(footerText)
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundColor(vm.phase == .online ? ZeroTheme.green : ZeroTheme.textMuted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)

                Spacer(minLength: 6)

                if vm.phase == .failed || vm.phase == .maintenance {
                    Button(action: {
                        ZeroHaptics.light()
                        vm.startCheck()
                    }) {
                        HStack(spacing: 5) {
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 11, weight: .semibold))
                            Text("Thử lại")
                                .font(.system(size: 12, weight: .semibold, design: .monospaced))
                        }
                        .foregroundColor(ZeroTheme.textWhite)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(ZeroTheme.bgBtnPrimary)
                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .stroke(ZeroTheme.cyan.opacity(0.45), lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(16)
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
            withAnimation(.linear(duration: 1.0).repeatForever(autoreverses: false)) {
                spin = true
            }
        }
    }

    private var footerText: String {
        if vm.phase == .online {
            return vm.autoLoginSnapshot != nil ? "Đang vào trang chủ..." : "Đang mở cổng đăng nhập..."
        }
        return vm.summary
    }

    private var statusColor: Color {
        switch vm.phase {
        case .checking:    return ZeroTheme.cyan
        case .online:      return ZeroTheme.green
        case .maintenance: return ZeroTheme.red
        case .failed:      return ZeroTheme.red
        }
    }

    private var statusTitle: String {
        switch vm.phase {
        case .checking:    return "KIỂM TRA SERVER"
        case .online:      return "SERVER ONLINE"
        case .maintenance: return "BẢO TRÌ HỆ THỐNG"
        case .failed:      return "MẤT KẾT NỐI"
        }
    }

    @ViewBuilder
    private func stepIcon(for state: StepState) -> some View {
        switch state {
        case .wait:
            Circle()
                .stroke(ZeroTheme.textMuted.opacity(0.6), lineWidth: 1.5)
                .frame(width: 11, height: 11)
        case .running:
            Circle()
                .trim(from: 0.12, to: 0.85)
                .stroke(ZeroTheme.cyan, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                .frame(width: 13, height: 13)
                .rotationEffect(.degrees(spin ? 360 : 0))
        case .ok:
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 14))
                .foregroundColor(ZeroTheme.green)
        case .error:
            Image(systemName: "exclamationmark.circle.fill")
                .font(.system(size: 14))
                .foregroundColor(ZeroTheme.red)
        }
    }

    private func stepLabelColor(_ state: StepState) -> Color {
        switch state {
        case .wait:    return ZeroTheme.textMuted
        case .running: return ZeroTheme.textWhite
        case .ok:      return ZeroTheme.textPrimary
        case .error:   return ZeroTheme.red
        }
    }

    private func stepInfoColor(_ state: StepState) -> Color {
        switch state {
        case .wait:    return ZeroTheme.textMuted
        case .running: return ZeroTheme.cyan
        case .ok:      return ZeroTheme.green
        case .error:   return ZeroTheme.red
        }
    }
}

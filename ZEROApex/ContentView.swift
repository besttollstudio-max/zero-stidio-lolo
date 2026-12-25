import SwiftUI
import UIKit

private enum AppStage: Equatable {
    case boot
    case auth
    case dashboard
}

struct ContentView: View {
    @StateObject private var serverVM = ServerStatusViewModel()
    @StateObject private var authVM = AuthViewModel()
    @StateObject private var dashVM = DashboardViewModel()

    @State private var stage: AppStage = .boot
    @State private var transitionTask: Task<Void, Never>?

    var body: some View {
        ZStack {
            ZeroTheme.bgOuter
                .ignoresSafeArea()
                .onTapGesture {
                    dismissKeyboard()
                }

            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    ZeroLogoCard()

                    if stage == .dashboard, let notice = dashVM.notice {
                        noticePill(notice)
                            .transition(.opacity.combined(with: .move(edge: .top)))
                    }

                    switch stage {
                    case .boot:
                        ServerStatusCard(vm: serverVM)
                            .transition(.asymmetric(
                                insertion: .opacity.combined(with: .scale(scale: 0.98)),
                                removal: .opacity.combined(with: .move(edge: .top))
                            ))

                    case .auth:
                        AuthCard(
                            authVM: authVM,
                            pingMs: serverVM.pingMs,
                            onRecheckServer: {
                                transitionTask?.cancel()
                                withAnimation(.spring(response: 0.36, dampingFraction: 0.86)) {
                                    stage = .boot
                                }
                                serverVM.startCheck()
                            },
                            onAuthenticated: { snap, welcomeMsg in
                                dashVM.applySnapshot(snap, fallbackPing: serverVM.pingMs)
                                dashVM.subScreen = .menu
                                withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) {
                                    stage = .dashboard
                                }
                                dashVM.showToast("✓ \(welcomeMsg)", kind: .ok, duration: 2.2)
                            }
                        )
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .move(edge: .bottom)),
                            removal: .opacity
                        ))

                    case .dashboard:
                        if dashVM.subScreen == .settings {
                            ProfileSettingsCard(
                                vm: dashVM,
                                onSessionExpired: { reason in
                                    handleForcedLogout(message: reason, kind: .error)
                                },
                                onLoggedOut: {
                                    handleForcedLogout(message: "Đã đăng xuất tài khoản", kind: .info)
                                }
                            )
                            .transition(.asymmetric(
                                insertion: .opacity.combined(with: .move(edge: .trailing)),
                                removal: .opacity
                            ))
                        } else {
                            VStack(spacing: 14) {
                                ProfileCompactCard(
                                    vm: dashVM,
                                    onSyncTap: {
                                        dashVM.syncLive(silent: false) { reason in
                                            handleForcedLogout(message: reason, kind: .error)
                                        }
                                    },
                                    onSettingsTap: {
                                        dismissKeyboard()
                                        dashVM.openSettings()
                                    }
                                )

                                dashboardCard3
                            }
                            .transition(.asymmetric(
                                insertion: .opacity.combined(with: .move(edge: .bottom)),
                                removal: .opacity
                            ))
                        }
                    }
                }
                .padding(14)
                .background(ZeroTheme.bgOuter)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(ZeroTheme.borderOuter, lineWidth: 1)
                )
                .padding(.horizontal, 14)
                .padding(.top, 18)
                .padding(.bottom, 28)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .preferredColorScheme(.dark)
        .onAppear {
            serverVM.startCheck()
        }
        .onChange(of: serverVM.phase) { newPhase in
            transitionTask?.cancel()
            if newPhase == .online && stage == .boot {
                transitionTask = Task {
                    try? await Task.sleep(nanoseconds: 650_000_000)
                    if Task.isCancelled { return }
                    await MainActor.run {
                        if let snap = serverVM.autoLoginSnapshot {
                            dashVM.applySnapshot(snap, fallbackPing: serverVM.pingMs)
                            dashVM.subScreen = .menu
                            withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) {
                                stage = .dashboard
                            }
                        } else {
                            withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) {
                                stage = .auth
                            }
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var dashboardCard3: some View {
        switch dashVM.subScreen {
        case .orderForm:
            OrderFormCard(vm: dashVM)
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .move(edge: .trailing)),
                    removal: .opacity
                ))

        case .orderRun:
            if let activeOrder = dashVM.activeOrder {
                OrderRunCard(vm: dashVM, order: activeOrder)
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .move(edge: .trailing)),
                        removal: .opacity
                    ))
            } else {
                ServiceMenuCard(
                    vm: dashVM,
                    onSyncTap: {
                        dashVM.syncLive(silent: false) { reason in
                            handleForcedLogout(message: reason, kind: .error)
                        }
                    }
                )
            }

        default:
            ServiceMenuCard(
                vm: dashVM,
                onSyncTap: {
                    dashVM.syncLive(silent: false) { reason in
                        handleForcedLogout(message: reason, kind: .error)
                    }
                }
            )
            .transition(.asymmetric(
                insertion: .opacity.combined(with: .move(edge: .leading)),
                removal: .opacity
            ))
        }
    }

    private func handleForcedLogout(message: String, kind: ZeroToastKind) {
        dismissKeyboard()
        authVM.resetAllFields()
        withAnimation(.spring(response: 0.38, dampingFraction: 0.86)) {
            stage = .auth
        }
        authVM.showToast(message, kind: kind, duration: 2.8)
    }

    private func noticePill(_ notice: ServerNotice) -> some View {
        let fg: Color = {
            switch notice.level {
            case "Khẩn cấp":   return ZeroTheme.red
            case "Cảnh báo":   return ZeroTheme.amber
            case "Khuyến mãi": return ZeroTheme.gold
            default:           return ZeroTheme.cyan
            }
        }()
        let bg: Color = {
            switch notice.level {
            case "Khẩn cấp":   return ZeroTheme.badgeRedBg
            case "Cảnh báo":   return ZeroTheme.badgeAmberBg
            default:           return ZeroTheme.badgeCyanBg
            }
        }()

        return HStack(spacing: 8) {
            Image(systemName: "megaphone.fill")
                .font(.system(size: 11.5))
            Text(notice.text)
                .font(.system(size: 12, weight: .medium, design: .monospaced))
                .lineLimit(2)
        }
        .foregroundColor(fg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(bg)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(fg.opacity(0.35), lineWidth: 1)
        )
    }

    private func dismissKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

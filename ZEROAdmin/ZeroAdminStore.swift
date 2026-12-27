import Foundation
import SwiftUI

enum ServerConnectionState {
    case unconfigured
    case online
    case offline
    case maintenance
}

struct ZeroMenuModule: Identifiable {
    let id: String
    let title: String
    let systemIcon: String
    let accentColor: Color
}

/// Trạng thái trung tâm của ZERO ADMIN — khởi tạo sạch 100%, không gắn cấu hình sẵn.
@MainActor
final class ZeroAdminStore: ObservableObject {
    let appVersion = "v1.0"

    @Published var serverURL: String = ""
    @Published var connectionState: ServerConnectionState = .unconfigured
    @Published var isSyncing: Bool = false
    @Published var isDetailExpanded: Bool = false
    @Published var isDeleteLocked: Bool = true
    @Published var toastMessage: String? = nil

    // Chỉ số thật từ Server (nil khi chưa cấu hình — tuyệt đối không hiện số giả)
    @Published var pingMs: Int? = nil
    @Published var onlineCount: Int? = nil
    @Published var accountCount: Int? = nil
    @Published var activeOrdersCount: Int? = nil
    @Published var serviceEnabledCount: Int? = nil
    @Published var serviceTotalCount: Int? = nil
    @Published var unreadMailCount: Int? = nil
    @Published var databaseName: String? = nil
    @Published var uptimeText: String? = nil

    @Published private(set) var deviceID: String = ""

    private var toastTask: Task<Void, Never>? = nil

    /// 7 mục quản lý server cốt lõi đồng bộ màu & icon theo mẫu (chưa mở mục con)
    let modules: [ZeroMenuModule] = [
        ZeroMenuModule(
            id: "accounts",
            title: "Danh Sách Tài Khoản",
            systemIcon: "person.2.fill",
            accentColor: ZeroTheme.cyan
        ),
        ZeroMenuModule(
            id: "power",
            title: "Bật/Tắt Server",
            systemIcon: "power.circle.fill",
            accentColor: ZeroTheme.green
        ),
        ZeroMenuModule(
            id: "config",
            title: "Cấu Hình Server",
            systemIcon: "slider.horizontal.3",
            accentColor: ZeroTheme.cyan
        ),
        ZeroMenuModule(
            id: "services",
            title: "Quản Lý Dịch Vụ",
            systemIcon: "square.grid.2x2.fill",
            accentColor: ZeroTheme.amber
        ),
        ZeroMenuModule(
            id: "monitor",
            title: "Giám Sát & Đơn Chạy",
            systemIcon: "waveform.path.ecg",
            accentColor: ZeroTheme.cyan
        ),
        ZeroMenuModule(
            id: "updates",
            title: "Thông Báo & Cập Nhật",
            systemIcon: "megaphone.fill",
            accentColor: ZeroTheme.cyan
        ),
        ZeroMenuModule(
            id: "mailbox",
            title: "Hộp Thư Bảo Mật",
            systemIcon: "shield.lefthalf.filled",
            accentColor: ZeroTheme.slate
        )
    ]

    init() {
        self.deviceID = ZeroKeychain.persistentDeviceID()
        reloadFromKeychain()
    }

    var isConfigured: Bool {
        !serverURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var displayServerHost: String {
        guard isConfigured else { return "Chưa cấu hình" }
        if let host = URL(string: serverURL)?.host, !host.isEmpty {
            return host
        }
        return serverURL
    }

    var statusLabel: String {
        switch connectionState {
        case .unconfigured: return "CHƯA CẤU HÌNH"
        case .online:       return "SERVER ONLINE"
        case .offline:      return "MẤT KẾT NỐI"
        case .maintenance:  return "BẢO TRÌ SEV-1"
        }
    }

    var statusColor: Color {
        switch connectionState {
        case .unconfigured: return ZeroTheme.textMuted
        case .online:       return ZeroTheme.green
        case .offline:      return ZeroTheme.amber
        case .maintenance:  return ZeroTheme.red
        }
    }

    func reloadFromKeychain() {
        let savedURL = ZeroKeychain.load(account: ZeroKeychain.Account.serverURL)
        self.serverURL = savedURL
        if savedURL.isEmpty {
            resetLiveMetrics()
            self.connectionState = .unconfigured
        }
    }

    func resetLiveMetrics() {
        pingMs = nil
        onlineCount = nil
        accountCount = nil
        activeOrdersCount = nil
        serviceEnabledCount = nil
        serviceTotalCount = nil
        unreadMailCount = nil
        databaseName = nil
        uptimeText = nil
    }

    func triggerSync() {
        guard !isSyncing else { return }
        ZeroHaptics.light()
        isSyncing = true

        Task {
            try? await Task.sleep(nanoseconds: 550_000_000)
            isSyncing = false
            if !isConfigured {
                resetLiveMetrics()
                connectionState = .unconfigured
                showToast("Chưa cấu hình máy chủ — không có dữ liệu đồng bộ")
            }
        }
    }

    func clearKeychainVault() {
        ZeroKeychain.clearServerCredentials()
        serverURL = ""
        resetLiveMetrics()
        connectionState = .unconfigured
        isDeleteLocked = true
        ZeroHaptics.warning()
        showToast("Đã xóa sạch khóa cấu hình trong Keychain")
    }

    func showToast(_ text: String) {
        toastTask?.cancel()
        withAnimation(.easeOut(duration: 0.18)) {
            toastMessage = text
        }
        toastTask = Task {
            try? await Task.sleep(nanoseconds: 1_900_000_000)
            guard !Task.isCancelled else { return }
            withAnimation(.easeIn(duration: 0.22)) {
                toastMessage = nil
            }
        }
    }
}

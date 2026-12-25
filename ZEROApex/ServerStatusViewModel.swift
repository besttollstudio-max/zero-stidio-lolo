import Foundation
import SwiftUI

enum ServerPhase: Equatable {
    case checking
    case online
    case maintenance
    case failed
}

enum StepState: Equatable {
    case wait
    case running
    case ok
    case error
}

struct CheckStep: Identifiable, Equatable {
    let id: Int
    let label: String
    var state: StepState
    var info: String
}

@MainActor
final class ServerStatusViewModel: ObservableObject {
    static let clientVersion = ZeroAPIClient.clientVersion

    @Published var phase: ServerPhase = .checking
    @Published var progress: Double = 0.08
    @Published var summary: String = "Đang kết nối máy chủ ZERO..."
    @Published var detailMessage: String = ""
    @Published var pingMs: Int? = nil
    @Published var autoLoginSnapshot: ClientSnapshot? = nil
    @Published var steps: [CheckStep] = [
        CheckStep(id: 0, label: "Kết nối Server", state: .running, info: "Đang gọi..."),
        CheckStep(id: 1, label: "Kiểm tra Hệ thống", state: .wait, info: "Chờ"),
        CheckStep(id: 2, label: "Kiểm tra Phiên bản", state: .wait, info: "Chờ")
    ]

    private var checkTask: Task<Void, Never>?

    func startCheck() {
        checkTask?.cancel()
        phase = .checking
        progress = 0.08
        summary = "Đang đánh thức máy chủ ZERO..."
        detailMessage = ""
        pingMs = nil
        autoLoginSnapshot = nil
        steps = [
            CheckStep(id: 0, label: "Kết nối Server", state: .running, info: "Đánh thức..."),
            CheckStep(id: 1, label: "Kiểm tra Hệ thống", state: .wait, info: "Chờ"),
            CheckStep(id: 2, label: "Kiểm tra Phiên bản", state: .wait, info: "Chờ")
        ]

        checkTask = Task { [weak self] in
            await self?.runSequence()
        }
    }

    private func runSequence() async {
        // Bước 1: Gọi /ping thật (tự thử lại 1 lần nếu Render Free đang ngủ đông)
        var pingOK = false
        var measuredMs = 0
        var lastErr = "Kết nối không ổn định"

        for attempt in 0..<2 {
            if Task.isCancelled { return }
            if attempt == 1 {
                steps[0].info = "Thử lại..."
                progress = 0.26
                summary = "Máy chủ đang khởi động lại, chờ chút..."
                try? await Task.sleep(nanoseconds: 1_500_000_000)
            } else {
                progress = 0.18
            }

            let res = await ZeroAPIClient.shared.request(method: "GET", path: "/ping", timeout: 35)
            if Task.isCancelled { return }
            if res.statusCode == 200, (res.json["ok"] as? Bool) == true {
                pingOK = true
                measuredMs = res.latencyMs
                break
            }
            lastErr = ZeroAPIClient.shared.opaqueError(code: res.statusCode, rawDetail: res.detail)
            if ![0, 502, 503, 504].contains(res.statusCode) {
                break
            }
        }

        guard pingOK else {
            steps[0].state = .error
            steps[0].info = "Gián đoạn"
            progress = 0.30
            phase = .failed
            summary = "Không kết nối được Server"
            detailMessage = lastErr
            ZeroHaptics.error()
            return
        }

        pingMs = measuredMs
        steps[0].state = .ok
        steps[0].info = "\(measuredMs)ms"
        progress = 0.44

        // Bước 2: Gọi /health kiểm tra hệ thống & bảo trì SEV-1
        steps[1].state = .running
        steps[1].info = "Đang kiểm..."
        summary = "Đang kiểm tra trạng thái hệ thống..."
        progress = 0.62

        let health = await ZeroAPIClient.shared.request(method: "GET", path: "/health", timeout: 25)
        if Task.isCancelled { return }

        if let stateStr = health.json["state"] as? String, stateStr.uppercased() == "MAINTENANCE" {
            steps[1].state = .error
            steps[1].info = "Bảo trì"
            progress = 0.68
            phase = .maintenance
            summary = "Hệ thống đang bảo trì"
            let notice = (health.json["maint_notice"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
            detailMessage = (notice?.isEmpty == false) ? notice! : "Vui lòng quay lại sau ít phút"
            ZeroHaptics.error()
            return
        }

        let dbReady = (health.json["db"] as? Bool) == true || (health.json["ok"] as? Bool) == true
        guard health.statusCode == 200, dbReady else {
            steps[1].state = .error
            steps[1].info = "Đang bận"
            progress = 0.64
            phase = .failed
            summary = "Hệ thống chưa sẵn sàng"
            detailMessage = ZeroAPIClient.shared.opaqueError(code: health.statusCode, rawDetail: health.detail)
            ZeroHaptics.error()
            return
        }

        steps[1].state = .ok
        steps[1].info = "Ổn định"
        progress = 0.78

        // Bước 3: Kiểm tra phiên bản & khôi phục phiên đã lưu trong Keychain (nếu có)
        steps[2].state = .running
        steps[2].info = "Đang kiểm..."
        summary = "Đang kiểm tra phiên bản..."
        progress = 0.90

        _ = ZeroKeychain.stableIdentifier()
        if ZeroKeychain.readSessionToken() != nil {
            let meRes = await ZeroAPIClient.shared.fetchMe()
            if Task.isCancelled { return }
            switch meRes {
            case .success(let snap):
                autoLoginSnapshot = snap
            case .failure(let err):
                if err.sessionExpired {
                    ZeroKeychain.clearSessionToken()
                }
            }
        } else {
            try? await Task.sleep(nanoseconds: 240_000_000)
        }
        if Task.isCancelled { return }

        steps[2].state = .ok
        steps[2].info = "v\(Self.clientVersion) · OK"
        progress = 1.0
        phase = .online
        summary = autoLoginSnapshot != nil ? "Khôi phục phiên thành công" : "Sẵn sàng · Ping \(measuredMs)ms"
        ZeroHaptics.success()
    }
}

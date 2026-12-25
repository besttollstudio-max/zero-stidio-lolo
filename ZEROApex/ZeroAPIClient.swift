import Foundation

struct ZeroRawResponse {
    let statusCode: Int
    let json: [String: Any]
    let detail: String
    let latencyMs: Int
}

struct ZeroAPIError: Error {
    let message: String
    let sessionExpired: Bool
    let isMaintenance: Bool
}

struct AuthSuccessPayload {
    let sessionToken: String
    let snapshot: ClientSnapshot
    let message: String
}

struct ProfileUpdatePayload {
    let snapshot: ClientSnapshot
    let message: String
}

final class ZeroAPIClient {
    static let shared = ZeroAPIClient()
    static let clientVersion = "1.0"
    static let serverBaseURL = "https://zero-core-3vcv.onrender.com"

    private let session: URLSession = {
        let cfg = URLSessionConfiguration.ephemeral
        cfg.timeoutIntervalForRequest = 35
        cfg.timeoutIntervalForResource = 45
        cfg.requestCachePolicy = .reloadIgnoringLocalCacheData
        cfg.urlCache = nil
        cfg.tlsMinimumSupportedProtocolVersion = .TLSv12
        return URLSession(configuration: cfg)
    }()

    private init() {}

    func request(
        method: String,
        path: String,
        body: [String: Any]? = nil,
        attachToken: Bool = false,
        timeout: TimeInterval = 25
    ) async -> ZeroRawResponse {
        guard let url = URL(string: Self.serverBaseURL + path) else {
            return ZeroRawResponse(statusCode: 0, json: [:], detail: "invalid_url", latencyMs: 0)
        }

        var req = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: timeout)
        req.httpMethod = method.uppercased()
        req.setValue("ZERO-Apex-iOS/\(Self.clientVersion)", forHTTPHeaderField: "User-Agent")
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        req.setValue("no-cache", forHTTPHeaderField: "Cache-Control")
        req.setValue(ZeroKeychain.stableIdentifier(), forHTTPHeaderField: "X-Zero-Hwid")

        if attachToken, let tok = ZeroKeychain.readSessionToken() {
            req.setValue(tok, forHTTPHeaderField: "X-Zero-Client-Token")
        }

        if let body = body {
            req.setValue("application/json; charset=utf-8", forHTTPHeaderField: "Content-Type")
            req.httpBody = try? JSONSerialization.data(withJSONObject: body)
        }

        let start = CFAbsoluteTimeGetCurrent()
        do {
            let (data, response) = try await session.data(for: req)
            let ms = max(1, Int((CFAbsoluteTimeGetCurrent() - start) * 1000.0))
            let http = response as? HTTPURLResponse
            let code = http?.statusCode ?? 0
            let parsed = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] ?? [:]
            let detail = (parsed["detail"] as? String) ?? (parsed["msg"] as? String) ?? ""
            return ZeroRawResponse(statusCode: code, json: parsed, detail: detail, latencyMs: ms)
        } catch {
            let ms = max(1, Int((CFAbsoluteTimeGetCurrent() - start) * 1000.0))
            return ZeroRawResponse(statusCode: 0, json: [:], detail: error.localizedDescription, latencyMs: ms)
        }
    }

    func register(username: String, password: String, phone: String, email: String) async -> Result<AuthSuccessPayload, ZeroAPIError> {
        let res = await request(
            method: "POST",
            path: "/client/auth/register",
            body: [
                "username": username,
                "password": password,
                "phone": phone,
                "email": email
            ],
            attachToken: false,
            timeout: 30
        )
        return parseAuthResult(res)
    }

    func login(username: String, password: String) async -> Result<AuthSuccessPayload, ZeroAPIError> {
        let res = await request(
            method: "POST",
            path: "/client/auth/login",
            body: [
                "username": username,
                "password": password
            ],
            attachToken: false,
            timeout: 30
        )
        return parseAuthResult(res)
    }

    func fetchMe() async -> Result<ClientSnapshot, ZeroAPIError> {
        let res = await request(method: "GET", path: "/client/me", attachToken: true, timeout: 25)
        guard res.statusCode == 200, (res.json["ok"] as? Bool) == true else {
            return .failure(mapError(res, isAuthEndpoint: false))
        }
        return .success(parseSnapshot(res.json, latencyMs: res.latencyMs))
    }

    func updateProfile(field: String, value: String, currentPassword: String = "") async -> Result<ProfileUpdatePayload, ZeroAPIError> {
        let res = await request(
            method: "PATCH",
            path: "/client/profile",
            body: [
                "field": field,
                "value": value,
                "current_password": currentPassword
            ],
            attachToken: true,
            timeout: 25
        )
        guard res.statusCode == 200, (res.json["ok"] as? Bool) == true else {
            return .failure(mapError(res, isAuthEndpoint: false))
        }
        let snap = parseSnapshot(res.json, latencyMs: res.latencyMs)
        let msg = (res.json["msg"] as? String) ?? "Đã cập nhật hồ sơ"
        return .success(ProfileUpdatePayload(snapshot: snap, message: msg))
    }

    func logout() async {
        _ = await request(method: "POST", path: "/client/auth/logout", attachToken: true, timeout: 10)
        ZeroKeychain.clearSessionToken()
    }

    private func parseAuthResult(_ res: ZeroRawResponse) -> Result<AuthSuccessPayload, ZeroAPIError> {
        guard res.statusCode == 200,
              (res.json["ok"] as? Bool) == true,
              let tok = res.json["session_token"] as? String,
              !tok.isEmpty else {
            return .failure(mapError(res, isAuthEndpoint: true))
        }
        let snap = parseSnapshot(res.json, latencyMs: res.latencyMs)
        let msg = (res.json["msg"] as? String) ?? "Đăng nhập thành công"
        return .success(AuthSuccessPayload(sessionToken: tok, snapshot: snap, message: msg))
    }

    private func parseSnapshot(_ json: [String: Any], latencyMs: Int) -> ClientSnapshot {
        let profDict = (json["profile"] as? [String: Any]) ?? [:]
        let profile = ClientProfile.from(dict: profDict)
        let services = ServicePlatform.parseList(json["services"])
        let notice = ServerNotice.from(dict: json["notice"] as? [String: Any])
        let ver = (json["server_ver"] as? String) ?? Self.clientVersion
        return ClientSnapshot(
            profile: profile,
            services: services,
            notice: notice,
            serverVersion: ver,
            latencyMs: latencyMs
        )
    }

    /// Chuẩn hóa thông báo lỗi kiểu "nói lái" — giấu hoàn toàn chi tiết kỹ thuật (401/403/HWID/VPN/HMAC)
    func opaqueError(code: Int, rawDetail: String) -> String {
        let low = rawDetail.lowercased()
        if code == 429 || low.contains("rate") || low.contains("nhanh") {
            return "Thao tác quá nhanh, thử lại sau"
        }
        if low.contains("vpn") || low.contains("proxy") || [0, 502, 503, 504].contains(code) {
            return "Kết nối không ổn định"
        }
        if low.contains("hwid") || low.contains("device") || low.contains("ban") {
            return "Phiên không hợp lệ"
        }
        if low.contains("hmac") || low.contains("nonce") || low.contains("replay") {
            return "Lỗi đồng bộ dữ liệu"
        }
        if code == 401 || code == 403 || low.contains("tamper") {
            return "Phiên không hợp lệ"
        }
        return "Kết nối không ổn định"
    }

    private func mapError(_ res: ZeroRawResponse, isAuthEndpoint: Bool) -> ZeroAPIError {
        let d = res.detail.trimmingCharacters(in: .whitespacesAndNewlines)

        if res.statusCode == 503 {
            let msg = d.isEmpty ? "Hệ thống đang bảo trì, thử lại sau" : d
            return ZeroAPIError(message: msg, sessionExpired: false, isMaintenance: true)
        }
        if res.statusCode == 404 {
            return ZeroAPIError(message: "Máy chủ chưa cập nhật cổng mới", sessionExpired: false, isMaintenance: false)
        }
        if res.statusCode == 400 || res.statusCode == 409 {
            return ZeroAPIError(message: d.isEmpty ? "Thông tin chưa hợp lệ" : d, sessionExpired: false, isMaintenance: false)
        }
        if isAuthEndpoint && res.statusCode == 401 {
            let safe = d.isEmpty ? "Sai tài khoản hoặc mật khẩu" : d
            return ZeroAPIError(message: safe, sessionExpired: false, isMaintenance: false)
        }
        if isAuthEndpoint && res.statusCode == 403 && d.contains("đăng ký") {
            return ZeroAPIError(message: d, sessionExpired: false, isMaintenance: false)
        }
        if !isAuthEndpoint && (res.statusCode == 401 || res.statusCode == 403) {
            return ZeroAPIError(message: "Phiên không hợp lệ", sessionExpired: true, isMaintenance: false)
        }
        return ZeroAPIError(message: opaqueError(code: res.statusCode, rawDetail: d), sessionExpired: false, isMaintenance: false)
    }
}

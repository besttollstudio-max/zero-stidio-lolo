import Foundation

struct ClientProfile: Equatable {
    var username: String
    var displayName: String
    var phone: String
    var email: String
    var balance: Int
    var totalTopup: Int
    var ordersRunning: Int
    var ordersTotal: Int
    var joinedAt: String

    static let empty = ClientProfile(
        username: "",
        displayName: "",
        phone: "",
        email: "",
        balance: 0,
        totalTopup: 0,
        ordersRunning: 0,
        ordersTotal: 0,
        joinedAt: ""
    )

    static func from(dict: [String: Any]) -> ClientProfile {
        ClientProfile(
            username: (dict["username"] as? String) ?? "",
            displayName: (dict["display_name"] as? String) ?? "",
            phone: (dict["phone"] as? String) ?? "",
            email: (dict["email"] as? String) ?? "",
            balance: Self.intVal(dict["balance"]),
            totalTopup: Self.intVal(dict["total_topup"]),
            ordersRunning: Self.intVal(dict["orders_running"]),
            ordersTotal: Self.intVal(dict["orders_total"]),
            joinedAt: (dict["joined_at"] as? String) ?? ""
        )
    }

    private static func intVal(_ any: Any?) -> Int {
        if let v = any as? Int { return v }
        if let v = any as? Double { return Int(v) }
        if let s = any as? String, let v = Int(s) { return v }
        return 0
    }
}

struct ServiceItem: Identifiable, Equatable {
    let id: String
    let name: String
    let enabled: Bool
}

struct ServicePlatform: Identifiable, Equatable {
    let id: String
    let name: String
    let enabled: Bool
    let items: [ServiceItem]

    static func parseList(_ raw: Any?) -> [ServicePlatform] {
        guard let arr = raw as? [[String: Any]], !arr.isEmpty else {
            return DefaultCatalog.services
        }
        return arr.compactMap { dict in
            guard let id = dict["id"] as? String, let name = dict["name"] as? String else {
                return nil
            }
            let enabled = (dict["enabled"] as? Bool) ?? true
            let rawItems = (dict["items"] as? [[String: Any]]) ?? []
            let parsedItems: [ServiceItem] = rawItems.compactMap { it in
                guard let iid = it["id"] as? String, let iname = it["name"] as? String else {
                    return nil
                }
                return ServiceItem(id: iid, name: iname, enabled: (it["enabled"] as? Bool) ?? true)
            }
            return ServicePlatform(id: id, name: name, enabled: enabled, items: parsedItems)
        }
    }
}

struct ServerNotice: Equatable {
    let enabled: Bool
    let level: String
    let text: String

    static func from(dict: [String: Any]?) -> ServerNotice? {
        guard let dict = dict else { return nil }
        let enabled = (dict["enabled"] as? Bool) ?? false
        let text = ((dict["text"] as? String) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard enabled, !text.isEmpty else { return nil }
        let level = (dict["level"] as? String) ?? "Thông tin"
        return ServerNotice(enabled: true, level: level, text: text)
    }
}

struct ClientSnapshot: Equatable {
    let profile: ClientProfile
    let services: [ServicePlatform]
    let notice: ServerNotice?
    let serverVersion: String
    let latencyMs: Int?
}

enum ZeroToastKind: Equatable {
    case ok
    case info
    case error
}

struct ZeroToast: Equatable {
    let message: String
    let kind: ZeroToastKind
}

enum ZeroMoney {
    private static let formatter: NumberFormatter = {
        let nf = NumberFormatter()
        nf.numberStyle = .decimal
        nf.groupingSeparator = ","
        return nf
    }()

    static func format(_ amount: Int, compact: Bool = false) -> String {
        let val = max(0, amount)
        if compact {
            if val >= 1_000_000 {
                return trimTrailingZero(Double(val) / 1_000_000.0) + "Mđ"
            }
            if val >= 10_000 {
                return trimTrailingZero(Double(val) / 1_000.0) + "Kđ"
            }
        }
        if val >= 10_000_000 {
            return trimTrailingZero(Double(val) / 1_000_000.0) + "Mđ"
        }
        let formatted = formatter.string(from: NSNumber(value: val)) ?? "\(val)"
        return "\(formatted)đ"
    }

    private static func trimTrailingZero(_ num: Double) -> String {
        var s = String(format: "%.1f", num)
        if s.hasSuffix(".0") {
            s.removeLast(2)
        }
        return s
    }
}

enum DefaultCatalog {
    static let services: [ServicePlatform] = [
        ServicePlatform(id: "facebook", name: "Facebook", enabled: true, items: [
            ServiceItem(id: "fb_like_post", name: "Tăng Like Bài Viết", enabled: true),
            ServiceItem(id: "fb_follow_profile", name: "Tăng Follow Cá Nhân", enabled: true),
            ServiceItem(id: "fb_like_page", name: "Tăng Like Fanpage", enabled: true),
            ServiceItem(id: "fb_comment", name: "Tăng Bình Luận", enabled: true),
            ServiceItem(id: "fb_share", name: "Tăng Chia Sẻ Bài", enabled: true),
            ServiceItem(id: "fb_live_eye", name: "Tăng Mắt Livestream", enabled: true),
            ServiceItem(id: "fb_view_video", name: "Tăng View Video / Reel", enabled: true),
            ServiceItem(id: "fb_member_group", name: "Tăng Thành Viên Nhóm", enabled: true),
            ServiceItem(id: "fb_like_cmt", name: "Tăng Like Bình Luận", enabled: true),
            ServiceItem(id: "fb_vip_like", name: "Gói VIP Like Tháng", enabled: true)
        ]),
        ServicePlatform(id: "tiktok", name: "TikTok", enabled: true, items: [
            ServiceItem(id: "tt_follow", name: "Tăng Follow Kênh", enabled: true),
            ServiceItem(id: "tt_like", name: "Tăng Tim Video", enabled: true),
            ServiceItem(id: "tt_view", name: "Tăng View Video", enabled: true),
            ServiceItem(id: "tt_comment", name: "Tăng Bình Luận", enabled: true),
            ServiceItem(id: "tt_share", name: "Tăng Chia Sẻ Video", enabled: true),
            ServiceItem(id: "tt_save", name: "Tăng Lưu Video", enabled: true),
            ServiceItem(id: "tt_live_eye", name: "Tăng Mắt Livestream", enabled: true),
            ServiceItem(id: "tt_live_pk", name: "Tăng Điểm PK Live", enabled: true)
        ]),
        ServicePlatform(id: "instagram", name: "Instagram", enabled: true, items: [
            ServiceItem(id: "ig_follow", name: "Tăng Follow Kênh", enabled: true),
            ServiceItem(id: "ig_like", name: "Tăng Tim Bài Viết", enabled: true),
            ServiceItem(id: "ig_view_reel", name: "Tăng View Reels", enabled: true),
            ServiceItem(id: "ig_comment", name: "Tăng Bình Luận", enabled: true),
            ServiceItem(id: "ig_view_story", name: "Tăng View Story", enabled: true),
            ServiceItem(id: "ig_save", name: "Tăng Lưu Bài Viết", enabled: true),
            ServiceItem(id: "ig_live_eye", name: "Tăng Mắt Livestream", enabled: true)
        ]),
        ServicePlatform(id: "youtube", name: "YouTube", enabled: true, items: [
            ServiceItem(id: "yt_sub", name: "Tăng Sub Kênh", enabled: true),
            ServiceItem(id: "yt_view", name: "Tăng View Video", enabled: true),
            ServiceItem(id: "yt_watch_time", name: "Tăng Giờ Xem 4000h", enabled: true),
            ServiceItem(id: "yt_like", name: "Tăng Like Video", enabled: true),
            ServiceItem(id: "yt_comment", name: "Tăng Bình Luận", enabled: true),
            ServiceItem(id: "yt_view_short", name: "Tăng View Shorts", enabled: true),
            ServiceItem(id: "yt_live_eye", name: "Tăng Mắt Livestream", enabled: true)
        ]),
        ServicePlatform(id: "telegram", name: "Telegram", enabled: true, items: [
            ServiceItem(id: "tg_member", name: "Tăng Thành Viên Kênh", enabled: true),
            ServiceItem(id: "tg_view", name: "Tăng View Bài Viết", enabled: true),
            ServiceItem(id: "tg_reaction", name: "Tăng Cảm Xúc Bài", enabled: true),
            ServiceItem(id: "tg_bot_start", name: "Tăng Lượt Start Bot", enabled: true),
            ServiceItem(id: "tg_poll", name: "Tăng Bình Chọn Poll", enabled: true),
            ServiceItem(id: "tg_share", name: "Tăng Chia Sẻ Bài", enabled: true),
            ServiceItem(id: "tg_boost", name: "Tăng Boost Kênh", enabled: true)
        ]),
        ServicePlatform(id: "threads", name: "Threads", enabled: true, items: [
            ServiceItem(id: "th_follow", name: "Tăng Follow Kênh", enabled: true),
            ServiceItem(id: "th_like", name: "Tăng Tim Bài Viết", enabled: true),
            ServiceItem(id: "th_comment", name: "Tăng Bình Luận", enabled: true),
            ServiceItem(id: "th_repost", name: "Tăng Đăng Lại Bài", enabled: true),
            ServiceItem(id: "th_share", name: "Tăng Chia Sẻ Bài", enabled: true)
        ]),
        ServicePlatform(id: "x", name: "X (Twitter)", enabled: true, items: [
            ServiceItem(id: "x_follow", name: "Tăng Follow Kênh", enabled: true),
            ServiceItem(id: "x_like", name: "Tăng Tim Bài Viết", enabled: true),
            ServiceItem(id: "x_view", name: "Tăng View Bài Viết", enabled: true),
            ServiceItem(id: "x_repost", name: "Tăng Retweet / Repost", enabled: true),
            ServiceItem(id: "x_comment", name: "Tăng Bình Luận", enabled: true),
            ServiceItem(id: "x_poll", name: "Tăng Bình Chọn Poll", enabled: true)
        ]),
        ServicePlatform(id: "shopee", name: "Shopee", enabled: true, items: [
            ServiceItem(id: "sp_follow", name: "Tăng Follow Shop", enabled: true),
            ServiceItem(id: "sp_like_prod", name: "Tăng Tim Sản Phẩm", enabled: true),
            ServiceItem(id: "sp_live_eye", name: "Tăng Mắt Livestream", enabled: true),
            ServiceItem(id: "sp_live_like", name: "Tăng Tim Livestream", enabled: true),
            ServiceItem(id: "sp_cart", name: "Tăng Thêm Giỏ Hàng", enabled: true),
            ServiceItem(id: "sp_video_view", name: "Tăng View Shopee Video", enabled: true)
        ]),
        ServicePlatform(id: "discord", name: "Discord", enabled: true, items: [
            ServiceItem(id: "dc_mem_off", name: "Tăng Member Offline", enabled: true),
            ServiceItem(id: "dc_mem_onl", name: "Tăng Member Online", enabled: true),
            ServiceItem(id: "dc_boost", name: "Tăng Boost Server", enabled: true),
            ServiceItem(id: "dc_reaction", name: "Tăng Cảm Xúc Tin Nhắn", enabled: true),
            ServiceItem(id: "dc_friend", name: "Tăng Lời Mời Kết Bạn", enabled: true)
        ])
    ]
}

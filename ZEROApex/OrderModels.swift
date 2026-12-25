import Foundation

enum OrderExtraKind: Equatable {
    case none
    case cycle(label: String, options: [String], priceMults: [Double]?)
    case text(label: String, placeholder: String)
}

struct ServiceMeta: Equatable {
    let targetPlaceholder: String
    let unit: String
    let unitPrice: Int
    let defaultDelay: Int
    let minQty: Int
    let maxQty: Int
    let defaultQty: Int
    let step: Int
    let extra: OrderExtraKind
    let actionWord: String

    func multiplier(for extraIndex: Int) -> Double {
        guard case .cycle(_, _, let mults) = extra, let mults = mults, !mults.isEmpty else {
            return 1.0
        }
        let safeIdx = max(0, min(mults.count - 1, extraIndex))
        return mults[safeIdx]
    }

    func totalPrice(qty: Int, extraIndex: Int) -> Int {
        let q = max(0, qty)
        return Int((Double(q * unitPrice) * multiplier(for: extraIndex)).rounded())
    }
}

enum ServiceMetaCatalog {
    static let actorPool: [String] = [
        "@Hà Phương", "@Tấn Vũ", "@Minh Anh", "@Quốc Bảo",
        "@Ngọc Hân", "@Gia Huy", "@Thảo Vy", "@Tuấn Kiệt",
        "@Khánh Linh", "@Đức Anh", "@Bảo Ngọc", "@Hoàng Nam",
        "@Thanh Trúc", "@Anh Quân", "@Phương Nhi", "@Hải Đăng",
        "@Lan Anh", "@Thành Đạt", "@Mỹ Duyên", "@Nhật Minh",
        "@Trà My", "@Trung Hiếu", "@Yến Nhi", "@Văn Khải"
    ]

    static let fbReactions: [String] = ["Like", "Tim", "Thương", "Haha", "Wow"]

    // Chuẩn khớp 100% FB_SERVICE_META từ zero_apex.py + mở rộng đầy đủ 8 nền tảng còn lại
    static let byItemId: [String: ServiceMeta] = [
        // MARK: - Facebook (10 gói)
        "fb_like_post": ServiceMeta(
            targetPlaceholder: "Link bài viết / ID bài...",
            unit: "like", unitPrice: 35, defaultDelay: 5,
            minQty: 50, maxQty: 50_000, defaultQty: 100, step: 50,
            extra: .cycle(label: "Cảm xúc", options: ["Like", "Tim", "Thương", "Haha", "Wow", "Ngẫu nhiên"], priceMults: nil),
            actionWord: "Like"
        ),
        "fb_follow_profile": ServiceMeta(
            targetPlaceholder: "Link trang cá nhân / UID...",
            unit: "sub", unitPrice: 45, defaultDelay: 5,
            minQty: 100, maxQty: 100_000, defaultQty: 200, step: 100,
            extra: .none,
            actionWord: "Sub"
        ),
        "fb_like_page": ServiceMeta(
            targetPlaceholder: "Link Fanpage / ID Page...",
            unit: "like", unitPrice: 50, defaultDelay: 5,
            minQty: 100, maxQty: 100_000, defaultQty: 200, step: 100,
            extra: .none,
            actionWord: "Like"
        ),
        "fb_comment": ServiceMeta(
            targetPlaceholder: "Link bài viết cần bình luận...",
            unit: "cmt", unitPrice: 250, defaultDelay: 10,
            minQty: 10, maxQty: 5_000, defaultQty: 20, step: 10,
            extra: .text(label: "Nội dung", placeholder: "Mỗi câu cách nhau dấu | ..."),
            actionWord: "Cmt"
        ),
        "fb_share": ServiceMeta(
            targetPlaceholder: "Link bài viết cần chia sẻ...",
            unit: "share", unitPrice: 40, defaultDelay: 5,
            minQty: 50, maxQty: 20_000, defaultQty: 100, step: 50,
            extra: .none,
            actionWord: "Share"
        ),
        "fb_live_eye": ServiceMeta(
            targetPlaceholder: "Link Livestream Facebook...",
            unit: "mắt", unitPrice: 120, defaultDelay: 3,
            minQty: 50, maxQty: 10_000, defaultQty: 100, step: 50,
            extra: .cycle(label: "Giữ mắt", options: ["30 phút", "60 phút", "90 phút", "120 phút"], priceMults: [1.0, 2.0, 3.0, 4.0]),
            actionWord: "Mắt"
        ),
        "fb_view_video": ServiceMeta(
            targetPlaceholder: "Link Video / Facebook Reel...",
            unit: "view", unitPrice: 8, defaultDelay: 3,
            minQty: 500, maxQty: 500_000, defaultQty: 1_000, step: 500,
            extra: .none,
            actionWord: "View"
        ),
        "fb_member_group": ServiceMeta(
            targetPlaceholder: "Link Nhóm Facebook / ID...",
            unit: "tv", unitPrice: 60, defaultDelay: 5,
            minQty: 100, maxQty: 50_000, defaultQty: 200, step: 100,
            extra: .none,
            actionWord: "TV"
        ),
        "fb_like_cmt": ServiceMeta(
            targetPlaceholder: "Link bình luận / ID cmt...",
            unit: "like", unitPrice: 40, defaultDelay: 5,
            minQty: 50, maxQty: 10_000, defaultQty: 100, step: 50,
            extra: .cycle(label: "Cảm xúc", options: ["Like", "Tim", "Thương", "Haha", "Wow"], priceMults: nil),
            actionWord: "Like"
        ),
        "fb_vip_like": ServiceMeta(
            targetPlaceholder: "Link trang cá nhân / Fanpage...",
            unit: "like/bài", unitPrice: 650, defaultDelay: 5,
            minQty: 50, maxQty: 5_000, defaultQty: 100, step: 50,
            extra: .cycle(label: "Thời hạn", options: ["7 ngày", "15 ngày", "30 ngày"], priceMults: [1.0, 2.0, 3.5]),
            actionWord: "Like"
        ),

        // MARK: - TikTok (8 gói)
        "tt_follow": ServiceMeta(
            targetPlaceholder: "Link kênh TikTok / @id...",
            unit: "sub", unitPrice: 55, defaultDelay: 5,
            minQty: 100, maxQty: 100_000, defaultQty: 200, step: 100,
            extra: .none, actionWord: "Sub"
        ),
        "tt_like": ServiceMeta(
            targetPlaceholder: "Link video TikTok...",
            unit: "tim", unitPrice: 28, defaultDelay: 4,
            minQty: 50, maxQty: 100_000, defaultQty: 100, step: 50,
            extra: .none, actionWord: "Tim"
        ),
        "tt_view": ServiceMeta(
            targetPlaceholder: "Link video TikTok...",
            unit: "view", unitPrice: 5, defaultDelay: 2,
            minQty: 500, maxQty: 1_000_000, defaultQty: 1_000, step: 500,
            extra: .none, actionWord: "View"
        ),
        "tt_comment": ServiceMeta(
            targetPlaceholder: "Link video TikTok cần cmt...",
            unit: "cmt", unitPrice: 220, defaultDelay: 8,
            minQty: 10, maxQty: 5_000, defaultQty: 20, step: 10,
            extra: .text(label: "Nội dung", placeholder: "Mỗi câu cách nhau dấu | ..."),
            actionWord: "Cmt"
        ),
        "tt_share": ServiceMeta(
            targetPlaceholder: "Link video TikTok...",
            unit: "share", unitPrice: 22, defaultDelay: 4,
            minQty: 50, maxQty: 50_000, defaultQty: 100, step: 50,
            extra: .none, actionWord: "Share"
        ),
        "tt_save": ServiceMeta(
            targetPlaceholder: "Link video TikTok...",
            unit: "lưu", unitPrice: 25, defaultDelay: 4,
            minQty: 50, maxQty: 50_000, defaultQty: 100, step: 50,
            extra: .none, actionWord: "Save"
        ),
        "tt_live_eye": ServiceMeta(
            targetPlaceholder: "Link Live TikTok...",
            unit: "mắt", unitPrice: 110, defaultDelay: 3,
            minQty: 50, maxQty: 10_000, defaultQty: 100, step: 50,
            extra: .cycle(label: "Giữ mắt", options: ["30 phút", "60 phút", "90 phút", "120 phút"], priceMults: [1.0, 2.0, 3.0, 4.0]),
            actionWord: "Mắt"
        ),
        "tt_live_pk": ServiceMeta(
            targetPlaceholder: "Link Live PK TikTok...",
            unit: "điểm", unitPrice: 95, defaultDelay: 3,
            minQty: 50, maxQty: 20_000, defaultQty: 100, step: 50,
            extra: .none, actionWord: "PK"
        ),

        // MARK: - Instagram (7 gói)
        "ig_follow": ServiceMeta(
            targetPlaceholder: "Link Instagram / @username...",
            unit: "sub", unitPrice: 60, defaultDelay: 5,
            minQty: 100, maxQty: 100_000, defaultQty: 200, step: 100,
            extra: .none, actionWord: "Sub"
        ),
        "ig_like": ServiceMeta(
            targetPlaceholder: "Link bài viết Instagram...",
            unit: "tim", unitPrice: 32, defaultDelay: 4,
            minQty: 50, maxQty: 50_000, defaultQty: 100, step: 50,
            extra: .none, actionWord: "Tim"
        ),
        "ig_view_reel": ServiceMeta(
            targetPlaceholder: "Link Instagram Reels...",
            unit: "view", unitPrice: 10, defaultDelay: 3,
            minQty: 500, maxQty: 500_000, defaultQty: 1_000, step: 500,
            extra: .none, actionWord: "View"
        ),
        "ig_comment": ServiceMeta(
            targetPlaceholder: "Link bài viết Instagram...",
            unit: "cmt", unitPrice: 240, defaultDelay: 8,
            minQty: 10, maxQty: 3_000, defaultQty: 20, step: 10,
            extra: .text(label: "Nội dung", placeholder: "Mỗi câu cách nhau dấu | ..."),
            actionWord: "Cmt"
        ),
        "ig_view_story": ServiceMeta(
            targetPlaceholder: "Link Story / @username...",
            unit: "view", unitPrice: 15, defaultDelay: 3,
            minQty: 100, maxQty: 100_000, defaultQty: 200, step: 100,
            extra: .none, actionWord: "Story"
        ),
        "ig_save": ServiceMeta(
            targetPlaceholder: "Link bài viết Instagram...",
            unit: "lưu", unitPrice: 30, defaultDelay: 4,
            minQty: 50, maxQty: 50_000, defaultQty: 100, step: 50,
            extra: .none, actionWord: "Save"
        ),
        "ig_live_eye": ServiceMeta(
            targetPlaceholder: "Link Live Instagram...",
            unit: "mắt", unitPrice: 130, defaultDelay: 3,
            minQty: 50, maxQty: 10_000, defaultQty: 100, step: 50,
            extra: .cycle(label: "Giữ mắt", options: ["30 phút", "60 phút", "90 phút"], priceMults: [1.0, 2.0, 3.0]),
            actionWord: "Mắt"
        ),

        // MARK: - YouTube (7 gói)
        "yt_sub": ServiceMeta(
            targetPlaceholder: "Link kênh YouTube...",
            unit: "sub", unitPrice: 180, defaultDelay: 6,
            minQty: 50, maxQty: 50_000, defaultQty: 100, step: 50,
            extra: .none, actionWord: "Sub"
        ),
        "yt_view": ServiceMeta(
            targetPlaceholder: "Link video YouTube...",
            unit: "view", unitPrice: 24, defaultDelay: 4,
            minQty: 200, maxQty: 500_000, defaultQty: 500, step: 100,
            extra: .none, actionWord: "View"
        ),
        "yt_watch_time": ServiceMeta(
            targetPlaceholder: "Link video dài ≥ 15 phút...",
            unit: "giờ", unitPrice: 950, defaultDelay: 8,
            minQty: 50, maxQty: 4_000, defaultQty: 100, step: 50,
            extra: .none, actionWord: "Giờ"
        ),
        "yt_like": ServiceMeta(
            targetPlaceholder: "Link video YouTube...",
            unit: "like", unitPrice: 45, defaultDelay: 4,
            minQty: 50, maxQty: 50_000, defaultQty: 100, step: 50,
            extra: .none, actionWord: "Like"
        ),
        "yt_comment": ServiceMeta(
            targetPlaceholder: "Link video YouTube...",
            unit: "cmt", unitPrice: 280, defaultDelay: 10,
            minQty: 10, maxQty: 2_000, defaultQty: 20, step: 10,
            extra: .text(label: "Nội dung", placeholder: "Mỗi câu cách nhau dấu | ..."),
            actionWord: "Cmt"
        ),
        "yt_view_short": ServiceMeta(
            targetPlaceholder: "Link YouTube Shorts...",
            unit: "view", unitPrice: 14, defaultDelay: 3,
            minQty: 500, maxQty: 500_000, defaultQty: 1_000, step: 500,
            extra: .none, actionWord: "Short"
        ),
        "yt_live_eye": ServiceMeta(
            targetPlaceholder: "Link Livestream YouTube...",
            unit: "mắt", unitPrice: 140, defaultDelay: 3,
            minQty: 50, maxQty: 10_000, defaultQty: 100, step: 50,
            extra: .cycle(label: "Giữ mắt", options: ["30 phút", "60 phút", "120 phút"], priceMults: [1.0, 2.0, 4.0]),
            actionWord: "Mắt"
        ),

        // MARK: - Telegram (7 gói)
        "tg_member": ServiceMeta(
            targetPlaceholder: "Link kênh / nhóm t.me/...",
            unit: "tv", unitPrice: 38, defaultDelay: 4,
            minQty: 100, maxQty: 100_000, defaultQty: 200, step: 100,
            extra: .none, actionWord: "Mem"
        ),
        "tg_view": ServiceMeta(
            targetPlaceholder: "Link bài viết t.me/...",
            unit: "view", unitPrice: 6, defaultDelay: 2,
            minQty: 500, maxQty: 500_000, defaultQty: 1_000, step: 500,
            extra: .none, actionWord: "View"
        ),
        "tg_reaction": ServiceMeta(
            targetPlaceholder: "Link bài viết t.me/...",
            unit: "react", unitPrice: 20, defaultDelay: 3,
            minQty: 50, maxQty: 50_000, defaultQty: 100, step: 50,
            extra: .cycle(label: "Cảm xúc", options: ["Tích cực", "Tim", "Lửa", "Vỗ tay", "Ngẫu nhiên"], priceMults: nil),
            actionWord: "React"
        ),
        "tg_bot_start": ServiceMeta(
            targetPlaceholder: "Link Bot Telegram t.me/...?start=",
            unit: "start", unitPrice: 45, defaultDelay: 4,
            minQty: 50, maxQty: 50_000, defaultQty: 100, step: 50,
            extra: .none, actionWord: "Start"
        ),
        "tg_poll": ServiceMeta(
            targetPlaceholder: "Link Poll t.me/...",
            unit: "vote", unitPrice: 35, defaultDelay: 4,
            minQty: 50, maxQty: 20_000, defaultQty: 100, step: 50,
            extra: .none, actionWord: "Vote"
        ),
        "tg_share": ServiceMeta(
            targetPlaceholder: "Link bài viết t.me/...",
            unit: "share", unitPrice: 18, defaultDelay: 3,
            minQty: 50, maxQty: 50_000, defaultQty: 100, step: 50,
            extra: .none, actionWord: "Share"
        ),
        "tg_boost": ServiceMeta(
            targetPlaceholder: "Link Boost kênh t.me/...",
            unit: "boost", unitPrice: 1_800, defaultDelay: 6,
            minQty: 5, maxQty: 500, defaultQty: 10, step: 5,
            extra: .none, actionWord: "Boost"
        ),

        // MARK: - Threads (5 gói)
        "th_follow": ServiceMeta(
            targetPlaceholder: "Link kênh Threads / @id...",
            unit: "sub", unitPrice: 55, defaultDelay: 5,
            minQty: 50, maxQty: 50_000, defaultQty: 100, step: 50,
            extra: .none, actionWord: "Sub"
        ),
        "th_like": ServiceMeta(
            targetPlaceholder: "Link bài viết Threads...",
            unit: "tim", unitPrice: 30, defaultDelay: 4,
            minQty: 50, maxQty: 50_000, defaultQty: 100, step: 50,
            extra: .none, actionWord: "Tim"
        ),
        "th_comment": ServiceMeta(
            targetPlaceholder: "Link bài viết Threads...",
            unit: "cmt", unitPrice: 230, defaultDelay: 8,
            minQty: 10, maxQty: 2_000, defaultQty: 20, step: 10,
            extra: .text(label: "Nội dung", placeholder: "Mỗi câu cách nhau dấu | ..."),
            actionWord: "Cmt"
        ),
        "th_repost": ServiceMeta(
            targetPlaceholder: "Link bài viết Threads...",
            unit: "repost", unitPrice: 38, defaultDelay: 4,
            minQty: 50, maxQty: 20_000, defaultQty: 100, step: 50,
            extra: .none, actionWord: "Repost"
        ),
        "th_share": ServiceMeta(
            targetPlaceholder: "Link bài viết Threads...",
            unit: "share", unitPrice: 28, defaultDelay: 4,
            minQty: 50, maxQty: 20_000, defaultQty: 100, step: 50,
            extra: .none, actionWord: "Share"
        ),

        // MARK: - X / Twitter (6 gói)
        "x_follow": ServiceMeta(
            targetPlaceholder: "Link trang X / @handle...",
            unit: "sub", unitPrice: 65, defaultDelay: 5,
            minQty: 50, maxQty: 50_000, defaultQty: 100, step: 50,
            extra: .none, actionWord: "Sub"
        ),
        "x_like": ServiceMeta(
            targetPlaceholder: "Link bài viết X (Twitter)...",
            unit: "tim", unitPrice: 35, defaultDelay: 4,
            minQty: 50, maxQty: 50_000, defaultQty: 100, step: 50,
            extra: .none, actionWord: "Tim"
        ),
        "x_view": ServiceMeta(
            targetPlaceholder: "Link bài viết X (Twitter)...",
            unit: "view", unitPrice: 6, defaultDelay: 2,
            minQty: 500, maxQty: 500_000, defaultQty: 1_000, step: 500,
            extra: .none, actionWord: "View"
        ),
        "x_repost": ServiceMeta(
            targetPlaceholder: "Link bài viết X (Twitter)...",
            unit: "rt", unitPrice: 45, defaultDelay: 4,
            minQty: 50, maxQty: 20_000, defaultQty: 100, step: 50,
            extra: .none, actionWord: "RT"
        ),
        "x_comment": ServiceMeta(
            targetPlaceholder: "Link bài viết X (Twitter)...",
            unit: "cmt", unitPrice: 260, defaultDelay: 8,
            minQty: 10, maxQty: 2_000, defaultQty: 20, step: 10,
            extra: .text(label: "Nội dung", placeholder: "Mỗi câu cách nhau dấu | ..."),
            actionWord: "Cmt"
        ),
        "x_poll": ServiceMeta(
            targetPlaceholder: "Link Poll X (Twitter)...",
            unit: "vote", unitPrice: 40, defaultDelay: 4,
            minQty: 50, maxQty: 20_000, defaultQty: 100, step: 50,
            extra: .none, actionWord: "Vote"
        ),

        // MARK: - Shopee (6 gói)
        "sp_follow": ServiceMeta(
            targetPlaceholder: "Link Shop Shopee...",
            unit: "sub", unitPrice: 50, defaultDelay: 5,
            minQty: 100, maxQty: 50_000, defaultQty: 200, step: 100,
            extra: .none, actionWord: "Sub"
        ),
        "sp_like_prod": ServiceMeta(
            targetPlaceholder: "Link sản phẩm Shopee...",
            unit: "tim", unitPrice: 35, defaultDelay: 4,
            minQty: 50, maxQty: 50_000, defaultQty: 100, step: 50,
            extra: .none, actionWord: "Tim"
        ),
        "sp_live_eye": ServiceMeta(
            targetPlaceholder: "Link Shopee Live...",
            unit: "mắt", unitPrice: 105, defaultDelay: 3,
            minQty: 50, maxQty: 10_000, defaultQty: 100, step: 50,
            extra: .cycle(label: "Giữ mắt", options: ["30 phút", "60 phút", "90 phút"], priceMults: [1.0, 2.0, 3.0]),
            actionWord: "Mắt"
        ),
        "sp_live_like": ServiceMeta(
            targetPlaceholder: "Link Shopee Live...",
            unit: "tim", unitPrice: 12, defaultDelay: 2,
            minQty: 500, maxQty: 200_000, defaultQty: 1_000, step: 500,
            extra: .none, actionWord: "Tim"
        ),
        "sp_cart": ServiceMeta(
            targetPlaceholder: "Link sản phẩm Shopee...",
            unit: "lượt", unitPrice: 75, defaultDelay: 5,
            minQty: 50, maxQty: 20_000, defaultQty: 100, step: 50,
            extra: .none, actionWord: "Cart"
        ),
        "sp_video_view": ServiceMeta(
            targetPlaceholder: "Link Shopee Video...",
            unit: "view", unitPrice: 9, defaultDelay: 3,
            minQty: 500, maxQty: 500_000, defaultQty: 1_000, step: 500,
            extra: .none, actionWord: "View"
        ),

        // MARK: - Discord (5 gói)
        "dc_mem_off": ServiceMeta(
            targetPlaceholder: "Link mời Server discord.gg/...",
            unit: "mem", unitPrice: 85, defaultDelay: 5,
            minQty: 50, maxQty: 20_000, defaultQty: 100, step: 50,
            extra: .none, actionWord: "Mem"
        ),
        "dc_mem_onl": ServiceMeta(
            targetPlaceholder: "Link mời Server discord.gg/...",
            unit: "mem", unitPrice: 165, defaultDelay: 5,
            minQty: 50, maxQty: 10_000, defaultQty: 100, step: 50,
            extra: .none, actionWord: "Online"
        ),
        "dc_boost": ServiceMeta(
            targetPlaceholder: "Link mời Server discord.gg/...",
            unit: "boost", unitPrice: 12_000, defaultDelay: 8,
            minQty: 2, maxQty: 100, defaultQty: 4, step: 2,
            extra: .cycle(label: "Thời hạn", options: ["1 tháng", "3 tháng"], priceMults: [1.0, 2.6]),
            actionWord: "Boost"
        ),
        "dc_reaction": ServiceMeta(
            targetPlaceholder: "Link tin nhắn Discord...",
            unit: "react", unitPrice: 45, defaultDelay: 4,
            minQty: 20, maxQty: 5_000, defaultQty: 50, step: 10,
            extra: .none, actionWord: "React"
        ),
        "dc_friend": ServiceMeta(
            targetPlaceholder: "Username Discord...",
            unit: "kb", unitPrice: 70, defaultDelay: 5,
            minQty: 20, maxQty: 5_000, defaultQty: 50, step: 10,
            extra: .none, actionWord: "Friend"
        )
    ]

    static func meta(for itemId: String) -> ServiceMeta {
        if let found = byItemId[itemId] {
            return found
        }
        return byItemId["fb_like_post"]!
    }

    static func orderPrefix(for platformId: String) -> String {
        switch platformId.lowercased() {
        case "facebook":  return "FB"
        case "tiktok":    return "TT"
        case "instagram": return "IG"
        case "youtube":   return "YT"
        case "telegram":  return "TG"
        case "threads":   return "TH"
        case "x":         return "XX"
        case "shopee":    return "SP"
        case "discord":   return "DC"
        default:          return "ZR"
        }
    }

    static func cleanTarget(_ raw: String) -> String {
        var s = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let prefixes = ["https://www.", "http://www.", "https://m.", "http://m.", "https://", "http://"]
        let lower = s.lowercased()
        for pref in prefixes {
            if lower.hasPrefix(pref) {
                s = String(s.dropFirst(pref.count))
                break
            }
        }
        if s.lowercased().hasPrefix("facebook.com/") {
            s = "fb.com/" + String(s.dropFirst("facebook.com/".count))
        }
        while s.hasSuffix("/") {
            s.removeLast()
        }
        return s
    }

    static func actionWord(itemId: String, extraDisplay: String) -> String {
        if itemId == "fb_like_post" || itemId == "fb_like_cmt" {
            let ex = extraDisplay.trimmingCharacters(in: .whitespacesAndNewlines)
            if ex.isEmpty || ex.lowercased().hasPrefix("ngẫu") {
                return fbReactions.randomElement() ?? "Like"
            }
            return ex
        }
        if itemId == "tg_reaction" {
            let ex = extraDisplay.trimmingCharacters(in: .whitespacesAndNewlines)
            if ex.isEmpty || ex.lowercased().hasPrefix("ngẫu") {
                return ["Tim", "Lửa", "Vỗ tay", "Like"].randomElement() ?? "React"
            }
            return ex
        }
        return meta(for: itemId).actionWord
    }
}

struct OrderFormState: Equatable {
    var platformId: String
    var platformName: String
    var itemId: String
    var itemName: String
    var target: String
    var delayText: String
    var extraIndex: Int
    var extraText: String
    var qtyText: String

    static let empty = OrderFormState(
        platformId: "facebook",
        platformName: "Facebook",
        itemId: "fb_like_post",
        itemName: "Tăng Like Bài Viết",
        target: "",
        delayText: "5",
        extraIndex: 0,
        extraText: "",
        qtyText: "100"
    )

    static func initial(platform: ServicePlatform, item: ServiceItem) -> OrderFormState {
        let m = ServiceMetaCatalog.meta(for: item.id)
        return OrderFormState(
            platformId: platform.id,
            platformName: platform.name,
            itemId: item.id,
            itemName: item.name,
            target: "",
            delayText: "\(m.defaultDelay)",
            extraIndex: 0,
            extraText: "",
            qtyText: "\(m.defaultQty)"
        )
    }

    var meta: ServiceMeta {
        ServiceMetaCatalog.meta(for: itemId)
    }

    var delayValue: Int? {
        let trimmed = delayText.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return 0 }
        return Int(trimmed)
    }

    var qtyValue: Int {
        Int(qtyText.trimmingCharacters(in: .whitespacesAndNewlines)) ?? 0
    }

    var totalPrice: Int {
        meta.totalPrice(qty: qtyValue, extraIndex: extraIndex)
    }

    var extraDisplay: String {
        switch meta.extra {
        case .none:
            return ""
        case .cycle(_, let options, _):
            guard !options.isEmpty else { return "" }
            let idx = max(0, min(options.count - 1, extraIndex))
            return options[idx]
        case .text:
            let parts = extraText
                .split(separator: "|")
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
            return "\(max(1, parts.count)) mẫu"
        }
    }
}

enum OrderState: String, Equatable {
    case queued = "QUEUED"
    case running = "RUNNING"
    case paused = "PAUSED"
    case done = "DONE"
    case canceled = "CANCELED"
}

struct OrderLogEntry: Identifiable, Equatable {
    let id: UUID
    let seq: Int
    let timestamp: String
    let actorName: String
    let actionText: String
    let isSuccess: Bool
    let createdAt: Date
}

struct ClientOrder: Identifiable, Equatable {
    let id: String
    let platformId: String
    let platformName: String
    let itemId: String
    let itemName: String
    let target: String
    let cleanTarget: String
    let extraDisplay: String
    let delaySec: Int
    var delayRem: Int
    var nextRunDate: Date?
    var pausedDelayRem: TimeInterval
    let qty: Int
    var done: Int
    var failCount: Int
    let price: Int
    let paidAmount: Int
    let isPreviewMode: Bool
    var state: OrderState
    let createdAt: Date
    var lastStepAt: Date
    var logs: [OrderLogEntry]
    var nextLogSeq: Int
    var lastLogPulseId: UUID

    var latestSeq: Int {
        logs.last?.seq ?? -1
    }

    var progress: Double {
        guard qty > 0 else { return 0 }
        return min(1.0, max(0.0, Double(done) / Double(qty)))
    }

    var percent: Int {
        guard qty > 0 else { return 0 }
        return min(100, max(0, (done * 100) / qty))
    }

    var isActive: Bool {
        state == .queued || state == .running || state == .paused
    }

    var isFinished: Bool {
        state == .done || state == .canceled
    }
}

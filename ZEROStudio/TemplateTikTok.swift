import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // O. TIKTOK LIVE 1-1 — 6 MÀN HÌNH + 3 BẢNG TRƯỢT (FULL-SCREEN FEED · RIGHT RAIL · LIVE · QUÀ!)
    // =========================================================================
    static func buildTikTokLiveApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addTikTokDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String, String)] = [
                ("house.fill", "Trang chủ", "tt_feed"),
                ("person.2.fill", "Bạn bè", "tt_discover"),
                ("plus", "", "tt_create"),
                ("bubble.right.fill", "Hộp thư", "tt_inbox"),
                ("person.fill", "Hồ sơ", "tt_profile")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                if idx == 2 {
                    p.frame(.miniBtnPrimary, x: midX - 3, y: dockY, w: 42, h: 28, accent: false, radius: 8, border: .none, surface: .flat, tap: .navigatePage, targetPage: it.2, pin: .bottom)
                    p.frame(.miniBtnPrimary, x: midX + 3, y: dockY, w: 42, h: 28, accent: true, radius: 8, border: .none, tap: .navigatePage, targetPage: it.2, pin: .bottom)
                    p.frame(.miniBtnPrimary, x: midX, y: dockY, w: 38, h: 28, accent: false, radius: 8, border: .none, surface: .shadow, tap: .navigatePage, targetPage: it.2, pin: .bottom)
                    p.icon("plus", x: midX, y: dockY, size: 17, tone: .onColor, tap: .navigatePage, targetPage: it.2, pin: .bottom)
                } else {
                    p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .onColor : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                    if idx == 3 && active != 3 {
                        p.badge("9", x: ix + 13, y: dockY - 14, w: 16, h: 16, style: .counterDot, tone: .red, pin: .bottom)
                    }
                    p.badge(it.1, x: ix, y: dockY + 13, w: step - 2, h: 14, style: .plainText, tone: active == idx ? .onColor : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                }
            }
        }

        // =====================================================================
        // 1. DÀNH CHO BẠN (FULL-BLEED DARK VIDEO STAGE + RIGHT ACTION RAIL 1-1!)
        // =====================================================================
        let pFeed = PageCraft(id: "tt_feed", name: "Dành Cho Bạn", builtHeight: ch, topBleed: false, bottomBleed: true)
        let stageH = max(720.0, ch + 180.0)
        pFeed.frame(.tallContainer, x: midX, y: stageH / 2.0 - 40.0, w: cw, h: stageH, radius: 0, border: .none, surface: .sunken)

        // Top Bar: LIVE | Đang Follow | Dành cho bạn | Tìm kiếm
        pFeed.icon("tv.fill", x: pad + 18, y: 28, size: 20, tone: .red, tap: .navigatePage, targetPage: "tt_live", pin: .top)
        pFeed.badge("Đang Follow", x: midX - 54, y: 28, w: 94, h: 22, style: .plainText, tone: .muted, altTone: .onColor, pin: .top, radio: "tt_top_tab", isDefault: false)
        pFeed.badge("Dành cho bạn", x: midX + 52, y: 28, w: 108, h: 22, style: .plainText, tone: .onColor, altTone: .muted, pin: .top, radio: "tt_top_tab", isDefault: true)
        pFeed.icon("magnifyingglass", x: cw - pad - 18, y: 28, size: 20, tone: .onColor, tap: .navigatePage, targetPage: "tt_discover", pin: .top)

        // Right Floating Action Rail (Avatar+Follow, Heart, Comment, Bookmark, Share, Spinning Disc)
        let railX = cw - pad - 24
        let ry = ch - 292.0
        pFeed.frame(.avatarStory, x: railX, y: ry - 86, w: 48, h: 48, tap: .navigatePage, targetPage: "tt_profile", pin: .bottom)
        pFeed.icon("plus.circle.fill", x: railX, y: ry - 60, size: 20, tone: .red, tap: .toggleState, altSymbol: "checkmark.circle.fill", altTone: .green, toast: "Đã Follow @zero.creator ✓", pin: .bottom)

        pFeed.icon("heart", x: railX, y: ry - 16, size: 30, tone: .onColor, tap: .toggleState, altSymbol: "heart.fill", altTone: .red, toast: "Đã thả tim ❤️", pin: .bottom)
        pFeed.badge("142.8K", x: railX, y: ry + 8, w: 54, h: 16, style: .plainText, tone: .onColor, pin: .bottom)

        pFeed.icon("bubble.left.fill", x: railX, y: ry + 42, size: 28, tone: .onColor, tap: .openSheet, targetPage: "tt_sh_comment", pin: .bottom)
        pFeed.badge("4.6K", x: railX, y: ry + 66, w: 54, h: 16, style: .plainText, tone: .onColor, tap: .openSheet, targetPage: "tt_sh_comment", pin: .bottom)

        pFeed.icon("bookmark", x: railX, y: ry + 100, size: 26, tone: .onColor, tap: .toggleState, altSymbol: "bookmark.fill", altTone: .amber, toast: "Đã lưu vào Yêu thích ⭐", pin: .bottom)
        pFeed.badge("21.3K", x: railX, y: ry + 122, w: 54, h: 16, style: .plainText, tone: .onColor, pin: .bottom)

        pFeed.icon("arrowshape.turn.up.right.fill", x: railX, y: ry + 154, size: 26, tone: .onColor, tap: .openSheet, targetPage: "tt_sh_share", pin: .bottom)
        pFeed.badge("9.8K", x: railX, y: ry + 176, w: 54, h: 16, style: .plainText, tone: .onColor, tap: .openSheet, targetPage: "tt_sh_share", pin: .bottom)

        pFeed.frame(.circleIcon, x: railX, y: ry + 214, w: 38, h: 38, accent: false, border: .bold, surface: .flat, tap: .showToast, toast: "Nhạc gốc · Midnight Synth", pin: .bottom)
        pFeed.icon("music.note", x: railX, y: ry + 214, size: 17, tone: .cyan, motion: .spin, pin: .bottom)

        // Bottom-Left Creator Caption + LIVE Pill + Sound Marquee
        let capY = ch - 118.0
        pFeed.badge("@zero.creator", x: pad + 62, y: capY - 46, w: 122, h: 22, style: .plainText, tone: .onColor, tap: .navigatePage, targetPage: "tt_profile", pin: .bottom)
        pFeed.icon("checkmark.seal.fill", x: pad + 132, y: capY - 46, size: 16, tone: .cyan, pin: .bottom)
        pFeed.badge("Đang phát LIVE · Vào xem", x: pad + 92, y: capY - 18, w: 178, h: 24, style: .solidPill, tone: .red, tap: .navigatePage, targetPage: "tt_live", pin: .bottom)
        pFeed.badge("Dựng app iOS 120Hz trên iPhone #zero", x: pad + 128, y: capY + 8, w: 252, h: 17, style: .plainText, tone: .onColor, pin: .bottom)
        pFeed.badge("Âm thanh gốc · ZERO Studio", x: pad + 106, y: capY + 34, w: 212, h: 24, style: .iconPill, tone: .onColor, symbol: "music.note", pin: .bottom)
        addTikTokDock(pFeed, active: 0)

        // =====================================================================
        // 2. PHÒNG TIKTOK LIVE (CHAT STREAM + TẶNG QUÀ + TIM BAY!)
        // =====================================================================
        let pLive = PageCraft(id: "tt_live", name: "Phòng LIVE", builtHeight: ch, topBleed: false, bottomBleed: true)
        pLive.frame(.tallContainer, x: midX, y: stageH / 2.0 - 40.0, w: cw, h: stageH, radius: 0, border: .none, surface: .sunken)

        pLive.frame(.singleRow, x: pad + 90, y: 28, w: 176, h: 38, radius: 19, tap: .navigatePage, targetPage: "tt_profile", pin: .top)
        pLive.badge("@zero.creator", x: pad + 66, y: 28, w: 102, h: 18, style: .plainText, tone: .onColor, pin: .top)
        pLive.badge("Follow", x: pad + 144, y: 28, w: 58, h: 24, style: .solidPill, tone: .red, tap: .toggleState, altText: "✓", altTone: .green, pin: .top)
        pLive.badge("16.4K LIVE", x: cw - pad - 86, y: 28, w: 88, h: 24, style: .dotPill, tone: .red, motion: .pulse, pin: .top)
        pLive.icon("xmark.circle.fill", x: cw - pad - 20, y: 28, size: 24, tone: .muted, tap: .goBack, pin: .top)

        pLive.badge("🏆 Top 1 · Khách VIP tặng Vương Miện 👑", x: pad + 132, y: ch - 206, w: 254, h: 26, style: .softPill, tone: .amber, pin: .bottom)
        pLive.badge("@linh: Giao diện giống thật 100%!", x: pad + 126, y: ch - 172, w: 244, h: 24, style: .softPill, tone: .onColor, pin: .bottom)
        pLive.badge("@nam: Xin bộ 405 nhãn động với!", x: pad + 122, y: ch - 140, w: 238, h: 24, style: .softPill, tone: .cyan, pin: .bottom)

        pLive.frame(.inputField, x: pad + (fullW - 112) / 2, y: ch - 84, w: fullW - 112, h: 40, radius: 20, pin: .bottom, placeholder: "Bình luận cùng phòng LIVE...")
        pLive.frame(.circleIcon, x: cw - pad - 76, y: ch - 84, w: 40, h: 40, accent: true, border: .none, tap: .openSheet, targetPage: "tt_sh_gift", pin: .bottom)
        pLive.icon("gift.fill", x: cw - pad - 76, y: ch - 84, size: 20, tone: .amber, tap: .openSheet, targetPage: "tt_sh_gift", pin: .bottom)
        pLive.icon("heart.fill", x: cw - pad - 24, y: ch - 84, size: 28, tone: .red, tap: .showPushBanner, targetPage: "tt_live", altText: "TikTok LIVE · Combo x10 Tim ❤️", altTone: .red, toast: "Chủ phòng @zero.creator vừa cảm ơn bạn trên LIVE!", pin: .bottom)
        addTikTokDock(pLive, active: 0)

        // =====================================================================
        // 3. KHÁM PHÁ & TÌM KIẾM XU HƯỚNG
        // =====================================================================
        let pDisc = PageCraft(id: "tt_discover", name: "Khám Phá", contentHeight: 780, builtHeight: ch, topBleed: true, bottomBleed: true)
        pDisc.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pDisc.frame(.searchBar, x: pad + (fullW - 44) / 2, y: 27, w: fullW - 44, h: 36, border: .none, surface: .sunken, pin: .top, placeholder: "Tìm xu hướng, @creator, #hashtag...")
        pDisc.badge("Tìm", x: cw - pad - 18, y: 27, w: 38, h: 20, style: .plainText, tone: .accent, tap: .showToast, toast: "Đang tìm xu hướng nổi bật...", pin: .top)

        let trends = ["#zerostudio · 24M", "#iosbuilder · 12M", "#swiftui · 8.4M", "#tiktoklive · 45M"]
        for (i, tr) in trends.enumerated() {
            pDisc.badge(tr, x: pad + 72.0 + Double(i) * 144.0, y: 80, w: 136, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .accent, hScroll: "tt_trend_chips", radio: "tt_trend_r", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }
        let gW = (fullW - 12) / 3.0
        for idx in 0..<6 {
            let r = idx / 3; let c = idx % 3
            let gx = pad + Double(c) * (gW + 6) + gW / 2.0
            let gy = 178.0 + Double(r) * 142.0
            pDisc.frame(.posterCard, x: gx, y: gy, w: gW, h: 134, accent: idx == 0, radius: 10, tap: .navigatePage, targetPage: "tt_feed")
            pDisc.badge("\(18 + idx * 9)K", x: gx, y: gy + 48, w: gW - 12, h: 16, style: .plainText, tone: .onColor)
        }
        addTikTokDock(pDisc, active: 1)

        // =====================================================================
        // 4. QUAY & ĐĂNG VIDEO (CAMERA TỐI · 15S / 60S / 10P / LIVE!)
        // =====================================================================
        let pCreate = PageCraft(id: "tt_create", name: "Đăng Video", builtHeight: ch, topBleed: false, bottomBleed: true)
        pCreate.frame(.tallContainer, x: midX, y: stageH / 2.0 - 40.0, w: cw, h: stageH, radius: 0, border: .none, surface: .sunken)
        pCreate.icon("xmark", x: pad + 18, y: 28, size: 22, tone: .onColor, tap: .goBack, pin: .top)
        pCreate.badge("Thêm âm thanh", x: midX, y: 28, w: 146, h: 28, style: .iconPill, tone: .onColor, symbol: "music.note", tap: .showToast, toast: "Đã chọn nhạc xu hướng 🎵", pin: .top)
        let modes = ["15s", "60s", "10p", "Ảnh", "LIVE"]
        for (i, m) in modes.enumerated() {
            pCreate.badge(m, x: pad + 38.0 + Double(i) * 72.0, y: ch - 148, w: 62, h: 26, style: i == 1 ? .solidPill : .plainText, tone: i == 1 ? .onColor : .muted, tap: i == 4 ? .navigatePage : .none, targetPage: i == 4 ? "tt_live" : "", pin: .bottom, radio: "tt_cam_mode", isDefault: i == 1, altStyle: i == 1 ? .plainText : .solidPill)
        }
        pCreate.frame(.circleIcon, x: midX, y: ch - 82, w: 68, h: 68, accent: true, border: .bold, tap: .showLoadingThen, targetPage: "tt_feed", altText: "Đang xử lý & đăng video...", toast: "Video đã đăng lên Dành cho bạn ✓", pin: .bottom)
        pCreate.badge("Đăng Ngay", x: cw - pad - 52, y: ch - 82, w: 94, h: 34, style: .solidPill, tone: .red, tap: .showLoadingThen, targetPage: "tt_feed", altText: "Đang tải video lên 100%...", toast: "Đăng video thành công ✓", pin: .bottom)

        // =====================================================================
        // 5. HỘP THƯ & HOẠT ĐỘNG · 6. HỒ SƠ CREATOR (LƯỚI 3 CỘT)
        // =====================================================================
        let pInbox = PageCraft(id: "tt_inbox", name: "Hộp Thư", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pInbox.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pInbox.badge("Hộp thư", x: midX, y: 27, w: 100, h: 24, style: .plainText, tone: .onColor, pin: .top)
        pInbox.icon("magnifyingglass", x: cw - pad - 18, y: 27, size: 19, tone: .onColor, tap: .navigatePage, targetPage: "tt_discover", pin: .top)
        let inboxRows: [(String, String, String, StudioSemanticTone)] = [
            ("Follower mới", "@linh.ui vừa follow bạn · 2p", "5", .cyan),
            ("Hoạt động", "Video của bạn đạt 142K view! ❤️", "4", .red),
            ("@zero.creator", "Cảm ơn bạn đã xem LIVE nha!", "", .accent),
            ("Thông báo hệ thống", "Quà LIVE vừa được quy đổi Xu", "", .amber)
        ]
        for (i, r) in inboxRows.enumerated() {
            let iy = 96.0 + Double(i) * 78.0
            pInbox.frame(.richRow, x: midX, y: iy, w: fullW, h: 68, radius: 14, tap: .openSheet, targetPage: "tt_sh_comment")
            pInbox.frame(i < 2 ? .avatarStory : .avatarSmall, x: pad + 30, y: iy, w: 44, h: 44)
            pInbox.badge(r.0, x: pad + 132, y: iy - 11, w: 152, h: 19, style: .plainText, tone: .neutral)
            pInbox.badge(r.1, x: pad + 158, y: iy + 11, w: 204, h: 15, style: .plainText, tone: .muted)
            if !r.2.isEmpty {
                pInbox.badge(r.2, x: cw - pad - 24, y: iy, w: 24, h: 20, style: .counterDot, tone: r.3)
            }
        }
        addTikTokDock(pInbox, active: 3)

        let pProf = PageCraft(id: "tt_profile", name: "Hồ Sơ", contentHeight: 820, builtHeight: ch, topBleed: true, bottomBleed: true)
        pProf.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pProf.icon("chevron.left", x: pad + 12, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pProf.badge("ZERO STUDIO", x: midX, y: 27, w: 142, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pProf.icon("bell.fill", x: cw - pad - 52, y: 27, size: 19, tone: .onColor, tap: .showPushBanner, targetPage: "tt_live", altText: "TikTok · @zero.creator đang LIVE!", altTone: .red, toast: "Nhấn để vào xem phòng LIVE ngay", pin: .top)
        pProf.icon("arrowshape.turn.up.right.fill", x: cw - pad - 18, y: 27, size: 19, tone: .onColor, tap: .openSheet, targetPage: "tt_sh_share", pin: .top)

        pProf.frame(.avatarLarge, x: midX, y: 106, w: 80, h: 80)
        pProf.badge("@zero.creator", x: midX, y: 162, w: 148, h: 22, style: .iconPill, tone: .cyan, symbol: "checkmark.seal.fill")
        pProf.badge("128 Đang Follow", x: pad + 56, y: 198, w: 110, h: 18, style: .plainText, tone: .neutral)
        pProf.badge("2.4M Follower", x: midX, y: 198, w: 108, h: 18, style: .plainText, tone: .neutral)
        pProf.badge("18.9M Thích", x: cw - pad - 56, y: 198, w: 106, h: 18, style: .plainText, tone: .neutral)

        pProf.badge("Follow", x: midX - 66, y: 240, w: 124, h: 38, style: .solidPill, tone: .red, tap: .toggleState, altText: "Đang Follow ✓", altTone: .green)
        pProf.badge("Nhắn tin", x: midX + 66, y: 240, w: 118, h: 38, style: .outlinePill, tone: .neutral, tap: .navigatePage, targetPage: "tt_inbox")

        pProf.frame(.segmentedBar, x: midX, y: 294, w: fullW, h: 36, placeholder: "Video|Đã thích|Yêu thích")
        for idx in 0..<6 {
            let r = idx / 3; let c = idx % 3
            let gx = pad + Double(c) * (gW + 6) + gW / 2.0
            let gy = 392.0 + Double(r) * 144.0
            pProf.frame(.posterCard, x: gx, y: gy, w: gW, h: 136, accent: idx == 0, radius: 8, tap: .navigatePage, targetPage: "tt_feed")
            pProf.badge("\(24 + idx * 11)K", x: gx, y: gy + 50, w: gW - 12, h: 16, style: .plainText, tone: .onColor)
        }
        addTikTokDock(pProf, active: 4)

        // =====================================================================
        // 3 BẢNG TRƯỢT: BÌNH LUẬN (SHAKE LỖI) · TẶNG QUÀ (ERROR THIẾU XU) · CHIA SẺ
        // =====================================================================
        let shCmt = PageCraft(id: "tt_sh_comment", name: "Bảng Bình Luận", kind: .sheet, sheetHeight: 370)
        shCmt.badge("4.6K bình luận", x: midX, y: 32, w: 140, h: 20, style: .plainText, tone: .neutral)
        shCmt.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        let cmts = [("@linh: Quá xịn luôn bà ơi!", "2.1K"), ("@nam.dev: Đúc IPA 1 chạm mượt ghê", "842"), ("@tuan: Xin link tải bản v2.17!", "318")]
        for (i, c) in cmts.enumerated() {
            let cy = 88.0 + Double(i) * 62.0
            shCmt.frame(.singleRow, x: midX, y: cy, w: fullW, h: 52, radius: 12)
            shCmt.badge(c.0, x: pad + 132, y: cy, w: 236, h: 19, style: .plainText, tone: .neutral)
            shCmt.icon("heart", x: cw - pad - 24, y: cy, size: 19, tone: .muted, tap: .toggleState, altSymbol: "heart.fill", altTone: .red)
        }
        let cmtInId = shCmt.frame(.inputField, id: "tt_cmt_in", x: pad + (fullW - 84) / 2, y: 306, w: fullW - 84, h: 42, radius: 21, placeholder: "Thêm bình luận...")
        shCmt.badge("Gửi", x: cw - pad - 36, y: 306, w: 68, h: 36, style: .solidPill, tone: .red, tap: .triggerShakeError, targetPiece: cmtInId, toast: "Nhập nội dung bình luận trước khi gửi!")

        let shGift = PageCraft(id: "tt_sh_gift", name: "Bảng Tặng Quà", kind: .sheet, sheetHeight: 340)
        shGift.badge("Tặng Quà LIVE", x: pad + 72, y: 32, w: 128, h: 20, style: .plainText, tone: .neutral)
        shGift.badge("500 Xu", x: cw - pad - 72, y: 32, w: 78, h: 22, style: .softPill, tone: .amber)
        shGift.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        let gifts: [(String, String, StudioSemanticTone, Bool)] = [
            ("heart.fill", "Hoa Hồng · 1 xu", .red, false),
            ("sparkles", "Pháo Hoa · 99 xu", .cyan, false),
            ("crown.fill", "Vương Miện · 499 xu", .amber, false),
            ("flame.fill", "Sư Tử · 29.999 xu", .purple, true)
        ]
        for (i, g) in gifts.enumerated() {
            let gx = (i % 2 == 0) ? (pad + halfW / 2) : (cw - pad - halfW / 2)
            let gy = (i < 2) ? 102.0 : 186.0
            shGift.frame(.bentoSquare, x: gx, y: gy, w: halfW, h: 74, radius: 14, tap: g.3 ? .showErrorAlert : .goBack, altText: "Số dư Xu không đủ", toast: g.3 ? "Bạn cần thêm 29.499 Xu để gửi quà Sư Tử Vũ Trụ. Nạp thêm Xu ngay?" : "Đã gửi \(g.1) lên LIVE 🎉")
            shGift.icon(g.0, x: gx, y: gy - 12, size: 22, tone: g.2)
            shGift.badge(g.1, x: gx, y: gy + 18, w: halfW - 12, h: 17, style: .plainText, tone: .neutral)
        }
        shGift.badge("Nạp Thêm Xu (+5.000 Xu)", x: midX, y: 276, w: fullW, h: 42, style: .solidPill, tone: .amber, tap: .showLoadingThen, targetPage: "tt_live", altText: "Đang nạp 5.000 Xu...", toast: "Đã cộng +5.000 Xu vào ví TikTok ✓")

        let shShare = PageCraft(id: "tt_sh_share", name: "Bảng Chia Sẻ", kind: .sheet, sheetHeight: 260)
        shShare.badge("Gửi đến", x: midX, y: 32, w: 96, h: 20, style: .plainText, tone: .neutral)
        shShare.icon("xmark", x: cw - pad - 16, y: 32, size: 18, tone: .muted, tap: .goBack)
        let shActs = [("link", "Sao chép", StudioSemanticTone.cyan), ("paperplane.fill", "Gửi bạn", .accent), ("arrow.down.circle.fill", "Lưu video", .green), ("exclamationmark.triangle.fill", "Báo cáo", .red)]
        let shStep = fullW / 4.0
        for (i, a) in shActs.enumerated() {
            let sx = pad + shStep * (Double(i) + 0.5)
            shShare.frame(.circleIcon, x: sx, y: 108, w: 52, h: 52, tap: .goBack, toast: "Đã chọn: \(a.1) ✓")
            shShare.icon(a.0, x: sx, y: 108, size: 22, tone: a.2)
            shShare.badge(a.1, x: sx, y: 152, w: shStep - 4, h: 16, style: .plainText, tone: .neutral)
        }
        shShare.badge("Hủy", x: midX, y: 212, w: fullW, h: 38, style: .outlinePill, tone: .neutral, tap: .goBack)

        return [
            pFeed.build(), pLive.build(), pDisc.build(), pCreate.build(), pInbox.build(), pProf.build(),
            shCmt.build(), shGift.build(), shShare.build()
        ]
    }
}

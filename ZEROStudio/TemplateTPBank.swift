import SwiftUI

extension AppTemplateBuilder {
    // =========================================================================
    // L. TPBANK TÍM (CHATPAY · NICKNAME · LIVEBANK 24/7) 1-1 TRÀN VIỀN — 11 MÀN + 3 BẢNG
    // =========================================================================
    static func buildTPBankApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let dockH = 62.0
        let dockY = ch - dockH / 2.0

        func addTPDock(_ p: PageCraft, active: Int) {
            p.frame(.dockCenterFAB, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 5.0
            let items: [(String, String, String)] = [
                ("house.fill", "Trang chủ", "tp_home"),
                ("bubble.right.fill", "ChatPay", "tp_chatpay"),
                ("qrcode.viewfinder", "Quét QR", "tp_scan"),
                ("map.fill", "LiveBank", "tp_livebank"),
                ("gearshape.fill", "Cài đặt", "tp_profile")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                if idx == 2 {
                    p.icon(it.0, x: midX, y: dockY - 12, size: 24, tone: .onColor, tap: active == 2 ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                } else {
                    p.icon(it.0, x: ix, y: dockY + 2, size: 20, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                    p.badge(it.1, x: ix, y: dockY + 21, w: step - 2, h: 14, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                }
            }
        }

        func addTPTopBar(_ p: PageCraft, title: String, rightBadge: String? = nil) {
            p.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
            p.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
            p.badge(title, x: midX, y: 27, w: 196, h: 24, style: .plainText, tone: .onColor, pin: .top)
            if let rb = rightBadge {
                p.badge(rb, x: cw - pad - 38, y: 27, w: 68, h: 22, style: .solidPill, tone: .second, pin: .top)
            }
        }

        // =====================================================================
        // 1. TRANG CHỦ TPBANK TÍM (NICKNAME · CHATPAY · FLASH 2IN1 · LIVEBANK!)
        // =====================================================================
        let pHome = PageCraft(
            id: "tp_home", name: "TPBank Tím",
            contentHeight: 1080, builtHeight: ch,
            topBleed: true, topOverscroll: true, bottomBleed: true
        )

        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.frame(.avatarStory, x: pad + 18, y: 27, w: 34, h: 34, tap: .navigatePage, targetPage: "tp_profile", pin: .top)
        pHome.badge("huynh.zero", x: pad + 88, y: 20, w: 98, h: 17, style: .plainText, tone: .onColor, pin: .top)
        pHome.badge("NICKNAME", x: pad + 78, y: 38, w: 76, h: 16, style: .solidPill, tone: .second, pin: .top)
        pHome.icon("magnifyingglass", x: cw - pad - 50, y: 27, size: 19, tone: .onColor, tap: .navigatePage, targetPage: "tp_hist", pin: .top)
        pHome.icon("bell.badge.fill", x: cw - pad - 16, y: 27, size: 20, tone: .onColor, tap: .navigatePage, targetPage: "tp_hist", pin: .top)
        pHome.badge("2", x: cw - pad - 8, y: 17, w: 17, h: 17, style: .counterDot, tone: .amber, pin: .top)

        pHome.frame(.headerBar, x: midX, y: 97, w: cw, h: 98, accent: true, radius: 22, border: .none)
        let qStep = fullW / 4.0
        let quickTop: [(String, String, String)] = [
            ("bubble.right.fill", "ChatPay", "tp_chatpay"),
            ("qrcode.viewfinder", "Quét QR", "tp_scan"),
            ("map.fill", "LiveBank", "tp_livebank"),
            ("creditcard.fill", "Flash 2in1", "tp_cards")
        ]
        for (i, q) in quickTop.enumerated() {
            let qx = pad + qStep * (Double(i) + 0.5)
            pHome.icon(q.0, x: qx, y: 78, size: 23, tone: .onColor, tap: .navigatePage, targetPage: q.2)
            pHome.badge(q.1, x: qx, y: 103, w: qStep - 4, h: 16, style: .plainText, tone: .onColor, tap: .navigatePage, targetPage: q.2)
        }

        // Thẻ Số Dư TPBank + NickName
        pHome.frame(.heroCard, x: midX, y: 184, w: fullW, h: 114, radius: 16, border: .thin, surface: .shadow)
        pHome.badge("Tài khoản chính", x: pad + 62, y: 148, w: 112, h: 18, style: .plainText, tone: .muted)
        pHome.badge("NickName: huynh.zero", x: cw - pad - 82, y: 148, w: 146, h: 20, style: .softPill, tone: .amber, tap: .showToast, toast: "Đã sao chép NickName huynh.zero ✓")
        let tpBalId = pHome.badge("64.280.000đ", id: "tp_home_bal", x: pad + 78, y: 182, w: 140, h: 28, style: .plainText, tone: .accent, tap: .toggleState, altText: "••••••••••", altTone: .muted)
        pHome.icon("eye.fill", x: pad + 158, y: 182, size: 19, tone: .muted, tap: .toggleState, targetPiece: tpBalId, altSymbol: "eye.slash.fill", altTone: .muted)
        pHome.badge("ChatPay", x: pad + 56, y: 218, w: 88, h: 24, style: .solidPill, tone: .accent, tap: .navigatePage, targetPage: "tp_chatpay")
        pHome.badge("QR NickName", x: cw - pad - 60, y: 218, w: 104, h: 24, style: .outlinePill, tone: .second, tap: .navigatePage, targetPage: "tp_myqr")

        // Lưới 4×2 Tính Năng TPBank Phẳng
        pHome.frame(.tallContainer, x: midX, y: 342, w: fullW, h: 174, radius: 16, border: .thin, surface: .flat)
        let svcW = (fullW - 12) / 4.0
        let tpSvcs: [[(String, String, StudioSemanticTone, String)]] = [
            [
                ("bubble.right.fill", "ChatPay", .accent, "tp_chatpay"),
                ("creditcard.fill", "Flash 2in1", .amber, "tp_cards"),
                ("banknote.fill", "Super Savy", .green, "tp_savy"),
                ("map.fill", "LiveBank 24/7", .cyan, "tp_livebank")
            ],
            [
                ("bolt.fill", "Hóa đơn", .amber, "tp_sh_confirm"),
                ("iphone", "Nạp ĐT", .accent, "tp_sh_confirm"),
                ("clock.arrow.circlepath", "Lịch sử", .muted, "tp_hist"),
                ("ellipsis.circle.fill", "Tất cả", .muted, "tp_sh_all")
            ]
        ]
        for r in 0..<2 {
            let ry = 298.0 + Double(r) * 76.0
            for c in 0..<4 {
                let it = tpSvcs[r][c]
                let tx = pad + 6 + svcW * (Double(c) + 0.5)
                let isSheet = it.3.hasPrefix("tp_sh")
                let act: StudioTapActionType = isSheet ? .openSheet : .navigatePage
                pHome.frame(.circleIcon, x: tx, y: ry - 8, w: 42, h: 42, border: .none, surface: .sunken, tap: act, targetPage: it.3)
                pHome.icon(it.0, x: tx, y: ry - 8, size: 20, tone: it.2, tap: act, targetPage: it.3)
                pHome.badge(it.1, x: tx, y: ry + 22, w: svcW - 2, h: 15, style: .plainText, tone: .neutral, tap: act, targetPage: it.3)
            }
        }

        // Dải Banner TPBank Vuốt Ngang
        pHome.badge("Đặc quyền TPBank", x: pad + 70, y: 458, w: 138, h: 20, style: .plainText, tone: .neutral)
        let banW = 286.0
        let banY = 528.0
        let tpBanners: [(String, String, String, StudioSemanticTone, String)] = [
            ("ChatPay · Chuyển Tiền Như Chat", "Nhắc nợ tinh tế · Tính tổng tự động", "HOT", .second, "tp_chatpay"),
            ("Thẻ Flash 2in1 Đa Năng", "Vừa là thẻ ATM vừa là thẻ Tín dụng", "2IN1", .amber, "tp_cards"),
            ("LiveBank+ 24/7 Quét Vân Tay", "Nộp/Rút tiền mặt, in thẻ trong 5 phút", "24/7", .cyan, "tp_livebank")
        ]
        for (i, b) in tpBanners.enumerated() {
            let bx = pad + banW / 2.0 + Double(i) * (banW + 12.0)
            pHome.frame(.mediumBanner, x: bx, y: banY, w: banW, h: 104, accent: i == 0, radius: 16, border: i == 0 ? .none : .thin, tap: .navigatePage, targetPage: b.4, hScroll: "tp_home_banners")
            pHome.badge(b.2, x: bx - banW / 2.0 + 44, y: banY - 26, w: 64, h: 20, style: .solidPill, tone: i == 0 ? .second : b.3, hScroll: "tp_home_banners")
            pHome.badge(b.0, x: bx, y: banY + 4, w: banW - 22, h: 20, style: .plainText, tone: i == 0 ? .onColor : .neutral, tap: .navigatePage, targetPage: b.4, hScroll: "tp_home_banners")
            pHome.badge(b.1, x: bx, y: banY + 28, w: banW - 22, h: 17, style: .plainText, tone: i == 0 ? .onColor : .muted, hScroll: "tp_home_banners")
        }

        // 2 Khối Super Savy + LiveBank
        let halfW = (fullW - 10) / 2.0
        pHome.frame(.bentoSquare, x: pad + halfW / 2, y: 654, w: halfW, h: 98, radius: 16, tap: .navigatePage, targetPage: "tp_savy")
        pHome.icon("banknote.fill", x: pad + 26, y: 626, size: 20, tone: .green)
        pHome.badge("Super Savy", x: pad + halfW / 2, y: 658, w: halfW - 12, h: 19, style: .plainText, tone: .neutral)
        pHome.badge("45.000.000đ · 5.7%", x: pad + halfW / 2, y: 682, w: halfW - 12, h: 17, style: .plainText, tone: .green)

        pHome.frame(.bentoSquare, x: cw - pad - halfW / 2, y: 654, w: halfW, h: 98, radius: 16, tap: .navigatePage, targetPage: "tp_livebank")
        pHome.icon("map.fill", x: cw - pad - halfW + 26, y: 626, size: 20, tone: .cyan)
        pHome.badge("LiveBank 24/7", x: cw - pad - halfW / 2, y: 658, w: halfW - 12, h: 19, style: .plainText, tone: .neutral)
        pHome.badge("Cách bạn 450m", x: cw - pad - halfW / 2, y: 682, w: halfW - 12, h: 17, style: .plainText, tone: .cyan)

        // Giao Dịch ChatPay Gần Đây
        pHome.badge("Giao dịch ChatPay gần đây", x: pad + 98, y: 734, w: 192, h: 20, style: .plainText, tone: .neutral)
        pHome.badge("Lịch sử", x: cw - pad - 34, y: 734, w: 62, h: 18, style: .plainText, tone: .accent, tap: .navigatePage, targetPage: "tp_hist")

        let homeTxs: [(String, String, String, String, StudioSemanticTone)] = [
            ("bubble.right.fill", "ChatPay · Minh Anh", "25/12 · Tiền cafe sáng", "-200.000đ", .second),
            ("arrow.down.left", "Nhận NickName · linh.le", "24/12 · Thành công", "+1.250.000đ", .green),
            ("creditcard.fill", "Flash 2in1 · CGV Cinema", "22/12 · Thành công", "-180.000đ", .red)
        ]
        for (i, tx) in homeTxs.enumerated() {
            let ty = 792.0 + Double(i) * 78.0
            pHome.frame(.richRow, x: midX, y: ty, w: fullW, h: 68, radius: 14, tap: .navigatePage, targetPage: "tp_receipt")
            pHome.icon(tx.0, x: pad + 28, y: ty, size: 19, tone: tx.4)
            pHome.badge(tx.1, x: pad + 148, y: ty - 12, w: 174, h: 19, style: .plainText, tone: .neutral, tap: .navigatePage, targetPage: "tp_receipt")
            pHome.badge(tx.2, x: pad + 140, y: ty + 12, w: 158, h: 16, style: .plainText, tone: .muted)
            pHome.badge(tx.3, x: cw - pad - 48, y: ty, w: 86, h: 20, style: .plainText, tone: tx.4)
        }
        addTPDock(pHome, active: 0)

        // =====================================================================
        // 2. CHATPAY TPBANK (CHUYỂN TIỀN DẠNG KHUNG CHAT + RADIO MỆNH GIÁ NHANH!)
        // =====================================================================
        let pChat = PageCraft(id: "tp_chatpay", name: "ChatPay TPBank", builtHeight: ch, topBleed: true, bottomBleed: true)
        addTPTopBar(pChat, title: "ChatPay · Minh Anh", rightBadge: "0đ phí")

        let contacts = ["Minh Anh", "linh.le", "Quốc Anh", "Hải Yến", "Mẹ"]
        for (i, c) in contacts.enumerated() {
            let ax = pad + 34.0 + Double(i) * 76.0
            pChat.frame(i == 0 ? .avatarStory : .avatarSmall, x: ax, y: 88, w: 42, h: 42, tap: .showToast, toast: "ChatPay cùng \(c)", hScroll: "tp_chat_contacts")
            pChat.badge(c, x: ax, y: 120, w: 72, h: 15, style: .plainText, tone: i == 0 ? .second : .muted, hScroll: "tp_chat_contacts")
        }

        // Bong Bóng Giao Dịch Dạng Chat Độc Quyền TPBank!
        pChat.frame(.sunkenPanel, x: pad + 114, y: 176, w: 224, h: 66, radius: 16)
        pChat.badge("Nhận +500.000đ", x: pad + 82, y: 162, w: 132, h: 22, style: .softPill, tone: .green)
        pChat.badge("Trả tiền vé xem phim nha ✨", x: pad + 114, y: 192, w: 196, h: 17, style: .plainText, tone: .muted)

        pChat.frame(.heroCard, x: cw - pad - 114, y: 262, w: 224, h: 66, accent: true, radius: 16)
        pChat.badge("Đã chuyển -200.000đ", x: cw - pad - 114, y: 248, w: 168, h: 22, style: .plainText, tone: .onColor)
        pChat.badge("Tiền cafe sáng nay ☕", x: cw - pad - 114, y: 276, w: 186, h: 17, style: .plainText, tone: .onColor)

        // Chọn Nhanh Số Tiền Gửi ChatPay (Radio + SyncText!)
        let tpSendBtnId = "tp_chat_send_btn"
        let amts = [("100K", "Chuyển 100.000đ"), ("200K", "Chuyển 200.000đ"), ("500K", "Chuyển 500.000đ"), ("1TR", "Chuyển 1.000.000đ"), ("2TR", "Chuyển 2.000.000đ")]
        for (i, a) in amts.enumerated() {
            let cx = pad + 44.0 + Double(i) * 86.0
            pChat.badge(a.0, x: cx, y: 344, w: 76, h: 30, style: i == 1 ? .solidPill : .outlinePill, tone: .second, targetPiece: tpSendBtnId, hScroll: "tp_chat_amts", radio: "tp_chat_amt", isDefault: i == 1, altStyle: i == 1 ? .outlinePill : .solidPill, syncText: a.1)
        }
        pChat.badge("90TR (Thiếu)", x: pad + 44.0 + 5.0 * 86.0 + 18.0, y: 344, w: 108, h: 30, style: .outlinePill, tone: .red, tap: .showErrorAlert, targetPage: "tp_sh_source", altText: "Số dư huynh.zero không đủ", toast: "Tài khoản còn 64.280.000đ. Chuyển sang thẻ Flash 2in1?", hScroll: "tp_chat_amts", syncText: "Đổi thẻ Flash")

        pChat.frame(.inputField, x: midX, y: 396, w: fullW, h: 42, radius: 21, placeholder: "Nhập số tiền hoặc lời nhắn ChatPay...")
        pChat.badge("Chuyển 200.000đ", id: tpSendBtnId, x: midX, y: dockY - 62, w: fullW, h: 46, style: .solidPill, tone: .second, tap: .openSheet, targetPage: "tp_sh_confirm", pin: .bottom)
        addTPDock(pChat, active: 1)

        // 3. QUÉT QR & 4. QR NICKNAME
        let pScan = PageCraft(id: "tp_scan", name: "Quét QR TPBank", builtHeight: ch, topBleed: true, bottomBleed: true)
        pScan.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pScan.icon("chevron.left", x: pad + 10, y: 27, size: 19, tone: .onColor, tap: .goBack, pin: .top)
        pScan.badge("Quét VietQR TPBank", x: midX, y: 27, w: 172, h: 24, style: .plainText, tone: .onColor, pin: .top)
        pScan.icon("flashlight.off.fill", x: cw - pad - 16, y: 27, size: 20, tone: .onColor, tap: .toggleState, altSymbol: "flashlight.on.fill", altTone: .amber, pin: .top)
        pScan.frame(.media16x9, x: midX, y: 214, w: fullW, h: 272, radius: 22)
        pScan.frame(.qrMiniBox, x: midX, y: 198, w: 154, h: 154)
        pScan.frame(.progressThin, x: midX, y: 198, w: 150, h: 8, motion: .progressRun)
        pScan.badge("Quét VietQR & Rút tiền LiveBank", x: midX, y: 314, w: 228, h: 24, style: .softPill, tone: .accent)
        let s3 = fullW / 3.0
        pScan.frame(.circleIcon, x: pad + s3 * 0.5, y: 392, w: 48, h: 48, border: .none, surface: .flat, tap: .showToast, toast: "Chọn ảnh QR")
        pScan.icon("photo.fill", x: pad + s3 * 0.5, y: 392, size: 20, tone: .accent, tap: .showToast, toast: "Chọn ảnh QR từ Thư viện")
        pScan.badge("Ảnh QR", x: pad + s3 * 0.5, y: 428, w: 72, h: 16, style: .plainText, tone: .neutral)
        pScan.frame(.circleIcon, x: midX, y: 392, w: 48, h: 48, accent: true, border: .none, tap: .navigatePage, targetPage: "tp_myqr")
        pScan.icon("qrcode", x: midX, y: 392, size: 22, tone: .onColor, tap: .navigatePage, targetPage: "tp_myqr")
        pScan.badge("QR NickName", x: midX, y: 428, w: 94, h: 16, style: .plainText, tone: .accent)
        pScan.frame(.circleIcon, x: cw - pad - s3 * 0.5, y: 392, w: 48, h: 48, border: .none, surface: .flat, tap: .openSheet, targetPage: "tp_sh_source")
        pScan.icon("creditcard.fill", x: cw - pad - s3 * 0.5, y: 392, size: 20, tone: .amber, tap: .openSheet, targetPage: "tp_sh_source")
        pScan.badge("Nguồn tiền", x: cw - pad - s3 * 0.5, y: 428, w: 84, h: 16, style: .plainText, tone: .neutral)
        pScan.badge("Mô phỏng Quét QR Thanh Toán", x: midX, y: dockY - 62, w: fullW, h: 46, style: .solidPill, tone: .second, tap: .openSheet, targetPage: "tp_sh_confirm", pin: .bottom)
        addTPDock(pScan, active: 2)

        let pQr = PageCraft(id: "tp_myqr", name: "QR NickName", builtHeight: ch, topBleed: true, bottomBleed: true)
        addTPTopBar(pQr, title: "Mã QR NickName")
        pQr.frame(.receiptCard, x: midX, y: 244, w: fullW, h: 332, radius: 18)
        pQr.badge("huynh.zero", x: midX, y: 104, w: 156, h: 24, style: .plainText, tone: .second)
        pQr.badge("TPBank · VietQR NickName", x: midX, y: 128, w: 196, h: 18, style: .plainText, tone: .muted)
        pQr.frame(.qrMiniBox, x: midX, y: 226, w: 156, h: 156)
        pQr.badge("Chuyển tiền chỉ cần nhớ NickName", x: midX, y: 334, w: 230, h: 24, style: .softPill, tone: .accent)
        pQr.badge("Tải QR", x: pad + 60, y: 378, w: 92, h: 30, style: .outlinePill, tone: .accent, tap: .showToast, toast: "Đã lưu QR NickName ✓")
        pQr.badge("Sao chép", x: midX, y: 378, w: 88, h: 30, style: .outlinePill, tone: .neutral, tap: .showToast, toast: "Đã sao chép huynh.zero ✓")
        pQr.badge("Chia sẻ", x: cw - pad - 56, y: 378, w: 88, h: 30, style: .solidPill, tone: .second, tap: .showToast, toast: "Đã mở chia sẻ QR ✓")
        addTPDock(pQr, active: 2)

        // 5. THẺ FLASH 2IN1 & 6. SUPER SAVY & 7. LIVEBANK 24/7 MAP!
        let pCard = PageCraft(id: "tp_cards", name: "Thẻ Flash 2in1", builtHeight: ch, topBleed: true, bottomBleed: true)
        addTPTopBar(pCard, title: "Thẻ Flash 2in1")
        pCard.frame(.bankCard, x: midX, y: 136, w: fullW, h: 126, accent: true, radius: 16)
        pCard.badge("TPBANK FLASH 2IN1", x: midX + 20, y: 104, w: 176, h: 20, style: .plainText, tone: .onColor)
        pCard.badge("Tích hợp Thẻ ATM + Tín dụng", x: midX, y: 138, w: 224, h: 18, style: .plainText, tone: .onColor)
        pCard.badge("Hoàn 10% Mua sắm Online", x: midX, y: 170, w: 206, h: 18, style: .plainText, tone: .onColor)

        pCard.frame(.singleRow, x: midX, y: 238, w: fullW, h: 52, radius: 14)
        pCard.icon("lock.fill", x: pad + 24, y: 238, size: 19, tone: .red)
        pCard.badge("Khóa thẻ tạm thời", x: pad + 114, y: 238, w: 144, h: 20, style: .plainText, tone: .neutral)
        pCard.frame(.switchToggle, x: cw - pad - 36, y: 238, w: 48, h: 26, accent: false, toggled: false, tap: .toggleState)

        pCard.frame(.singleRow, x: midX, y: 300, w: fullW, h: 52, radius: 14)
        pCard.icon("globe", x: pad + 24, y: 300, size: 19, tone: .second)
        pCard.badge("Tự động dùng hạn mức Tín dụng", x: pad + 150, y: 300, w: 214, h: 19, style: .plainText, tone: .neutral)
        pCard.frame(.switchToggle, x: cw - pad - 36, y: 300, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)
        addTPDock(pCard, active: 0)

        let pSavy = PageCraft(id: "tp_savy", name: "Super Savy", builtHeight: ch, topBleed: true, bottomBleed: true)
        addTPTopBar(pSavy, title: "Tiết kiệm Super Savy")
        pSavy.frame(.heroCard, x: midX, y: 140, w: fullW, h: 130, radius: 16)
        pSavy.badge("Mục tiêu: Mua Xe Mới", x: pad + 88, y: 98, w: 156, h: 18, style: .plainText, tone: .muted)
        let tpRateId = pSavy.badge("Lãi suất: 5.7%/năm", id: "tp_savy_rate", x: cw - pad - 72, y: 98, w: 126, h: 22, style: .softPill, tone: .green)
        pSavy.badge("45.000.000đ / 100.000.000đ", x: pad + 116, y: 136, w: 214, h: 22, style: .plainText, tone: .accent)
        pSavy.frame(.progressThin, x: midX, y: 174, w: fullW - 28, h: 12, motion: .progressRun)

        let terms = [("3 Tháng", "Lãi suất: 4.7%/năm"), ("6 Tháng", "Lãi suất: 5.3%/năm"), ("12 Tháng", "Lãi suất: 5.7%/năm")]
        for (i, t) in terms.enumerated() {
            let tx = pad + 52.0 + Double(i) * 108.0
            pSavy.badge(t.0, x: tx, y: 240, w: 96, h: 30, style: i == 2 ? .solidPill : .outlinePill, tone: .second, targetPiece: tpRateId, hScroll: "tp_savy_t", radio: "tp_savy_r", isDefault: i == 2, altStyle: i == 2 ? .outlinePill : .solidPill, syncText: t.1)
        }
        pSavy.badge("Gửi Thêm Vào Savy", x: midX, y: dockY - 62, w: fullW, h: 46, style: .solidPill, tone: .second, tap: .openSheet, targetPage: "tp_sh_confirm", pin: .bottom)
        addTPDock(pSavy, active: 0)

        let pLive = PageCraft(id: "tp_livebank", name: "LiveBank 24/7", builtHeight: ch, topBleed: false, bottomBleed: true)
        let mapH = max(620.0, ch + 180.0)
        pLive.frame(.mapCanvas, x: midX, y: mapH / 2.0 - 40.0, w: cw, h: mapH, radius: 0, border: .none)
        pLive.badge("TPBank LiveBank+ 24/7", x: midX, y: 34, w: 186, h: 28, style: .solidPill, tone: .accent, pin: .top)
        pLive.frame(.circleIcon, x: cw - pad - 20, y: ch - 384, w: 38, h: 38, border: .none, surface: .shadow, tap: .showToast, toast: "Tìm LiveBank gần nhất", pin: .bottom)
        pLive.icon("scope", x: cw - pad - 20, y: ch - 384, size: 19, tone: .accent, tap: .showToast, toast: "Tìm LiveBank gần nhất", pin: .bottom)

        pLive.frame(.tallContainer, x: midX, y: ch - 180, w: cw, h: 360, radius: 22, border: .thin, surface: .flat, pin: .bottom)
        pLive.badge("LiveBank+ gần bạn nhất", x: pad + 92, y: ch - 332, w: 174, h: 20, style: .plainText, tone: .neutral, pin: .bottom)
        pLive.frame(.richRow, x: midX, y: ch - 274, w: fullW, h: 68, radius: 14, tap: .navigatePage, targetPage: "tp_scan", pin: .bottom)
        pLive.icon("mappin.and.ellipse", x: pad + 30, y: ch - 274, size: 21, tone: .second, pin: .bottom)
        pLive.badge("LiveBank 57 Lý Thường Kiệt", x: pad + 158, y: ch - 286, w: 194, h: 19, style: .plainText, tone: .neutral, pin: .bottom)
        pLive.badge("450m · Mở cửa 24/7 · In thẻ 5p", x: pad + 160, y: ch - 262, w: 198, h: 16, style: .plainText, tone: .green, pin: .bottom)
        pLive.badge("Rút / Nộp tiền mặt bằng QR", x: midX, y: ch - 194, w: fullW, h: 42, style: .solidPill, tone: .second, tap: .navigatePage, targetPage: "tp_scan", pin: .bottom)
        addTPDock(pLive, active: 3)

        // 8. LỊCH SỬ & 9. ETOKEN+ OTP & 10. BIÊN LAI & 11. CÀI ĐẶT
        let pHist = PageCraft(id: "tp_hist", name: "Lịch Sử TPB", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        addTPTopBar(pHist, title: "Lịch sử giao dịch")
        pHist.badge("Thử TB ChatPay +1.25TR", x: midX, y: dockY - 62, w: fullW, h: 42, style: .solidPill, tone: .second, tap: .showPushBanner, targetPage: "tp_receipt", altText: "TPBank ChatPay · +1.250.000đ", altTone: .green, toast: "linh.le vừa gửi tiền kèm tin nhắn cho huynh.zero", pin: .bottom)
        let hFilters = ["Tất cả", "ChatPay", "Tiền vào", "Tiền ra"]
        for (i, hf) in hFilters.enumerated() {
            let hx = pad + 48.0 + Double(i) * 96.0
            pHist.badge(hf, x: hx, y: 82, w: 88, h: 28, style: i == 0 ? .solidPill : .outlinePill, tone: .second, hScroll: "tp_hist_flt", radio: "tp_hist_r", isDefault: i == 0, altStyle: i == 0 ? .outlinePill : .solidPill)
        }
        for (i, tx) in homeTxs.enumerated() {
            let hy = 152.0 + Double(i) * 84.0
            pHist.frame(.richRow, x: midX, y: hy, w: fullW, h: 72, radius: 14, tap: .navigatePage, targetPage: "tp_receipt")
            pHist.icon(tx.0, x: pad + 28, y: hy, size: 19, tone: tx.4)
            pHist.badge(tx.1, x: pad + 148, y: hy - 12, w: 174, h: 19, style: .plainText, tone: .neutral)
            pHist.badge(tx.2, x: pad + 140, y: hy + 12, w: 158, h: 16, style: .plainText, tone: .muted)
            pHist.badge(tx.3, x: cw - pad - 48, y: hy, w: 86, h: 20, style: .plainText, tone: tx.4)
        }
        addTPDock(pHist, active: 0)

        let pOtp = PageCraft(id: "tp_otp", name: "eToken+ OTP", builtHeight: ch, topBleed: false, bottomBleed: true)
        pOtp.icon("chevron.left", x: pad + 12, y: 28, size: 19, tone: .neutral, tap: .goBack, pin: .top)
        pOtp.badge("TPBank eToken+", x: midX, y: 28, w: 152, h: 24, style: .plainText, tone: .neutral, pin: .top)
        pOtp.icon("checkmark.shield.fill", x: cw - pad - 16, y: 28, size: 22, tone: .green, pin: .top)
        pOtp.icon("lock.fill", x: midX, y: 92, size: 32, tone: .second)
        pOtp.badge("Nhập mã PIN eToken+", x: midX, y: 132, w: 224, h: 24, style: .plainText, tone: .neutral)
        pOtp.badge("eToken+", x: midX - 54, y: 164, w: 88, h: 24, style: .softPill, tone: .accent)
        pOtp.badge("01:59", x: midX + 46, y: 164, w: 72, h: 24, style: .countdown, tone: .second)
        let tpPinId = pOtp.frame(.pinCodeRow, id: "tp_otp_pin", x: midX, y: 226, w: fullW - 24, h: 48, tap: .navigatePage, targetPage: "tp_receipt", toast: "Xác thực eToken+ thành công ✓")
        pOtp.badge("Thử sai eToken+", x: midX, y: 278, w: 132, h: 26, style: .softPill, tone: .red, tap: .triggerShakeError, targetPiece: tpPinId, toast: "Mã PIN eToken+ chưa chính xác · Còn 4 lần")
        pOtp.frame(.numPadGrid, x: midX, y: ch - 124, w: fullW, h: 236, radius: 12, tap: .navigatePage, targetPage: "tp_receipt", toast: "Xác thực thành công ✓", pin: .bottom)

        let pRecp = PageCraft(id: "tp_receipt", name: "Biên Lai TPB", builtHeight: ch, topBleed: true, bottomBleed: false)
        pRecp.frame(.headerBar, x: midX, y: 58, w: cw, h: 116, accent: true, radius: 24, border: .none, pin: .top)
        pRecp.icon("checkmark.seal.fill", x: midX, y: 40, size: 42, tone: .second, pin: .top)
        pRecp.badge("ChatPay thành công", x: midX, y: 80, w: 196, h: 24, style: .plainText, tone: .onColor, pin: .top)
        pRecp.frame(.receiptCard, x: midX, y: 260, w: fullW, h: 318, radius: 18)
        pRecp.badge("200.000đ", x: midX, y: 148, w: 160, h: 30, style: .plainText, tone: .second)
        pRecp.badge("TPBank ChatPay · 0đ phí", x: midX, y: 180, w: 174, h: 22, style: .softPill, tone: .green)
        pRecp.badge("Người nhận", x: pad + 56, y: 254, w: 92, h: 18, style: .plainText, tone: .muted)
        pRecp.badge("MINH ANH · TPBank", x: cw - pad - 82, y: 254, w: 148, h: 19, style: .plainText, tone: .neutral)
        pRecp.badge("Mã giao dịch", x: pad + 56, y: 294, w: 94, h: 18, style: .plainText, tone: .muted)
        pRecp.badge("TP2612256601", x: cw - pad - 68, y: 294, w: 118, h: 19, style: .plainText, tone: .neutral)
        pRecp.badge("Chia sẻ", x: pad + halfW / 2, y: ch - 42, w: halfW, h: 44, style: .outlinePill, tone: .accent, tap: .showToast, toast: "Đã gửi biên lai ChatPay ✓", pin: .bottom)
        pRecp.badge("Hoàn tất", x: cw - pad - halfW / 2, y: ch - 42, w: halfW, h: 44, style: .solidPill, tone: .second, tap: .navigatePage, targetPage: "tp_home", pin: .bottom)

        let pProf = PageCraft(id: "tp_profile", name: "Cài Đặt TPBank", contentHeight: 720, builtHeight: ch, topBleed: true, bottomBleed: true)
        pProf.frame(.headerBar, x: midX, y: 54, w: cw, h: 108, accent: true, radius: 20, border: .none, pin: .top)
        pProf.frame(.avatarStory, x: pad + 34, y: 54, w: 56, h: 56, pin: .top)
        pProf.badge("huynh.zero", x: pad + 118, y: 36, w: 112, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pProf.badge("TPBank · NickName VIP", x: pad + 150, y: 64, w: 172, h: 18, style: .plainText, tone: .second, pin: .top)
        pProf.frame(.singleRow, x: midX, y: 154, w: fullW, h: 54, radius: 14)
        pProf.icon("faceid", x: pad + 26, y: 154, size: 19, tone: .green)
        pProf.badge("Đăng nhập Face ID & VoicePay", x: pad + 154, y: 154, w: 212, h: 19, style: .plainText, tone: .neutral)
        pProf.frame(.switchToggle, x: cw - pad - 36, y: 154, w: 48, h: 26, accent: true, toggled: true, tap: .toggleState)
        pProf.frame(.singleRow, x: midX, y: 218, w: fullW, h: 54, radius: 14, tap: .navigatePage, targetPage: "tp_otp")
        pProf.icon("checkmark.shield.fill", x: pad + 26, y: 218, size: 19, tone: .green)
        pProf.badge("Cài đặt eToken+ OTP", x: pad + 124, y: 218, w: 156, h: 19, style: .plainText, tone: .neutral)
        pProf.icon("chevron.right", x: cw - pad - 18, y: 218, size: 14, tone: .muted)
        pProf.badge("Đăng xuất", x: midX, y: 314, w: fullW, h: 44, style: .outlinePill, tone: .red, tap: .openAlert, targetPage: "tp_home", altText: "Đăng xuất TPBank?", toast: "Xác nhận kết thúc phiên đăng nhập.")
        addTPDock(pProf, active: 4)

        // 3 BẢNG TRƯỢT
        let shConf = PageCraft(id: "tp_sh_confirm", name: "Xác Nhận TPB", kind: .sheet, sheetHeight: 340)
        shConf.badge("Xác nhận giao dịch", x: pad + 88, y: 34, w: 160, h: 24, style: .plainText, tone: .neutral)
        shConf.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        shConf.frame(.sunkenPanel, x: midX, y: 136, w: fullW, h: 122, radius: 14)
        shConf.badge("Từ NickName: huynh.zero", x: pad + 110, y: 100, w: 194, h: 19, style: .plainText, tone: .neutral)
        shConf.badge("Số tiền: 200.000đ · Miễn phí", x: pad + 116, y: 134, w: 206, h: 20, style: .plainText, tone: .second)
        shConf.badge("Xác thực TPBank eToken+", x: pad + 108, y: 168, w: 190, h: 17, style: .plainText, tone: .green)
        shConf.badge("Xác nhận & Nhập eToken+", x: midX, y: 256, w: fullW - 6, h: 46, style: .solidPill, tone: .second, tap: .showLoadingThen, targetPage: "tp_otp", altText: "Đang đồng bộ eToken+...")

        let shSrc = PageCraft(id: "tp_sh_source", name: "Nguồn Tiền TPB", kind: .sheet, sheetHeight: 290)
        shSrc.badge("Chọn nguồn tiền", x: pad + 78, y: 34, w: 140, h: 24, style: .plainText, tone: .neutral)
        shSrc.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        let srcs = [("NickName huynh.zero", "64.280.000đ", true), ("Thẻ Flash 2in1", "HM 80M", false)]
        for (i, s) in srcs.enumerated() {
            let sy = 96.0 + Double(i) * 60.0
            shSrc.frame(.singleRow, x: midX, y: sy, w: fullW, h: 50, radius: 14, tap: .goBack, toast: "Đã chọn \(s.0)")
            shSrc.badge(s.0, x: pad + 92, y: sy, w: 152, h: 19, style: .plainText, tone: .neutral)
            shSrc.badge(s.1, x: cw - pad - 88, y: sy, w: 92, h: 18, style: .plainText, tone: .second)
            shSrc.icon(s.2 ? "checkmark.circle.fill" : "circle", x: cw - pad - 20, y: sy, size: 20, tone: s.2 ? .second : .muted, altSymbol: s.2 ? "circle" : "checkmark.circle.fill", altTone: s.2 ? .muted : .second, radio: "tp_src_r", isDefault: s.2)
        }

        let shAll = PageCraft(id: "tp_sh_all", name: "Tất Cả TPBank", kind: .sheet, sheetHeight: 300)
        shAll.badge("Tiện ích TPBank", x: pad + 78, y: 34, w: 144, h: 22, style: .plainText, tone: .neutral)
        shAll.icon("xmark", x: cw - pad - 16, y: 34, size: 18, tone: .muted, tap: .goBack)
        for r in 0..<2 {
            let sy = 104.0 + Double(r) * 90.0
            for c in 0..<4 {
                let it = tpSvcs[r][c]
                let sx = pad + 6 + svcW * (Double(c) + 0.5)
                let dest = it.3 == "tp_sh_all" ? "tp_home" : it.3
                let act: StudioTapActionType = dest.hasPrefix("tp_sh") ? .openSheet : .navigatePage
                shAll.frame(.circleIcon, x: sx, y: sy - 8, w: 42, h: 42, border: .none, surface: .sunken, tap: act, targetPage: dest)
                shAll.icon(it.0, x: sx, y: sy - 8, size: 20, tone: it.2, tap: act, targetPage: dest)
                shAll.badge(it.1, x: sx, y: sy + 22, w: svcW - 2, h: 16, style: .plainText, tone: .neutral, tap: act, targetPage: dest)
            }
        }

        return [
            pHome.build(), pChat.build(), pScan.build(), pQr.build(), pCard.build(),
            pSavy.build(), pLive.build(), pHist.build(), pOtp.build(), pRecp.build(), pProf.build(),
            shConf.build(), shSrc.build(), shAll.build()
        ]
    }
}

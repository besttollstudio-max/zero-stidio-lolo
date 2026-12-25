import SwiftUI

enum AppTemplateBuilder {
    static func build(for theme: StudioThemePack, canvasSize: CGSize) -> [CanvasPiece] {
        let cw = max(320.0, Double(canvasSize.width))
        let ch = max(580.0, Double(canvasSize.height))
        let pad = 16.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0

        var out: [CanvasPiece] = []
        var zFrame = 10
        var zTop = 300

        func addFrame(_ kind: StudioPieceKind, x: Double, y: Double, w: Double, h: Double, accent: Bool = false, toggled: Bool = true, radius: Double? = nil) {
            zFrame += 1
            out.append(CanvasPiece(
                pieceType: .frame,
                kind: kind,
                x: x, y: y, width: w, height: h,
                zIndex: zFrame,
                customRadius: radius,
                accentOn: accent,
                isToggledOn: toggled
            ))
        }

        func addIcon(_ symbol: String, x: Double, y: Double, size: Double = 26, tone: StudioSemanticTone = .accent) {
            zTop += 1
            out.append(CanvasPiece(
                pieceType: .icon,
                kind: .iconBoxSmall,
                x: x, y: y, width: size, height: size,
                zIndex: zTop,
                iconSymbol: symbol,
                semanticTone: tone
            ))
        }

        func addBadge(_ text: String, x: Double, y: Double, w: Double, h: Double = 26, style: StudioBadgeStyle = .softPill, tone: StudioSemanticTone = .accent, symbol: String = "") {
            zTop += 1
            out.append(CanvasPiece(
                pieceType: .badge,
                kind: .pillSingle,
                x: x, y: y, width: w, height: h,
                zIndex: zTop,
                iconSymbol: symbol,
                badgeText: text,
                badgeStyle: style,
                semanticTone: tone
            ))
        }

        // Route all 100 themes to their authentic real-app layout archetype!
        switch theme.id {
        // =====================================================================
        // 1. TIKTOK LIVE — Exact TikTok Full-Screen Video Feed & Action Rail!
        // =====================================================================
        case "tiktok_live":
            let dockY = ch - 42
            let videoH = max(380, ch - 94)
            let videoY = 12 + videoH / 2

            // Full-bleed video frame (separate piece, movable!)
            addFrame(.tallContainer, x: midX, y: videoY, w: fullW, h: videoH, radius: 18)

            // Top TikTok bar: LIVE icon | Đang Follow · Dành cho bạn | Search
            let topY = 36.0
            addIcon("tv.fill", x: pad + 26, y: topY, size: 22, tone: .red)
            addBadge("Đang Follow", x: midX - 52, y: topY, w: 96, h: 24, style: .plainText, tone: .neutral)
            addBadge("Dành cho bạn", x: midX + 46, y: topY, w: 102, h: 24, style: .plainText, tone: .accent)
            addIcon("magnifyingglass", x: cw - pad - 24, y: topY, size: 22, tone: .neutral)

            // Right-Side TikTok Floating Action Rail (Avatar + Plus, Heart, Comment, Bookmark, Share, Music Disc)
            let railX = cw - pad - 30
            let baseRailY = videoY + 12
            addFrame(.avatarSmall, x: railX, y: baseRailY - 84, w: 46, h: 46)
            addIcon("plus.circle.fill", x: railX, y: baseRailY - 62, size: 20, tone: .red)

            addIcon("heart.fill", x: railX, y: baseRailY - 20, size: 32, tone: .red)
            addBadge("128K", x: railX, y: baseRailY + 6, w: 54, h: 18, style: .plainText, tone: .neutral)

            addIcon("bubble.left.fill", x: railX, y: baseRailY + 42, size: 30, tone: .neutral)
            addBadge("4.2K", x: railX, y: baseRailY + 68, w: 54, h: 18, style: .plainText, tone: .neutral)

            addIcon("bookmark.fill", x: railX, y: baseRailY + 104, size: 28, tone: .amber)
            addBadge("18.5K", x: railX, y: baseRailY + 128, w: 56, h: 18, style: .plainText, tone: .neutral)

            addIcon("arrowshape.turn.up.right.fill", x: railX, y: baseRailY + 162, size: 28, tone: .neutral)
            addBadge("9.4K", x: railX, y: baseRailY + 186, w: 54, h: 18, style: .plainText, tone: .neutral)

            addFrame(.circleIcon, x: railX, y: baseRailY + 224, w: 38, h: 38)
            addIcon("music.note", x: railX, y: baseRailY + 224, size: 18, tone: .cyan)

            // Bottom-Left Creator Handle + Verified Badge + Caption + Music Tag
            let botY = videoY + videoH / 2 - 58
            addBadge("@studio.live", x: pad + 72, y: botY - 22, w: 120, h: 24, style: .plainText, tone: .neutral)
            addIcon("checkmark.seal.fill", x: pad + 138, y: botY - 22, size: 18, tone: .cyan)
            addBadge("LIVE · Xu hướng", x: pad + 72, y: botY + 6, w: 118, h: 24, style: .solidPill, tone: .red)
            addBadge("Âm thanh gốc", x: pad + 78, y: botY + 34, w: 132, h: 24, style: .iconPill, tone: .neutral, symbol: "music.note")

            // Bottom 5-Icon TikTok Navigation Bar (Separate icons + center '+' pill!)
            addFrame(.singleRow, x: midX, y: dockY, w: fullW, h: 52, radius: 16)
            let stepX = fullW / 5.0
            addIcon("house.fill", x: pad + stepX * 0.5, y: dockY, size: 24, tone: .neutral)
            addIcon("person.2.fill", x: pad + stepX * 1.5, y: dockY, size: 24, tone: .neutral)
            addFrame(.miniBtnPrimary, x: midX, y: dockY, w: 46, h: 30, accent: true, radius: 9)
            addIcon("plus", x: midX, y: dockY, size: 18, tone: .neutral)
            addIcon("bubble.right.fill", x: pad + stepX * 3.5, y: dockY, size: 24, tone: .neutral)
            addIcon("person.fill", x: pad + stepX * 4.5, y: dockY, size: 24, tone: .neutral)

        // =====================================================================
        // 2. ADMIN / DEVOPS / ZERO DEPLOY CONSOLE
        // =====================================================================
        case "zero_admin", "github_dark", "vercel_black", "vscode_dark", "supabase_db",
             "hacker", "linear", "crimson", "nord", "dracula", "minimal", "amoled", "titanium", "monochrome":
            // Top account header card
            addFrame(.singleRow, x: midX, y: 46, w: fullW, h: 56)
            addIcon("circle.fill", x: pad + 20, y: 46, size: 10, tone: .green)
            addBadge("@admin · 7 kho", x: pad + 92, y: 46, w: 124, h: 24, style: .plainText, tone: .neutral)
            addBadge("Tài khoản", x: cw - pad - 56, y: 46, w: 94, h: 28, style: .iconPill, tone: .cyan, symbol: "person.3.fill")

            // 5-Tab Navigation Row (IPA / Server / Render / Neon / Kho)
            let gap = 7.0
            let tabW = (fullW - gap * 4) / 5.0
            let tabY = 108.0
            let tabSyms = ["hammer.fill", "server.rack", "cloud.fill", "cylinder.split.1x2.fill", "folder.fill"]
            for i in 0..<5 {
                let tx = pad + Double(i) * (tabW + gap) + tabW / 2
                addFrame(.shortcutTile, x: tx, y: tabY, w: tabW, h: 50, accent: i == 0)
                addIcon(tabSyms[i], x: tx, y: tabY, size: 20, tone: i == 0 ? .neutral : .cyan)
            }

            // Main Deploy Panel
            let panelY = 336.0
            let panelH = 380.0
            addFrame(.tallContainer, x: midX, y: panelY, w: fullW, h: panelH)
            addBadge("ĐÚC IPA TỰ ĐỘNG", x: pad + 92, y: 174, w: 150, h: 24, style: .iconPill, tone: .cyan, symbol: "hammer.fill")
            addBadge("28s", x: cw - pad - 38, y: 174, w: 52, h: 24, style: .softPill, tone: .amber)

            // Repo Row
            addFrame(.inputField, x: midX, y: 222, w: fullW - 24, h: 44)
            addIcon("lock.fill", x: pad + 32, y: 222, size: 16, tone: .cyan)
            addBadge("zero-studio-ios", x: pad + 114, y: 222, w: 136, h: 22, style: .plainText, tone: .neutral)
            addBadge("main", x: cw - pad - 48, y: 222, w: 56, h: 22, style: .outlinePill, tone: .neutral)

            // Green Verified Zip Row
            addFrame(.sunkenPanel, x: midX, y: 280, w: fullW - 24, h: 52)
            addIcon("checkmark.seal.fill", x: pad + 34, y: 280, size: 24, tone: .green)
            addBadge("ZERO_STUDIO_v2.3.zip", x: pad + 138, y: 280, w: 168, h: 22, style: .plainText, tone: .neutral)

            // 2 Toggle Switches
            addBadge("Thay sạch nhánh khi đẩy", x: pad + 104, y: 334, w: 176, h: 22, style: .plainText, tone: .neutral)
            addFrame(.switchToggle, x: cw - pad - 42, y: 334, w: 48, h: 26, accent: true, toggled: true)

            addBadge("Tự lọc log khi lỗi", x: pad + 88, y: 372, w: 146, h: 22, style: .plainText, tone: .neutral)
            addFrame(.switchToggle, x: cw - pad - 42, y: 372, w: 48, h: 26, accent: false, toggled: true)

            // Amber Stop + Red Cancel Cloud Buttons
            let btnW1 = (fullW - 34) * 0.65
            let btnW2 = (fullW - 34) * 0.35
            addFrame(.miniBtnSub, x: pad + 12 + btnW1 / 2, y: 424, w: btnW1, h: 44)
            addBadge("Dừng Theo Dõi", x: pad + 12 + btnW1 / 2, y: 424, w: 128, h: 26, style: .iconPill, tone: .amber, symbol: "stop.fill")

            addFrame(.miniBtnSub, x: cw - pad - 12 - btnW2 / 2, y: 424, w: btnW2, h: 44)
            addIcon("xmark.circle.fill", x: cw - pad - 12 - btnW2 / 2, y: 416, size: 18, tone: .red)
            addBadge("Hủy Cloud", x: cw - pad - 12 - btnW2 / 2, y: 434, w: 78, h: 18, style: .plainText, tone: .red)

            // Progress Bar + 49%
            addBadge("Đang biên dịch ARM64", x: pad + 104, y: 472, w: 168, h: 22, style: .iconPill, tone: .cyan, symbol: "arrow.triangle.2.circlepath")
            addBadge("49%", x: cw - pad - 38, y: 472, w: 48, h: 22, style: .plainText, tone: .cyan)
            addFrame(.progressThin, x: midX, y: 500, w: fullW - 28, h: 14)

        // =====================================================================
        // 3. VÍ ĐIỆN TỬ & NGÂN HÀNG (MoMo, ZaloPay, VNPay, Bank VIP, TCB, MB...)
        // =====================================================================
        case "momo_pink", "zalopay_blue", "vnpay_qr", "bank_vip", "techcombank",
             "mb_royal", "tpbank_purple", "vcb_emerald", "stripe_clean", "cashapp_neon", "wise_lime", "black_card":
            // Top Greeting Header
            addFrame(.avatarSmall, x: pad + 20, y: 40, w: 38, h: 38)
            addBadge("Xin chào · \(theme.name)", x: pad + 114, y: 40, w: 144, h: 24, style: .plainText, tone: .neutral)
            addIcon("qrcode.viewfinder", x: cw - pad - 54, y: 40, size: 22, tone: .accent)
            addIcon("bell.badge.fill", x: cw - pad - 18, y: 40, size: 22, tone: .red)

            // Hero Balance Card
            addFrame(.heroCard, x: midX, y: 146, w: fullW, h: 146)
            addBadge("Số dư khả dụng", x: pad + 76, y: 102, w: 124, h: 22, style: .plainText, tone: .neutral)
            addBadge("VIP 3", x: cw - pad - 44, y: 102, w: 62, h: 24, style: .solidPill, tone: .amber)
            addBadge("12.850.000đ", x: pad + 88, y: 142, w: 148, h: 28, style: .softPill, tone: .accent)
            addIcon("eye.fill", x: cw - pad - 34, y: 142, size: 20, tone: .neutral)
            addBadge("+ Nạp Tiền", x: pad + 72, y: 192, w: 112, h: 30, style: .solidPill, tone: .accent)
            addBadge("Chuyển tiền", x: pad + 190, y: 192, w: 108, h: 30, style: .outlinePill, tone: .neutral)

            // 4 Quick Shortcuts Row
            let gap = 10.0
            let sw = (fullW - gap * 3) / 4.0
            let sy = 266.0
            let wIcons = ["arrow.down.circle.fill", "arrow.up.circle.fill", "qrcode.viewfinder", "creditcard.fill"]
            for i in 0..<4 {
                let sx = pad + Double(i) * (sw + gap) + sw / 2
                addFrame(.shortcutTile, x: sx, y: sy, w: sw, h: 68)
                addIcon(wIcons[i], x: sx, y: sy, size: 24, tone: i == 0 ? .green : (i == 1 ? .amber : .accent))
            }

            // 2x2 Service Tiles
            let bw = (fullW - gap) / 2.0
            let bh = 86.0
            let by1 = 360.0
            let by2 = by1 + bh + gap
            let bTitles = ["Thanh toán QR", "Đặt dịch vụ", "Lịch sử GD", "Ưu đãi VIP"]
            let bSyms = ["qrcode", "shippingbox.fill", "doc.text.fill", "gift.fill"]
            let coords = [(pad + bw / 2, by1), (cw - pad - bw / 2, by1), (pad + bw / 2, by2), (cw - pad - bw / 2, by2)]
            for i in 0..<4 {
                addFrame(.bentoSquare, x: coords[i].0, y: coords[i].1, w: bw, h: bh)
                addIcon(bSyms[i], x: coords[i].0 - bw / 2 + 26, y: coords[i].1 - 16, size: 22, tone: i == 3 ? .amber : .accent)
                addBadge(bTitles[i], x: coords[i].0, y: coords[i].1 + 20, w: bw - 16, h: 22, style: .plainText, tone: .neutral)
            }

            // Bottom Dock
            addFrame(.floatingDock, x: midX, y: ch - 44, w: fullW, h: 54)

        // =====================================================================
        // 4. SÀN TMĐT & APP DỊCH VỤ (Shopee, Lazada, Tiki, Grab, Be, Dịch Vụ Pro)
        // =====================================================================
        case "ecom_orange", "lazada_blue", "tiki_sky", "service_pro", "super_green", "be_yellow":
            // Search Bar + Cart & Chat Icons
            addFrame(.searchBar, x: pad + (fullW - 76) / 2, y: 40, w: fullW - 76, h: 40)
            addIcon("cart.fill", x: cw - pad - 48, y: 40, size: 22, tone: .accent)
            addIcon("bubble.right.fill", x: cw - pad - 14, y: 40, size: 22, tone: .neutral)

            // Promo Banner 16:9
            addFrame(.media16x9, x: midX, y: 146, w: fullW, h: 144)
            addBadge("MALL", x: pad + 44, y: 98, w: 62, h: 24, style: .solidPill, tone: .red)
            addBadge("-50% HOT", x: pad + 120, y: 98, w: 86, h: 24, style: .solidPill, tone: .amber)
            addBadge("Freeship · Auto 10s", x: pad + 92, y: 192, w: 146, h: 26, style: .dotPill, tone: .green)

            // 4 Category Shortcuts
            let gap = 10.0
            let sw = (fullW - gap * 3) / 4.0
            let sy = 264.0
            let sIcons = ["bolt.fill", "shippingbox.fill", "ticket.fill", "gift.fill"]
            for i in 0..<4 {
                let sx = pad + Double(i) * (sw + gap) + sw / 2
                addFrame(.shortcutTile, x: sx, y: sy, w: sw, h: 66)
                addIcon(sIcons[i], x: sx, y: sy, size: 24, tone: i == 0 ? .amber : .accent)
            }

            // 2x2 Product / Service Cards
            let bw = (fullW - gap) / 2.0
            let bh = 104.0
            let by1 = 368.0
            let by2 = by1 + bh + gap
            let pTags = ["HOT", "Auto 10s", "★ 5.0", "VIP"]
            let pTones: [StudioSemanticTone] = [.red, .green, .amber, .accent]
            let pCoords = [(pad + bw / 2, by1), (cw - pad - bw / 2, by1), (pad + bw / 2, by2), (cw - pad - bw / 2, by2)]
            for i in 0..<4 {
                addFrame(.bentoSquare, x: pCoords[i].0, y: pCoords[i].1, w: bw, h: bh)
                addBadge(pTags[i], x: pCoords[i].0 - bw / 2 + 44, y: pCoords[i].1 - 28, w: 68, h: 22, style: .softPill, tone: pTones[i])
                addIcon("bag.fill", x: pCoords[i].0 + bw / 2 - 26, y: pCoords[i].1 + 26, size: 20, tone: .accent)
            }

            addFrame(.floatingDock, x: midX, y: ch - 44, w: fullW, h: 54)

        // =====================================================================
        // 5. CRYPTO & TRADING (Binance, OKX, Bybit, Coinbase, MetaMask, TradingView...)
        // =====================================================================
        case "binance_gold", "okx_black", "bybit_amber", "coinbase_blue", "metamask_fox",
             "phantom_sol", "tradingview", "bloomberg_pro", "robinhood_neo", "trust_wallet", "tonkeeper":
            // Top Trading Pair Header
            addIcon("bitcoinsign.circle.fill", x: pad + 18, y: 40, size: 28, tone: .amber)
            addBadge("BTC / USDT", x: pad + 88, y: 40, w: 106, h: 24, style: .plainText, tone: .neutral)
            addBadge("+5.82%", x: cw - pad - 96, y: 40, w: 68, h: 24, style: .softPill, tone: .green)
            addBadge("SPOT", x: cw - pad - 28, y: 40, w: 52, h: 24, style: .outlinePill, tone: .amber)

            // Main Chart Hero Card
            addFrame(.heroCard, x: midX, y: 174, w: fullW, h: 204)
            addIcon("chart.line.uptrend.xyaxis", x: midX, y: 162, size: 64, tone: .green)
            let tfs = ["15m", "1H", "4H", "1D"]
            for i in 0..<4 {
                addBadge(tfs[i], x: pad + 38 + Double(i) * 58, y: 246, w: 48, h: 24, style: .softPill, tone: i == 1 ? .accent : .neutral)
            }

            // 3 KPI Tiles
            let gap = 9.0
            let tw = (fullW - gap * 2) / 3.0
            let ky = 328.0
            let kVals = ["$98.4K", "+12.4%", "24h Vol"]
            let kTones: [StudioSemanticTone] = [.neutral, .green, .amber]
            for i in 0..<3 {
                let kx = pad + Double(i) * (tw + gap) + tw / 2
                addFrame(.kpiThirdTile, x: kx, y: ky, w: tw, h: 72)
                addBadge(kVals[i], x: kx, y: ky, w: tw - 10, h: 24, style: .plainText, tone: kTones[i])
            }

            // Buy / Sell Dual Buttons
            let bw = (fullW - 10) / 2.0
            let by = 408.0
            addFrame(.miniBtnPrimary, x: pad + bw / 2, y: by, w: bw, h: 46, accent: true)
            addBadge("MUA / LONG", x: pad + bw / 2, y: by, w: 120, h: 26, style: .solidPill, tone: .green)

            addFrame(.miniBtnSub, x: cw - pad - bw / 2, y: by, w: bw, h: 46)
            addBadge("BÁN / SHORT", x: cw - pad - bw / 2, y: by, w: 120, h: 26, style: .solidPill, tone: .red)

            // Order Row
            addFrame(.singleRow, x: midX, y: 474, w: fullW, h: 50)
            addIcon("arrow.2.squarepath", x: pad + 26, y: 474, size: 20, tone: .accent)
            addBadge("Lệnh đang mở · 20x", x: pad + 118, y: 474, w: 150, h: 22, style: .plainText, tone: .neutral)

            addFrame(.floatingDock, x: midX, y: ch - 44, w: fullW, h: 54)

        // =====================================================================
        // 6. CHAT & CỘNG ĐỒNG (Telegram, Discord, Zalo, WhatsApp)
        // =====================================================================
        case "telegram_night", "discord_dark", "zalo_clean", "whatsapp_dark":
            addBadge(theme.name, x: pad + 64, y: 38, w: 120, h: 26, style: .plainText, tone: .neutral)
            addIcon("plus.circle.fill", x: cw - pad - 18, y: 38, size: 24, tone: .accent)

            addFrame(.searchBar, x: midX, y: 82, w: fullW, h: 38)

            // 5 Online Avatars with Green Dots
            let avStep = fullW / 5.0
            for i in 0..<5 {
                let ax = pad + avStep * (Double(i) + 0.5)
                addFrame(.avatarSmall, x: ax, y: 140, w: 46, h: 46)
                addIcon("circle.fill", x: ax + 16, y: 156, size: 11, tone: .green)
            }

            // 4 Chat Rows
            let chatNames = ["Nhóm Admin", "Khách VIP 3", "Thông báo Bot", "Hỗ trợ 24/7"]
            let unread = ["99+", "3", "12", ""]
            for i in 0..<4 {
                let ry = 216.0 + Double(i) * 76.0
                addFrame(.richRow, x: midX, y: ry, w: fullW, h: 66)
                addBadge(chatNames[i], x: pad + 114, y: ry - 10, w: 124, h: 22, style: .plainText, tone: .neutral)
                addBadge("10:4\(i)", x: cw - pad - 34, y: ry - 12, w: 48, h: 18, style: .plainText, tone: .neutral)
                if !unread[i].isEmpty {
                    addBadge(unread[i], x: cw - pad - 34, y: ry + 12, w: 40, h: 22, style: .solidPill, tone: .accent)
                }
            }

            addFrame(.floatingDock, x: midX, y: ch - 44, w: fullW, h: 54)

        // =====================================================================
        // 7. SOCIAL FEED (Instagram, Threads/X, Facebook, Pinterest, Reddit)
        // =====================================================================
        case "instagram_rose", "threads_x", "facebook_blue", "pinterest_red", "reddit_orange":
            addBadge(theme.name, x: pad + 62, y: 38, w: 118, h: 26, style: .plainText, tone: .neutral)
            addIcon("heart.fill", x: cw - pad - 52, y: 38, size: 22, tone: .red)
            addIcon("paperplane.fill", x: cw - pad - 18, y: 38, size: 22, tone: .accent)

            // Stories Avatars
            let stStep = fullW / 5.0
            for i in 0..<5 {
                let ax = pad + stStep * (Double(i) + 0.5)
                addFrame(.avatarSmall, x: ax, y: 94, w: 50, h: 50)
            }

            // Main Post Card
            addFrame(.avatarSmall, x: pad + 20, y: 152, w: 34, h: 34)
            addBadge("@creator.pro", x: pad + 92, y: 152, w: 108, h: 22, style: .plainText, tone: .neutral)
            addIcon("checkmark.seal.fill", x: pad + 150, y: 152, size: 16, tone: .cyan)

            addFrame(.media16x9, x: midX, y: 274, w: fullW, h: 204)

            // Like / Comment / Share / Bookmark Row
            let ay = 398.0
            addIcon("heart.fill", x: pad + 20, y: ay, size: 24, tone: .red)
            addIcon("bubble.left.fill", x: pad + 56, y: ay, size: 22, tone: .neutral)
            addIcon("paperplane.fill", x: pad + 92, y: ay, size: 22, tone: .neutral)
            addIcon("bookmark.fill", x: cw - pad - 18, y: ay, size: 22, tone: .amber)
            addBadge("24.8K lượt thích", x: pad + 72, y: ay + 30, w: 128, h: 20, style: .plainText, tone: .neutral)

            addFrame(.floatingDock, x: midX, y: ch - 44, w: fullW, h: 54)

        // =====================================================================
        // 8. MUSIC, CINEMA & STREAMING (Spotify, Apple Music, Netflix, YouTube, Twitch)
        // =====================================================================
        case "spotify_dark", "apple_music", "netflix_cine", "youtube_dark", "twitch_purple":
            addBadge("Tất cả", x: pad + 38, y: 40, w: 68, h: 26, style: .solidPill, tone: .accent)
            addBadge("Xu hướng", x: pad + 120, y: 40, w: 82, h: 26, style: .softPill, tone: .neutral)
            addBadge("LIVE", x: pad + 200, y: 40, w: 62, h: 26, style: .dotPill, tone: .red)
            addIcon("magnifyingglass", x: cw - pad - 18, y: 40, size: 22, tone: .neutral)

            // Featured Cover Hero
            addFrame(.media16x9, x: midX, y: 158, w: fullW, h: 178)
            addBadge("HD 4K", x: pad + 44, y: 94, w: 64, h: 22, style: .outlinePill, tone: .accent)
            addIcon("play.circle.fill", x: midX, y: 158, size: 52, tone: .accent)

            // 2x2 Playlist / Video Grid
            let gap = 10.0
            let bw = (fullW - gap) / 2.0
            let bh = 90.0
            let by1 = 310.0
            let by2 = by1 + bh + gap
            let mCoords = [(pad + bw / 2, by1), (cw - pad - bw / 2, by1), (pad + bw / 2, by2), (cw - pad - bw / 2, by2)]
            for i in 0..<4 {
                addFrame(.bentoSquare, x: mCoords[i].0, y: mCoords[i].1, w: bw, h: bh)
                addIcon(i % 2 == 0 ? "music.note" : "play.fill", x: mCoords[i].0, y: mCoords[i].1, size: 24, tone: .accent)
            }

            // Mini Player Bar
            let py = ch - 110
            addFrame(.singleRow, x: midX, y: py, w: fullW, h: 52)
            addIcon("music.note", x: pad + 26, y: py, size: 20, tone: .accent)
            addBadge("Đang phát · Mix Pro", x: pad + 114, y: py, w: 144, h: 22, style: .plainText, tone: .neutral)
            addIcon("heart.fill", x: cw - pad - 58, y: py, size: 20, tone: .red)
            addIcon("play.fill", x: cw - pad - 24, y: py, size: 20, tone: .neutral)

            addFrame(.floatingDock, x: midX, y: ch - 44, w: fullW, h: 54)

        // =====================================================================
        // 9. GAMING & ESPORTS HUB
        // =====================================================================
        case "esports_rgb", "razer_toxic", "rog_crimson", "playstation", "xbox_green", "nintendo_red", "synthwave", "gameboy_8bit":
            addFrame(.avatarSmall, x: pad + 20, y: 40, w: 38, h: 38)
            addBadge("LV. 99", x: pad + 78, y: 40, w: 62, h: 24, style: .solidPill, tone: .amber)
            addBadge("ONLINE", x: pad + 158, y: 40, w: 78, h: 24, style: .dotPill, tone: .green)
            addIcon("trophy.fill", x: cw - pad - 20, y: 40, size: 22, tone: .amber)

            addFrame(.media16x9, x: midX, y: 154, w: fullW, h: 164)
            addIcon("gamecontroller.fill", x: midX, y: 142, size: 48, tone: .accent)
            addBadge("PLAY NOW", x: midX, y: 206, w: 112, h: 28, style: .solidPill, tone: .accent)

            let gap = 9.0
            let tw = (fullW - gap * 2) / 3.0
            let sy = 286.0
            let stats = ["RANK S", "18ms", "WIN 78%"]
            let stTones: [StudioSemanticTone] = [.purple, .green, .amber]
            for i in 0..<3 {
                let sx = pad + Double(i) * (tw + gap) + tw / 2
                addFrame(.kpiThirdTile, x: sx, y: sy, w: tw, h: 72)
                addBadge(stats[i], x: sx, y: sy, w: tw - 8, h: 24, style: .softPill, tone: stTones[i])
            }

            let bw = (fullW - 10) / 2.0
            addFrame(.bentoSquare, x: pad + bw / 2, y: 394, w: bw, h: 112)
            addIcon("flame.fill", x: pad + bw / 2, y: 394, size: 28, tone: .red)
            addFrame(.bentoSquare, x: cw - pad - bw / 2, y: 394, w: bw, h: 112)
            addIcon("bolt.shield.fill", x: cw - pad - bw / 2, y: 394, size: 28, tone: .accent)

            addFrame(.floatingDock, x: midX, y: ch - 44, w: fullW, h: 54)

        // =====================================================================
        // 10. LUXURY, APPLE LIGHT, NOTION, PASTEL, HEALTH & LIFESTYLE BENTO
        // =====================================================================
        default:
            addBadge(theme.name, x: pad + 72, y: 40, w: 132, h: 26, style: .plainText, tone: .neutral)
            addBadge(theme.badge, x: cw - pad - 42, y: 40, w: 68, h: 24, style: .solidPill, tone: .accent)

            // Hero Card + Status Pill + Progress
            addFrame(.heroCard, x: midX, y: 150, w: fullW, h: 154)
            addBadge("ONLINE", x: pad + 56, y: 102, w: 82, h: 24, style: .dotPill, tone: .green)
            addIcon("crown.fill", x: cw - pad - 32, y: 102, size: 22, tone: .amber)
            addFrame(.progressThin, x: midX, y: 196, w: fullW - 32, h: 14)

            // Asymmetric Bento (1 Tall Left + 2 Small Right)
            let gap = 10.0
            let bw = (fullW - gap) / 2.0
            let smallH = 88.0
            let bigH = smallH * 2 + gap
            let topBento = 248.0

            addFrame(.bentoTall, x: pad + bw / 2, y: topBento + bigH / 2, w: bw, h: bigH)
            addIcon("sparkles", x: pad + bw / 2, y: topBento + bigH / 2 - 14, size: 32, tone: .accent)
            addBadge("VIP PRO", x: pad + bw / 2, y: topBento + bigH / 2 + 32, w: 82, h: 24, style: .softPill, tone: .accent)

            addFrame(.bentoSquare, x: cw - pad - bw / 2, y: topBento + smallH / 2, w: bw, h: smallH)
            addIcon("star.fill", x: cw - pad - bw / 2, y: topBento + smallH / 2, size: 26, tone: .amber)

            addFrame(.bentoSquare, x: cw - pad - bw / 2, y: topBento + smallH + gap + smallH / 2, w: bw, h: smallH)
            addIcon("checkmark.seal.fill", x: cw - pad - bw / 2, y: topBento + smallH + gap + smallH / 2, size: 26, tone: .green)

            // Quick Action Bar + Dock
            addFrame(.singleRow, x: midX, y: topBento + bigH + 40, w: fullW, h: 50)
            addBadge("Bắt đầu ngay", x: midX, y: topBento + bigH + 40, w: 120, h: 26, style: .solidPill, tone: .accent)
            addFrame(.floatingDock, x: midX, y: ch - 44, w: fullW, h: 54)
        }

        return out
    }
}

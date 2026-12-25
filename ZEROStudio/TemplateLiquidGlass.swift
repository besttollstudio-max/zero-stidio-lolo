import SwiftUI

extension AppTemplateBuilder {
    static func buildLiquidGlassApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addGlassDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 4.0
            let items: [(String, String, String)] = [
                ("house.fill", "Home OS", "lg_home"),
                ("bolt.fill", "Tự động", "lg_auto"),
                ("shield.fill", "An ninh", "lg_sec"),
                ("sparkles", "Apple AI", "lg_ai")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 4, h: 14, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }

        // 1. iOS 26 LIQUID GLASS SMART HOME & CONTROL CENTER OS (WEATHER · 4 SCENES · LIGHT/AC TILES · HOMEPOD MINI!)
        let pHome = PageCraft(id: "lg_home", name: "Liquid Glass · OS", contentHeight: 980, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.badge("Sky Villa · iOS 26", x: pad + 78, y: 27, w: 152, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pHome.icon("bell.badge.fill", x: cw - pad - 18, y: 27, size: 19, tone: .accent, tap: .showPushBanner, targetPage: "lg_sec", altText: "Smart Home · Cửa chính đã tự khóa 🔒", altTone: .green, toast: "Chế độ An Ninh Đêm vừa kích hoạt lúc 22:00!", pin: .top)

        // Weather & Ambient Climate Glass Hero
        pHome.frame(.heroCard, x: midX, y: 126, w: fullW, h: 118, radius: 22, surface: .glass)
        pHome.icon("sun.max.fill", x: pad + 32, y: 110, size: 28, tone: .amber)
        pHome.badge("22°C · Hà Nội", x: pad + 114, y: 102, w: 132, h: 24, style: .plainText, tone: .onColor)
        pHome.badge("Trong nhà 24°C · Độ ẩm 54%", x: pad + 144, y: 128, w: 196, h: 15, style: .plainText, tone: .muted)
        pHome.badge("AQI 28 Tốt", x: cw - pad - 54, y: 102, w: 88, h: 22, style: .softPill, tone: .green)
        pHome.badge("4 thiết bị đang bật · 1.2 kW", x: pad + 112, y: 162, w: 204, h: 15, style: .plainText, tone: .accent)

        // 4 Kịch Bản Nhanh Vuốt Ngang (Chào Sáng · Tập Trung · Xem Phim · Ngủ Đêm)
        let scenes = [("☀️ Chào Sáng", true), ("💻 Tập Trung", false), ("🎬 Xem Phim", false), ("🌙 Ngủ Đêm", false)]
        for (i, sc) in scenes.enumerated() {
            pHome.badge(sc.0, x: pad + 60.0 + Double(i) * 120.0, y: 214, w: 112, h: 32, style: sc.1 ? .solidPill : .outlinePill, tone: .accent, hScroll: "lg_scenes", radio: "lg_sc_r", isDefault: sc.1, altStyle: sc.1 ? .outlinePill : .solidPill)
        }

        // Lưới 2×2 Điều Khiển Thiết Bị Thông Minh (Bấm Bật/Tắt + Thanh Kéo Nhiệt Độ!)
        let devices: [(String, String, String, StudioSemanticTone, Bool)] = [
            ("sun.max.fill", "Đèn Phòng Khách", "Đang bật · 80%", .amber, true),
            ("snowflake", "Điều Hòa 24°C", "Làm mát êm", .cyan, true),
            ("lock.fill", "Khóa Cửa Chính", "Đã khóa an toàn", .green, true),
            ("hifispeaker.fill", "HomePod Stereo", "Đang phát Chill", .accent, false)
        ]
        for (idx, dv) in devices.enumerated() {
            let r = idx / 2; let c = idx % 2
            let dx = (c == 0) ? (pad + halfW / 2) : (cw - pad - halfW / 2)
            let dy = 304.0 + Double(r) * 116.0
            pHome.frame(.bentoSquare, x: dx, y: dy, w: halfW, h: 104, accent: dv.4 && idx == 0, radius: 20, surface: .glass, tap: .toggleState, toast: "Đã chuyển trạng thái \(dv.1) ✓")
            pHome.icon(dv.0, x: dx - halfW / 2 + 24, y: dy - 24, size: 22, tone: dv.4 && idx == 0 ? .onColor : dv.3)
            pHome.frame(.switchToggle, x: dx + halfW / 2 - 30, y: dy - 24, w: 42, h: 22, accent: dv.4, toggled: dv.4, tap: .toggleState)
            pHome.badge(dv.1, x: dx, y: dy + 10, w: halfW - 14, h: 18, style: .plainText, tone: dv.4 && idx == 0 ? .onColor : .neutral)
            pHome.badge(dv.2, x: dx, y: dy + 32, w: halfW - 14, h: 14, style: .plainText, tone: dv.4 && idx == 0 ? .onColor : .muted)
        }

        // Thanh Trượt Điều Chỉnh Đèn & Điều Hòa + Mini Player Kính Lỏng
        pHome.badge("Độ sáng Đèn phòng khách", x: pad + 92, y: 498, w: 180, h: 17, style: .plainText, tone: .muted)
        pHome.frame(.sliderThin, x: midX, y: 530, w: fullW, h: 24)
        pHome.frame(.miniPlayerBar, x: midX, y: 598, w: fullW, h: 56, radius: 16, tap: .showToast, toast: "HomePod · Đang phát Midnight Jazz")
        pHome.badge("HomePod · Midnight Jazz", x: pad + 132, y: 598, w: 168, h: 18, style: .plainText, tone: .onColor)
        pHome.icon("pause.fill", x: cw - pad - 24, y: 598, size: 19, tone: .onColor, tap: .toggleState, altSymbol: "play.fill", altTone: .accent)
        addGlassDock(pHome, active: 0)

        // 2. TỰ ĐỘNG HÓA · 3. AN NINH CAMERA · 4. APPLE INTELLIGENCE AI
        let pAuto = PageCraft(id: "lg_auto", name: "Tự Động Hóa", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pAuto.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pAuto.badge("Tự động hóa Nhà", x: pad + 82, y: 27, w: 160, h: 22, style: .plainText, tone: .onColor, pin: .top)
        let autos = [("Về tới nhà → Bật đèn & AC 24°C", true), ("23:00 → Khóa cửa & Tắt toàn bộ đèn", true), ("Rời khỏi nhà → Bật Camera An Ninh", true)]
        for (i, a) in autos.enumerated() {
            let ay = 102.0 + Double(i) * 68.0
            pAuto.frame(.singleRow, x: midX, y: ay, w: fullW, h: 56, radius: 16, surface: .glass)
            pAuto.badge(a.0, x: pad + 132, y: ay, w: fullW - 92, h: 17, style: .plainText, tone: .onColor)
            pAuto.frame(.switchToggle, x: cw - pad - 36, y: ay, w: 48, h: 26, accent: true, toggled: a.1, tap: .toggleState)
        }
        addGlassDock(pAuto, active: 1)

        let pSec = PageCraft(id: "lg_sec", name: "An Ninh Villa", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pSec.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pSec.badge("An ninh & Camera", x: pad + 82, y: 27, w: 160, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pSec.badge("Mở Khóa Khẩn (Test Lỗi Cảm Biến)", x: midX, y: 102, w: fullW, h: 44, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "Yêu cầu Face ID Chủ Nhà", toast: "Mở khóa cửa chính từ xa yêu cầu xác thực sinh trắc học Face ID!")
        addGlassDock(pSec, active: 2)

        let pAi = PageCraft(id: "lg_ai", name: "Apple AI Control", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pAi.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pAi.badge("✨ AI Smart Assistant", x: pad + 92, y: 27, w: 178, h: 22, style: .plainText, tone: .cyan, pin: .top)
        let lgAiId = pAi.frame(.inputField, id: "lg_ai_in", x: midX, y: 98, w: fullW, h: 46, radius: 14, placeholder: "Ra lệnh nhà thông minh (vd: Tắt hết đèn)...")
        pAi.badge("Test Lệnh Trống", x: pad + halfW / 2, y: 168, w: halfW, h: 42, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: lgAiId, toast: "Nhập hoặc nói lệnh điều khiển nhà thông minh!")
        pAi.badge("Thực Thi AI", x: cw - pad - halfW / 2, y: 168, w: halfW, h: 42, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "lg_home", altText: "Đang thực thi kịch bản Smart Home...", toast: "Đã tối ưu toàn bộ thiết bị Sky Villa ✓")
        addGlassDock(pAi, active: 3)

        return [pHome.build(), pAuto.build(), pSec.build(), pAi.build()]
    }
}

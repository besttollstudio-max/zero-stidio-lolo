import SwiftUI

extension AppTemplateBuilder {
    static func buildEsportsApp(theme: StudioThemePack, cw: Double, ch: Double) -> [StudioPage] {
        let pad = 14.0
        let fullW = cw - pad * 2
        let midX = cw / 2.0
        let halfW = (fullW - 10.0) / 2.0
        let dockH = 56.0
        let dockY = ch - dockH / 2.0

        func addEspDock(_ p: PageCraft, active: Int) {
            p.frame(.tabBarFlush, x: midX, y: dockY, w: cw, h: dockH, radius: 0, border: .none, pin: .bottom)
            let step = cw / 4.0
            let items: [(String, String, String)] = [
                ("gauge.medium", "Boost", "esp_home"),
                ("trophy.fill", "Giải Đấu", "esp_tour"),
                ("bolt.fill", "RGB Gear", "esp_gear"),
                ("person.2.fill", "Squad", "esp_squad")
            ]
            for (idx, it) in items.enumerated() {
                let ix = step * (Double(idx) + 0.5)
                p.icon(it.0, x: ix, y: dockY - 7, size: 19, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
                p.badge(it.1, x: ix, y: dockY + 13, w: step - 4, h: 14, style: .plainText, tone: active == idx ? .accent : .muted, tap: active == idx ? .none : .navigatePage, targetPage: it.2, pin: .bottom)
            }
        }

        // 1. ARMOURY / PRO GAMING TELEMETRY HUB (FPS · GPU TEMP · PING GAUGES + TURBO BOOST!)
        let pHome = PageCraft(id: "esp_home", name: "Esports · Boost", contentHeight: 960, builtHeight: ch, topBleed: true, topOverscroll: true, bottomBleed: true)
        pHome.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pHome.badge("ARMOURY PRO", x: pad + 68, y: 27, w: 126, h: 22, style: .plainText, tone: .accent, pin: .top)
        pHome.badge("240 FPS", x: cw - pad - 92, y: 27, w: 72, h: 22, style: .dotPill, tone: .green, motion: .pulse, pin: .top)
        pHome.icon("bell.badge.fill", x: cw - pad - 18, y: 27, size: 19, tone: .amber, tap: .showPushBanner, targetPage: "esp_tour", altText: "Esports · Trận Chung Kết Bắt Đầu!", altTone: .red, toast: "T1 vs Gen.G · Game 5 BO5 đang Live 482K người xem!", pin: .top)

        // 3 Đồng Hồ Telemetry (GPU 68°C · CPU 42% · PING 9ms)
        pHome.frame(.heroCard, x: midX, y: 140, w: fullW, h: 146, radius: 14, border: .bold)
        pHome.badge("HYPER-TURBO PERFORMANCE MODE", x: pad + 132, y: 88, w: 244, h: 16, style: .plainText, tone: .accent)
        let gauges: [(String, String, String, StudioSemanticTone)] = [("68", "68°C", "GPU 4090", .amber), ("42", "42%", "CPU Load", .accent), ("12", "9ms", "Ping SG", .green)]
        let gStep = fullW / 3.0
        for (i, g) in gauges.enumerated() {
            let gx = pad + gStep * (Double(i) + 0.5)
            pHome.frame(.ringGauge, x: gx, y: 144, w: 68, h: 68, placeholder: g.0)
            pHome.badge(g.1, x: gx, y: 144, w: 48, h: 17, style: .plainText, tone: g.3)
            pHome.badge(g.2, x: gx, y: 192, w: gStep - 6, h: 14, style: .plainText, tone: .muted)
        }

        // Game Mode Profile Switcher (Silent | Balanced | Turbo | Overclock)
        let espModeId = "esp_mode_cta"
        let modes = [("Silent", "Chế độ Im Lặng · 60 FPS"), ("Turbo", "Kích Hoạt Turbo · 240 FPS"), ("Overclock", "Ép Xung Max · 360 FPS")]
        let m3 = (fullW - 12) / 3.0
        for (i, m) in modes.enumerated() {
            let mx = pad + Double(i) * (m3 + 6) + m3 / 2.0
            pHome.badge(m.0, x: mx, y: 242, w: m3, h: 32, style: i == 1 ? .solidPill : .outlinePill, tone: .accent, targetPiece: espModeId, radio: "esp_m_r", isDefault: i == 1, altStyle: i == 1 ? .outlinePill : .solidPill, syncText: m.1)
        }
        pHome.badge("Kích Hoạt Turbo · 240 FPS", id: espModeId, x: midX, y: 294, w: fullW, h: 42, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "esp_home", altText: "Boosting GPU Clock + Fan 100%...", toast: "Turbo Mode Active · 240 FPS Locked ✓")

        // FPS Frame Time Chart
        pHome.badge("Real-time Frame Rate (FPS)", x: pad + 98, y: 344, w: 192, h: 18, style: .plainText, tone: .onColor)
        pHome.frame(.metricChart, x: midX, y: 422, w: fullW, h: 118, radius: 12, motion: .pulse)

        // Live Match Bracket Card
        pHome.badge("Live Tournament · BO5", x: pad + 88, y: 506, w: 174, h: 19, style: .plainText, tone: .onColor)
        pHome.frame(.richRow, x: midX, y: 568, w: fullW, h: 76, radius: 14, tap: .navigatePage, targetPage: "esp_tour")
        pHome.badge("T1  2 — 2  GEN.G", x: pad + 98, y: 554, w: 168, h: 22, style: .plainText, tone: .onColor)
        pHome.badge("LCK Finals · Map 5 Live · 482K viewers", x: pad + 158, y: 582, w: 248, h: 15, style: .plainText, tone: .accent)
        pHome.badge("LIVE", x: cw - pad - 36, y: 568, w: 54, h: 22, style: .dotPill, tone: .red, motion: .pulse)
        addEspDock(pHome, active: 0)

        // 2. GIẢI ĐẤU · 3. RGB GEAR & DPI · 4. SQUAD LFG
        let pTour = PageCraft(id: "esp_tour", name: "Giải Đấu", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pTour.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pTour.badge("Esports Brackets", x: pad + 82, y: 27, w: 160, h: 22, style: .plainText, tone: .onColor, pin: .top)
        pTour.frame(.videoPlayer, x: midX, y: 172, w: fullW, h: 192, accent: true, radius: 14)
        pTour.badge("T1 vs Gen.G · Game 5 Decider", x: pad + 126, y: 292, w: 238, h: 19, style: .plainText, tone: .onColor)
        addEspDock(pTour, active: 1)

        let pGear = PageCraft(id: "esp_gear", name: "RGB Gear & DPI", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pGear.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pGear.badge("RGB & Mouse DPI", x: pad + 82, y: 27, w: 160, h: 22, style: .plainText, tone: .accent, pin: .top)
        pGear.frame(.heroCard, x: midX, y: 138, w: fullW, h: 132, radius: 14)
        pGear.badge("Mouse Sensitivity · 1600 DPI · 8000Hz", x: pad + 148, y: 102, w: 268, h: 18, style: .plainText, tone: .onColor)
        pGear.frame(.sliderThin, x: midX, y: 152, w: fullW - 28, h: 24)
        pGear.badge("Test Overheat Warning", x: midX, y: 242, w: fullW, h: 42, style: .outlinePill, tone: .red, tap: .showErrorAlert, altText: "GPU Thermal Throttling (92°C)", toast: "Nhiệt độ GPU vượt ngưỡng an toàn khi ép xung. Đã tự động tăng tốc quạt lên 100%!")
        addEspDock(pGear, active: 2)

        let pSqd = PageCraft(id: "esp_squad", name: "Tìm Squad LFG", contentHeight: 740, builtHeight: ch, topBleed: true, bottomBleed: true)
        pSqd.frame(.headerBar, x: midX, y: 27, w: cw, h: 54, accent: true, radius: 0, border: .none, pin: .top)
        pSqd.badge("Squad Room (4/5)", x: pad + 82, y: 27, w: 160, h: 22, style: .plainText, tone: .onColor, pin: .top)
        let espCodeId = pSqd.frame(.inputField, id: "esp_room_code", x: midX, y: 92, w: fullW, h: 44, radius: 12, placeholder: "Nhập mã phòng thi đấu (vd: LCK-2026)...")
        pSqd.badge("Test Mã Sai", x: pad + halfW / 2, y: 158, w: halfW, h: 42, style: .outlinePill, tone: .red, tap: .triggerShakeError, targetPiece: espCodeId, toast: "Mã phòng thi đấu không tồn tại!")
        pSqd.badge("Vào Phòng", x: cw - pad - halfW / 2, y: 158, w: halfW, h: 42, style: .solidPill, tone: .accent, tap: .showLoadingThen, targetPage: "esp_home", altText: "Đang kết nối Server 9ms...", toast: "Đã vào Squad Room ✓")
        addEspDock(pSqd, active: 3)

        return [pHome.build(), pTour.build(), pGear.build(), pSqd.build()]
    }
}

import Foundation
import SwiftUI

enum DashboardSubScreen: Equatable {
    case menu
    case serviceItems(platformId: String)
    case orderForm(platformId: String, itemId: String)
    case orderRun(orderId: String)
    case settings
}

@MainActor
final class DashboardViewModel: ObservableObject {
    @Published var profile: ClientProfile = .empty
    @Published var services: [ServicePlatform] = DefaultCatalog.services
    @Published var notice: ServerNotice? = nil
    @Published var serverVersion: String = ZeroAPIClient.clientVersion
    @Published var pingMs: Int? = nil
    @Published var subScreen: DashboardSubScreen = .menu
    @Published var isSyncing: Bool = false
    @Published var isSavingProfile: Bool = false
    @Published var toast: ZeroToast? = nil

    // Trạng thái Form đặt đơn & Luồng chạy dịch vụ 60fps
    @Published var orderForm: OrderFormState = .empty
    @Published var clientOrders: [ClientOrder] = []

    private var toastTask: Task<Void, Never>?
    private var orderTickerTask: Task<Void, Never>?

    private static let logTimeFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "HH:mm:ss"
        return df
    }()

    func applySnapshot(_ snap: ClientSnapshot, fallbackPing: Int? = nil) {
        profile = snap.profile
        services = snap.services
        notice = snap.notice
        serverVersion = snap.serverVersion
        if let ms = snap.latencyMs {
            pingMs = ms
        } else if let fb = fallbackPing {
            pingMs = fb
        }
    }

    func clearAll() {
        toastTask?.cancel()
        orderTickerTask?.cancel()
        orderTickerTask = nil
        profile = .empty
        services = DefaultCatalog.services
        notice = nil
        subScreen = .menu
        orderForm = .empty
        clientOrders = []
        isSyncing = false
        isSavingProfile = false
        toast = nil
    }

    var activePlatform: ServicePlatform? {
        switch subScreen {
        case .serviceItems(let pid), .orderForm(let pid, _):
            return services.first(where: { $0.id == pid })
        default:
            return nil
        }
    }

    var activeOrder: ClientOrder? {
        guard case .orderRun(let oid) = subScreen else { return nil }
        return clientOrders.first(where: { $0.id == oid })
    }

    var latestRunningOrder: ClientOrder? {
        clientOrders.first(where: { $0.isActive })
    }

    var localRunningCount: Int {
        clientOrders.filter { $0.isActive }.count
    }

    var displayOrdersRunning: Int {
        max(profile.ordersRunning, localRunningCount)
    }

    var displayOrdersTotal: Int {
        max(profile.ordersTotal, clientOrders.count)
    }

    // MARK: - Navigation

    func openPlatform(_ plat: ServicePlatform) {
        guard plat.enabled else {
            ZeroHaptics.error()
            showToast("\(plat.name) đang tạm bảo trì", kind: .error)
            return
        }
        ZeroHaptics.light()
        toast = nil
        withAnimation(.spring(response: 0.34, dampingFraction: 0.88)) {
            subScreen = .serviceItems(platformId: plat.id)
        }
    }

    func openOrderForm(platform: ServicePlatform, item: ServiceItem) {
        guard platform.enabled && item.enabled else {
            ZeroHaptics.error()
            showToast("Gói dịch vụ này đang bảo trì", kind: .error)
            return
        }
        ZeroHaptics.light()
        toast = nil
        orderForm = OrderFormState.initial(platform: platform, item: item)
        withAnimation(.spring(response: 0.34, dampingFraction: 0.88)) {
            subScreen = .orderForm(platformId: platform.id, itemId: item.id)
        }
    }

    func openOrderRun(orderId: String) {
        guard clientOrders.contains(where: { $0.id == orderId }) else { return }
        ZeroHaptics.light()
        toast = nil
        withAnimation(.spring(response: 0.34, dampingFraction: 0.88)) {
            subScreen = .orderRun(orderId: orderId)
        }
    }

    func openLatestOrderIfAvailable() {
        if let active = latestRunningOrder {
            openOrderRun(orderId: active.id)
        } else if let first = clientOrders.first {
            openOrderRun(orderId: first.id)
        }
    }

    func openSettings() {
        ZeroHaptics.light()
        toast = nil
        withAnimation(.spring(response: 0.34, dampingFraction: 0.88)) {
            subScreen = .settings
        }
    }

    func backToMenu() {
        ZeroHaptics.light()
        toast = nil
        withAnimation(.spring(response: 0.34, dampingFraction: 0.88)) {
            subScreen = .menu
        }
    }

    func backFromOrderForm() {
        ZeroHaptics.light()
        toast = nil
        let pid = orderForm.platformId
        withAnimation(.spring(response: 0.34, dampingFraction: 0.88)) {
            if services.contains(where: { $0.id == pid }) {
                subScreen = .serviceItems(platformId: pid)
            } else {
                subScreen = .menu
            }
        }
    }

    func backFromOrderRun() {
        ZeroHaptics.light()
        toast = nil
        let pid = activeOrder?.platformId ?? ""
        withAnimation(.spring(response: 0.34, dampingFraction: 0.88)) {
            if !pid.isEmpty, services.contains(where: { $0.id == pid }) {
                subScreen = .serviceItems(platformId: pid)
            } else {
                subScreen = .menu
            }
        }
    }

    // MARK: - Order Creation & Live 60fps Engine

    func submitOrderForm() {
        let meta = orderForm.meta
        let targetTrim = orderForm.target.trimmingCharacters(in: .whitespacesAndNewlines)
        if targetTrim.count < 4 {
            ZeroHaptics.error()
            showToast("Nhập Link hoặc ID mục tiêu hợp lệ", kind: .error)
            return
        }

        let delayTrim = orderForm.delayText.trimmingCharacters(in: .whitespacesAndNewlines)
        let delayVal: Int
        if delayTrim.isEmpty {
            delayVal = 0
        } else if let parsed = Int(delayTrim), (0...3600).contains(parsed) {
            delayVal = parsed
        } else {
            ZeroHaptics.error()
            showToast("Time Delay hợp lệ từ 0 đến 3600 giây", kind: .error)
            return
        }

        if case .text = meta.extra {
            let cleanExtra = orderForm.extraText.trimmingCharacters(in: .whitespacesAndNewlines)
            if cleanExtra.count < 2 {
                ZeroHaptics.error()
                showToast("Nhập nội dung bình luận trước khi đặt", kind: .error)
                return
            }
        }

        let qtyTrim = orderForm.qtyText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let qtyVal = Int(qtyTrim), qtyVal >= meta.minQty && qtyVal <= meta.maxQty else {
            ZeroHaptics.error()
            showToast("Số lượng hợp lệ từ \(meta.minQty) đến \(meta.maxQty)", kind: .error)
            return
        }

        let totalCost = orderForm.totalPrice
        let paidAmount: Int
        let previewMode: Bool
        if profile.balance >= totalCost && totalCost > 0 {
            profile.balance -= totalCost
            paidAmount = totalCost
            previewMode = false
        } else {
            paidAmount = 0
            previewMode = true
        }

        let prefix = ServiceMetaCatalog.orderPrefix(for: orderForm.platformId)
        let randNum = Int.random(in: 1000...9999)
        let orderId = "\(prefix)-\(randNum)"
        let now = Date()

        let newOrder = ClientOrder(
            id: orderId,
            platformId: orderForm.platformId,
            platformName: orderForm.platformName,
            itemId: orderForm.itemId,
            itemName: orderForm.itemName,
            target: targetTrim,
            cleanTarget: ServiceMetaCatalog.cleanTarget(targetTrim),
            extraDisplay: orderForm.extraDisplay,
            delaySec: delayVal,
            delayRem: delayVal,
            nextRunDate: nil,
            pausedDelayRem: 0,
            qty: qtyVal,
            done: 0,
            failCount: 0,
            price: totalCost,
            paidAmount: paidAmount,
            isPreviewMode: previewMode,
            state: .queued,
            createdAt: now,
            lastStepAt: now,
            logs: [],
            nextLogSeq: 0,
            lastLogPulseId: UUID()
        )

        clientOrders.insert(newOrder, at: 0)
        ZeroHaptics.success()
        toast = nil

        withAnimation(.spring(response: 0.36, dampingFraction: 0.86)) {
            subScreen = .orderRun(orderId: orderId)
        }
        ensureOrderTickerRunning()
    }

    func togglePauseOrder(orderId: String) {
        guard let idx = clientOrders.firstIndex(where: { $0.id == orderId }) else { return }
        let now = Date()
        let st = clientOrders[idx].state
        let dSec = clientOrders[idx].delaySec

        if st == .paused {
            clientOrders[idx].state = .running
            clientOrders[idx].lastStepAt = now
            if dSec > 0 {
                let rem = clientOrders[idx].pausedDelayRem > 0 ? clientOrders[idx].pausedDelayRem : TimeInterval(dSec)
                clientOrders[idx].nextRunDate = now.addingTimeInterval(rem)
                clientOrders[idx].delayRem = max(1, Int(ceil(rem)))
            }
            ZeroHaptics.light()
            showToast("✓ Đã tiếp tục chạy đơn #\(orderId)", kind: .ok, duration: 2.0)
            ensureOrderTickerRunning()
        } else if st == .running || st == .queued {
            clientOrders[idx].state = .paused
            if dSec > 0 {
                let rem: TimeInterval
                if st == .queued || clientOrders[idx].nextRunDate == nil {
                    rem = TimeInterval(dSec)
                } else {
                    rem = max(0, clientOrders[idx].nextRunDate!.timeIntervalSince(now))
                }
                clientOrders[idx].pausedDelayRem = rem
                clientOrders[idx].delayRem = max(0, Int(ceil(rem)))
            }
            ZeroHaptics.light()
            showToast("○ Đã tạm dừng đơn #\(orderId)", kind: .info, duration: 2.0)
        }
    }

    func cancelOrder(orderId: String) {
        guard let idx = clientOrders.firstIndex(where: { $0.id == orderId }) else { return }
        guard !clientOrders[idx].isFinished else { return }

        let qty = max(1, clientOrders[idx].qty)
        let done = max(0, min(qty, clientOrders[idx].done))
        let paid = clientOrders[idx].paidAmount
        let refund: Int = (paid > 0 && qty > done)
            ? Int((Double(paid) * Double(qty - done) / Double(qty)).rounded())
            : 0

        withAnimation(.easeOut(duration: 0.22)) {
            clientOrders[idx].state = .canceled
            clientOrders[idx].delayRem = 0
        }

        if refund > 0 {
            profile.balance += refund
            ZeroHaptics.medium()
            showToast("✓ Đã hủy #\(orderId) · Hoàn +\(ZeroMoney.format(refund))", kind: .info, duration: 3.0)
        } else {
            ZeroHaptics.medium()
            showToast("○ Đã hủy đơn #\(orderId)", kind: .info, duration: 2.4)
        }
    }

    func reorder(from order: ClientOrder) {
        let plat = services.first(where: { $0.id == order.platformId })
            ?? ServicePlatform(id: order.platformId, name: order.platformName, enabled: true, items: [])
        let item = plat.items.first(where: { $0.id == order.itemId })
            ?? ServiceItem(id: order.itemId, name: order.itemName, enabled: true)
        openOrderForm(platform: plat, item: item)
    }

    private func ensureOrderTickerRunning() {
        guard orderTickerTask == nil else { return }
        orderTickerTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 100_000_000) // 10Hz logic tick; GPU renders 60/120fps
                guard let self else { break }
                let stillNeedsTick = self.tickOrders()
                if !stillNeedsTick {
                    break
                }
            }
            await MainActor.run { [weak self] in
                self?.orderTickerTask = nil
            }
        }
    }

    private func tickOrders() -> Bool {
        let now = Date()
        var anyRunningOrQueued = false

        for idx in clientOrders.indices {
            let st = clientOrders[idx].state
            guard st == .queued || st == .running else { continue }
            anyRunningOrQueued = true

            let qty = max(1, clientOrders[idx].qty)
            let dSec = max(0, clientOrders[idx].delaySec)

            if st == .queued {
                if now.timeIntervalSince(clientOrders[idx].createdAt) >= 0.8 {
                    withAnimation(.easeOut(duration: 0.25)) {
                        clientOrders[idx].state = .running
                        clientOrders[idx].lastStepAt = now
                        if dSec > 0 {
                            clientOrders[idx].nextRunDate = now.addingTimeInterval(TimeInterval(dSec))
                            clientOrders[idx].delayRem = dSec
                        }
                    }
                }
                continue
            }

            // State == .running
            if dSec > 0 {
                let nextDate = clientOrders[idx].nextRunDate ?? now
                let rem = nextDate.timeIntervalSince(now)
                if rem <= 0 {
                    fireStep(at: idx, now: now, qty: qty, dSec: dSec)
                } else {
                    let remSec = max(1, Int(ceil(rem)))
                    if remSec != clientOrders[idx].delayRem {
                        clientOrders[idx].delayRem = remSec
                    }
                }
            } else {
                // Time Delay == 0s: nhịp đều 0.82s để mỗi dòng trồi lên nối tiếp mượt mà
                if now.timeIntervalSince(clientOrders[idx].lastStepAt) >= 0.82 {
                    fireStep(at: idx, now: now, qty: qty, dSec: 0)
                }
            }
        }

        return anyRunningOrQueued
    }

    private func fireStep(at idx: Int, now: Date, qty: Int, dSec: Int) {
        clientOrders[idx].lastStepAt = now
        let isOk = Double.random(in: 0..<1) >= 0.14

        let lastUser = clientOrders[idx].logs.last?.actorName ?? ""
        var pickedUser = ServiceMetaCatalog.actorPool.randomElement() ?? "@Minh Anh"
        if pickedUser == lastUser, ServiceMetaCatalog.actorPool.count > 1 {
            let others = ServiceMetaCatalog.actorPool.filter { $0 != lastUser }
            pickedUser = others.randomElement() ?? pickedUser
        }

        let word = ServiceMetaCatalog.actionWord(
            itemId: clientOrders[idx].itemId,
            extraDisplay: clientOrders[idx].extraDisplay
        )
        let assignedSeq = clientOrders[idx].nextLogSeq
        clientOrders[idx].nextLogSeq = assignedSeq + 1

        let entry = OrderLogEntry(
            id: UUID(),
            seq: assignedSeq,
            timestamp: Self.logTimeFormatter.string(from: now),
            actorName: pickedUser,
            actionText: isOk ? "+1 \(word)" : "-1 \(word)",
            isSuccess: isOk,
            createdAt: now
        )

        let wasViewingThisOrder: Bool = {
            if case .orderRun(let activeId) = subScreen {
                return activeId == clientOrders[idx].id
            }
            return false
        }()

        // Nạp dòng mới ở trạng thái tĩnh (nằm sẵn ngay dưới mép khung), CreditRollLogBox sẽ tự kéo cả băng trồi lên 60/120fps
        clientOrders[idx].logs.append(entry)
        if clientOrders[idx].logs.count > 40 {
            clientOrders[idx].logs.removeFirst(clientOrders[idx].logs.count - 40)
        }
        clientOrders[idx].lastLogPulseId = entry.id

        if isOk {
            let newDone = min(qty, clientOrders[idx].done + 1)
            clientOrders[idx].done = newDone
            if newDone >= qty {
                withAnimation(.easeOut(duration: 0.25)) {
                    clientOrders[idx].state = .done
                }
                clientOrders[idx].delayRem = 0
                if wasViewingThisOrder {
                    ZeroHaptics.success()
                }
            } else if dSec > 0 {
                clientOrders[idx].nextRunDate = now.addingTimeInterval(TimeInterval(dSec))
                clientOrders[idx].delayRem = dSec
            }
        } else {
            clientOrders[idx].failCount += 1
            if dSec > 0 {
                clientOrders[idx].nextRunDate = now.addingTimeInterval(TimeInterval(dSec))
                clientOrders[idx].delayRem = dSec
            }
        }
    }

    // MARK: - Toast & Server Sync

    func showToast(_ message: String, kind: ZeroToastKind, duration: Double = 2.8) {
        toastTask?.cancel()
        withAnimation(.easeOut(duration: 0.2)) {
            toast = ZeroToast(message: message, kind: kind)
        }
        toastTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
            if Task.isCancelled { return }
            withAnimation(.easeIn(duration: 0.2)) {
                self?.toast = nil
            }
        }
    }

    func syncLive(silent: Bool = false, onSessionExpired: @escaping (String) -> Void) {
        guard !isSyncing else { return }
        isSyncing = true
        if !silent {
            ZeroHaptics.light()
        }

        Task { [weak self] in
            let res = await ZeroAPIClient.shared.fetchMe()
            guard let self else { return }
            self.isSyncing = false

            switch res {
            case .success(let snap):
                self.applySnapshot(snap)
                if !silent {
                    ZeroHaptics.success()
                    self.showToast("✓ Đã đồng bộ dữ liệu (\(snap.latencyMs ?? 0)ms)", kind: .ok, duration: 2.0)
                }
            case .failure(let err):
                if err.sessionExpired {
                    ZeroKeychain.clearSessionToken()
                    self.clearAll()
                    ZeroHaptics.error()
                    onSessionExpired(err.message)
                } else if !silent {
                    ZeroHaptics.error()
                    self.showToast(err.message, kind: .error)
                }
            }
        }
    }

    func saveProfileField(
        field: String,
        value: String,
        currentPassword: String = "",
        onSuccess: @escaping () -> Void,
        onSessionExpired: @escaping (String) -> Void
    ) {
        guard !isSavingProfile else { return }
        isSavingProfile = true
        ZeroHaptics.light()

        Task { [weak self] in
            let res = await ZeroAPIClient.shared.updateProfile(
                field: field,
                value: value,
                currentPassword: currentPassword
            )
            guard let self else { return }
            self.isSavingProfile = false

            switch res {
            case .success(let payload):
                self.applySnapshot(payload.snapshot)
                ZeroHaptics.success()
                self.showToast("✓ \(payload.message)", kind: .ok, duration: 2.6)
                onSuccess()
            case .failure(let err):
                if err.sessionExpired {
                    ZeroKeychain.clearSessionToken()
                    self.clearAll()
                    ZeroHaptics.error()
                    onSessionExpired(err.message)
                } else {
                    ZeroHaptics.error()
                    self.showToast(err.message, kind: .error, duration: 3.0)
                }
            }
        }
    }

    func performLogout(onDone: @escaping () -> Void) {
        ZeroHaptics.light()
        Task { [weak self] in
            await ZeroAPIClient.shared.logout()
            guard let self else { return }
            self.clearAll()
            onDone()
        }
    }
}

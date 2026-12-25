import SwiftUI

struct OrderRunCard: View {
    @ObservedObject var vm: DashboardViewModel
    let order: ClientOrder

    @State private var confirmCancel: Bool = false
    @State private var bezelGlow: Double = 0.0

    var body: some View {
        VStack(spacing: 12) {
            // 1. Header: Đơn Hàng • #FB-xxxx | ← Quay lại
            HStack {
                Text("Đơn Hàng • #\(order.id)")
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .foregroundColor(ZeroTheme.cyan)
                    .lineLimit(1)

                Spacer(minLength: 8)

                Button(action: {
                    confirmCancel = false
                    vm.backFromOrderRun()
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 11, weight: .semibold))
                        Text("Quay lại")
                            .font(.system(size: 12, weight: .medium, design: .monospaced))
                    }
                    .foregroundColor(ZeroTheme.textMuted)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(ZeroTheme.bgInput)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                .buttonStyle(.plain)
            }

            Rectangle()
                .fill(ZeroTheme.hairline)
                .frame(height: 1)

            // 2. Tên dịch vụ + Mục tiêu rút gọn + Pill trạng thái động
            HStack(alignment: .center, spacing: 8) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("\(order.platformName) • \(order.itemName)")
                        .font(.system(size: 13.5, weight: .semibold, design: .monospaced))
                        .foregroundColor(ZeroTheme.textWhite)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)

                    HStack(spacing: 6) {
                        Text(order.cleanTarget)
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundColor(ZeroTheme.textMuted)
                            .lineLimit(1)
                            .truncationMode(.middle)

                        if !order.extraDisplay.isEmpty {
                            Text("· \(order.extraDisplay)")
                                .font(.system(size: 11, weight: .medium, design: .monospaced))
                                .foregroundColor(ZeroTheme.cyan)
                                .lineLimit(1)
                        }
                    }
                }

                Spacer(minLength: 6)

                OrderStatusPill(state: order.state)
            }

            // 3. Thanh tiến trình 60fps + Bộ đếm ngược Time Delay
            VStack(spacing: 7) {
                HStack(spacing: 8) {
                    HStack(spacing: 2) {
                        Text("\(order.done)")
                            .fontWeight(.bold)
                            .foregroundColor(accentColor)
                        Text("/\(order.qty)")
                            .foregroundColor(ZeroTheme.textMuted)
                    }
                    .font(.system(size: 13, design: .monospaced))
                    .monospacedDigit()

                    Spacer(minLength: 6)

                    HStack(spacing: 8) {
                        if order.state == .running && order.delaySec > 0 && order.done < order.qty {
                            HStack(spacing: 4) {
                                LiveSpinArc(color: ZeroTheme.amber, size: 10)
                                Text("\(order.delayRem)s")
                                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                                    .monospacedDigit()
                                    .foregroundColor(ZeroTheme.amber)
                            }
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(ZeroTheme.badgeAmberBg)
                            .clipShape(Capsule())
                        } else if order.state == .paused && order.delaySec > 0 && order.delayRem > 0 {
                            Text("◉ \(order.delayRem)s")
                                .font(.system(size: 11.5, weight: .semibold, design: .monospaced))
                                .monospacedDigit()
                                .foregroundColor(ZeroTheme.amber)
                        }

                        Text("\(order.percent)%")
                            .font(.system(size: 13, weight: .bold, design: .monospaced))
                            .monospacedDigit()
                            .foregroundColor(accentColor)
                            .frame(minWidth: 38, alignment: .trailing)
                    }
                }

                LiveProgressBar(
                    progress: order.progress,
                    color: accentColor,
                    isShimmering: order.state == .running
                )
            }

            // 4. Khung Luồng Chạy 4 Cột Tĩnh Trồi Từ Đáy Lên Kiểu Credit Cuối Phim (60fps GPU)
            CreditRollLogBox(order: order, bezelGlow: bezelGlow)

            // 5. Đáy khung: Xác nhận hủy 2 bước hoặc Hàng nút hành động
            if confirmCancel {
                VStack(spacing: 9) {
                    Text("Xác nhận hủy đơn #\(order.id)?")
                        .font(.system(size: 12.5, weight: .semibold, design: .monospaced))
                        .foregroundColor(ZeroTheme.red)

                    HStack(spacing: 10) {
                        Button(action: {
                            confirmCancel = false
                            vm.cancelOrder(orderId: order.id)
                        }) {
                            Text("Xác nhận hủy")
                                .font(.system(size: 13, weight: .bold, design: .monospaced))
                                .foregroundColor(ZeroTheme.red)
                                .frame(maxWidth: .infinity)
                                .frame(height: 40)
                                .background(ZeroTheme.badgeRedBg)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .stroke(ZeroTheme.red.opacity(0.55), lineWidth: 1)
                                )
                        }
                        .buttonStyle(ZeroScaleButtonStyle())

                        Button(action: {
                            ZeroHaptics.light()
                            withAnimation(.easeOut(duration: 0.18)) {
                                confirmCancel = false
                            }
                        }) {
                            Text("Không")
                                .font(.system(size: 13, weight: .medium, design: .monospaced))
                                .foregroundColor(ZeroTheme.textPrimary)
                                .frame(width: 92, height: 40)
                                .background(ZeroTheme.bgBtnMuted)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                        .buttonStyle(ZeroScaleButtonStyle())
                    }
                }
                .padding(11)
                .background(ZeroTheme.bgInput)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(ZeroTheme.red.opacity(0.35), lineWidth: 1)
                )
                .transition(.opacity.combined(with: .scale(scale: 0.97)))
            } else {
                actionButtonsRow
            }

            if let toast = vm.toast {
                ZeroToastBanner(toast: toast)
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
            }
        }
        .padding(14)
        .background(ZeroTheme.bgInner)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(ZeroTheme.borderInner.opacity(0.65), lineWidth: 1)
        )
        .onChange(of: order.lastLogPulseId) { _ in
            // Nhịp sáng cyan dịu dọc viền đáy khi dòng mới bắt đầu trồi lên từ mép dưới
            withAnimation(.easeOut(duration: 0.20)) {
                bezelGlow = 1.0
            }
            withAnimation(.easeInOut(duration: 0.65).delay(0.20)) {
                bezelGlow = 0.0
            }
        }
    }

    private var accentColor: Color {
        switch order.state {
        case .running:  return ZeroTheme.cyan
        case .queued:   return ZeroTheme.amber
        case .paused:   return ZeroTheme.amber
        case .done:     return ZeroTheme.green
        case .canceled: return ZeroTheme.textMuted
        }
    }

    @ViewBuilder
    private var actionButtonsRow: some View {
        if order.isFinished {
            HStack(spacing: 10) {
                Button(action: {
                    vm.reorder(from: order)
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 12.5))
                        Text("Đặt Đơn Mới")
                            .font(.system(size: 13, weight: .bold, design: .monospaced))
                    }
                    .foregroundColor(ZeroTheme.green)
                    .frame(maxWidth: .infinity)
                    .frame(height: 42)
                    .background(ZeroTheme.badgeGreenBg)
                    .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 11, style: .continuous)
                            .stroke(ZeroTheme.green.opacity(0.5), lineWidth: 1)
                    )
                }
                .buttonStyle(ZeroScaleButtonStyle())

                Button(action: {
                    vm.backToMenu()
                }) {
                    Text("Về Menu")
                        .font(.system(size: 13, weight: .semibold, design: .monospaced))
                        .foregroundColor(ZeroTheme.textWhite)
                        .frame(maxWidth: .infinity)
                        .frame(height: 42)
                        .background(ZeroTheme.bgBtnPrimary)
                        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 11, style: .continuous)
                                .stroke(ZeroTheme.cyan.opacity(0.5), lineWidth: 1)
                        )
                }
                .buttonStyle(ZeroScaleButtonStyle())
            }
        } else {
            let isPaused = order.state == .paused
            HStack(spacing: 10) {
                Button(action: {
                    vm.togglePauseOrder(orderId: order.id)
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: isPaused ? "play.fill" : "pause.fill")
                            .font(.system(size: 12))
                        Text(isPaused ? "Tiếp Tục" : "Tạm Dừng")
                            .font(.system(size: 13, weight: .bold, design: .monospaced))
                    }
                    .foregroundColor(isPaused ? ZeroTheme.green : ZeroTheme.amber)
                    .frame(maxWidth: .infinity)
                    .frame(height: 42)
                    .background(isPaused ? ZeroTheme.badgeGreenBg : ZeroTheme.badgeAmberBg)
                    .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 11, style: .continuous)
                            .stroke((isPaused ? ZeroTheme.green : ZeroTheme.amber).opacity(0.5), lineWidth: 1)
                    )
                }
                .buttonStyle(ZeroScaleButtonStyle())

                Button(action: {
                    ZeroHaptics.light()
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) {
                        confirmCancel = true
                    }
                }) {
                    HStack(spacing: 5) {
                        Image(systemName: "xmark.octagon.fill")
                            .font(.system(size: 12))
                        Text("Hủy Đơn")
                            .font(.system(size: 13, weight: .semibold, design: .monospaced))
                    }
                    .foregroundColor(ZeroTheme.red)
                    .frame(maxWidth: .infinity)
                    .frame(height: 42)
                    .background(ZeroTheme.badgeRedBg)
                    .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 11, style: .continuous)
                            .stroke(ZeroTheme.red.opacity(0.45), lineWidth: 1)
                    )
                }
                .buttonStyle(ZeroScaleButtonStyle())
            }
        }
    }
}

// MARK: - Credit-Roll Live Stream Box (60fps/120fps True Rising Tape)

private struct CreditRollLogBox: View {
    let order: ClientOrder
    let bezelGlow: Double

    // Thông số hình học chuẩn khớp tuyệt đối:
    // 5 hàng hiển thị (30pt) + 4 khoảng cách (6pt) + lề trên/dưới (6pt x 2) = 186pt.
    // Dòng mới (delta = +1) có tâm tại 165 + 36 = 201pt -> mép trên nằm đúng 186pt (ẩn hoàn toàn ngay dưới mép khung)
    // rồi cả băng trồi mượt từng pixel từ đáy lên trên ở 60/120fps.
    private let boxHeight: CGFloat = 186
    private let rowHeight: CGFloat = 30
    private let rowSpacing: CGFloat = 6
    private let bottomPadding: CGFloat = 6
    private let mountedBufferCount: Int = 9

    @State private var scrollPos: CGFloat

    private var rowPitch: CGFloat { rowHeight + rowSpacing }
    private var bottomSlotY: CGFloat { boxHeight - bottomPadding - rowHeight * 0.5 }

    init(order: ClientOrder, bezelGlow: Double) {
        self.order = order
        self.bezelGlow = bezelGlow
        _scrollPos = State(initialValue: CGFloat(order.latestSeq))
    }

    var body: some View {
        let mountedLogs = Array(order.logs.suffix(mountedBufferCount))

        ZStack(alignment: .bottom) {
            ZeroTheme.bgInput

            // Băng luồng chạy luôn được giữ cố định (không swap nhánh view ở lượt đầu)
            GeometryReader { geo in
                ZStack {
                    ForEach(mountedLogs) { entry in
                        CreditLogRow(entry: entry, isNewest: entry.seq == order.latestSeq)
                            .frame(width: max(10, geo.size.width - 18), height: rowHeight)
                            .position(
                                x: geo.size.width * 0.5,
                                y: bottomSlotY + CGFloat(entry.seq) * rowPitch
                            )
                            .transition(.identity)
                    }
                }
                .frame(width: geo.size.width, height: geo.size.height)
                .offset(y: -scrollPos * rowPitch)
            }
            .clipped()
            // Mặt nạ GPU: dòng mới nổi dịu ngay mép đáy, sáng rõ ở giữa/đáy, tan mịn hoàn toàn khi trôi lên đỉnh
            .mask(
                LinearGradient(
                    gradient: Gradient(stops: [
                        .init(color: Color.white.opacity(0.00), location: 0.00),
                        .init(color: Color.white.opacity(0.30), location: 0.14),
                        .init(color: Color.white.opacity(0.75), location: 0.32),
                        .init(color: Color.white,               location: 0.48),
                        .init(color: Color.white,               location: 0.93),
                        .init(color: Color.white.opacity(0.00), location: 1.00)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
            )

            // Trạng thái chờ ban đầu (mờ êm đi khi dòng đầu tiên bắt đầu trồi lên)
            emptyStreamPlaceholder
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .opacity(order.logs.isEmpty ? 1.0 : 0.0)
                .animation(.easeOut(duration: 0.28), value: order.logs.isEmpty)
                .allowsHitTesting(false)

            // Vệt sáng viền đáy nhá dịu mỗi khi dòng mới chui lên từ dưới mép khung
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [
                            ZeroTheme.cyan.opacity(0.0),
                            ZeroTheme.cyan.opacity(0.85 * bezelGlow),
                            ZeroTheme.cyan.opacity(0.0)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(height: 1.8)
        }
        .frame(height: boxHeight)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(
                    bezelGlow > 0.1 ? ZeroTheme.hairlineGlow.opacity(0.75) : ZeroTheme.hairline,
                    lineWidth: 1
                )
        )
        .onChange(of: order.id) { _ in
            scrollPos = CGFloat(order.latestSeq)
        }
        .onChange(of: order.latestSeq) { newSeq in
            guard newSeq >= 0 else {
                scrollPos = -1
                return
            }
            // Đẩy sang nhịp runloop kế tiếp để dòng mới kịp gắn sẵn bên dưới mép đáy (y = 201pt)
            // rồi Core Animation kéo cả băng trồi mượt lên trên ở full 60/120fps.
            let target = CGFloat(newSeq)
            let anim: Animation = order.delaySec == 0
                ? .timingCurve(0.25, 0.86, 0.35, 1.0, duration: 0.78)
                : .timingCurve(0.16, 1.0, 0.30, 1.0, duration: 0.88)

            DispatchQueue.main.async {
                withAnimation(anim) {
                    scrollPos = target
                }
            }
        }
    }

    @ViewBuilder
    private var emptyStreamPlaceholder: some View {
        HStack(spacing: 8) {
            if order.state == .running && order.delaySec > 0 {
                LiveSpinArc(color: ZeroTheme.amber, size: 13)
                Text("Chờ Time Delay \(order.delayRem)s cho lượt đầu...")
                    .foregroundColor(ZeroTheme.amber)
            } else if order.state == .paused {
                Circle()
                    .fill(ZeroTheme.amber)
                    .frame(width: 7, height: 7)
                Text(order.delaySec > 0 && order.delayRem > 0 ? "Đang tạm dừng (còn \(order.delayRem)s)" : "Đang tạm dừng...")
                    .foregroundColor(ZeroTheme.amber)
            } else if order.state == .canceled {
                Image(systemName: "nosign")
                    .foregroundColor(ZeroTheme.red)
                Text("Đơn hàng đã hủy")
                    .foregroundColor(ZeroTheme.textMuted)
            } else {
                LiveSpinArc(color: ZeroTheme.cyan, size: 13)
                Text("Đang khởi tạo luồng tương tác...")
                    .foregroundColor(ZeroTheme.textMuted)
            }
        }
        .font(.system(size: 12, weight: .medium, design: .monospaced))
        .monospacedDigit()
        .padding(.horizontal, 12)
    }
}

private struct CreditLogRow: View {
    let entry: OrderLogEntry
    let isNewest: Bool

    @State private var highlightRise: Bool = true

    var body: some View {
        HStack(spacing: 8) {
            Text(entry.timestamp)
                .font(.system(size: 11, design: .monospaced))
                .monospacedDigit()
                .foregroundColor(ZeroTheme.textMuted)
                .frame(width: 58, alignment: .leading)

            Text(entry.actorName)
                .font(.system(size: 12, weight: .medium, design: .monospaced))
                .foregroundColor(entry.isSuccess ? ZeroTheme.textPrimary : ZeroTheme.textMuted)
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(entry.actionText)
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundColor(entry.isSuccess ? ZeroTheme.cyan : ZeroTheme.red)
                .lineLimit(1)
                .frame(minWidth: 64, alignment: .trailing)

            Text(entry.isSuccess ? "Ok" : "Lỗi")
                .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                .foregroundColor(entry.isSuccess ? ZeroTheme.green : ZeroTheme.red)
                .frame(width: 28, alignment: .trailing)
        }
        .padding(.horizontal, 8)
        .frame(height: 30)
        .background(
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(isNewest && highlightRise ? ZeroTheme.bgRise : Color.clear)
        )
        .onAppear {
            withAnimation(.easeOut(duration: 1.05)) {
                highlightRise = false
            }
        }
    }
}

// MARK: - Isolated 60fps Leaf Views (Zero Re-render Overhead)

private struct LiveProgressBar: View {
    let progress: Double
    let color: Color
    let isShimmering: Bool

    var body: some View {
        GeometryReader { geo in
            let filledW = max(progress > 0 ? 8 : 0, geo.size.width * CGFloat(progress))
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(ZeroTheme.barTrack.opacity(0.55))

                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [color.opacity(0.75), color],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: filledW)
                    .overlay(
                        Group {
                            if isShimmering && filledW > 20 {
                                TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { timeline in
                                    let t = timeline.date.timeIntervalSinceReferenceDate
                                    let phase = CGFloat(t.truncatingRemainder(dividingBy: 1.8) / 1.8)
                                    let beamX = -40 + phase * (filledW + 80)
                                    LinearGradient(
                                        colors: [.clear, Color.white.opacity(0.5), .clear],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                    .frame(width: 44)
                                    .offset(x: beamX - filledW * 0.5)
                                }
                            }
                        }
                        .clipShape(Capsule())
                    )
                    .animation(.spring(response: 0.36, dampingFraction: 0.86), value: progress)
            }
        }
        .frame(height: 6.5)
    }
}

private struct OrderStatusPill: View {
    let state: OrderState

    var body: some View {
        HStack(spacing: 5) {
            switch state {
            case .running:
                LivePulseDot(color: ZeroTheme.cyan)
                Text("Đang chạy")
            case .queued:
                LiveSpinArc(color: ZeroTheme.amber, size: 10)
                Text("Khởi tạo")
            case .paused:
                Circle()
                    .fill(ZeroTheme.amber)
                    .frame(width: 6.5, height: 6.5)
                Text("Tạm dừng")
            case .done:
                Image(systemName: "checkmark")
                    .font(.system(size: 10, weight: .bold))
                Text("Hoàn tất")
            case .canceled:
                Image(systemName: "nosign")
                    .font(.system(size: 10, weight: .bold))
                Text("Đã hủy")
            }
        }
        .font(.system(size: 11, weight: .bold, design: .monospaced))
        .foregroundColor(fgColor)
        .padding(.horizontal, 9)
        .padding(.vertical, 5)
        .background(bgColor)
        .clipShape(Capsule())
    }

    private var fgColor: Color {
        switch state {
        case .running:  return ZeroTheme.cyan
        case .queued:   return ZeroTheme.amber
        case .paused:   return ZeroTheme.amber
        case .done:     return ZeroTheme.green
        case .canceled: return ZeroTheme.textMuted
        }
    }

    private var bgColor: Color {
        switch state {
        case .running:  return ZeroTheme.badgeCyanBg
        case .queued:   return ZeroTheme.badgeAmberBg
        case .paused:   return ZeroTheme.badgeAmberBg
        case .done:     return ZeroTheme.badgeGreenBg
        case .canceled: return ZeroTheme.badgeMutedBg
        }
    }
}

struct LivePulseDot: View {
    let color: Color
    @State private var pulse = false

    var body: some View {
        Circle()
            .fill(color)
            .frame(width: 7, height: 7)
            .shadow(color: color.opacity(pulse ? 0.9 : 0.25), radius: pulse ? 4.5 : 1.5)
            .scaleEffect(pulse ? 1.15 : 0.9)
            .onAppear {
                withAnimation(.easeInOut(duration: 1.05).repeatForever(autoreverses: true)) {
                    pulse = true
                }
            }
    }
}

struct LiveSpinArc: View {
    let color: Color
    let size: CGFloat
    @State private var spinning = false

    var body: some View {
        Circle()
            .trim(from: 0.12, to: 0.84)
            .stroke(color, style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
            .frame(width: size, height: size)
            .rotationEffect(.degrees(spinning ? 360 : 0))
            .onAppear {
                withAnimation(.linear(duration: 0.9).repeatForever(autoreverses: false)) {
                    spinning = true
                }
            }
    }
}

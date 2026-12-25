import SwiftUI
import UIKit

private enum OrderFormFocus: Hashable {
    case target
    case delay
    case extraText
    case qty
}

struct OrderFormCard: View {
    @ObservedObject var vm: DashboardViewModel
    @FocusState private var focused: OrderFormFocus?

    private let delayPresets = [0, 3, 5, 10, 30]

    private var meta: ServiceMeta {
        vm.orderForm.meta
    }

    private var qtyPresets: [Int] {
        let base = [meta.minQty, meta.defaultQty, meta.defaultQty * 2, meta.defaultQty * 5]
        var seen: Set<Int> = []
        return base.filter { q in
            q >= meta.minQty && q <= meta.maxQty && seen.insert(q).inserted
        }
    }

    private var qtyOutOfRange: Bool {
        let q = vm.orderForm.qtyValue
        return q < meta.minQty || q > meta.maxQty
    }

    private var delayOutOfRange: Bool {
        guard let d = vm.orderForm.delayValue else { return true }
        return d < 0 || d > 3600
    }

    var body: some View {
        VStack(spacing: 12) {
            // Header: ĐẶT ĐƠN · <NỀN TẢNG> | ← Quay lại
            HStack {
                Text("ĐẶT ĐƠN · \(vm.orderForm.platformName.uppercased())")
                    .font(.system(size: 12.5, weight: .bold, design: .monospaced))
                    .foregroundColor(ZeroTheme.cyan)
                    .lineLimit(1)

                Spacer(minLength: 8)

                Button(action: {
                    focused = nil
                    vm.backFromOrderForm()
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

            // Tên dịch vụ + Đơn giá
            HStack(spacing: 8) {
                Text(vm.orderForm.itemName)
                    .font(.system(size: 14, weight: .semibold, design: .monospaced))
                    .foregroundColor(ZeroTheme.textWhite)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)

                Spacer(minLength: 6)

                Text("\(ZeroMoney.format(meta.unitPrice))/\(meta.unit)")
                    .font(.system(size: 11.5, weight: .semibold, design: .monospaced))
                    .monospacedDigit()
                    .foregroundColor(ZeroTheme.gold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(ZeroTheme.bgInput)
                    .clipShape(Capsule())
            }

            Rectangle()
                .fill(ZeroTheme.hairline)
                .frame(height: 1)

            // 1. Link / ID mục tiêu
            VStack(alignment: .leading, spacing: 6) {
                fieldHeader(title: "Link / ID", trailing: nil)

                HStack(spacing: 8) {
                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .fill(focused == .target ? ZeroTheme.cyan : Color.clear)
                        .frame(width: 3, height: 22)
                        .animation(.easeOut(duration: 0.16), value: focused == .target)

                    ZStack(alignment: .leading) {
                        if vm.orderForm.target.isEmpty {
                            Text(meta.targetPlaceholder)
                                .font(.system(size: 13.5, design: .monospaced))
                                .foregroundColor(ZeroTheme.placeholder)
                                .lineLimit(1)
                                .allowsHitTesting(false)
                        }
                        TextField("", text: $vm.orderForm.target)
                            .font(.system(size: 13.5, design: .monospaced))
                            .foregroundColor(focused == .target ? ZeroTheme.textWhite : ZeroTheme.textPrimary)
                            .tint(ZeroTheme.cyan)
                            .keyboardType(.URL)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled(true)
                            .focused($focused, equals: .target)
                            .submitLabel(.next)
                            .onSubmit { focused = .delay }
                    }
                    .frame(maxWidth: .infinity, minHeight: 42)

                    if vm.orderForm.target.isEmpty {
                        Button(action: {
                            if let clip = UIPasteboard.general.string?.trimmingCharacters(in: .whitespacesAndNewlines),
                               !clip.isEmpty {
                                ZeroHaptics.light()
                                vm.orderForm.target = clip
                            } else {
                                ZeroHaptics.error()
                                vm.showToast("Bộ nhớ tạm đang trống", kind: .info, duration: 1.6)
                            }
                        }) {
                            Text("Dán")
                                .font(.system(size: 11.5, weight: .semibold, design: .monospaced))
                                .foregroundColor(ZeroTheme.cyan)
                                .padding(.horizontal, 9)
                                .padding(.vertical, 5)
                                .background(ZeroTheme.bgBtnPrimary)
                                .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    } else {
                        Button(action: {
                            ZeroHaptics.light()
                            vm.orderForm.target = ""
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 14))
                                .foregroundColor(ZeroTheme.textMuted)
                                .frame(width: 28, height: 28)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 8)
                .background(focused == .target ? ZeroTheme.bgInputActive : ZeroTheme.bgInput)
                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .stroke(focused == .target ? ZeroTheme.cyan.opacity(0.55) : ZeroTheme.hairline, lineWidth: 1)
                )
            }

            // 2. Time Delay (giây)
            VStack(alignment: .leading, spacing: 6) {
                fieldHeader(title: "Time Delay", trailing: "0 – 3600 giây")

                HStack(spacing: 8) {
                    stepperButton(systemName: "minus") {
                        let cur = vm.orderForm.delayValue ?? 0
                        vm.orderForm.delayText = "\(max(0, cur - 1))"
                    }

                    HStack(spacing: 4) {
                        TextField("0", text: $vm.orderForm.delayText)
                            .font(.system(size: 14, weight: .semibold, design: .monospaced))
                            .monospacedDigit()
                            .multilineTextAlignment(.center)
                            .foregroundColor(delayOutOfRange ? ZeroTheme.red : ZeroTheme.textWhite)
                            .tint(ZeroTheme.cyan)
                            .keyboardType(.numberPad)
                            .focused($focused, equals: .delay)
                            .onChange(of: vm.orderForm.delayText) { newVal in
                                let filtered = newVal.filter { $0.isNumber }
                                if filtered != newVal {
                                    vm.orderForm.delayText = String(filtered.prefix(4))
                                } else if filtered.count > 4 {
                                    vm.orderForm.delayText = String(filtered.prefix(4))
                                }
                            }
                        Text("giây")
                            .font(.system(size: 12, design: .monospaced))
                            .foregroundColor(ZeroTheme.textMuted)
                    }
                    .frame(maxWidth: .infinity, minHeight: 40)
                    .background(focused == .delay ? ZeroTheme.bgInputActive : ZeroTheme.bgInput)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(
                                delayOutOfRange ? ZeroTheme.red.opacity(0.7) : (focused == .delay ? ZeroTheme.cyan.opacity(0.55) : ZeroTheme.hairline),
                                lineWidth: 1
                            )
                    )

                    stepperButton(systemName: "plus") {
                        let cur = vm.orderForm.delayValue ?? 0
                        vm.orderForm.delayText = "\(min(3600, cur + 1))"
                    }
                }

                HStack(spacing: 6) {
                    ForEach(delayPresets, id: \.self) { sec in
                        let selected = (vm.orderForm.delayValue ?? -1) == sec
                        Button(action: {
                            ZeroHaptics.selection()
                            withAnimation(.easeOut(duration: 0.16)) {
                                vm.orderForm.delayText = "\(sec)"
                            }
                        }) {
                            Text(sec == 0 ? "0s · Nhanh" : "\(sec)s")
                                .font(.system(size: 11, weight: selected ? .semibold : .medium, design: .monospaced))
                                .monospacedDigit()
                                .foregroundColor(selected ? ZeroTheme.cyan : ZeroTheme.textMuted)
                                .padding(.horizontal, 9)
                                .padding(.vertical, 5)
                                .frame(maxWidth: sec == 0 ? nil : .infinity)
                                .background(selected ? ZeroTheme.bgBtnPrimary : ZeroTheme.bgInput)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .stroke(selected ? ZeroTheme.cyan.opacity(0.5) : ZeroTheme.hairline, lineWidth: 1)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            // 3. Tùy chọn phụ (chỉ hiện ở các gói có extra: Cảm xúc / Giữ mắt / Thời hạn / Nội dung)
            extraSection

            // 4. Số lượng
            VStack(alignment: .leading, spacing: 6) {
                fieldHeader(title: "Số lượng", trailing: "\(meta.minQty) – \(meta.maxQty)")

                HStack(spacing: 8) {
                    stepperButton(systemName: "minus") {
                        let cur = vm.orderForm.qtyValue
                        let next = max(meta.minQty, (cur > 0 ? cur : meta.minQty) - meta.step)
                        vm.orderForm.qtyText = "\(next)"
                    }

                    HStack(spacing: 4) {
                        TextField("\(meta.defaultQty)", text: $vm.orderForm.qtyText)
                            .font(.system(size: 14, weight: .semibold, design: .monospaced))
                            .monospacedDigit()
                            .multilineTextAlignment(.center)
                            .foregroundColor(qtyOutOfRange ? ZeroTheme.red : ZeroTheme.textWhite)
                            .tint(ZeroTheme.cyan)
                            .keyboardType(.numberPad)
                            .focused($focused, equals: .qty)
                            .onChange(of: vm.orderForm.qtyText) { newVal in
                                let filtered = newVal.filter { $0.isNumber }
                                if filtered != newVal || filtered.count > 7 {
                                    vm.orderForm.qtyText = String(filtered.prefix(7))
                                }
                            }
                        Text(meta.unit)
                            .font(.system(size: 12, design: .monospaced))
                            .foregroundColor(ZeroTheme.textMuted)
                    }
                    .frame(maxWidth: .infinity, minHeight: 40)
                    .background(focused == .qty ? ZeroTheme.bgInputActive : ZeroTheme.bgInput)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(
                                qtyOutOfRange ? ZeroTheme.red.opacity(0.7) : (focused == .qty ? ZeroTheme.cyan.opacity(0.55) : ZeroTheme.hairline),
                                lineWidth: 1
                            )
                    )

                    stepperButton(systemName: "plus") {
                        let cur = vm.orderForm.qtyValue
                        let next = min(meta.maxQty, (cur > 0 ? cur : meta.minQty) + meta.step)
                        vm.orderForm.qtyText = "\(next)"
                    }
                }

                if !qtyPresets.isEmpty {
                    HStack(spacing: 6) {
                        ForEach(qtyPresets, id: \.self) { q in
                            let selected = vm.orderForm.qtyValue == q
                            Button(action: {
                                ZeroHaptics.selection()
                                withAnimation(.easeOut(duration: 0.16)) {
                                    vm.orderForm.qtyText = "\(q)"
                                }
                            }) {
                                Text("\(q)")
                                    .font(.system(size: 11, weight: selected ? .semibold : .medium, design: .monospaced))
                                    .monospacedDigit()
                                    .foregroundColor(selected ? ZeroTheme.cyan : ZeroTheme.textMuted)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 5)
                                    .background(selected ? ZeroTheme.bgBtnPrimary : ZeroTheme.bgInput)
                                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                                            .stroke(selected ? ZeroTheme.cyan.opacity(0.5) : ZeroTheme.hairline, lineWidth: 1)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            Rectangle()
                .fill(ZeroTheme.hairline)
                .frame(height: 1)

            // 5. Tạm tính & Số dư ví
            VStack(spacing: 6) {
                HStack(spacing: 8) {
                    HStack(spacing: 5) {
                        Text("Tạm tính:")
                            .foregroundColor(ZeroTheme.textMuted)
                        Text(ZeroMoney.format(vm.orderForm.totalPrice))
                            .fontWeight(.bold)
                            .monospacedDigit()
                            .foregroundColor(ZeroTheme.gold)
                    }
                    Spacer(minLength: 6)
                    HStack(spacing: 4) {
                        Text("Ví:")
                            .foregroundColor(ZeroTheme.textMuted)
                        Text(ZeroMoney.format(vm.profile.balance, compact: true))
                            .monospacedDigit()
                            .foregroundColor(vm.profile.balance >= vm.orderForm.totalPrice ? ZeroTheme.green : ZeroTheme.amber)
                    }
                }
                .font(.system(size: 13, design: .monospaced))

                if vm.profile.balance < vm.orderForm.totalPrice && vm.orderForm.totalPrice > 0 {
                    HStack(spacing: 6) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 10.5))
                        Text("Ví chưa đủ · Sẽ chạy ở chế độ xem trước luồng")
                            .font(.system(size: 11, design: .monospaced))
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                    }
                    .foregroundColor(ZeroTheme.amber)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }

            // 6. Nút Đặt Đơn Ngay & Hủy
            HStack(spacing: 10) {
                Button(action: {
                    focused = nil
                    vm.submitOrderForm()
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "play.fill")
                            .font(.system(size: 11.5))
                        Text("Đặt Đơn Ngay")
                            .font(.system(size: 13.5, weight: .bold, design: .monospaced))
                    }
                    .foregroundColor(ZeroTheme.green)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(ZeroTheme.badgeGreenBg)
                    .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 11, style: .continuous)
                            .stroke(ZeroTheme.green.opacity(0.5), lineWidth: 1)
                    )
                }
                .buttonStyle(ZeroScaleButtonStyle())

                Button(action: {
                    focused = nil
                    vm.backFromOrderForm()
                }) {
                    Text("Hủy")
                        .font(.system(size: 13, weight: .medium, design: .monospaced))
                        .foregroundColor(ZeroTheme.textMuted)
                        .frame(width: 82, height: 44)
                        .background(ZeroTheme.bgBtnMuted)
                        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 11, style: .continuous)
                                .stroke(ZeroTheme.hairline, lineWidth: 1)
                        )
                }
                .buttonStyle(ZeroScaleButtonStyle())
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
    }

    @ViewBuilder
    private var extraSection: some View {
        switch meta.extra {
        case .none:
            EmptyView()

        case .cycle(let label, let options, let mults):
            VStack(alignment: .leading, spacing: 6) {
                fieldHeader(title: label, trailing: vm.orderForm.extraDisplay)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 7) {
                        ForEach(Array(options.enumerated()), id: \.offset) { idx, opt in
                            let selected = vm.orderForm.extraIndex == idx
                            let multStr: String? = {
                                guard let mults = mults, idx < mults.count, mults[idx] > 1.0 else { return nil }
                                let m = mults[idx]
                                return m.truncatingRemainder(dividingBy: 1) == 0 ? "x\(Int(m))" : String(format: "x%.1f", m)
                            }()

                            Button(action: {
                                ZeroHaptics.selection()
                                withAnimation(.spring(response: 0.26, dampingFraction: 0.82)) {
                                    vm.orderForm.extraIndex = idx
                                }
                            }) {
                                HStack(spacing: 4) {
                                    Text(opt)
                                        .font(.system(size: 12, weight: selected ? .semibold : .medium, design: .monospaced))
                                        .foregroundColor(selected ? ZeroTheme.textWhite : ZeroTheme.textMuted)
                                    if let ms = multStr {
                                        Text(ms)
                                            .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                                            .foregroundColor(selected ? ZeroTheme.gold : ZeroTheme.textMuted)
                                    }
                                }
                                .padding(.horizontal, 11)
                                .padding(.vertical, 8)
                                .background(selected ? ZeroTheme.bgBtnPrimary : ZeroTheme.bgInput)
                                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                                        .stroke(selected ? ZeroTheme.cyan.opacity(0.6) : ZeroTheme.hairline, lineWidth: 1)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

        case .text(let label, let placeholder):
            VStack(alignment: .leading, spacing: 6) {
                let sampleCount = vm.orderForm.extraText
                    .split(separator: "|")
                    .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                    .filter { !$0.isEmpty }
                    .count
                fieldHeader(title: label, trailing: sampleCount > 0 ? "\(sampleCount) mẫu" : "Tách câu bằng |")

                HStack(spacing: 8) {
                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .fill(focused == .extraText ? ZeroTheme.cyan : Color.clear)
                        .frame(width: 3, height: 22)

                    ZStack(alignment: .leading) {
                        if vm.orderForm.extraText.isEmpty {
                            Text(placeholder)
                                .font(.system(size: 13.5, design: .monospaced))
                                .foregroundColor(ZeroTheme.placeholder)
                                .allowsHitTesting(false)
                        }
                        TextField("", text: $vm.orderForm.extraText)
                            .font(.system(size: 13.5, design: .monospaced))
                            .foregroundColor(ZeroTheme.textWhite)
                            .tint(ZeroTheme.cyan)
                            .focused($focused, equals: .extraText)
                            .submitLabel(.next)
                            .onSubmit { focused = .qty }
                    }
                    .frame(maxWidth: .infinity, minHeight: 42)
                }
                .padding(.horizontal, 8)
                .background(focused == .extraText ? ZeroTheme.bgInputActive : ZeroTheme.bgInput)
                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .stroke(focused == .extraText ? ZeroTheme.cyan.opacity(0.55) : ZeroTheme.hairline, lineWidth: 1)
                )
            }
        }
    }

    private func fieldHeader(title: String, trailing: String?) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 12, weight: .semibold, design: .monospaced))
                .foregroundColor(ZeroTheme.textMuted)
            Spacer()
            if let trailing = trailing {
                Text(trailing)
                    .font(.system(size: 11, design: .monospaced))
                    .monospacedDigit()
                    .foregroundColor(ZeroTheme.placeholder)
            }
        }
    }

    private func stepperButton(systemName: String, action: @escaping () -> Void) -> some View {
        Button(action: {
            ZeroHaptics.selection()
            action()
        }) {
            Image(systemName: systemName)
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(ZeroTheme.textPrimary)
                .frame(width: 40, height: 40)
                .background(ZeroTheme.bgBtnMuted)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(ZeroTheme.hairline, lineWidth: 1)
                )
        }
        .buttonStyle(ZeroScaleButtonStyle())
    }
}

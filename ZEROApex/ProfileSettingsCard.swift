import SwiftUI

private enum EditableProfileField: String, Equatable {
    case displayName = "display_name"
    case phone = "phone"
    case email = "email"
    case password = "password"

    var label: String {
        switch self {
        case .displayName: return "Tên hiển thị"
        case .phone:       return "Số điện thoại"
        case .email:       return "Email"
        case .password:    return "Đổi mật khẩu"
        }
    }

    var placeholder: String {
        switch self {
        case .displayName: return "Nhập tên hiển thị..."
        case .phone:       return "VD: 0912345678..."
        case .email:       return "VD: ten@gmail.com..."
        case .password:    return "Mật khẩu mới..."
        }
    }
}

struct ProfileSettingsCard: View {
    @ObservedObject var vm: DashboardViewModel
    let onSessionExpired: (String) -> Void
    let onLoggedOut: () -> Void

    @State private var editingField: EditableProfileField? = nil
    @State private var editValue: String = ""
    @State private var currentPassword: String = ""
    @State private var confirmNewPassword: String = ""
    @State private var confirmLogout: Bool = false
    @State private var pulse = false

    var body: some View {
        VStack(spacing: 12) {
            // Header
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "line.3.horizontal")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(ZeroTheme.cyan)
                    Text("CÀI ĐẶT HỒ SƠ")
                        .font(.system(size: 13, weight: .bold, design: .monospaced))
                        .foregroundColor(ZeroTheme.textWhite)
                }

                Spacer()

                Button(action: {
                    editingField = nil
                    confirmLogout = false
                    vm.backToMenu()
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

            // Banner danh tính online
            HStack {
                HStack(spacing: 8) {
                    Circle()
                        .fill(ZeroTheme.green)
                        .frame(width: 8, height: 8)
                        .shadow(color: ZeroTheme.green.opacity(pulse ? 0.85 : 0.25), radius: pulse ? 5 : 2)
                    Text("@\(vm.profile.username)")
                        .font(.system(size: 14, weight: .semibold, design: .monospaced))
                        .foregroundColor(ZeroTheme.textWhite)
                }

                Spacer()

                Text("ONLINE")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundColor(ZeroTheme.green)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(ZeroTheme.badgeGreenBg)
                    .clipShape(Capsule())
            }

            Rectangle()
                .fill(ZeroTheme.hairline)
                .frame(height: 1)

            // Nhóm EDIT (chỉnh sửa trực tiếp đồng bộ Neon DB)
            VStack(spacing: 8) {
                editableRow(
                    field: .displayName,
                    value: vm.profile.displayName.isEmpty ? "Chưa đặt" : vm.profile.displayName,
                    isEmpty: vm.profile.displayName.isEmpty
                )
                editableRow(
                    field: .phone,
                    value: vm.profile.phone.isEmpty ? "Chưa cập nhật" : vm.profile.phone,
                    isEmpty: vm.profile.phone.isEmpty
                )
                editableRow(
                    field: .email,
                    value: vm.profile.email.isEmpty ? "Chưa cập nhật" : vm.profile.email,
                    isEmpty: vm.profile.email.isEmpty
                )
                editableRow(
                    field: .password,
                    value: "•••••••• (Đổi MK)",
                    isEmpty: true
                )
            }

            if let activeEdit = editingField {
                inlineEditor(for: activeEdit)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }

            Rectangle()
                .fill(ZeroTheme.hairline)
                .frame(height: 1)

            // Nhóm INFO (chỉ xem, đồng bộ từ Server)
            VStack(spacing: 9) {
                infoRow(label: "Tài khoản", value: "@\(vm.profile.username)", valueColor: ZeroTheme.cyan)
                infoRow(
                    label: "Số dư / Nạp",
                    value: "\(ZeroMoney.format(vm.profile.balance, compact: true)) / \(ZeroMoney.format(vm.profile.totalTopup, compact: true))",
                    valueColor: vm.profile.balance > 0 ? ZeroTheme.gold : ZeroTheme.textMuted
                )
                infoRow(
                    label: "Đơn hàng",
                    value: "\(vm.profile.ordersRunning) chạy · \(vm.profile.ordersTotal) tổng",
                    valueColor: ZeroTheme.textPrimary
                )
                infoRow(label: "Ngày tham gia", value: vm.profile.joinedAt.isEmpty ? "--" : vm.profile.joinedAt, valueColor: ZeroTheme.textMuted)
                infoRow(
                    label: "Trạng thái",
                    value: vm.pingMs != nil ? "Đã xác thực · \(vm.pingMs!)ms" : "Đã xác thực · v\(vm.serverVersion)",
                    valueColor: ZeroTheme.green
                )
            }
            .padding(.horizontal, 4)

            Rectangle()
                .fill(ZeroTheme.hairline)
                .frame(height: 1)

            // Nhóm SESSION: Đăng xuất 2 bước
            if confirmLogout {
                VStack(spacing: 10) {
                    Text("Xác nhận đăng xuất tài khoản @\(vm.profile.username)?")
                        .font(.system(size: 12.5, weight: .medium, design: .monospaced))
                        .foregroundColor(ZeroTheme.red)
                        .multilineTextAlignment(.center)

                    HStack(spacing: 10) {
                        Button(action: {
                            vm.performLogout(onDone: onLoggedOut)
                        }) {
                            Text("Đăng xuất")
                                .font(.system(size: 13, weight: .semibold, design: .monospaced))
                                .foregroundColor(ZeroTheme.red)
                                .frame(maxWidth: .infinity)
                                .frame(height: 38)
                                .background(ZeroTheme.badgeRedBg)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .stroke(ZeroTheme.red.opacity(0.5), lineWidth: 1)
                                )
                        }
                        .buttonStyle(.plain)

                        Button(action: {
                            ZeroHaptics.light()
                            withAnimation(.easeOut(duration: 0.18)) {
                                confirmLogout = false
                            }
                        }) {
                            Text("Hủy")
                                .font(.system(size: 13, weight: .medium, design: .monospaced))
                                .foregroundColor(ZeroTheme.textPrimary)
                                .frame(maxWidth: .infinity)
                                .frame(height: 38)
                                .background(ZeroTheme.bgBtnMuted)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(12)
                .background(ZeroTheme.bgInput)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            } else {
                Button(action: {
                    ZeroHaptics.light()
                    editingField = nil
                    withAnimation(.easeOut(duration: 0.18)) {
                        confirmLogout = true
                    }
                }) {
                    HStack {
                        Text("Đăng xuất tài khoản")
                            .font(.system(size: 13.5, weight: .semibold, design: .monospaced))
                            .foregroundColor(ZeroTheme.red)
                        Spacer()
                        HStack(spacing: 4) {
                            Text("Thoát phiên")
                                .font(.system(size: 11.5, design: .monospaced))
                                .foregroundColor(ZeroTheme.textMuted)
                            Image(systemName: "chevron.right")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(ZeroTheme.red)
                        }
                    }
                    .padding(.horizontal, 12)
                    .frame(height: 44)
                    .background(ZeroTheme.badgeRedBg.opacity(0.65))
                    .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 11, style: .continuous)
                            .stroke(ZeroTheme.red.opacity(0.35), lineWidth: 1)
                    )
                }
                .buttonStyle(ZeroScaleButtonStyle())
            }

            if let toast = vm.toast {
                ZeroToastBanner(toast: toast)
                    .transition(.opacity)
            }
        }
        .padding(14)
        .background(ZeroTheme.bgInner)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(ZeroTheme.borderInner.opacity(0.65), lineWidth: 1)
        )
        .onAppear {
            withAnimation(.easeInOut(duration: 1.15).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }

    private func editableRow(field: EditableProfileField, value: String, isEmpty: Bool) -> some View {
        let isEditing = editingField == field
        return Button(action: {
            ZeroHaptics.light()
            confirmLogout = false
            withAnimation(.spring(response: 0.3, dampingFraction: 0.86)) {
                if isEditing {
                    editingField = nil
                } else {
                    editingField = field
                    currentPassword = ""
                    confirmNewPassword = ""
                    switch field {
                    case .displayName: editValue = vm.profile.displayName
                    case .phone:       editValue = vm.profile.phone
                    case .email:       editValue = vm.profile.email
                    case .password:    editValue = ""
                    }
                }
            }
        }) {
            HStack(spacing: 8) {
                Text(field.label)
                    .font(.system(size: 12.5, design: .monospaced))
                    .foregroundColor(ZeroTheme.textMuted)
                    .lineLimit(1)

                Spacer(minLength: 6)

                Text(value)
                    .font(.system(size: 13, weight: .medium, design: .monospaced))
                    .foregroundColor(isEmpty ? ZeroTheme.textMuted : ZeroTheme.textPrimary)
                    .lineLimit(1)
                    .truncationMode(.tail)

                Image(systemName: isEditing ? "chevron.down" : "chevron.right")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(isEditing ? ZeroTheme.cyan : ZeroTheme.textMuted)
            }
            .padding(.horizontal, 12)
            .frame(height: 42)
            .background(isEditing ? ZeroTheme.bgInputActive : ZeroTheme.bgInput)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(isEditing ? ZeroTheme.cyan.opacity(0.55) : ZeroTheme.hairline, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private func inlineEditor(for field: EditableProfileField) -> some View {
        VStack(spacing: 9) {
            if field == .password {
                settingsFieldBox(placeholder: "Mật khẩu hiện tại...", text: $currentPassword, isSecure: true, keyboard: .default)
                settingsFieldBox(placeholder: "Mật khẩu mới (≥4 ký tự)...", text: $editValue, isSecure: true, keyboard: .default)
                settingsFieldBox(placeholder: "Nhập lại mật khẩu mới...", text: $confirmNewPassword, isSecure: true, keyboard: .default)
            } else {
                let kb: UIKeyboardType = field == .phone ? .phonePad : (field == .email ? .emailAddress : .default)
                settingsFieldBox(placeholder: field.placeholder, text: $editValue, isSecure: false, keyboard: kb)
            }

            HStack(spacing: 10) {
                Button(action: { submitEdit(for: field) }) {
                    HStack(spacing: 6) {
                        if vm.isSavingProfile {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: ZeroTheme.cyan))
                                .scaleEffect(0.7)
                        }
                        Text("Lưu thay đổi")
                            .font(.system(size: 12.5, weight: .semibold, design: .monospaced))
                            .foregroundColor(ZeroTheme.green)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 38)
                    .background(ZeroTheme.badgeGreenBg)
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                            .stroke(ZeroTheme.green.opacity(0.45), lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
                .disabled(vm.isSavingProfile)

                Button(action: {
                    ZeroHaptics.light()
                    withAnimation(.easeOut(duration: 0.18)) {
                        editingField = nil
                    }
                }) {
                    Text("Hủy")
                        .font(.system(size: 12.5, weight: .medium, design: .monospaced))
                        .foregroundColor(ZeroTheme.textMuted)
                        .frame(width: 78, height: 38)
                        .background(ZeroTheme.bgBtnMuted)
                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(11)
        .background(ZeroTheme.bgOuter.opacity(0.85))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(ZeroTheme.cyan.opacity(0.35), lineWidth: 1)
        )
    }

    private func settingsFieldBox(placeholder: String, text: Binding<String>, isSecure: Bool, keyboard: UIKeyboardType) -> some View {
        ZStack(alignment: .leading) {
            if text.wrappedValue.isEmpty {
                Text(placeholder)
                    .font(.system(size: 13.5, design: .monospaced))
                    .foregroundColor(ZeroTheme.placeholder)
                    .allowsHitTesting(false)
            }
            if isSecure {
                SecureField("", text: text)
                    .font(.system(size: 13.5, design: .monospaced))
                    .foregroundColor(ZeroTheme.textWhite)
                    .tint(ZeroTheme.cyan)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled(true)
            } else {
                TextField("", text: text)
                    .font(.system(size: 13.5, design: .monospaced))
                    .foregroundColor(ZeroTheme.textWhite)
                    .tint(ZeroTheme.cyan)
                    .keyboardType(keyboard)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled(true)
            }
        }
        .padding(.horizontal, 11)
        .frame(height: 40)
        .background(ZeroTheme.bgInputActive)
        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
    }

    private func infoRow(label: String, value: String, valueColor: Color) -> some View {
        HStack(spacing: 8) {
            Text(label)
                .font(.system(size: 12.5, design: .monospaced))
                .foregroundColor(ZeroTheme.textMuted)
            Spacer(minLength: 6)
            Text(value)
                .font(.system(size: 12.5, weight: .medium, design: .monospaced))
                .foregroundColor(valueColor)
                .lineLimit(1)
        }
    }

    private func submitEdit(for field: EditableProfileField) {
        if field == .password {
            if currentPassword.isEmpty {
                ZeroHaptics.error()
                vm.showToast("Nhập mật khẩu hiện tại", kind: .error)
                return
            }
            if editValue.count < 4 {
                ZeroHaptics.error()
                vm.showToast("Mật khẩu mới tối thiểu 4 ký tự", kind: .error)
                return
            }
            if editValue != confirmNewPassword {
                ZeroHaptics.error()
                vm.showToast("Mật khẩu nhập lại chưa khớp", kind: .error)
                return
            }
        }

        vm.saveProfileField(
            field: field.rawValue,
            value: editValue,
            currentPassword: currentPassword,
            onSuccess: {
                withAnimation(.easeOut(duration: 0.2)) {
                    editingField = nil
                    currentPassword = ""
                    confirmNewPassword = ""
                }
            },
            onSessionExpired: onSessionExpired
        )
    }
}

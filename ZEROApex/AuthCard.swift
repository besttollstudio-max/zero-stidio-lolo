import SwiftUI

struct ZeroToastBanner: View {
    let toast: ZeroToast

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: iconName)
                .font(.system(size: 12.5))
            Text(toast.message)
                .font(.system(size: 12, weight: .medium, design: .monospaced))
                .lineLimit(2)
        }
        .foregroundColor(fgColor)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(bgColor)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private var fgColor: Color {
        switch toast.kind {
        case .ok:    return ZeroTheme.green
        case .info:  return ZeroTheme.cyan
        case .error: return ZeroTheme.red
        }
    }

    private var bgColor: Color {
        switch toast.kind {
        case .ok:    return ZeroTheme.badgeGreenBg
        case .info:  return ZeroTheme.badgeCyanBg
        case .error: return ZeroTheme.badgeRedBg
        }
    }

    private var iconName: String {
        switch toast.kind {
        case .ok:    return "checkmark.circle.fill"
        case .info:  return "info.circle.fill"
        case .error: return "exclamationmark.circle.fill"
        }
    }
}

struct AuthCard: View {
    @ObservedObject var authVM: AuthViewModel
    let pingMs: Int?
    let onRecheckServer: () -> Void
    let onAuthenticated: (ClientSnapshot, String) -> Void

    @FocusState private var focusedField: AuthField?
    @State private var pulseOnline = false

    var body: some View {
        VStack(spacing: 14) {
            ZStack {
                Text(authVM.mode.title)
                    .font(.system(size: 18, weight: .bold, design: .monospaced))
                    .foregroundColor(ZeroTheme.textWhite)

                HStack {
                    Spacer()
                    Button(action: {
                        ZeroHaptics.light()
                        focusedField = nil
                        onRecheckServer()
                    }) {
                        HStack(spacing: 5) {
                            Circle()
                                .fill(ZeroTheme.green)
                                .frame(width: 6.5, height: 6.5)
                                .shadow(color: ZeroTheme.green.opacity(pulseOnline ? 0.85 : 0.25), radius: pulseOnline ? 4 : 1)
                            if let ms = pingMs {
                                Text("\(ms)ms")
                                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                                    .foregroundColor(ZeroTheme.green)
                            }
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(ZeroTheme.bgInput)
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.top, 2)

            VStack(spacing: 10) {
                ZeroInputField(
                    text: $authVM.username,
                    placeholder: "Tài Khoản",
                    field: .username,
                    focusedField: $focusedField,
                    isSecure: false,
                    keyboardType: .asciiCapable,
                    submitLabel: .next,
                    onSubmit: { focusedField = .password }
                )

                ZeroInputField(
                    text: $authVM.password,
                    placeholder: "Mật Khẩu",
                    field: .password,
                    focusedField: $focusedField,
                    isSecure: true,
                    keyboardType: .default,
                    submitLabel: authVM.mode == .login ? .done : .next,
                    onSubmit: {
                        if authVM.mode == .login {
                            focusedField = nil
                            authVM.submit(onAuthenticated: onAuthenticated)
                        } else {
                            focusedField = .phone
                        }
                    }
                )

                if authVM.mode == .register {
                    ZeroInputField(
                        text: $authVM.phone,
                        placeholder: "SDT Không Bắt Buộc",
                        field: .phone,
                        focusedField: $focusedField,
                        isSecure: false,
                        keyboardType: .phonePad,
                        submitLabel: .next,
                        onSubmit: { focusedField = .email }
                    )
                    .transition(.opacity.combined(with: .move(edge: .top)))

                    ZeroInputField(
                        text: $authVM.email,
                        placeholder: "Email Không Bắt Buộc",
                        field: .email,
                        focusedField: $focusedField,
                        isSecure: false,
                        keyboardType: .emailAddress,
                        submitLabel: .next,
                        onSubmit: { focusedField = .confirmPassword }
                    )
                    .transition(.opacity.combined(with: .move(edge: .top)))

                    ZeroInputField(
                        text: $authVM.confirmPassword,
                        placeholder: "Nhập Lại Mật Khẩu",
                        field: .confirmPassword,
                        focusedField: $focusedField,
                        isSecure: true,
                        keyboardType: .default,
                        submitLabel: .done,
                        onSubmit: {
                            focusedField = nil
                            authVM.submit(onAuthenticated: onAuthenticated)
                        }
                    )
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }

            HStack(spacing: 12) {
                authButton(
                    title: "Đăng Nhập",
                    isPrimary: authVM.mode == .login,
                    isLoading: authVM.isSubmitting && authVM.mode == .login
                ) {
                    if authVM.mode == .login {
                        focusedField = nil
                        authVM.submit(onAuthenticated: onAuthenticated)
                    } else {
                        authVM.switchMode(.login)
                        focusedField = .username
                    }
                }

                authButton(
                    title: "Đăng Ký",
                    isPrimary: authVM.mode == .register,
                    isLoading: authVM.isSubmitting && authVM.mode == .register
                ) {
                    if authVM.mode == .register {
                        focusedField = nil
                        authVM.submit(onAuthenticated: onAuthenticated)
                    } else {
                        authVM.switchMode(.register)
                        focusedField = .username
                    }
                }
            }
            .padding(.top, 4)

            Rectangle()
                .fill(ZeroTheme.hairline)
                .frame(height: 1)

            if let toast = authVM.toast {
                ZeroToastBanner(toast: toast)
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
            } else {
                Text(authVM.mode == .login ? "Nhập tài khoản để vào hệ thống ZERO" : "SDT & Email có thể bỏ trống nếu muốn")
                    .font(.system(size: 11.5, design: .monospaced))
                    .foregroundColor(ZeroTheme.textMuted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 2)
            }
        }
        .padding(16)
        .background(ZeroTheme.bgInner)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(ZeroTheme.borderInner.opacity(0.65), lineWidth: 1)
        )
        .onAppear {
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                pulseOnline = true
            }
        }
    }

    @ViewBuilder
    private func authButton(
        title: String,
        isPrimary: Bool,
        isLoading: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: ZeroTheme.cyan))
                        .scaleEffect(0.75)
                }
                Text(title)
                    .font(.system(size: 13.5, weight: isPrimary ? .semibold : .medium, design: .monospaced))
                    .foregroundColor(isPrimary ? ZeroTheme.textWhite : ZeroTheme.textMuted)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 42)
            .background(isPrimary ? ZeroTheme.bgBtnPrimary : ZeroTheme.bgBtnMuted)
            .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .stroke(isPrimary ? ZeroTheme.cyan.opacity(0.55) : ZeroTheme.hairline, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .disabled(authVM.isSubmitting)
    }
}

private struct ZeroInputField: View {
    @Binding var text: String
    let placeholder: String
    let field: AuthField
    var focusedField: FocusState<AuthField?>.Binding
    let isSecure: Bool
    let keyboardType: UIKeyboardType
    let submitLabel: SubmitLabel
    let onSubmit: () -> Void

    @State private var revealSecret = false

    private var isFocused: Bool {
        focusedField.wrappedValue == field
    }

    var body: some View {
        HStack(spacing: 10) {
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(isFocused ? ZeroTheme.cyan : Color.clear)
                .frame(width: 3, height: 22)
                .animation(.easeOut(duration: 0.16), value: isFocused)

            ZStack(alignment: .leading) {
                if text.isEmpty {
                    Text(placeholder)
                        .font(.system(size: 14, design: .monospaced))
                        .foregroundColor(ZeroTheme.placeholder)
                        .allowsHitTesting(false)
                }

                if isSecure && !revealSecret {
                    SecureField("", text: $text)
                        .font(.system(size: 14, design: .monospaced))
                        .foregroundColor(isFocused ? ZeroTheme.textWhite : ZeroTheme.textPrimary)
                        .tint(ZeroTheme.cyan)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)
                        .focused(focusedField, equals: field)
                        .submitLabel(submitLabel)
                        .onSubmit(onSubmit)
                } else {
                    TextField("", text: $text)
                        .font(.system(size: 14, design: .monospaced))
                        .foregroundColor(isFocused ? ZeroTheme.textWhite : ZeroTheme.textPrimary)
                        .tint(ZeroTheme.cyan)
                        .keyboardType(keyboardType)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)
                        .focused(focusedField, equals: field)
                        .submitLabel(submitLabel)
                        .onSubmit(onSubmit)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 42)

            if isSecure {
                Button(action: {
                    ZeroHaptics.light()
                    revealSecret.toggle()
                }) {
                    Image(systemName: revealSecret ? "eye.slash" : "eye")
                        .font(.system(size: 13.5, weight: .medium))
                        .foregroundColor(revealSecret ? ZeroTheme.cyan : ZeroTheme.textMuted)
                        .frame(width: 32, height: 32)
                }
                .buttonStyle(.plain)
            } else if isFocused && !text.isEmpty {
                Button(action: {
                    ZeroHaptics.light()
                    text = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 13.5))
                        .foregroundColor(ZeroTheme.textMuted)
                        .frame(width: 28, height: 28)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.leading, 8)
        .padding(.trailing, 8)
        .background(isFocused ? ZeroTheme.bgInputActive : ZeroTheme.bgInput)
        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .stroke(isFocused ? ZeroTheme.cyan.opacity(0.55) : ZeroTheme.hairline, lineWidth: 1)
        )
        .animation(.easeOut(duration: 0.16), value: isFocused)
    }
}

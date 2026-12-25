import Foundation
import SwiftUI

enum AuthMode: Equatable {
    case login
    case register

    var title: String {
        switch self {
        case .login:    return "Đăng Nhập"
        case .register: return "Đăng Ký"
        }
    }
}

enum AuthField: Hashable {
    case username
    case password
    case phone
    case email
    case confirmPassword
}

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var mode: AuthMode = .login
    @Published var username: String = ""
    @Published var password: String = ""
    @Published var phone: String = ""
    @Published var email: String = ""
    @Published var confirmPassword: String = ""
    @Published var isSubmitting: Bool = false
    @Published var toast: ZeroToast? = nil

    private var toastTask: Task<Void, Never>?

    func resetAllFields() {
        username = ""
        password = ""
        phone = ""
        email = ""
        confirmPassword = ""
        mode = .login
        isSubmitting = false
    }

    func switchMode(_ target: AuthMode) {
        guard mode != target else { return }
        ZeroHaptics.light()
        withAnimation(.spring(response: 0.34, dampingFraction: 0.86)) {
            mode = target
            password = ""
            confirmPassword = ""
            toast = nil
        }
    }

    func showToast(_ message: String, kind: ZeroToastKind, duration: Double = 3.0) {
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

    func submit(onAuthenticated: @escaping (ClientSnapshot, String) -> Void) {
        guard !isSubmitting else { return }

        let u = username.trimmingCharacters(in: .whitespacesAndNewlines)
        let p = password
        let ph = phone.trimmingCharacters(in: .whitespacesAndNewlines)
        let em = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let p2 = confirmPassword

        let userRegex = #"^[A-Za-z0-9_.-]{3,32}$"#
        if u.range(of: userRegex, options: .regularExpression) == nil {
            ZeroHaptics.error()
            showToast("Tài khoản 3-32 ký tự (chữ/số/_)", kind: .error)
            return
        }

        if p.count < 4 {
            ZeroHaptics.error()
            showToast("Mật khẩu tối thiểu 4 ký tự", kind: .error)
            return
        }

        if mode == .register {
            if !ph.isEmpty {
                let digits = ph.filter { $0.isNumber }
                if digits.count < 9 || digits.count > 15 {
                    ZeroHaptics.error()
                    showToast("SDT không hợp lệ (hoặc bỏ trống)", kind: .error)
                    return
                }
            }
            if !em.isEmpty {
                let emailRegex = #"^[^@\s]+@[^@\s]+\.[^@\s]+$"#
                if em.range(of: emailRegex, options: .regularExpression) == nil {
                    ZeroHaptics.error()
                    showToast("Email không hợp lệ (hoặc bỏ trống)", kind: .error)
                    return
                }
            }
            if p != p2 {
                ZeroHaptics.error()
                showToast("Mật khẩu nhập lại chưa khớp", kind: .error)
                return
            }
        }

        isSubmitting = true
        toast = nil
        ZeroHaptics.light()
        let activeMode = mode

        Task { [weak self] in
            let result: Result<AuthSuccessPayload, ZeroAPIError>
            if activeMode == .register {
                result = await ZeroAPIClient.shared.register(username: u, password: p, phone: ph, email: em)
            } else {
                result = await ZeroAPIClient.shared.login(username: u, password: p)
            }

            guard let self else { return }
            self.isSubmitting = false

            switch result {
            case .success(let payload):
                ZeroKeychain.saveSessionToken(payload.sessionToken)
                self.password = ""
                self.confirmPassword = ""
                ZeroHaptics.success()
                onAuthenticated(payload.snapshot, payload.message)
            case .failure(let err):
                ZeroHaptics.error()
                self.showToast(err.message, kind: .error, duration: 3.4)
            }
        }
    }
}

import Foundation
import Security

/// Kho lưu trữ Keychain chuẩn iOS — không ghi cứng URL, Admin Key hay Secret trong mã nguồn.
enum ZeroKeychain {
    private static let service = "com.zero.admin.vault"

    enum Account {
        static let serverURL  = "server_url"
        static let adminKey   = "admin_key"
        static let hmacSecret = "hmac_secret"
        static let deviceID   = "device_hwid"
    }

    @discardableResult
    static func save(_ value: String, account: String) -> Bool {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let data = trimmed.data(using: .utf8) else {
            return delete(account: account)
        }
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        SecItemDelete(query as CFDictionary)

        var attrs = query
        attrs[kSecValueData as String] = data
        attrs[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        return SecItemAdd(attrs as CFDictionary, nil) == errSecSuccess
    }

    static func load(account: String) -> String {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess,
              let data = result as? Data,
              let str = String(data: data, encoding: .utf8) else {
            return ""
        }
        return str
    }

    @discardableResult
    static func delete(account: String) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        let status = SecItemDelete(query as CFDictionary)
        return status == errSecSuccess || status == errSecItemNotFound
    }

    /// Tạo và giữ cố định mã thiết bị cục bộ dạng IOS-XXXXXXXXXXXXXXXX trong Keychain
    static func persistentDeviceID() -> String {
        let existing = load(account: Account.deviceID)
        if !existing.isEmpty { return existing }
        let rawHex = UUID().uuidString.replacingOccurrences(of: "-", with: "").prefix(16)
        let generated = "IOS-\(rawHex.uppercased())"
        save(generated, account: Account.deviceID)
        return generated
    }

    /// Xóa toàn bộ khóa cấu hình server trong Keychain (giữ nguyên mã thiết bị)
    static func clearServerCredentials() {
        delete(account: Account.serverURL)
        delete(account: Account.adminKey)
        delete(account: Account.hmacSecret)
    }
}

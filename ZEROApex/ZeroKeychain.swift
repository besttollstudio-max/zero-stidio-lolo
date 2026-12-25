import Foundation
import Security

enum ZeroKeychain {
    private static let service = "com.zero.apex.identity"
    private static let anchorAccount = "client_anchor_v1"
    private static let sessionAccount = "client_session_v1"

    static func stableIdentifier() -> String {
        if let existing = read(account: anchorAccount), existing.count >= 12 {
            return existing
        }
        let raw = UUID().uuidString.replacingOccurrences(of: "-", with: "")
        let generated = "IOS-" + String(raw.prefix(16)).uppercased()
        save(generated, account: anchorAccount)
        return generated
    }

    static func readSessionToken() -> String? {
        guard let tok = read(account: sessionAccount), tok.count >= 12 else {
            return nil
        }
        return tok
    }

    static func saveSessionToken(_ token: String) {
        let trimmed = token.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        save(trimmed, account: sessionAccount)
    }

    static func clearSessionToken() {
        delete(account: sessionAccount)
    }

    private static func read(account: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess, let data = result as? Data else {
            return nil
        }
        return String(data: data, encoding: .utf8)
    }

    private static func save(_ value: String, account: String) {
        guard let data = value.data(using: .utf8) else { return }
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        SecItemDelete(query as CFDictionary)

        var addQuery = query
        addQuery[kSecValueData as String] = data
        addQuery[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        SecItemAdd(addQuery as CFDictionary, nil)
    }

    private static func delete(account: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        SecItemDelete(query as CFDictionary)
    }
}

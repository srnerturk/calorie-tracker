import Foundation
import Security

/// A small secret store; the Keychain in production.
protocol SecureValueStore: Sendable {
    func read(key: String) throws -> String?
    func write(_ value: String, forKey key: String) throws
}

/// The anonymous identity of this installation, shared by the backend and RevenueCat (analysis §1.1, §14.1).
/// Kept in the Keychain, so it survives reinstalling the app on the same device.
public enum InstallationID {
    static let key = "installation-id"

    public static func current() throws -> String {
        try resolve(using: KeychainStore())
    }

    static func resolve(using store: SecureValueStore) throws -> String {
        if let existing = try store.read(key: key) {
            return existing
        }
        let created = UUID().uuidString
        try store.write(created, forKey: key)
        return created
    }
}

struct KeychainStore: SecureValueStore {
    struct Failure: Error {
        let status: OSStatus
    }

    private static let service = "CalorieTracker"

    func read(key: String) throws -> String? {
        var query = baseQuery(key)
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        if status == errSecItemNotFound {
            return nil
        }
        guard status == errSecSuccess, let data = item as? Data else { throw Failure(status: status) }
        return String(data: data, encoding: .utf8)
    }

    func write(_ value: String, forKey key: String) throws {
        var query = baseQuery(key)
        query[kSecValueData as String] = Data(value.utf8)
        // This device only: a new phone is a new installation; the subscription moves with "restore".
        query[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        let status = SecItemAdd(query as CFDictionary, nil)
        guard status == errSecSuccess else { throw Failure(status: status) }
    }

    private func baseQuery(_ key: String) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: Self.service,
            kSecAttrAccount as String: key,
        ]
    }
}

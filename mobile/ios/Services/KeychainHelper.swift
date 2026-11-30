import Foundation
import Security

/// تخزين آمن للمفتاح السحابي في Keychain فقط.
/// لا يُحفظ المفتاح في UserDefaults ولا في أي ملف، ولا يوجد
/// أي مفتاح مكتوب في الكود — المستخدم يُدخله بنفسه في الإعدادات.
enum KeychainHelper {

    private static let service = "com.abdfaith.mobileai.cloud"
    private static let account = "cloud-api-key"

    @discardableResult
    static func saveCloudKey(_ key: String) -> Bool {
        guard let data = key.data(using: .utf8), !key.isEmpty else { return false }
        // احذف أي قيمة قديمة أولاً حتى يكون الحفظ عملية واحدة نظيفة.
        deleteCloudKey()
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
        ]
        return SecItemAdd(query as CFDictionary, nil) == errSecSuccess
    }

    static func loadCloudKey() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]
        var result: AnyObject?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    static var hasCloudKey: Bool { loadCloudKey() != nil }

    @discardableResult
    static func deleteCloudKey() -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
        ]
        let status = SecItemDelete(query as CFDictionary)
        return status == errSecSuccess || status == errSecItemNotFound
    }
}


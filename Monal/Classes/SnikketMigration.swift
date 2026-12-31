//
//  SnikketMigration.swift
//  monalxmpp
//
//  Created by Matthew Fennell on 30/11/2026.
//  Copyright © 2026 monal-im.org. All rights reserved.
//

#if SNIKKET_MIGRATION
public class SnikketMigration: NSObject {

    @objc
    static func getAccounts() -> [String] {
        let query = [ String(kSecClass) : kSecClassGenericPassword, String(kSecMatchLimit) : kSecMatchLimitAll, String(kSecReturnAttributes) : kCFBooleanTrue as Any, String(kSecAttrService) : "xmpp" ] as [String : Any];
        var result: CFTypeRef?;
        guard SecItemCopyMatching(query as CFDictionary, &result) == noErr else {
            return [];
        }
        guard let results = result as? [[String: NSObject]] else {
            return [];
        }
        return results.map { item -> String in
            return item[kSecAttrAccount as String] as! String
        }.sorted()
    }

    @objc
    static func isAccountActive(for jid: String) -> Bool {
        let query = getAccountQuery(jid);

        var result: CFTypeRef?;

        guard SecItemCopyMatching(query as CFDictionary, &result) == noErr else {
            return true;
        }

        guard let r = result as? [String: NSObject] else {
            return true;
        }

        var dict: [String: Any] = [:]
        if let data = r[String(kSecAttrGeneric)] as? NSData {
            dict = NSKeyedUnarchiver.unarchiveObject(with: data as Data) as? [String: Any] ?? [:];
        }

        return dict["active"] as? Bool ?? true
    }

    @objc
    static func getAccountPassword(for account: String) -> String? {
        let query = getAccountQuery(account, withData: kSecReturnData);

        var result: CFTypeRef?;

        guard SecItemCopyMatching(query as CFDictionary, &result) == noErr else {
            return nil;
        }

        guard let data = result as? Data else {
            return nil;
        }

        return String(data: data, encoding: .utf8);
    }

    @objc
    private static func getAccountQuery(_ name:String, withData:CFString = kSecReturnAttributes) -> [String: Any] {
        return [ String(kSecClass) : kSecClassGenericPassword, String(kSecMatchLimit) : kSecMatchLimitOne, String(withData) : kCFBooleanTrue!, String(kSecAttrService) : "xmpp" as NSObject, String(kSecAttrAccount) : name as NSObject ];
    }

    @objc
    static func mainDbURL() -> URL {
        let containerURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.snikket.shared")!;
        return containerURL.appendingPathComponent("snikket_main.db");
    }

    @objc
    static func pathForAttachment(id: String) -> String? {
        guard let diskCacheUrl = try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: false).appendingPathComponent("download", isDirectory: true) else {
            return nil
        }

        let linkUrl = diskCacheUrl.appendingPathComponent(id, isDirectory: true).appendingPathComponent(id);

        guard let filePath = try? FileManager.default.destinationOfSymbolicLink(atPath: linkUrl.path) else {
            return nil
        }

        let filename = URL(fileURLWithPath: filePath).lastPathComponent
        let realPathToFile = diskCacheUrl.appendingPathComponent(id, isDirectory: true).appendingPathComponent(filename)
        return realPathToFile.path(percentEncoded: false)
    }

}
#endif

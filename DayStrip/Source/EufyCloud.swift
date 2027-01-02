import Foundation
import Security

/// eufy Life のログイン情報の置き場所。キーチェーンだけに置き、ファイルや設定には書かない
struct EufyAccount: Codable, Equatable {
    var email: String, password: String
    var token = "", user = ""
    var expires = Date.distantPast
}
struct EufyVault {
    var load: () -> EufyAccount?
    var save: (EufyAccount) -> Bool
    var clear: () -> Void

    static let keychain: EufyVault = {
        let base: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: "jp.dtp-transit.daystrip.eufylife", kSecAttrAccount as String: "eufyLife"]
        return EufyVault(load: {
            var found: CFTypeRef?
            guard SecItemCopyMatching(base.merging([kSecReturnData as String: true]) { $1 } as CFDictionary, &found) == errSecSuccess, let data = found as? Data else { return nil }
            return try? JSONDecoder().decode(EufyAccount.self, from: data)
        }, save: { account in
            guard let data = try? JSONEncoder().encode(account) else { return false }
            let status = SecItemUpdate(base as CFDictionary, [kSecValueData as String: data] as CFDictionary)
            if status != errSecItemNotFound { return status == errSecSuccess }
            return SecItemAdd(base.merging([kSecValueData as String: data, kSecAttrLabel as String: "DayStrip (eufy Life)"]) { $1 } as CFDictionary, nil) == errSecSuccess
        }, clear: { SecItemDelete(base as CFDictionary) })
    }()
}

/// eufy Life のサーバーから、体脂肪率などを取り込む。公開されている API ではないので、仕様の変更で止まることがある。
/// 通信の形は MIT ライセンスの eufylife-api-hacs（m4ary）と eufy-sync による
@MainActor final class EufyCloud: ObservableObject {
    enum Failure: Error { case rejected, network, server, keychain }
    enum State: Equatable { case signedOut, working, ready(Date), choosing([EufyProfile]), failed(Failure) }
    @Published private(set) var state = State.signedOut
    @Published private(set) var email: String?
    /// 取り込んだ記録。選んだ人の分だけ
    var onRecords: (([CloudWeight]) -> Void)?
    private let vault: EufyVault
    private let session: URLSession
    private let defaults: UserDefaults
    private var timer: Timer?
    private var job: Task<Void, Never>?
    private var account: EufyAccount?
    private var found: [CloudWeight] = []
    static let interval: TimeInterval = 30 * 60
    private static let profileKey = "eufyProfile"
    private var profile: String? { defaults.string(forKey: Self.profileKey) }

    init(vault: EufyVault = .keychain, configuration: URLSessionConfiguration = .ephemeral, defaults: UserDefaults = .standard) {
        self.vault = vault; self.defaults = defaults
        configuration.timeoutIntervalForRequest = 30
        session = URLSession(configuration: configuration, delegate: NoRedirect(), delegateQueue: nil)
    }
    func start() {
        account = vault.load(); email = account?.email
        if account != nil { sync() }
    }
    func signIn(email: String, password: String) {
        job?.cancel(); timer?.invalidate(); defaults.removeObject(forKey: Self.profileKey)
        account = EufyAccount(email: email.trimmingCharacters(in: .whitespacesAndNewlines), password: password)
        self.email = account?.email
        sync()
    }
    /// ログイン情報だけを消す。取り込んだ記録は残す
    func signOut() {
        job?.cancel(); timer?.invalidate(); vault.clear(); defaults.removeObject(forKey: Self.profileKey)
        account = nil; email = nil; found = []; state = .signedOut
    }
    func choose(_ id: String) { defaults.set(id, forKey: Self.profileKey); deliver() }
    /// 自動の取り込み。ログインを拒まれたあとは、入力し直すまで繰り返さない
    func refresh() {
        switch state { case .working, .choosing, .failed(.rejected), .signedOut: return; default: sync() }
    }
    func sync() {
        guard account != nil else { return }
        job?.cancel(); state = .working
        job = Task {
            do {
                let records = try await fetch()
                guard !Task.isCancelled else { return }
                found = records; deliver()
            } catch {
                guard !Task.isCancelled else { return }
                state = .failed(error as? Failure ?? .network)
            }
            schedule()
        }
    }
    private func schedule() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: Self.interval, repeats: false) { [weak self] _ in MainActor.assumeIsolated { self?.refresh() } }
        timer?.tolerance = 60
    }
    private func deliver() {
        let people = EufyProfile.list(found)
        // 家族の記録を混ぜないよう、2人以上いるときは選んでもらう
        if people.count > 1, !people.contains(where: { $0.id == profile }) { state = .choosing(people); return }
        let id = people.count == 1 && profile == nil ? people.first?.id : profile
        if let id { defaults.set(id, forKey: Self.profileKey); onRecords?(found.filter { $0.customer == id }) }
        found = []; state = .ready(Date()); schedule()
    }

    private func fetch() async throws -> [CloudWeight] {
        if (account?.expires ?? .distantPast) < Date().addingTimeInterval(3600) { try await logIn() }
        if let records = try await records() { return records }
        try await logIn()   // トークンが無効になっていたら、1度だけログインし直す
        guard let records = try await records() else { throw Failure.server }
        return records
    }
    /// nil はトークンが無効
    private func records() async throws -> [CloudWeight]? {
        guard let account else { throw Failure.rejected }
        var request = URLRequest(url: URL(string: "https://api.eufylife.com/v1/device/data")!)
        for (name, value) in ["Accept": "*/*", "User-Agent": "EufyLife-iOS-3.3.7", "Category": "Health", "Token": account.token, "Uid": account.user] { request.setValue(value, forHTTPHeaderField: name) }
        let (data, code) = try await send(request)
        if code == 401 || code == 403 { return nil }
        guard code == 200, let reply = CloudWeight.parse(data) else { throw Failure.server }
        return reply.ok ? reply.records : nil
    }
    private func logIn() async throws {
        guard var account else { throw Failure.rejected }
        let country = Locale.current.region?.identifier ?? "US"
        var request = URLRequest(url: URL(string: "https://home-api.eufylife.com/v1/user/v2/email/login/")!)
        request.httpMethod = "POST"
        for (name, value) in ["Accept": "*/*", "User-Agent": "EufyLife-Android-3.3.12", "Category": "Health", "Language": "en", "Timezone": "UTC", "Country": country.uppercased(), "Content-Type": "application/json"] { request.setValue(value, forHTTPHeaderField: name) }
        // client_id と client_Secret は、アプリに共通の値で、利用者ごとの秘密ではない
        request.httpBody = try JSONSerialization.data(withJSONObject: ["client_id": "eufy-app", "client_Secret": "8FHf22gaTKu7MZXqz5zytw", "email": account.email, "password": account.password, "ab": country.lowercased(), "un_subscribe_flag": true] as [String: Any])
        let (data, code) = try await send(request)
        if code == 401 || code == 403 { throw Failure.rejected }
        guard code == 200, let reply = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { throw Failure.server }
        guard (reply["res_code"] as? NSNumber)?.intValue == 1 else { throw Failure.rejected }
        guard let token = reply["access_token"] as? String, let user = reply["user_id"] as? String else { throw Failure.server }
        try Task.checkCancellation()   // 待っている間にログアウトしたら、保存しない
        let life = (reply["expires_in"] as? NSNumber)?.doubleValue ?? 0
        account.token = token; account.user = user; account.expires = Date().addingTimeInterval(life > 0 ? life : 30 * 86400)
        self.account = account
        guard vault.save(account) else { throw Failure.keychain }
    }
    private func send(_ request: URLRequest) async throws -> (Data, Int) {
        do {
            let (data, response) = try await session.data(for: request)
            return (data, (response as? HTTPURLResponse)?.statusCode ?? 0)
        } catch { throw Failure.network }
    }
}
/// ログイン情報をほかのサーバーへ送らないよう、転送には従わない
private final class NoRedirect: NSObject, URLSessionTaskDelegate {
    func urlSession(_ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse, newRequest request: URLRequest) async -> URLRequest? { nil }
}

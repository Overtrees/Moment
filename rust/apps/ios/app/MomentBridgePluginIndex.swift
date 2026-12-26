// ── Moment 扩展插件 Git 索引分发（阶段五，
// 裁定 B）──
// 自有 Git 仓库索引，不自建服务器：客户端拉
// index.json（格式见 bridge/plugins/INDEX.md）
// → 下载单文件插件 → sha256 与索引对账 →
// 既有 preview（Ed25519 验签 + 逐工具声明校
// 验）→ 用户确认安装。任一步失败拒绝并点名
// 错误码，不降级、不静默。索引只承载元数据
// 与下载地址，代码真值以签名 + 哈希双锁。
// 更新提示：索引版本 semver 大于已装版本即
// 在管理面标「可更新」，不自动安装。

import Foundation
import CryptoKit

struct BridgePluginIndexEntry: Identifiable {
    let id: String
    let name: String
    let version: String
    let apiVersion: String
    let author: String
    let description: String
    let tools: [String]
    let publicKey: String
    let url: String
    let sha256: String
    /// 商店呈现图标（与 manifest icon 对账，
    /// 下载后不一致拒绝，见 download）。
    let iconSymbol: String
    let iconTint: String
    /// 五语展示名/说明（索引侧可选字段，
    /// 键为语言码 zh-CN/zh-TW/en-US/ja-JP/
    /// ko-KR；缺失回落 name/description，
    /// manifest 本体不承载本地化）。
    let nameI18n: [String: String]
    let descriptionI18n: [String: String]

    var displayName: String {
        nameI18n[LangStore.shared.code]
            ?? nameI18n["zh-CN"] ?? name
    }
    var displayDescription: String {
        descriptionI18n[LangStore.shared.code]
            ?? descriptionI18n["zh-CN"] ?? description
    }
}

enum BridgePluginIndex {
    /// 默认索引（自有仓库 main 分支 raw）。
    static let defaultIndexURL =
        "https://raw.githubusercontent.com/"
        + "Overtrees/Moment/main/bridge/plugins/"
        + "index.json"
    static let maxIndexBytes = 512 * 1024

    /// semver 比较：a<b 回 -1，a==b 回 0，a>b
    /// 回 1；非数字段按 0 计（更新判定只认
    /// 数字段，不因后缀误报更新）。
    static func compareVersion(
        _ a: String, _ b: String
    ) -> Int {
        func parts(_ s: String) -> [Int] {
            s.split(separator: ".").map {
                Int($0.prefix(while: \.isNumber))
                    ?? 0
            }
        }
        let pa = parts(a), pb = parts(b)
        for i in 0..<max(pa.count, pb.count) {
            let x = i < pa.count ? pa[i] : 0
            let y = i < pb.count ? pb[i] : 0
            if x != y { return x < y ? -1 : 1 }
        }
        return 0
    }

    /// 索引解析 + 结构校验（纯函数）：version
    /// 须 1、条目字段齐全、url 须 https、sha256
    /// 须 64 位小写 hex、tools 非空。坏条目整
    /// 索引拒绝（不部分呈现，避免半真清单）。
    static func parse(
        _ data: Data
    ) -> Result<[BridgePluginIndexEntry],
                BridgeToolError> {
        guard data.count <= maxIndexBytes,
              let obj = try? JSONSerialization
                .jsonObject(with: data)
                as? [String: Any],
              (obj["version"] as? NSNumber)?
                .intValue == 1,
              let raw = obj["plugins"]
                as? [[String: Any]]
        else {
            return .failure(BridgeToolError(
                code: "plugin_index_invalid",
                message: "plugin index malformed "
                    + "or unsupported version"))
        }
        var out: [BridgePluginIndexEntry] = []
        for d in raw {
            func str(_ k: String) -> String {
                (d[k] as? String) ?? ""
            }
            let entry = BridgePluginIndexEntry(
                id: str("id"), name: str("name"),
                version: str("version"),
                apiVersion: str("apiVersion"),
                author: str("author"),
                description: str("description"),
                tools: (d["tools"] as? [Any])?
                    .compactMap { $0 as? String }
                    ?? [],
                publicKey: str("publicKey"),
                url: str("url"),
                sha256: str("sha256"),
                iconSymbol: ((d["icon"]
                    as? [String: Any])?["symbol"]
                    as? String) ?? "",
                iconTint: ((d["icon"]
                    as? [String: Any])?["tint"]
                    as? String) ?? "",
                nameI18n: (d["nameI18n"]
                    as? [String: String]) ?? [:],
                descriptionI18n: (d["descriptionI18n"]
                    as? [String: String]) ?? [:])
            let shaOK = entry.sha256.count == 64
                && entry.sha256.allSatisfy {
                    $0.isNumber
                        || ("a"..."f").contains($0)
                }
            guard !entry.id.isEmpty,
                  !entry.name.isEmpty,
                  !entry.version.isEmpty,
                  !entry.tools.isEmpty,
                  entry.url.hasPrefix("https://"),
                  shaOK
            else {
                return .failure(BridgeToolError(
                    code: "plugin_index_invalid",
                    message: "plugin index entry "
                        + "invalid: \(entry.id)"))
            }
            out.append(entry)
        }
        return .success(out)
    }

    /// 拉取索引（用户点按刷新时才联网，不后台
    /// 轮询）。完成回主线。
    static func fetch(
        urlString: String = defaultIndexURL,
        completion: @escaping (
            Result<[BridgePluginIndexEntry],
                   BridgeToolError>) -> Void
    ) {
        guard let url = URL(string: urlString),
              url.scheme == "https"
        else {
            completion(.failure(.invalidParams(
                "index url must be https")))
            return
        }
        var req = URLRequest(url: url)
        req.timeoutInterval = 20
        req.cachePolicy = .reloadIgnoringLocalCacheData
        URLSession.shared.dataTask(with: req) {
            data, _, error in
            DispatchQueue.main.async {
                guard let data, error == nil else {
                    completion(.failure(
                        BridgeToolError(
                            code: "plugin_index_fetch_failed",
                            message: "plugin index "
                                + "fetch failed",
                            retryable: true)))
                    return
                }
                completion(parse(data))
            }
        }.resume()
    }

    /// 下载条目插件并对账：sha256 须与索引逐
    /// 字一致、manifest id/version/publicKey
    /// 须与索引一致，再走既有 preview（验签 +
    /// 声明）。回待确认包，安装仍须用户点按。
    static func download(
        entry: BridgePluginIndexEntry,
        scopes: [String],
        completion: @escaping (
            Result<BridgePluginPackage,
                   BridgeToolError>) -> Void
    ) {
        guard let url = URL(string: entry.url),
              url.scheme == "https"
        else {
            completion(.failure(.invalidParams(
                "plugin url must be https")))
            return
        }
        var req = URLRequest(url: url)
        req.timeoutInterval = 30
        URLSession.shared.dataTask(with: req) {
            data, _, error in
            DispatchQueue.main.async {
                guard let data, error == nil,
                      data.count <= BridgePluginPackageParser
                        .maxSourceBytes
                else {
                    completion(.failure(
                        BridgeToolError(
                            code: "plugin_download_failed",
                            message: "plugin download "
                                + "failed",
                            retryable: true)))
                    return
                }
                let digest = SHA256.hash(data: data)
                    .map { String(
                        format: "%02x", $0) }
                    .joined()
                guard digest == entry.sha256 else {
                    DiagLog.shared.log(.warn,
                        "PLUGIN index sha_mismatch "
                        + "id=\(entry.id) "
                        + "src=plugin-index")
                    completion(.failure(
                        BridgeToolError(
                            code: "plugin_sha_mismatch",
                            message: "plugin sha256 "
                                + "does not match "
                                + "index")))
                    return
                }
                guard let source = String(
                    data: data, encoding: .utf8)
                else {
                    completion(.failure(
                        .invalidParams(
                            "plugin source not utf8")))
                    return
                }
                switch BridgePluginStore.shared.preview(
                    source: source, scopes: scopes) {
                case .failure(let e):
                    completion(.failure(e))
                case .success(let pkg):
                    let m = pkg.manifest
                    guard m.id == entry.id,
                          m.version == entry.version,
                          m.publicKey == entry.publicKey,
                          m.iconSymbol
                              == entry.iconSymbol,
                          m.iconTint == entry.iconTint
                    else {
                        completion(.failure(
                            BridgeToolError(
                                code: "plugin_index_mismatch",
                                message: "plugin "
                                    + "manifest does "
                                    + "not match index "
                                    + "entry")))
                        return
                    }
                    DiagLog.shared.log(.info,
                        "PLUGIN index verified "
                        + "id=\(entry.id) "
                        + "version=\(entry.version) "
                        + "src=plugin-index")
                    completion(.success(pkg))
                }
            }
        }.resume()
    }
}

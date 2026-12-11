import Foundation

/// Pasta do iCloud Drive compartilhada com o Mac. Sem conta paga da Apple não dá
/// para usar o CloudKit, mas uma pasta escolhida pela pessoa funciona nos dois aparelhos.
/// Arquivos: progresso.json (gravado pelo Mac e pelo iPhone) e, opcional,
/// trilha-ads.html (a versão da trilha que o iPhone deve abrir).
enum PastaSync {
    static let chave = "pastaSyncBookmark"
    static let progresso = "progresso.json"
    static let pagina = "trilha-ads.html"

    private(set) static var ativa: URL?

    static func restaurar(_ defaults: UserDefaults = .standard) {
        guard let dados = defaults.data(forKey: chave) else { return }
        var velho = false
        guard let url = try? URL(resolvingBookmarkData: dados, options: [], relativeTo: nil, bookmarkDataIsStale: &velho) else { return }
        _ = url.startAccessingSecurityScopedResource()
        if velho, let novo = try? url.bookmarkData() { defaults.set(novo, forKey: chave) }
        ativa = url
    }

    static func adotar(_ url: URL, _ defaults: UserDefaults = .standard) throws {
        ativa?.stopAccessingSecurityScopedResource()
        _ = url.startAccessingSecurityScopedResource()
        defaults.set(try url.bookmarkData(), forKey: chave)
        ativa = url
    }

    static func parar(_ defaults: UserDefaults = .standard) {
        ativa?.stopAccessingSecurityScopedResource()
        ativa = nil
        defaults.removeObject(forKey: chave)
    }

    /// Conteúdo de progresso.json, já validado como objeto JSON com "t" e "chaves".
    static func lerProgresso() -> (json: String, t: Double)? {
        guard let pasta = ativa, let dados = ler(pasta.appendingPathComponent(progresso)),
              let obj = try? JSONSerialization.jsonObject(with: dados) as? [String: Any],
              obj["chaves"] is [String: Any],
              let texto = String(data: dados, encoding: .utf8) else { return nil }
        return (texto, (obj["t"] as? NSNumber)?.doubleValue ?? 0)
    }

    /// Grava o que veio do iPhone juntando chave por chave com o arquivo: se o Mac tiver
    /// gravado uma chave depois (e o iCloud só trouxe agora), a versão do Mac fica.
    /// `trouxeNovidade` diz que o arquivo tinha algo mais novo que o iPhone ainda não viu.
    static func juntarEGravar(_ texto: String) throws -> (t: Double, trouxeNovidade: Bool) {
        guard let pasta = ativa,
              var novo = try JSONSerialization.jsonObject(with: Data(texto.utf8)) as? [String: Any] else { return (0, false) }
        var chaves = novo["chaves"] as? [String: Any] ?? [:]
        var tempos = (novo["tempos"] as? [String: Any] ?? [:]).mapValues { ($0 as? NSNumber)?.doubleValue ?? 0 }
        var trouxe = false
        if let atual = lerProgresso(),
           let obj = try? JSONSerialization.jsonObject(with: Data(atual.json.utf8)) as? [String: Any],
           let chavesArq = obj["chaves"] as? [String: Any] {
            let temposArq = obj["tempos"] as? [String: Any] ?? [:]
            for (k, v) in chavesArq {
                let tArq = (temposArq[k] as? NSNumber)?.doubleValue ?? atual.t
                if tArq > (tempos[k] ?? 0) { chaves[k] = v; tempos[k] = tArq; trouxe = true }
            }
        }
        let t = tempos.values.max() ?? 0
        novo["chaves"] = chaves; novo["tempos"] = tempos; novo["t"] = t
        let dados = try JSONSerialization.data(withJSONObject: novo, options: [.sortedKeys])
        try gravar(dados, em: pasta.appendingPathComponent(progresso))
        return (t, trouxe)
    }

    static func lerPagina() -> String? {
        guard let pasta = ativa, let dados = ler(pasta.appendingPathComponent(pagina)) else { return nil }
        return String(data: dados, encoding: .utf8)
    }

    static func existeProgresso() -> Bool {
        guard let pasta = ativa else { return false }
        let nomes = (try? FileManager.default.contentsOfDirectory(atPath: pasta.path)) ?? []
        return nomes.contains(progresso) || nomes.contains(".\(progresso).icloud")
    }

    // MARK: leitura e gravação coordenadas (o iCloud baixa antes de ler e não atropela outra gravação)

    private static func ler(_ url: URL) -> Data? {
        try? FileManager.default.startDownloadingUbiquitousItem(at: url)
        var dados: Data?
        var erro: NSError?
        NSFileCoordinator().coordinate(readingItemAt: url, options: [], error: &erro) { real in
            dados = try? Data(contentsOf: real)
        }
        return dados
    }

    private static func gravar(_ dados: Data, em url: URL) throws {
        var erro: NSError?
        var falha: Error?
        NSFileCoordinator().coordinate(writingItemAt: url, options: .forReplacing, error: &erro) { real in
            do { try dados.write(to: real, options: .atomic) } catch { falha = error }
        }
        if let e = erro ?? falha { throw e }
    }
}

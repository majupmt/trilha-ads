import SwiftUI
import UserNotifications
import WebKit

/// Dono do WKWebView e da ponte com a página (window.trilhaNativo).
@MainActor
final class Navegador: NSObject, ObservableObject {
    let web: WKWebView
    @Published var mostrarAjustes = false
    @Published var pasta: URL?
    @Published var aviso: String?

    /// Endereço de mentira só para a página ter uma origem fixa (e o localStorage persistir).
    static let base = URL(string: "https://trilha.local/")!

    /// "t" do progresso.json que a página já conhece (aplicado ou gravado por nós).
    private var tConhecido: Double = 0
    private var tarefaFundo: UIBackgroundTaskIdentifier = .invalid

    var textoIA: String {
        let s = IAApple.status()
        if s == "ok" { return "Ligada. O assistente responde no próprio iPhone, sem internet." }
        if s.contains("NotEnabled") { return "Ative a Apple Intelligence em Ajustes › Apple Intelligence e Siri." }
        if s.contains("NotReady") { return "A Apple Intelligence ainda está baixando o modelo (precisa de Wi-Fi). Tente de novo mais tarde." }
        if s.contains("NotEligible") { return "Este iPhone não tem Apple Intelligence (precisa de iPhone 15 Pro ou mais novo). O resto da trilha funciona normalmente." }
        if s.hasPrefix("indisponivel") { return "A Apple Intelligence está indisponível agora (\(s.dropFirst(14))). Confira em Ajustes › Apple Intelligence e Siri." }
        return "Precisa do iOS 26 ou mais novo. O resto da trilha funciona normalmente."
    }

    override init() {
        let cfg = WKWebViewConfiguration()
        cfg.websiteDataStore = .default()
        cfg.allowsInlineMediaPlayback = true
        web = WKWebView(frame: .zero, configuration: cfg)
        super.init()
        cfg.userContentController.addScriptMessageHandler(self, contentWorld: .page, name: "trilha")
        web.navigationDelegate = self
        web.uiDelegate = self
        web.isOpaque = false
        web.backgroundColor = .clear
        web.scrollView.contentInsetAdjustmentBehavior = .automatic
        #if DEBUG
        if #available(iOS 16.4, *) { web.isInspectable = true }
        #endif
        UNUserNotificationCenter.current().delegate = self
        PastaSync.restaurar()
        pasta = PastaSync.ativa
    }

    // MARK: carregar a página

    private var carregou = false
    func carregar() {
        guard !carregou else { return }
        carregou = true
        recarregar()
        if pasta == nil && !UserDefaults.standard.bool(forKey: "jaMostrouAjustes") {
            UserDefaults.standard.set(true, forKey: "jaMostrouAjustes")
            mostrarAjustes = true
        }
    }

    /// Monta de novo o script inicial (com o progresso.json mais recente) e recarrega a página.
    /// `forcar`: aplica o arquivo mesmo que o iPhone tenha algo mais novo (ao escolher a pasta).
    func recarregar(forcar: Bool = false) {
        let ucc = web.configuration.userContentController
        ucc.removeAllUserScripts()
        let arq = PastaSync.lerProgresso()
        tConhecido = max(tConhecido, arq?.t ?? 0)
        let fonte = "(function(){var ARQ=\(arq?.json ?? "null");var FORCAR=\(forcar);\(Self.ponte)})();"
        ucc.addUserScript(WKUserScript(source: fonte, injectionTime: .atDocumentStart, forMainFrameOnly: true))

        let html = PastaSync.lerPagina()
            ?? Bundle.main.url(forResource: "index", withExtension: "html").flatMap { try? String(contentsOf: $0, encoding: .utf8) }
            ?? "<p>Página da trilha não encontrada.</p>"
        web.loadHTMLString(html, baseURL: Self.base)
    }

    // MARK: ciclo de vida

    func voltouParaFrente() {
        // O Mac gravou algo depois da última vez: recarrega (o script junta chave por chave, sem perder nada daqui).
        guard carregou, let arq = PastaSync.lerProgresso(), arq.t > tConhecido else { return }
        web.evaluateJavaScript("window.trilhaNativo&&window.trilhaNativo.enviarAgora()") { [weak self] _, _ in
            Task { @MainActor in self?.recarregar() }
        }
    }

    func foiParaFundo() {
        tarefaFundo = UIApplication.shared.beginBackgroundTask { [weak self] in self?.fimFundo() }
        web.evaluateJavaScript("window.trilhaNativo&&window.trilhaNativo.enviarAgora()")
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in self?.fimFundo() }
    }

    private func fimFundo() {
        guard tarefaFundo != .invalid else { return }
        UIApplication.shared.endBackgroundTask(tarefaFundo)
        tarefaFundo = .invalid
    }

    // MARK: pasta

    func usarPasta(_ url: URL) {
        do {
            try PastaSync.adotar(url)
            pasta = url
            if PastaSync.existeProgresso() {
                aviso = "Pasta ligada. O progresso que já estava nela foi trazido para o iPhone."
                recarregar(forcar: true)
            } else {
                aviso = "Pasta ligada. O progresso deste iPhone foi copiado para ela."
                web.evaluateJavaScript("window.trilhaNativo&&window.trilhaNativo.enviarTudo()") { [weak self] _, _ in
                    Task { @MainActor in if PastaSync.lerPagina() != nil { self?.recarregar() } }
                }
            }
        } catch {
            aviso = "Não consegui usar essa pasta: \(error.localizedDescription)"
        }
    }

    func pararSync() {
        PastaSync.parar()
        pasta = nil
        aviso = "O progresso continua neste iPhone, mas não vai mais para o Mac."
    }

    // MARK: script injetado antes da página (ponte JS)

    /// Usa ARQ (progresso.json ou null) e FORCAR, definidos antes dele.
    /// Espelha no arquivo as chaves do localStorage que começam com "trilha".
    static let ponte = #"""
    var N=window.webkit.messageHandlers.trilha,ls=window.localStorage,P=Storage.prototype,set=P.setItem,rm=P.removeItem,TK='__trilhaTempos',tm=null;
    function eh(k){return /^trilha/.test(k)}
    function tempos(){try{return JSON.parse(ls.getItem(TK)||'{}')||{}}catch(e){return {}}}
    try{if(ARQ&&ARQ.chaves){var tl=tempos(),ta=ARQ.tempos||{};
      Object.keys(ARQ.chaves).forEach(function(k){if(!eh(k))return;var t=+ta[k]||+ARQ.t||1,v=ARQ.chaves[k];
        if(FORCAR||t>(+tl[k]||0)){if(v===null)rm.call(ls,k);else set.call(ls,k,String(v));tl[k]=t}});
      set.call(ls,TK,JSON.stringify(tl))}}catch(e){}
    function enviar(){clearTimeout(tm);tm=null;var tl=tempos(),c={},agora=Date.now(),mx=0,i,k;
      for(i=0;i<ls.length;i++){k=ls.key(i);if(eh(k)){c[k]=ls.getItem(k);if(!tl[k])tl[k]=agora}}
      for(k in tl){if(!(k in c))c[k]=null;mx=Math.max(mx,tl[k])}
      set.call(ls,TK,JSON.stringify(tl));
      return N.postMessage({tipo:'salvar',dados:JSON.stringify({t:mx,de:'iphone',chaves:c,tempos:tl})})}
    function marca(k){var tl=tempos();tl[k]=Date.now();set.call(ls,TK,JSON.stringify(tl));clearTimeout(tm);tm=setTimeout(enviar,1500)}
    P.setItem=function(k,v){var m=this===ls&&eh(k)&&ls.getItem(k)!==String(v);set.call(this,k,v);if(m)marca(k)};
    P.removeItem=function(k){var m=this===ls&&eh(k)&&ls.getItem(k)!==null;rm.call(this,k);if(m)marca(k)};
    window.trilhaNativo={plataforma:'iphone',
      ia:function(i,p){return N.postMessage({tipo:'ia',instrucoes:String(i),pedido:String(p)}).then(function(r){if(r&&r.ok)return r.texto;throw {code:(r&&r.code)||'apple_fail',message:(r&&r.texto)||''}})},
      iaStatus:function(){return N.postMessage({tipo:'iaStatus'})},
      ajustes:function(){N.postMessage({tipo:'ajustes'})},
      avisos:function(l,selo){return N.postMessage({tipo:'avisos',lista:l||[],selo:selo|0})},
      avisosStatus:function(){return N.postMessage({tipo:'avisosStatus'})},
      avisoTeste:function(c){return N.postMessage({tipo:'avisoTeste',corpo:String(c||'')})},
      enviarAgora:function(){if(tm)return enviar()},
      enviarTudo:function(){return enviar()}};
    """#
}

// MARK: mensagens da página

extension Navegador: WKScriptMessageHandlerWithReply {
    func userContentController(_ ucc: WKUserContentController, didReceive message: WKScriptMessage,
                               replyHandler: @escaping @MainActor @Sendable (Any?, String?) -> Void) {
        guard let corpo = message.body as? [String: Any], let tipo = corpo["tipo"] as? String else {
            replyHandler(nil, "mensagem inválida"); return
        }
        switch tipo {
        case "salvar":
            guard let dados = corpo["dados"] as? String, pasta != nil else { replyHandler(false, nil); return }
            do {
                let r = try PastaSync.juntarEGravar(dados)
                tConhecido = max(tConhecido, r.t)
                replyHandler(true, nil)
                if r.trouxeNovidade { recarregar() }
            } catch {
                aviso = "Não consegui gravar o progresso na pasta: \(error.localizedDescription)"
                replyHandler(false, nil)
            }
        case "ia":
            let instrucoes = corpo["instrucoes"] as? String ?? ""
            let pedido = corpo["pedido"] as? String ?? ""
            Task { @MainActor in
                do {
                    let texto = try await IAApple.responder(instrucoes: instrucoes, pedido: pedido)
                    replyHandler(["ok": true, "texto": texto], nil)
                } catch let f as IAApple.Falha {
                    replyHandler(["ok": false, "code": f.code, "texto": f.texto], nil)
                } catch {
                    replyHandler(["ok": false, "code": "apple_fail", "texto": error.localizedDescription], nil)
                }
            }
        case "iaStatus":
            replyHandler(IAApple.status(), nil)
        case "ajustes":
            mostrarAjustes = true
            replyHandler(true, nil)
        case "avisos":
            let lista = corpo["lista"] as? [[String: Any]] ?? []
            let selo = corpo["selo"] as? Int ?? 0
            Task { @MainActor in replyHandler(await Avisos.agendar(lista, selo: selo), nil) }
        case "avisosStatus":
            Task { @MainActor in replyHandler(await Avisos.status(), nil) }
        case "avisoTeste":
            let texto = corpo["corpo"] as? String ?? ""
            Task { @MainActor in replyHandler(await Avisos.testar(corpo: texto), nil) }
        default:
            replyHandler(nil, "tipo desconhecido")
        }
    }
}

// MARK: links e janelas (alert, confirm, prompt)

extension Navegador: WKNavigationDelegate, WKUIDelegate {
    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction) async -> WKNavigationActionPolicy {
        if let url = action.request.url, action.navigationType == .linkActivated,
           url.host != Self.base.host, ["http", "https", "mailto"].contains(url.scheme ?? "") {
            await UIApplication.shared.open(url)
            return .cancel
        }
        return .allow
    }

    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                 for action: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let url = action.request.url, url.scheme == "http" || url.scheme == "https" { UIApplication.shared.open(url) }
        return nil
    }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) { recarregar() }

    func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo) async {
        await withCheckedContinuation { (c: CheckedContinuation<Void, Never>) in
            let a = UIAlertController(title: nil, message: message, preferredStyle: .alert)
            a.addAction(UIAlertAction(title: "OK", style: .default) { _ in c.resume() })
            if !mostrar(a) { c.resume() }
        }
    }

    func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo) async -> Bool {
        await withCheckedContinuation { (c: CheckedContinuation<Bool, Never>) in
            let a = UIAlertController(title: nil, message: message, preferredStyle: .alert)
            a.addAction(UIAlertAction(title: "Cancelar", style: .cancel) { _ in c.resume(returning: false) })
            a.addAction(UIAlertAction(title: "OK", style: .default) { _ in c.resume(returning: true) })
            if !mostrar(a) { c.resume(returning: false) }
        }
    }

    func webView(_ webView: WKWebView, runJavaScriptTextInputPanelWithPrompt prompt: String, defaultText: String?,
                 initiatedByFrame frame: WKFrameInfo) async -> String? {
        await withCheckedContinuation { (c: CheckedContinuation<String?, Never>) in
            let a = UIAlertController(title: nil, message: prompt, preferredStyle: .alert)
            a.addTextField { $0.text = defaultText }
            a.addAction(UIAlertAction(title: "Cancelar", style: .cancel) { _ in c.resume(returning: nil) })
            a.addAction(UIAlertAction(title: "OK", style: .default) { [weak a] _ in c.resume(returning: a?.textFields?.first?.text ?? "") })
            if !mostrar(a) { c.resume(returning: nil) }
        }
    }

    private func mostrar(_ alerta: UIAlertController) -> Bool {
        let cena = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        guard var topo = cena?.keyWindow?.rootViewController else { return false }
        while let p = topo.presentedViewController { topo = p }
        topo.present(alerta, animated: true)
        return true
    }
}

// MARK: lembretes com o app aberto

extension Navegador: UNUserNotificationCenterDelegate {
    /// Com o app na frente, só o aviso de teste aparece (os outros seriam redundantes: você já está estudando).
    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification)
        async -> UNNotificationPresentationOptions {
        notification.request.identifier == Avisos.teste ? [.banner, .sound, .list] : []
    }
}

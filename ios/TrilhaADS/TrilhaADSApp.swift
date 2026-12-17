import SwiftUI
import UniformTypeIdentifiers

/// App de iPhone do Trilha ADS: a mesma página do site, rodando num WKWebView,
/// com duas coisas que o navegador não dá: a IA da Apple no próprio aparelho
/// e o progresso sincronizado com o Mac por uma pasta do iCloud Drive.
@main
struct TrilhaADSApp: App {
    @StateObject private var navegador = Navegador()
    @Environment(\.scenePhase) private var fase

    var body: some Scene {
        WindowGroup {
            Tela()
                .environmentObject(navegador)
                .onChange(of: fase) { _, nova in
                    switch nova {
                    case .active: navegador.voltouParaFrente()
                    case .background: navegador.foiParaFundo()
                    default: break
                    }
                }
        }
    }
}

struct Tela: View {
    @EnvironmentObject private var navegador: Navegador

    var body: some View {
        PaginaTrilha(web: navegador.web)
            .background(Color(red: 0.055, green: 0.31, blue: 0.36))
            .sheet(isPresented: $navegador.mostrarAjustes) {
                Ajustes().environmentObject(navegador)
            }
            .task { navegador.carregar() }
    }
}

struct PaginaTrilha: UIViewRepresentable {
    let web: UIView
    func makeUIView(context: Context) -> UIView { web }
    func updateUIView(_ view: UIView, context: Context) {}
}

/// Tela nativa de ajustes: pasta do iCloud Drive e estado da IA da Apple.
/// Abre pelo botão "Sincronizar com o Mac" na configuração do assistente (⚙)
/// ou sozinha na primeira vez.
struct Ajustes: View {
    @EnvironmentObject private var navegador: Navegador
    @Environment(\.dismiss) private var fechar
    @State private var escolhendo = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    if let pasta = navegador.pasta {
                        Label(pasta.lastPathComponent, systemImage: "icloud")
                        Text("Sincronizando por esta pasta.").font(.footnote).foregroundStyle(.secondary)
                        Button("Trocar pasta…") { escolhendo = true }
                        Button("Parar de sincronizar", role: .destructive) { navegador.pararSync() }
                    } else {
                        Label("Só neste iPhone", systemImage: "iphone")
                        Button("Escolher pasta…") { escolhendo = true }
                    }
                } header: {
                    Text("Sincronizar com o Mac")
                } footer: {
                    Text("Escolha iCloud Drive › Trilha ADS (o app do Mac cria essa pasta). O progresso fica nela e os dois aparelhos veem o mesmo. Se a pasta tiver um arquivo trilha-ads.html, o iPhone usa essa versão da trilha no lugar da que vem no app.")
                }

                Section("IA da Apple") {
                    Text(navegador.textoIA).font(.callout)
                }

                if let aviso = navegador.aviso {
                    Section { Text(aviso).font(.footnote).foregroundStyle(.secondary) }
                }

                Section {
                    Button("Recarregar a trilha") { navegador.recarregar(); fechar() }
                }
            }
            .navigationTitle("Ajustes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("OK") { fechar() } } }
            .fileImporter(isPresented: $escolhendo, allowedContentTypes: [.folder]) { resultado in
                if case .success(let url) = resultado { navegador.usarPasta(url) }
            }
        }
    }
}

import Foundation
#if canImport(FoundationModels)
import FoundationModels
#endif

/// IA da Apple (Apple Intelligence) rodando no próprio iPhone, sem internet e sem custo.
/// Precisa de iOS 26 e de um iPhone com Apple Intelligence (15 Pro ou mais novo).
enum IAApple {
    struct Falha: Error { let code: String; let texto: String }

    /// "ok", "indisponivel: <motivo>" ou "antigo".
    static func status() -> String {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            switch SystemLanguageModel.default.availability {
            case .available: return "ok"
            case .unavailable(let motivo): return "indisponivel: \(motivo)"
            @unknown default: return "indisponivel"
            }
        }
        #endif
        return "antigo"
    }

    static func responder(instrucoes: String, pedido: String) async throws -> String {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            guard case .available = SystemLanguageModel.default.availability else {
                throw Falha(code: "apple_unavailable", texto: "A Apple Intelligence está desligada ou indisponível neste iPhone.")
            }
            do {
                let sessao = LanguageModelSession(instructions: instrucoes)
                let resposta = try await sessao.respond(to: pedido)
                return resposta.content
            } catch {
                throw Falha(code: "apple_fail", texto: "A IA da Apple falhou: \(error.localizedDescription)")
            }
        }
        #endif
        throw Falha(code: "apple_unavailable", texto: "A IA da Apple precisa do iOS 26 ou mais novo.")
    }
}

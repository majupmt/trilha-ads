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
            } catch let erro as LanguageModelSession.GenerationError {
                switch erro {
                case .exceededContextWindowSize:
                    throw Falha(code: "apple_long", texto: "A pergunta ficou longa demais para a IA do iPhone. Tente uma pergunta mais curta ou apague a conversa.")
                case .unsupportedLanguageOrLocale:
                    throw Falha(code: "apple_lang", texto: "A IA da Apple não aceitou o idioma. Em Ajustes › Apple Intelligence e Siri, deixe o idioma em Português (Brasil), igual ao idioma do iPhone.")
                case .guardrailViolation:
                    throw Falha(code: "apple_fail", texto: "A IA da Apple se recusou a responder essa pergunta (filtro de segurança). Tente reformular.")
                case .assetsUnavailable:
                    throw Falha(code: "apple_unavailable", texto: "O modelo da Apple Intelligence ainda não está pronto neste iPhone (baixando ou atualizando). Tente daqui a pouco.")
                default:
                    throw Falha(code: "apple_fail", texto: "A IA da Apple falhou: \(erro.localizedDescription)")
                }
            } catch {
                throw Falha(code: "apple_fail", texto: "A IA da Apple falhou: \(error.localizedDescription)")
            }
        }
        #endif
        throw Falha(code: "apple_unavailable", texto: "A IA da Apple precisa do iOS 26 ou mais novo.")
    }
}

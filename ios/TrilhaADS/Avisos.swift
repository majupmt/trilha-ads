import Foundation
import UserNotifications

/// Lembretes de estudo do Trilha: notificações locais do próprio iPhone.
/// A página monta a lista dos próximos dias (horário e texto) e manda pela ponte;
/// aqui só trocamos os avisos agendados por essa lista. Chegam com o app fechado.
enum Avisos {
    /// Todo aviso do Trilha começa com isto, para trocar só os nossos.
    static let prefixo = "trilha."
    static let teste = "trilha.teste"

    /// "ok", "negado" (a pessoa recusou nos Ajustes) ou "pendente" (ainda não perguntamos).
    static func status() async -> String {
        switch await UNUserNotificationCenter.current().notificationSettings().authorizationStatus {
        case .authorized, .provisional, .ephemeral: return "ok"
        case .denied: return "negado"
        default: return "pendente"
        }
    }

    /// Pede permissão se ainda não pediu (o iOS só mostra a pergunta uma vez).
    static func pedir() async -> String {
        if await status() == "pendente" {
            _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
        }
        return await status()
    }

    /// Troca os avisos agendados pela lista da página. Lista vazia = desligar.
    /// Cada item: id, quando (ms desde 1970), titulo, corpo.
    static func agendar(_ lista: [[String: Any]], selo: Int) async -> String {
        let central = UNUserNotificationCenter.current()
        let nossos = await central.pendingNotificationRequests().map(\.identifier)
            .filter { $0.hasPrefix(prefixo) && $0 != teste }
        central.removePendingNotificationRequests(withIdentifiers: nossos)

        let st = lista.isEmpty ? await status() : await pedir()
        guard st == "ok" else { return st }
        try? await central.setBadgeCount(lista.isEmpty ? 0 : max(0, selo))

        let agora = Date()
        for item in lista {
            guard let id = item["id"] as? String, id.hasPrefix(prefixo),
                  let ms = item["quando"] as? Double else { continue }
            let quando = Date(timeIntervalSince1970: ms / 1000)
            guard quando > agora else { continue }
            let c = UNMutableNotificationContent()
            c.title = item["titulo"] as? String ?? "Trilha ADS"
            c.body = item["corpo"] as? String ?? ""
            c.sound = .default
            if let n = item["selo"] as? Int { c.badge = NSNumber(value: n) }
            let quandoC = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: quando)
            let pedido = UNNotificationRequest(identifier: id, content: c,
                                               trigger: UNCalendarNotificationTrigger(dateMatching: quandoC, repeats: false))
            try? await central.add(pedido)
        }
        return "ok"
    }

    /// Um aviso daqui a 5 segundos, para conferir que está chegando.
    static func testar(corpo: String) async -> String {
        let st = await pedir()
        guard st == "ok" else { return st }
        let c = UNMutableNotificationContent()
        c.title = "Trilha ADS"
        c.body = corpo
        c.sound = .default
        let pedido = UNNotificationRequest(identifier: teste, content: c,
                                           trigger: UNTimeIntervalNotificationTrigger(timeInterval: 5, repeats: false))
        do { try await UNUserNotificationCenter.current().add(pedido) } catch { return "erro" }
        return "ok"
    }
}

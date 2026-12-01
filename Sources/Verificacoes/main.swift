import Foundation
import PresencaCore

var falhas = 0
func checar(_ nome: String, _ ok: Bool) {
    print("\(ok ? "ok   " : "FALHA") \(nome)")
    if !ok { falhas += 1 }
}

var cal = Calendar(identifier: .gregorian)
cal.timeZone = TimeZone(identifier: "America/Sao_Paulo")!
func data(_ dia: Int, _ h: Int, _ m: Int, _ s: Int = 0) -> Date {
    cal.date(from: DateComponents(year: 2026, month: 12, day: dia, hour: h, minute: m, second: s))!
}
let h = Horario()
checar("08:59:59 fora", !h.contem(data(1, 8, 59, 59), calendario: cal))
checar("09:00 dentro", h.contem(data(1, 9, 0), calendario: cal))
checar("14:59:59 dentro", h.contem(data(1, 14, 59, 59), calendario: cal))
checar("15:00 fora", !h.contem(data(1, 15, 0), calendario: cal))
checar("sábado fora", !h.contem(data(5, 10, 0), calendario: cal))
checar("segunda dentro", h.contem(data(7, 10, 0), calendario: cal))

func estado(_ ligado: Bool = true, _ perm: Bool = true, _ bloq: Bool = false, _ hora: Int = 10) -> Estado {
    calcularEstado(ligado: ligado, permitido: perm, bloqueado: bloq, agora: data(1, hora, 0), horario: h, calendario: cal)
}
checar("ativo", estado() == .ativo)
checar("desligado", estado(false) == .desligado)
checar("sem permissão", estado(true, false) == .semPermissao)
checar("bloqueado", estado(true, true, true) == .telaBloqueada)
checar("fora do horário", estado(true, true, false, 16) == .foraDoHorario)
checar("não simula antes do limite", !deveSimular(estado: .ativo, segundosInativo: 119, limite: 120))
checar("simula no limite", deveSimular(estado: .ativo, segundosInativo: 120, limite: 120))
checar("não simula bloqueado", !deveSimular(estado: .telaBloqueada, segundosInativo: 999, limite: 120))
checar("não simula fora do horário", !deveSimular(estado: .foraDoHorario, segundosInativo: 999, limite: 120))

print(falhas == 0 ? "Tudo certo." : "\(falhas) falha(s).")
exit(falhas == 0 ? 0 : 1)

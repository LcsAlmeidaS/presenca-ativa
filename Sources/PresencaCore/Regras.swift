import Foundation

public struct Horario {
    public var inicioHora: Int
    public var fimHora: Int
    public var dias: Set<Int>

    public init(inicioHora: Int = 9, fimHora: Int = 15, dias: Set<Int> = [2, 3, 4, 5, 6]) {
        self.inicioHora = inicioHora
        self.fimHora = fimHora
        self.dias = dias
    }

    public func contem(_ data: Date, calendario: Calendar = .current) -> Bool {
        let c = calendario.dateComponents([.weekday, .hour], from: data)
        guard let dia = c.weekday, let hora = c.hour else { return false }
        return dias.contains(dia) && hora >= inicioHora && hora < fimHora
    }
}

public enum Estado: Equatable {
    case desligado
    case semPermissao
    case foraDoHorario
    case telaBloqueada
    case ativo

    public var descricao: String {
        switch self {
        case .desligado: return "Desligado"
        case .semPermissao: return "Falta a permissão de Acessibilidade"
        case .foraDoHorario: return "Fora do horário"
        case .telaBloqueada: return "Pausado: tela bloqueada"
        case .ativo: return "Ativo"
        }
    }
}

public func calcularEstado(ligado: Bool, permitido: Bool, bloqueado: Bool,
                           agora: Date, horario: Horario,
                           calendario: Calendar = .current) -> Estado {
    if !ligado { return .desligado }
    if !permitido { return .semPermissao }
    if !horario.contem(agora, calendario: calendario) { return .foraDoHorario }
    if bloqueado { return .telaBloqueada }
    return .ativo
}

public func deveSimular(estado: Estado, segundosInativo: Double, limite: Double) -> Bool {
    estado == .ativo && segundosInativo >= limite
}

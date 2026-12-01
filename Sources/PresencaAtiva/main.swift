import AppKit
import PresencaCore

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let linhaEstado = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    private let linhaLigado = NSMenuItem(title: "Ligado", action: #selector(alternar), keyEquivalent: "")
    private let linhaPermissao = NSMenuItem(title: "Conceder permissão…", action: #selector(permitir), keyEquivalent: "")
    private let tela = TelaAcesa()
    private let horario = Horario()
    private let limite = 120.0
    private var ligado = true
    private var timer: Timer?

    func applicationDidFinishLaunching(_ n: Notification) {
        let menu = NSMenu()
        linhaEstado.isEnabled = false
        linhaLigado.target = self
        linhaPermissao.target = self
        let linhaHorario = NSMenuItem(
            title: "Horário: seg a sex, \(horario.inicioHora)h às \(horario.fimHora)h",
            action: nil, keyEquivalent: "")
        linhaHorario.isEnabled = false
        menu.addItem(linhaEstado)
        menu.addItem(linhaHorario)
        menu.addItem(.separator())
        menu.addItem(linhaLigado)
        menu.addItem(linhaPermissao)
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Sair", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        item.menu = menu

        if !Sistema.temPermissao() { Sistema.pedirPermissao() }
        let t = Timer(timeInterval: 15, repeats: true) { [weak self] _ in self?.verificar() }
        RunLoop.main.add(t, forMode: .common)
        timer = t
        verificar()
    }

    func applicationWillTerminate(_ n: Notification) { tela.definir(false) }

    @objc private func alternar() { ligado.toggle(); verificar() }
    @objc private func permitir() { Sistema.pedirPermissao() }

    private func verificar() {
        let estado = calcularEstado(
            ligado: ligado, permitido: Sistema.temPermissao(),
            bloqueado: Sistema.telaBloqueada(), agora: Date(), horario: horario)
        tela.definir(estado == .ativo)
        if deveSimular(estado: estado, segundosInativo: Sistema.segundosInativo(), limite: limite) {
            Sistema.moverMouse()
        }
        linhaEstado.title = estado.descricao
        linhaLigado.state = ligado ? .on : .off
        linhaPermissao.isHidden = estado != .semPermissao
        let simbolo = estado == .ativo ? "cup.and.saucer.fill" : "cup.and.saucer"
        item.button?.image = NSImage(systemSymbolName: simbolo, accessibilityDescription: "Presença Ativa: \(estado.descricao)")
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()

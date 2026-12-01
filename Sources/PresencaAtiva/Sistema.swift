import AppKit
import ApplicationServices
import IOKit.pwr_mgt

enum Sistema {
    static func temPermissao() -> Bool { AXIsProcessTrusted() }

    static func pedirPermissao() {
        let chave = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        _ = AXIsProcessTrustedWithOptions([chave: true] as CFDictionary)
    }

    static func segundosInativo() -> Double {
        let qualquer = CGEventType(rawValue: UInt32.max)!
        return CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: qualquer)
    }

    static func telaBloqueada() -> Bool {
        guard let s = CGSessionCopyCurrentDictionary() as? [String: Any] else { return true }
        if let b = s["CGSSessionScreenIsLocked"] as? Bool, b { return true }
        if let c = s[kCGSessionOnConsoleKey as String] as? Bool, !c { return true }
        return false
    }

    static func moverMouse() {
        guard let pos = CGEvent(source: nil)?.location else { return }
        let dx: CGFloat = pos.x >= 1 ? -1 : 1
        for p in [CGPoint(x: pos.x + dx, y: pos.y), pos] {
            CGEvent(mouseEventSource: nil, mouseType: .mouseMoved,
                    mouseCursorPosition: p, mouseButton: .left)?.post(tap: .cghidEventTap)
            usleep(20_000)
        }
    }
}

final class TelaAcesa {
    private var id: IOPMAssertionID?

    func definir(_ ligar: Bool) {
        if ligar, id == nil {
            var novo = IOPMAssertionID(0)
            let r = IOPMAssertionCreateWithName(
                kIOPMAssertionTypePreventUserIdleDisplaySleep as CFString,
                IOPMAssertionLevel(kIOPMAssertionLevelOn),
                "Presença Ativa" as CFString, &novo)
            if r == kIOReturnSuccess { id = novo }
        } else if !ligar, let atual = id {
            IOPMAssertionRelease(atual)
            id = nil
        }
    }
}

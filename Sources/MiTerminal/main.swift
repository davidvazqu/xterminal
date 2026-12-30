import AppKit
import SwiftTerm

// MARK: - Tema azul (cambia estos valores para personalizarlo)
func rgb(_ hex: Int) -> NSColor {
    NSColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
}
func ansi(_ hex: Int) -> SwiftTerm.Color {
    SwiftTerm.Color(red: UInt16((hex >> 16) & 0xFF) * 257,
                    green: UInt16((hex >> 8) & 0xFF) * 257,
                    blue: UInt16(hex & 0xFF) * 257)
}
let fondo = rgb(0x050B1F)
let texto = rgb(0xCFE6FF)
let cursor = rgb(0x00D4FF)
let seleccion = rgb(0x123A7A)
let paleta = [
    0x0C1633, 0xFF4D8D, 0x2EF2C2, 0xFFD166, 0x2F7BFF, 0x8C6CFF, 0x00D4FF, 0xB8CCF0,
    0x4A5F99, 0xFF7AAB, 0x7CFFDD, 0xFFE29A, 0x6AA6FF, 0xB29BFF, 0x6BEBFF, 0xF2F8FF
].map(ansi)

final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate, LocalProcessTerminalViewDelegate {
    var ventanas: [NSWindow] = []

    func applicationDidFinishLaunching(_ notification: Notification) {
        nuevaVentana(nil)
    }

    @objc func nuevaVentana(_ sender: Any?) {
        let frame = NSRect(x: 0, y: 0, width: 860, height: 540)
        let window = NSWindow(contentRect: frame,
                          styleMask: [.titled, .closable, .miniaturizable, .resizable],
                          backing: .buffered, defer: false)
        window.title = "xterminal"
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.appearance = NSAppearance(named: .darkAqua)
        window.titlebarAppearsTransparent = true
        window.isOpaque = false
        window.backgroundColor = fondo.withAlphaComponent(0.75)

        let terminal = LocalProcessTerminalView(frame: frame)
        terminal.autoresizingMask = [.width, .height]
        terminal.processDelegate = self
        terminal.font = NSFont.monospacedSystemFont(ofSize: 14, weight: .regular)
        terminal.nativeBackgroundColor = .clear
        terminal.wantsLayer = true
        terminal.layer?.backgroundColor = NSColor.clear.cgColor
        terminal.nativeForegroundColor = texto
        terminal.caretColor = cursor
        terminal.selectedTextBackgroundColor = seleccion
        terminal.installColors(paleta)

        window.contentView = terminal
        if let anterior = NSApp.keyWindow {
            window.setFrameOrigin(NSPoint(x: anterior.frame.minX + 30, y: anterior.frame.minY - 30))
        } else {
            window.center()
        }
        ventanas.append(window)
        window.makeKeyAndOrderFront(nil)
        window.makeFirstResponder(terminal)

        var env = ProcessInfo.processInfo.environment
        env["TERM"] = "xterm-256color"
        env["COLORTERM"] = "truecolor"
        env["LANG"] = env["LANG"] ?? "es_MX.UTF-8"
        let shell = env["SHELL"] ?? "/bin/zsh"
        FileManager.default.changeCurrentDirectoryPath(NSHomeDirectory())
        terminal.startProcess(executable: shell,
                              environment: env.map { "\($0.key)=\($0.value)" },
                              execName: "-" + (shell as NSString).lastPathComponent)
        NSApp.activate(ignoringOtherApps: true)
    }

    func sizeChanged(source: LocalProcessTerminalView, newCols: Int, newRows: Int) {}
    func setTerminalTitle(source: LocalProcessTerminalView, title: String) { source.window?.title = title }
    func hostCurrentDirectoryUpdate(source: TerminalView, directory: String?) {}
    func processTerminated(source: TerminalView, exitCode: Int32?) { source.window?.close() }
    func windowWillClose(_ notification: Notification) {
        guard let window = notification.object as? NSWindow else { return }
        (window.contentView as? LocalProcessTerminalView)?.terminate()
        ventanas.removeAll { $0 === window }
    }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}

func menuPrincipal() -> NSMenu {
    let barra = NSMenu()
    func agregar(_ titulo: String, _ items: [(String, Selector, String)]) {
        let entrada = NSMenuItem()
        let menu = NSMenu(title: titulo)
        for (nombre, accion, tecla) in items {
            menu.addItem(withTitle: nombre, action: accion, keyEquivalent: tecla)
        }
        entrada.submenu = menu
        barra.addItem(entrada)
    }
    agregar("xterminal", [("Salir", #selector(NSApplication.terminate(_:)), "q")])
    agregar("Shell", [("Nueva ventana", #selector(AppDelegate.nuevaVentana(_:)), "n"),
                      ("Cerrar ventana", #selector(NSWindow.performClose(_:)), "w")])
    agregar("Edición", [("Copiar", #selector(NSText.copy(_:)), "c"),
                        ("Pegar", #selector(NSText.paste(_:)), "v"),
                        ("Seleccionar todo", #selector(NSText.selectAll(_:)), "a")])
    return barra
}

func activarAutoScroll() {
    var arrastre: NSEvent?
    NSEvent.addLocalMonitorForEvents(matching: [.leftMouseDragged, .leftMouseUp]) { evento in
        arrastre = evento.type == .leftMouseDragged ? evento : nil
        return evento
    }
    let timer = Timer(timeInterval: 0.05, repeats: true) { _ in
        guard let evento = arrastre,
              let t = evento.window?.contentView as? LocalProcessTerminalView else { return }
        let y = t.convert(evento.locationInWindow, from: nil).y
        if y > t.bounds.maxY - 4 {
            t.scrollUp(lines: 4)
        } else if y < 4 {
            t.scrollDown(lines: 4)
        } else {
            return
        }
        t.mouseDragged(with: evento)
    }
    RunLoop.main.add(timer, forMode: .common)
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.regular)
app.mainMenu = menuPrincipal()
activarAutoScroll()
app.run()

import Foundation

extension Notification.Name {
    static let pacmanLanguageChanged = Notification.Name("pacmanLanguageChanged")
}

enum AppLanguage: String {
    case es
    case en
}

enum L10n {
    private static let key = "PacManLanguage"

    static var current: AppLanguage {
        get {
            if let saved = UserDefaults.standard.string(forKey: key),
               let lang = AppLanguage(rawValue: saved) {
                return lang
            }
            let preferred = Locale.preferredLanguages.first ?? "es"
            return preferred.hasPrefix("en") ? .en : .es
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: key)
            NotificationCenter.default.post(name: .pacmanLanguageChanged, object: nil)
        }
    }

    static func toggle() {
        current = (current == .es) ? .en : .es
    }

    static var isSpanish: Bool { current == .es }

    // Window & Menu
    static var windowTitle: String { isSpanish ? "Pac-Man — 10 Niveles" : "Pac-Man — 10 Levels" }
    static var menuLanguage: String { isSpanish ? "Cambiar a English" : "Switch to Español" }
    static var menuDonate: String { isSpanish ? "Donar vía PayPal (ormayjcapote@gmail.com)..." : "Donate via PayPal (ormayjcapote@gmail.com)..." }
    static var menuQuit: String { isSpanish ? "Salir de Pac-Man" : "Quit Pac-Man" }

    // HUD
    static var score: String { isSpanish ? "PUNTOS" : "SCORE" }
    static var highScore: String { isSpanish ? "RÉCORD" : "HIGH SCORE" }
    static var level: String { isSpanish ? "NIVEL" : "LEVEL" }
    static var controlsHint: String {
        isSpanish
            ? "Flechas/WASD: Mover  •  Espacio: Pausa  •  R: Reiniciar"
            : "Arrows/WASD: Move  •  Space: Pause  •  R: Restart"
    }

    // Overlays
    static var titleSubtitle: String { isSpanish ? "10 NIVELES ARCADE PARA macOS" : "10 ARCADE LEVELS FOR macOS" }
    static var titleBody: String {
        isSpanish
            ? "Come todos los puntos de cada laberinto.\nUsa los puntos grandes para cazar fantasmas.\n\nPresiona ESPACIO o cualquier flecha para jugar"
            : "Eat all pellets in every maze.\nUse power pellets to hunt the ghosts.\n\nPress SPACE or any arrow key to play"
    }

    static func readyBanner(level: Int) -> String {
        isSpanish ? "¡LISTO! NIVEL \(level)" : "READY! LEVEL \(level)"
    }

    static var pausedTitle: String { isSpanish ? "PAUSA" : "PAUSED" }
    static func pausedSubtitle(level: Int, name: String) -> String {
        isSpanish ? "Nivel \(level): \(name)" : "Level \(level): \(name)"
    }
    static var pausedBody: String {
        isSpanish
            ? "Presiona ESPACIO para continuar\nPresiona R para reiniciar"
            : "Press SPACE to resume\nPress R to restart"
    }

    static func levelClearBanner(level: Int) -> String {
        isSpanish ? "¡NIVEL \(level) COMPLETADO!" : "LEVEL \(level) CLEARED!"
    }

    static var gameOverTitle: String { "GAME OVER" }
    static func finalScore(_ score: Int) -> String {
        isSpanish ? "Puntuación final: \(score)" : "Final score: \(score)"
    }
    static func gameOverBody(highScore: Int) -> String {
        isSpanish
            ? "Récord: \(highScore)\n\nPresiona ESPACIO o ENTER para volver a jugar"
            : "High Score: \(highScore)\n\nPress SPACE or ENTER to play again"
    }

    static var victoryTitle: String { isSpanish ? "¡VICTORIA!" : "VICTORY!" }
    static var victorySubtitle: String { isSpanish ? "¡Completaste los 10 niveles!" : "You cleared all 10 levels!" }
    static func victoryBody(score: Int, highScore: Int) -> String {
        isSpanish
            ? "Puntuación final: \(score)\nRécord: \(highScore)\n\nPresiona ESPACIO o ENTER para jugar otra vez"
            : "Final score: \(score)\nHigh Score: \(highScore)\n\nPress SPACE or ENTER to play again"
    }

    // Buttons
    static var donateButton: String { isSpanish ? "♥ Donar con PayPal" : "♥ Donate with PayPal" }
    static var languageButton: String { isSpanish ? "🌐 English" : "🌐 Español" }
}

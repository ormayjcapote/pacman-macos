import AppKit

final class GameView: NSView {
    static let tileSize: CGFloat = 28.0
    static let topHUDHeight: CGFloat = 62.0
    static let bottomHUDHeight: CGFloat = 44.0

    static var preferredSize: NSSize {
        NSSize(
            width: CGFloat(GameEngine.cols) * tileSize + 24,
            height: CGFloat(GameEngine.rows) * tileSize + topHUDHeight + bottomHUDHeight + 16
        )
    }

    private let engine = GameEngine()
    private var timer: Timer?
    private var lastTick: CFTimeInterval = CACurrentMediaTime()
    private var donateButtonRect: CGRect = .zero
    private var languageButtonRect: CGRect = .zero

    private static let paypalURL = URL(string: "https://www.paypal.com/donate/?business=ormayjcapote%40gmail.com&currency_code=USD")!

    override var isFlipped: Bool { true }
    override var acceptsFirstResponder: Bool { true }

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        startLoop()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        startLoop()
    }

    deinit {
        timer?.invalidate()
    }

    private func startLoop() {
        lastTick = CACurrentMediaTime()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            let now = CACurrentMediaTime()
            let dt = now - self.lastTick
            self.lastTick = now
            self.engine.update(dt: dt)
            self.needsDisplay = true
        }
    }

    override func keyDown(with event: NSEvent) {
        switch event.keyCode {
        case 126, 13: engine.setQueuedDirection(.up)    // Up arrow / W
        case 125, 1:  engine.setQueuedDirection(.down)  // Down arrow / S
        case 123, 0:  engine.setQueuedDirection(.left)  // Left arrow / A
        case 124, 2:  engine.setQueuedDirection(.right) // Right arrow / D
        case 49: // Space
            if engine.state == .title || engine.state == .gameOver || engine.state == .victory {
                engine.startNewGame()
            } else {
                engine.togglePause()
            }
        case 36: // Return / Enter
            if engine.state == .title || engine.state == .gameOver || engine.state == .victory {
                engine.startNewGame()
            }
        case 15: // R
            engine.startNewGame()
        case 53: // Esc
            if engine.state == .playing || engine.state == .paused {
                engine.togglePause()
            }
        default:
            super.keyDown(with: event)
        }
    }

    override func mouseDown(with event: NSEvent) {
        let pt = convert(event.locationInWindow, from: nil)
        if !donateButtonRect.isEmpty && donateButtonRect.contains(pt) {
            NSWorkspace.shared.open(Self.paypalURL)
            return
        }
        if !languageButtonRect.isEmpty && languageButtonRect.contains(pt) {
            L10n.toggle()
            needsDisplay = true
            return
        }
        super.mouseDown(with: event)
    }

    override func draw(_ dirtyRect: NSRect) {
        guard let ctx = NSGraphicsContext.current?.cgContext else { return }

        // Background
        NSColor(calibratedRed: 0.03, green: 0.03, blue: 0.08, alpha: 1.0).setFill()
        ctx.fill(bounds)

        let boardWidth = CGFloat(GameEngine.cols) * Self.tileSize
        let offsetX = (bounds.width - boardWidth) / 2.0
        let offsetY = Self.topHUDHeight

        // Reset hit rects each frame
        donateButtonRect = .zero
        languageButtonRect = .zero

        drawTopHUD()
        drawBoard(ctx: ctx, offsetX: offsetX, offsetY: offsetY)
        drawFruit(ctx: ctx, offsetX: offsetX, offsetY: offsetY)
        drawPacMan(ctx: ctx, offsetX: offsetX, offsetY: offsetY)
        drawGhosts(ctx: ctx, offsetX: offsetX, offsetY: offsetY)
        drawPopups(offsetX: offsetX, offsetY: offsetY)
        drawBottomHUD(offsetX: offsetX, offsetY: offsetY + CGFloat(GameEngine.rows) * Self.tileSize)
        drawOverlayIfNeeded(offsetX: offsetX, offsetY: offsetY, boardWidth: boardWidth, boardHeight: CGFloat(GameEngine.rows) * Self.tileSize)
    }

    // MARK: - HUD

    private func drawTopHUD() {
        let labelAttrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedSystemFont(ofSize: 11, weight: .bold),
            .foregroundColor: NSColor(white: 0.65, alpha: 1.0)
        ]
        let valueAttrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedSystemFont(ofSize: 20, weight: .heavy),
            .foregroundColor: NSColor.white
        ]
        let levelAttrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedSystemFont(ofSize: 16, weight: .heavy),
            .foregroundColor: engine.currentLevel.wallColor.blended(withFraction: 0.35, of: .white) ?? .cyan
        ]

        // Score
        NSString(string: L10n.score).draw(at: NSPoint(x: 20, y: 10), withAttributes: labelAttrs)
        NSString(string: "\(engine.score)").draw(at: NSPoint(x: 20, y: 26), withAttributes: valueAttrs)

        // High Score (center)
        let hiTitle = NSString(string: L10n.highScore)
        let hiTitleSize = hiTitle.size(withAttributes: labelAttrs)
        hiTitle.draw(at: NSPoint(x: (bounds.width - hiTitleSize.width) / 2.0, y: 10), withAttributes: labelAttrs)

        let hiVal = NSString(string: "\(engine.highScore)")
        let hiValSize = hiVal.size(withAttributes: valueAttrs)
        hiVal.draw(at: NSPoint(x: (bounds.width - hiValSize.width) / 2.0, y: 26), withAttributes: valueAttrs)

        // Level (right)
        let lvlTitle = NSString(string: "\(L10n.level) \(engine.currentLevel.number)/\(Levels.all.count)")
        let lvlTitleSize = lvlTitle.size(withAttributes: labelAttrs)
        lvlTitle.draw(at: NSPoint(x: bounds.width - lvlTitleSize.width - 20, y: 10), withAttributes: labelAttrs)

        let lvlName = NSString(string: engine.currentLevel.name.uppercased())
        let lvlNameSize = lvlName.size(withAttributes: levelAttrs)
        lvlName.draw(at: NSPoint(x: bounds.width - lvlNameSize.width - 20, y: 28), withAttributes: levelAttrs)
    }

    private func drawBottomHUD(offsetX: CGFloat, offsetY: CGFloat) {
        let y = offsetY + 12

        // Lives icons
        for i in 0..<max(0, engine.lives) {
            let cx = offsetX + 14 + CGFloat(i) * 24
            let cy = y + 10
            let path = NSBezierPath()
            path.move(to: NSPoint(x: cx, y: cy))
            path.appendArc(withCenter: NSPoint(x: cx, y: cy), radius: 8.5, startAngle: 35, endAngle: 325, clockwise: false)
            path.close()
            NSColor.systemYellow.setFill()
            path.fill()
        }

        // Controls hint
        let hintAttrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedSystemFont(ofSize: 11, weight: .medium),
            .foregroundColor: NSColor(white: 0.55, alpha: 1.0)
        ]
        let hint = NSString(string: L10n.controlsHint)
        let size = hint.size(withAttributes: hintAttrs)
        hint.draw(at: NSPoint(x: bounds.width - size.width - 18, y: y + 3), withAttributes: hintAttrs)
    }

    // MARK: - Board

    private func drawBoard(ctx: CGContext, offsetX: CGFloat, offsetY: CGFloat) {
        let ts = Self.tileSize
        let flashWhite = (engine.state == .levelClear) && (Int(engine.animTime * 8) % 2 == 0)
        let wallColor = flashWhite ? NSColor.white : engine.currentLevel.wallColor
        let wallFill = wallColor.withAlphaComponent(0.22)

        for r in 0..<GameEngine.rows {
            for c in 0..<GameEngine.cols {
                let tile = engine.grid[r][c]
                let rx = offsetX + CGFloat(c) * ts
                let ry = offsetY + CGFloat(r) * ts

                switch tile {
                case .wall:
                    let rect = CGRect(x: rx + 2, y: ry + 2, width: ts - 4, height: ts - 4)
                    let path = NSBezierPath(roundedRect: rect, xRadius: 5, yRadius: 5)
                    wallFill.setFill()
                    path.fill()
                    wallColor.setStroke()
                    path.lineWidth = 2.0
                    path.stroke()

                case .door:
                    NSColor(calibratedRed: 1.0, green: 0.72, blue: 0.88, alpha: 0.9).setFill()
                    ctx.fill(CGRect(x: rx + 1, y: ry + ts * 0.42, width: ts - 2, height: 4))

                case .pellet:
                    NSColor(calibratedRed: 1.0, green: 0.88, blue: 0.68, alpha: 1.0).setFill()
                    let pSize: CGFloat = 5.0
                    ctx.fillEllipse(in: CGRect(x: rx + (ts - pSize) / 2, y: ry + (ts - pSize) / 2, width: pSize, height: pSize))

                case .powerPellet:
                    let pulse = 0.85 + 0.25 * sin(engine.animTime * 7.0)
                    let pSize: CGFloat = 13.0 * CGFloat(pulse)
                    NSColor(calibratedRed: 1.0, green: 0.92, blue: 0.72, alpha: 1.0).setFill()
                    ctx.fillEllipse(in: CGRect(x: rx + (ts - pSize) / 2, y: ry + (ts - pSize) / 2, width: pSize, height: pSize))

                default:
                    break
                }
            }
        }
    }

    // MARK: - Entities

    private func drawFruit(ctx: CGContext, offsetX: CGFloat, offsetY: CGFloat) {
        guard engine.fruitActive else { return }
        let ts = Self.tileSize
        let cx = offsetX + (CGFloat(engine.pacStart.0) + 0.5) * ts
        let cy = offsetY + (CGFloat(engine.pacStart.1) + 0.5) * ts
        let r: CGFloat = 8.5

        engine.currentLevel.fruitColor.setFill()
        ctx.fillEllipse(in: CGRect(x: cx - r, y: cy - r + 1, width: r * 2, height: r * 2))

        // Little green leaf
        NSColor.systemGreen.setFill()
        ctx.fillEllipse(in: CGRect(x: cx - 1, y: cy - r - 3, width: 6, height: 4))
    }

    private func drawPacMan(ctx: CGContext, offsetX: CGFloat, offsetY: CGFloat) {
        let ts = Self.tileSize
        let cx = offsetX + (CGFloat(engine.pacX) + 0.5) * ts
        let cy = offsetY + (CGFloat(engine.pacY) + 0.5) * ts
        let radius = ts * 0.44

        var mouthAngle: CGFloat = CGFloat(abs(sin(engine.mouthPhase))) * 38.0 + 4.0
        if engine.state == .dying {
            let progress = max(0, min(1, 1.0 - engine.stateTimer / 1.15))
            mouthAngle = CGFloat(progress * 175.0)
        }

        let baseAngle: CGFloat = {
            switch engine.pacDir {
            case .right, .none: return 0
            case .down:         return 90
            case .left:         return 180
            case .up:           return 270
            }
        }()

        let path = NSBezierPath()
        path.move(to: NSPoint(x: cx, y: cy))
        path.appendArc(
            withCenter: NSPoint(x: cx, y: cy),
            radius: radius,
            startAngle: baseAngle + mouthAngle,
            endAngle: baseAngle + 360 - mouthAngle,
            clockwise: false
        )
        path.close()

        NSColor(calibratedRed: 1.0, green: 0.88, blue: 0.12, alpha: 1.0).setFill()
        path.fill()
    }

    private func drawGhosts(ctx: CGContext, offsetX: CGFloat, offsetY: CGFloat) {
        let ts = Self.tileSize
        let r = ts * 0.44

        for g in engine.ghosts {
            let cx = offsetX + (CGFloat(g.x) + 0.5) * ts
            let cy = offsetY + (CGFloat(g.y) + 0.5) * ts

            if g.mode != .eaten {
                let bodyColor: NSColor = {
                    if g.mode == .frightened {
                        let flashing = engine.frightenedTimer < 2.0 && (Int(engine.animTime * 10) % 2 == 0)
                        return flashing ? NSColor(white: 0.92, alpha: 1.0) : NSColor(calibratedRed: 0.14, green: 0.24, blue: 0.92, alpha: 1.0)
                    }
                    return g.personality.color
                }()

                let path = NSBezierPath()
                // Top semicircle
                path.appendArc(withCenter: NSPoint(x: cx, y: cy - 1), radius: r, startAngle: 180, endAngle: 0, clockwise: false)
                // Right side down
                path.line(to: NSPoint(x: cx + r, y: cy + r))
                // Wavy bottom skirt
                let wave = CGFloat(sin(engine.animTime * 12.0)) * 2.0
                path.line(to: NSPoint(x: cx + r * 0.5, y: cy + r - 3.5 + wave))
                path.line(to: NSPoint(x: cx, y: cy + r))
                path.line(to: NSPoint(x: cx - r * 0.5, y: cy + r - 3.5 - wave))
                path.line(to: NSPoint(x: cx - r, y: cy + r))
                path.close()

                bodyColor.setFill()
                path.fill()
            }

            // Eyes
            if g.mode == .frightened {
                NSColor.white.setFill()
                ctx.fillEllipse(in: CGRect(x: cx - 5.5, y: cy - 4, width: 3.5, height: 3.5))
                ctx.fillEllipse(in: CGRect(x: cx + 2.0, y: cy - 4, width: 3.5, height: 3.5))
            } else {
                let eyeOffsetX = CGFloat(g.dir.dx) * 1.8
                let eyeOffsetY = CGFloat(g.dir.dy) * 1.8

                NSColor.white.setFill()
                ctx.fillEllipse(in: CGRect(x: cx - 7, y: cy - 6, width: 6, height: 7))
                ctx.fillEllipse(in: CGRect(x: cx + 1, y: cy - 6, width: 6, height: 7))

                NSColor(calibratedRed: 0.08, green: 0.18, blue: 0.65, alpha: 1.0).setFill()
                ctx.fillEllipse(in: CGRect(x: cx - 5.5 + eyeOffsetX, y: cy - 4 + eyeOffsetY, width: 3.2, height: 3.5))
                ctx.fillEllipse(in: CGRect(x: cx + 2.5 + eyeOffsetX, y: cy - 4 + eyeOffsetY, width: 3.2, height: 3.5))
            }
        }
    }

    private func drawPopups(offsetX: CGFloat, offsetY: CGFloat) {
        let ts = Self.tileSize
        for p in engine.popups {
            let attrs: [NSAttributedString.Key: Any] = [
                .font: NSFont.monospacedSystemFont(ofSize: 13, weight: .heavy),
                .foregroundColor: p.color
            ]
            let str = NSString(string: p.text)
            let size = str.size(withAttributes: attrs)
            let x = offsetX + (CGFloat(p.x) + 0.5) * ts - size.width / 2
            let y = offsetY + (CGFloat(p.y) + 0.2) * ts - CGFloat(1.0 - p.timer) * 12
            str.draw(at: NSPoint(x: x, y: y), withAttributes: attrs)
        }
    }

    // MARK: - Overlays

    private func drawOverlayIfNeeded(offsetX: CGFloat, offsetY: CGFloat, boardWidth: CGFloat, boardHeight: CGFloat) {
        switch engine.state {
        case .title:
            drawCard(
                title: "PAC-MAN",
                titleColor: .systemYellow,
                subtitle: L10n.titleSubtitle,
                body: L10n.titleBody,
                offsetX: offsetX, offsetY: offsetY, boardWidth: boardWidth, boardHeight: boardHeight
            )
        case .ready:
            drawBanner(text: L10n.readyBanner(level: engine.currentLevel.number), color: .systemYellow, offsetX: offsetX, offsetY: offsetY, boardWidth: boardWidth, boardHeight: boardHeight)
        case .paused:
            drawCard(
                title: L10n.pausedTitle,
                titleColor: .cyan,
                subtitle: L10n.pausedSubtitle(level: engine.currentLevel.number, name: engine.currentLevel.name),
                body: L10n.pausedBody,
                offsetX: offsetX, offsetY: offsetY, boardWidth: boardWidth, boardHeight: boardHeight
            )
        case .levelClear:
            drawBanner(text: L10n.levelClearBanner(level: engine.currentLevel.number), color: .systemGreen, offsetX: offsetX, offsetY: offsetY, boardWidth: boardWidth, boardHeight: boardHeight)
        case .gameOver:
            drawCard(
                title: L10n.gameOverTitle,
                titleColor: .systemRed,
                subtitle: L10n.finalScore(engine.score),
                body: L10n.gameOverBody(highScore: engine.highScore),
                offsetX: offsetX, offsetY: offsetY, boardWidth: boardWidth, boardHeight: boardHeight
            )
        case .victory:
            drawCard(
                title: L10n.victoryTitle,
                titleColor: .systemYellow,
                subtitle: L10n.victorySubtitle,
                body: L10n.victoryBody(score: engine.score, highScore: engine.highScore),
                offsetX: offsetX, offsetY: offsetY, boardWidth: boardWidth, boardHeight: boardHeight
            )
        default:
            break
        }
    }

    private func drawBanner(text: String, color: NSColor, offsetX: CGFloat, offsetY: CGFloat, boardWidth: CGFloat, boardHeight: CGFloat) {
        let attrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedSystemFont(ofSize: 20, weight: .black),
            .foregroundColor: color
        ]
        let str = NSString(string: text)
        let size = str.size(withAttributes: attrs)
        let rect = CGRect(
            x: offsetX + (boardWidth - size.width) / 2 - 20,
            y: offsetY + boardHeight * 0.56 - 10,
            width: size.width + 40,
            height: size.height + 20
        )
        let bg = NSBezierPath(roundedRect: rect, xRadius: 10, yRadius: 10)
        NSColor(white: 0.0, alpha: 0.82).setFill()
        bg.fill()
        color.withAlphaComponent(0.7).setStroke()
        bg.lineWidth = 2
        bg.stroke()

        str.draw(at: NSPoint(x: rect.minX + 20, y: rect.minY + 10), withAttributes: attrs)
    }

    private func drawCard(title: String, titleColor: NSColor, subtitle: String, body: String, offsetX: CGFloat, offsetY: CGFloat, boardWidth: CGFloat, boardHeight: CGFloat) {
        // Dim background
        NSColor(white: 0.0, alpha: 0.65).setFill()
        NSBezierPath(rect: CGRect(x: offsetX, y: offsetY, width: boardWidth, height: boardHeight)).fill()

        let cardW: CGFloat = min(boardWidth - 36, 400)
        let cardH: CGFloat = 250
        let cardRect = CGRect(
            x: offsetX + (boardWidth - cardW) / 2,
            y: offsetY + (boardHeight - cardH) / 2,
            width: cardW,
            height: cardH
        )
        let card = NSBezierPath(roundedRect: cardRect, xRadius: 16, yRadius: 16)
        NSColor(calibratedRed: 0.07, green: 0.08, blue: 0.16, alpha: 0.96).setFill()
        card.fill()
        titleColor.withAlphaComponent(0.85).setStroke()
        card.lineWidth = 2.5
        card.stroke()

        let para = NSMutableParagraphStyle()
        para.alignment = .center

        let titleAttrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedSystemFont(ofSize: 32, weight: .black),
            .foregroundColor: titleColor,
            .paragraphStyle: para
        ]
        let subAttrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedSystemFont(ofSize: 13, weight: .bold),
            .foregroundColor: NSColor.white,
            .paragraphStyle: para
        ]
        let bodyAttrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 13, weight: .medium),
            .foregroundColor: NSColor(white: 0.82, alpha: 1.0),
            .paragraphStyle: para
        ]

        NSString(string: title).draw(in: CGRect(x: cardRect.minX + 16, y: cardRect.minY + 18, width: cardW - 32, height: 42), withAttributes: titleAttrs)
        NSString(string: subtitle).draw(in: CGRect(x: cardRect.minX + 16, y: cardRect.minY + 62, width: cardW - 32, height: 22), withAttributes: subAttrs)
        NSString(string: body).draw(in: CGRect(x: cardRect.minX + 20, y: cardRect.minY + 92, width: cardW - 40, height: 92), withAttributes: bodyAttrs)

        // Action buttons row: PayPal Donation + Language Toggle
        let btnH: CGFloat = 34
        let gap: CGFloat = 10
        let donateW: CGFloat = 210
        let langW: CGFloat = 115
        let totalBtnsW = donateW + gap + langW
        let startX = cardRect.minX + (cardW - totalBtnsW) / 2
        let btnY = cardRect.maxY - btnH - 18

        // PayPal Donation button
        let btnRect = CGRect(x: startX, y: btnY, width: donateW, height: btnH)
        donateButtonRect = btnRect
        let btnPath = NSBezierPath(roundedRect: btnRect, xRadius: 8, yRadius: 8)
        NSColor(calibratedRed: 0.0, green: 0.44, blue: 0.73, alpha: 1.0).setFill()
        btnPath.fill()
        NSColor(calibratedRed: 0.45, green: 0.78, blue: 1.0, alpha: 0.85).setStroke()
        btnPath.lineWidth = 1.5
        btnPath.stroke()

        let btnAttrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 12.5, weight: .bold),
            .foregroundColor: NSColor.white,
            .paragraphStyle: para
        ]
        NSString(string: L10n.donateButton).draw(in: CGRect(x: btnRect.minX, y: btnRect.minY + 8, width: donateW, height: 22), withAttributes: btnAttrs)

        // Language Toggle button
        let langRect = CGRect(x: btnRect.maxX + gap, y: btnY, width: langW, height: btnH)
        languageButtonRect = langRect
        let langPath = NSBezierPath(roundedRect: langRect, xRadius: 8, yRadius: 8)
        NSColor(calibratedRed: 0.16, green: 0.18, blue: 0.30, alpha: 1.0).setFill()
        langPath.fill()
        NSColor(white: 0.65, alpha: 0.8).setStroke()
        langPath.lineWidth = 1.5
        langPath.stroke()

        NSString(string: L10n.languageButton).draw(in: CGRect(x: langRect.minX, y: langRect.minY + 8, width: langW, height: 22), withAttributes: btnAttrs)
    }
}

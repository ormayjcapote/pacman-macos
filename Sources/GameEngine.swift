import AppKit
import Foundation

enum Direction: CaseIterable {
    case up, down, left, right, none

    var dx: Int {
        switch self {
        case .left: return -1
        case .right: return 1
        default: return 0
        }
    }

    var dy: Int {
        switch self {
        case .up: return -1
        case .down: return 1
        default: return 0
        }
    }

    var opposite: Direction {
        switch self {
        case .up: return .down
        case .down: return .up
        case .left: return .right
        case .right: return .left
        case .none: return .none
        }
    }

    static let cardinal: [Direction] = [.up, .left, .down, .right]
}

enum TileType {
    case empty
    case wall
    case pellet
    case powerPellet
    case door
    case ghostHouse
}

enum GameState {
    case title
    case ready
    case playing
    case paused
    case dying
    case levelClear
    case gameOver
    case victory
}

enum GhostPersonality: Int, CaseIterable {
    case blinky = 0
    case pinky = 1
    case inky = 2
    case clyde = 3

    var name: String {
        switch self {
        case .blinky: return "Blinky"
        case .pinky: return "Pinky"
        case .inky: return "Inky"
        case .clyde: return "Clyde"
        }
    }

    var color: NSColor {
        switch self {
        case .blinky: return NSColor(calibratedRed: 0.96, green: 0.16, blue: 0.16, alpha: 1.0)
        case .pinky:  return NSColor(calibratedRed: 1.00, green: 0.68, blue: 0.84, alpha: 1.0)
        case .inky:   return NSColor(calibratedRed: 0.12, green: 0.92, blue: 0.96, alpha: 1.0)
        case .clyde:  return NSColor(calibratedRed: 1.00, green: 0.65, blue: 0.14, alpha: 1.0)
        }
    }

    var scatterTarget: (Int, Int) {
        switch self {
        case .blinky: return (17, 1)
        case .pinky:  return (1, 1)
        case .inky:   return (17, 19)
        case .clyde:  return (1, 19)
        }
    }
}

enum GhostMode {
    case inHouse
    case exiting
    case scatter
    case chase
    case frightened
    case eaten
}

struct Ghost {
    let personality: GhostPersonality
    var x: Double
    var y: Double
    var dir: Direction
    var mode: GhostMode
    var releaseTimer: Double
    var lastDecisionTile: (Int, Int) = (-1, -1)
}

struct ScorePopup {
    let text: String
    let x: Double
    let y: Double
    let color: NSColor
    var timer: Double
}

final class GameEngine {
    static let cols = 19
    static let rows = 21

    private(set) var state: GameState = .title
    private(set) var levelIndex: Int = 0
    private(set) var grid: [[TileType]] = []
    private(set) var totalPellets: Int = 0
    private(set) var pelletsEaten: Int = 0

    private(set) var score: Int = 0
    private(set) var highScore: Int = UserDefaults.standard.integer(forKey: "PacManHighScore")
    private(set) var lives: Int = 3

    // Pac-Man state
    private(set) var pacX: Double = 9.0
    private(set) var pacY: Double = 15.0
    private(set) var pacDir: Direction = .left
    private(set) var queuedDir: Direction = .left
    private(set) var mouthPhase: Double = 0.0
    private(set) var pacStart: (Int, Int) = (9, 15)
    private(set) var blinkyStart: (Int, Int) = (9, 7)

    // Ghosts
    private(set) var ghosts: [Ghost] = []
    private(set) var frightenedTimer: Double = 0.0
    private(set) var ghostCombo: Int = 0
    private(set) var modeTimer: Double = 0.0
    private(set) var globalChaseMode: Bool = false

    // Fruit
    private(set) var fruitActive: Bool = false
    private(set) var fruitSpawnedThisLevel: Bool = false
    private(set) var fruitTimer: Double = 0.0

    // Timers & animations
    private(set) var stateTimer: Double = 0.0
    private(set) var animTime: Double = 0.0
    private(set) var popups: [ScorePopup] = []

    var currentLevel: LevelConfig {
        Levels.all[min(levelIndex, Levels.all.count - 1)]
    }

    init() {
        loadLevel(0)
        state = .title
    }

    func startNewGame() {
        score = 0
        lives = 3
        levelIndex = 0
        loadLevel(0)
        state = .ready
        stateTimer = 1.6
    }

    func togglePause() {
        if state == .playing {
            state = .paused
        } else if state == .paused {
            state = .playing
        }
    }

    func setQueuedDirection(_ dir: Direction) {
        if state == .title || state == .gameOver || state == .victory {
            startNewGame()
            return
        }
        queuedDir = dir
    }

    private func loadLevel(_ index: Int) {
        levelIndex = index
        let cfg = currentLevel
        grid = Array(repeating: Array(repeating: .empty, count: Self.cols), count: Self.rows)
        totalPellets = 0
        pelletsEaten = 0
        fruitActive = false
        fruitSpawnedThisLevel = false
        fruitTimer = 0.0
        popups = []

        for (r, rowStr) in cfg.grid.enumerated() where r < Self.rows {
            for (c, ch) in rowStr.enumerated() where c < Self.cols {
                switch ch {
                case "#": grid[r][c] = .wall
                case ".":
                    grid[r][c] = .pellet
                    totalPellets += 1
                case "o":
                    grid[r][c] = .powerPellet
                    totalPellets += 1
                case "-": grid[r][c] = .door
                case "G": grid[r][c] = .ghostHouse
                case "P":
                    grid[r][c] = .empty
                    pacStart = (c, r)
                case "B":
                    grid[r][c] = .empty
                    blinkyStart = (c, r)
                default:
                    grid[r][c] = .empty
                }
            }
        }
        resetPositions()
    }

    private func resetPositions() {
        pacX = Double(pacStart.0)
        pacY = Double(pacStart.1)
        pacDir = .left
        queuedDir = .left
        frightenedTimer = 0.0
        ghostCombo = 0
        modeTimer = 0.0
        globalChaseMode = false

        let bx = Double(blinkyStart.0)
        let by = Double(blinkyStart.1)
        ghosts = [
            Ghost(personality: .blinky, x: bx, y: by, dir: .left, mode: .scatter, releaseTimer: 0.0),
            Ghost(personality: .pinky,  x: bx, y: by + 2.0, dir: .up, mode: .inHouse, releaseTimer: 1.5),
            Ghost(personality: .inky,   x: bx - 1.0, y: by + 2.0, dir: .up, mode: .inHouse, releaseTimer: 4.0),
            Ghost(personality: .clyde,  x: bx + 1.0, y: by + 2.0, dir: .up, mode: .inHouse, releaseTimer: 6.5)
        ]
    }

    func update(dt: Double) {
        let clampedDt = min(dt, 0.05)
        animTime += clampedDt

        // Update popups
        popups = popups.compactMap { p in
            var copy = p
            copy.timer -= clampedDt
            return copy.timer > 0 ? copy : nil
        }

        switch state {
        case .title, .paused, .gameOver, .victory:
            return

        case .ready:
            stateTimer -= clampedDt
            if stateTimer <= 0 {
                state = .playing
            }
            return

        case .dying:
            stateTimer -= clampedDt
            if stateTimer <= 0 {
                lives -= 1
                if lives <= 0 {
                    state = .gameOver
                } else {
                    resetPositions()
                    state = .ready
                    stateTimer = 1.4
                }
            }
            return

        case .levelClear:
            stateTimer -= clampedDt
            if stateTimer <= 0 {
                if levelIndex + 1 < Levels.all.count {
                    loadLevel(levelIndex + 1)
                    state = .ready
                    stateTimer = 1.8
                } else {
                    state = .victory
                }
            }
            return

        case .playing:
            break
        }

        // Update global scatter/chase cycle
        if frightenedTimer > 0 {
            frightenedTimer -= clampedDt
            if frightenedTimer <= 0 {
                frightenedTimer = 0
                for i in ghosts.indices where ghosts[i].mode == .frightened {
                    ghosts[i].mode = globalChaseMode ? .chase : .scatter
                }
            }
        } else {
            modeTimer += clampedDt
            let cycleDuration = globalChaseMode ? 20.0 : 7.0
            if modeTimer >= cycleDuration {
                modeTimer = 0
                globalChaseMode.toggle()
                for i in ghosts.indices {
                    if ghosts[i].mode == .chase || ghosts[i].mode == .scatter {
                        ghosts[i].mode = globalChaseMode ? .chase : .scatter
                        ghosts[i].dir = ghosts[i].dir.opposite
                        ghosts[i].lastDecisionTile = (-1, -1)
                    }
                }
            }
        }

        // Update fruit timer
        if fruitActive {
            fruitTimer -= clampedDt
            if fruitTimer <= 0 {
                fruitActive = false
            }
        }

        updatePacMan(dt: clampedDt)
        updateGhosts(dt: clampedDt)
        checkCollisions()
    }

    private func isWalkableForPacMan(col: Int, row: Int) -> Bool {
        if row < 0 || row >= Self.rows { return false }
        let wrappedCol = ((col % Self.cols) + Self.cols) % Self.cols
        let tile = grid[row][wrappedCol]
        return tile != .wall && tile != .door && tile != .ghostHouse
    }

    private func isWalkableForGhost(col: Int, row: Int, allowDoor: Bool) -> Bool {
        if row < 0 || row >= Self.rows { return false }
        let wrappedCol = ((col % Self.cols) + Self.cols) % Self.cols
        let tile = grid[row][wrappedCol]
        if tile == .wall { return false }
        if tile == .door || tile == .ghostHouse { return allowDoor }
        return true
    }

    private func updatePacMan(dt: Double) {
        let speed = currentLevel.pacmanSpeed
        let step = speed * dt

        let tileCol = Int(round(pacX))
        let tileRow = Int(round(pacY))
        let distToCenter = hypot(pacX - Double(tileCol), pacY - Double(tileRow))

        // Allow immediate 180-degree reversal
        if queuedDir != .none && queuedDir == pacDir.opposite {
            pacDir = queuedDir
        }

        // Try turning at tile center
        if queuedDir != .none && queuedDir != pacDir && distToCenter <= max(step * 1.1, 0.14) {
            let nextCol = tileCol + queuedDir.dx
            let nextRow = tileRow + queuedDir.dy
            if isWalkableForPacMan(col: nextCol, row: nextRow) {
                pacX = Double(tileCol)
                pacY = Double(tileRow)
                pacDir = queuedDir
            }
        }

        // Move in current direction
        let nextX = pacX + Double(pacDir.dx) * step
        let nextY = pacY + Double(pacDir.dy) * step

        // Check wall ahead
        let aheadCol = tileCol + pacDir.dx
        let aheadRow = tileRow + pacDir.dy
        let movingPastCenter: Bool = {
            switch pacDir {
            case .right: return nextX > Double(tileCol)
            case .left:  return nextX < Double(tileCol)
            case .down:  return nextY > Double(tileRow)
            case .up:    return nextY < Double(tileRow)
            case .none:  return false
            }
        }()

        if movingPastCenter && !isWalkableForPacMan(col: aheadCol, row: aheadRow) {
            pacX = Double(tileCol)
            pacY = Double(tileRow)
        } else {
            pacX = nextX
            pacY = nextY
            mouthPhase += dt * 14.0
        }

        // Tunnel wrap-around
        if pacX < -0.5 { pacX += Double(Self.cols) }
        if pacX >= Double(Self.cols) - 0.5 { pacX -= Double(Self.cols) }

        // Eat pellets at current tile
        let curCol = ((Int(round(pacX)) % Self.cols) + Self.cols) % Self.cols
        let curRow = max(0, min(Self.rows - 1, Int(round(pacY))))
        let tile = grid[curRow][curCol]

        if tile == .pellet {
            grid[curRow][curCol] = .empty
            addScore(10)
            pelletsEaten += 1
            checkFruitSpawn()
            checkLevelComplete()
        } else if tile == .powerPellet {
            grid[curRow][curCol] = .empty
            addScore(50)
            pelletsEaten += 1
            activatePowerPellet()
            checkFruitSpawn()
            checkLevelComplete()
        }

        // Eat bonus fruit
        if fruitActive && hypot(pacX - Double(pacStart.0), pacY - Double(pacStart.1)) < 0.6 {
            fruitActive = false
            let pts = currentLevel.fruitPoints
            addScore(pts)
            popups.append(ScorePopup(text: "+\(pts)", x: Double(pacStart.0), y: Double(pacStart.1), color: currentLevel.fruitColor, timer: 1.2))
        }
    }

    private func activatePowerPellet() {
        frightenedTimer = currentLevel.frightenedDuration
        ghostCombo = 0
        for i in ghosts.indices {
            if ghosts[i].mode == .chase || ghosts[i].mode == .scatter || ghosts[i].mode == .frightened {
                ghosts[i].mode = .frightened
                ghosts[i].dir = ghosts[i].dir.opposite
                ghosts[i].lastDecisionTile = (-1, -1)
            }
        }
    }

    private func checkFruitSpawn() {
        if !fruitSpawnedThisLevel && pelletsEaten >= min(45, totalPellets / 3) {
            fruitSpawnedThisLevel = true
            fruitActive = true
            fruitTimer = 11.0
        }
    }

    private func checkLevelComplete() {
        if pelletsEaten >= totalPellets {
            state = .levelClear
            stateTimer = 2.2
        }
    }

    private func addScore(_ points: Int) {
        score += points
        if score > highScore {
            highScore = score
            UserDefaults.standard.set(highScore, forKey: "PacManHighScore")
        }
    }

    private func updateGhosts(dt: Double) {
        let baseSpeed = currentLevel.ghostSpeed
        let houseExitX = Double(blinkyStart.0)
        let houseExitY = Double(blinkyStart.1)

        for i in ghosts.indices {
            var g = ghosts[i]

            switch g.mode {
            case .inHouse:
                g.releaseTimer -= dt
                // Gentle bobbing inside ghost house
                g.y = houseExitY + 2.0 + sin(animTime * 5.0 + Double(i)) * 0.15
                if g.releaseTimer <= 0 {
                    g.mode = .exiting
                }
                ghosts[i] = g
                continue

            case .exiting:
                let exitSpeed = baseSpeed * 0.65 * dt
                if abs(g.x - houseExitX) > 0.08 {
                    g.x += (houseExitX > g.x ? 1 : -1) * min(exitSpeed, abs(houseExitX - g.x))
                } else {
                    g.x = houseExitX
                    if g.y > houseExitY {
                        g.y = max(houseExitY, g.y - exitSpeed)
                    } else {
                        g.y = houseExitY
                        g.dir = .left
                        g.mode = frightenedTimer > 0 ? .frightened : (globalChaseMode ? .chase : .scatter)
                        g.lastDecisionTile = (-1, -1)
                    }
                }
                ghosts[i] = g
                continue

            default:
                break
            }

            let speedMultiplier: Double = {
                switch g.mode {
                case .frightened: return 0.58
                case .eaten:      return 1.85
                default:          return 1.0
                }
            }()
            let step = baseSpeed * speedMultiplier * dt

            let tileCol = Int(round(g.x))
            let tileRow = Int(round(g.y))
            let distToCenter = hypot(g.x - Double(tileCol), g.y - Double(tileRow))

            // If eaten ghost reached ghost house entrance, re-enter
            if g.mode == .eaten && hypot(g.x - houseExitX, g.y - houseExitY) < 0.35 {
                g.x = houseExitX
                g.y = houseExitY + 2.0
                g.mode = .inHouse
                g.releaseTimer = 1.2
                ghosts[i] = g
                continue
            }

            // Decide direction at tile centers
            if distToCenter <= max(step * 1.1, 0.12) && (g.lastDecisionTile.0 != tileCol || g.lastDecisionTile.1 != tileRow) {
                g.x = Double(tileCol)
                g.y = Double(tileRow)
                g.lastDecisionTile = (tileCol, tileRow)

                let allowDoor = (g.mode == .eaten)
                var validDirs: [Direction] = []
                for d in Direction.cardinal {
                    if d == g.dir.opposite { continue }
                    if isWalkableForGhost(col: tileCol + d.dx, row: tileRow + d.dy, allowDoor: allowDoor) {
                        validDirs.append(d)
                    }
                }
                if validDirs.isEmpty {
                    validDirs = [g.dir.opposite]
                }

                if g.mode == .frightened {
                    g.dir = validDirs.randomElement() ?? g.dir
                } else {
                    let target = targetTile(for: g)
                    var bestDir = validDirs[0]
                    var bestDist = Double.greatestFiniteMagnitude
                    for d in validDirs {
                        let nx = Double(tileCol + d.dx)
                        let ny = Double(tileRow + d.dy)
                        let dist = hypot(nx - Double(target.0), ny - Double(target.1))
                        if dist < bestDist {
                            bestDist = dist
                            bestDir = d
                        }
                    }
                    g.dir = bestDir
                }
            }

            g.x += Double(g.dir.dx) * step
            g.y += Double(g.dir.dy) * step

            // Tunnel wrap-around
            if g.x < -0.5 { g.x += Double(Self.cols); g.lastDecisionTile = (-1, -1) }
            if g.x >= Double(Self.cols) - 0.5 { g.x -= Double(Self.cols); g.lastDecisionTile = (-1, -1) }

            ghosts[i] = g
        }
    }

    private func targetTile(for ghost: Ghost) -> (Int, Int) {
        if ghost.mode == .eaten {
            return blinkyStart
        }
        if ghost.mode == .scatter {
            return ghost.personality.scatterTarget
        }
        let px = Int(round(pacX))
        let py = Int(round(pacY))
        switch ghost.personality {
        case .blinky:
            return (px, py)
        case .pinky:
            return (px + pacDir.dx * 4, py + pacDir.dy * 4)
        case .inky:
            let aheadX = px + pacDir.dx * 2
            let aheadY = py + pacDir.dy * 2
            let bx = Int(round(ghosts[0].x))
            let by = Int(round(ghosts[0].y))
            return (aheadX + (aheadX - bx), aheadY + (aheadY - by))
        case .clyde:
            let dist = hypot(ghost.x - pacX, ghost.y - pacY)
            return dist > 6.5 ? (px, py) : ghost.personality.scatterTarget
        }
    }

    private func checkCollisions() {
        for i in ghosts.indices {
            let g = ghosts[i]
            if g.mode == .inHouse || g.mode == .eaten { continue }
            if hypot(g.x - pacX, g.y - pacY) < 0.68 {
                if g.mode == .frightened {
                    ghosts[i].mode = .eaten
                    ghostCombo += 1
                    let pts = 200 * (1 << min(ghostCombo - 1, 3))
                    addScore(pts)
                    popups.append(ScorePopup(text: "+\(pts)", x: g.x, y: g.y, color: .cyan, timer: 1.0))
                } else {
                    state = .dying
                    stateTimer = 1.15
                    return
                }
            }
        }
    }
}

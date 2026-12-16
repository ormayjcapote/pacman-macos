import AppKit

struct LevelConfig {
    let number: Int
    let nameES: String
    let nameEN: String
    let wallColor: NSColor
    let ghostSpeed: Double      // tiles per second
    let pacmanSpeed: Double     // tiles per second
    let frightenedDuration: Double
    let fruitName: String
    let fruitPoints: Int
    let fruitColor: NSColor
    let grid: [String]

    var name: String { L10n.isSpanish ? nameES : nameEN }
}

// Legend for 19x21 grid:
// '#' = Wall
// '.' = Pellet
// 'o' = Power Pellet
// ' ' = Empty / Tunnel
// '-' = Ghost House Door
// 'P' = Pac-Man Start
// 'G' = Ghost House Interior (Blinky starts above door, others inside)
// 'B' = Blinky Start

enum Levels {
    static let all: [LevelConfig] = [
        // LEVEL 1: Classic Arcade
        LevelConfig(
            number: 1,
            nameES: "Clásico",
            nameEN: "Classic",
            wallColor: NSColor(calibratedRed: 0.13, green: 0.35, blue: 0.95, alpha: 1.0),
            ghostSpeed: 4.8,
            pacmanSpeed: 5.8,
            frightenedDuration: 8.0,
            fruitName: "Cereza",
            fruitPoints: 100,
            fruitColor: .systemRed,
            grid: [
                "###################",
                "#........#........#",
                "#o##.###.#.###.##o#",
                "#.................#",
                "#.##.#.#####.#.##.#",
                "#....#...#...#....#",
                "####.### # ###.####",
                "   #.#   B   #.#   ",
                "####.# ##-## #.####",
                "    .  #GGG#  .    ",
                "####.# ##### #.####",
                "   #.#       #.#   ",
                "####.# ##### #.####",
                "#........#........#",
                "#.##.###.#.###.##.#",
                "#o.#.....P.....#.o#",
                "##.#.#.#####.#.#.##",
                "#....#...#...#....#",
                "#.######.#.######.#",
                "#.................#",
                "###################"
            ]
        ),

        // LEVEL 2: Twin Corridors (Emerald)
        LevelConfig(
            number: 2,
            nameES: "Corredores",
            nameEN: "Corridors",
            wallColor: NSColor(calibratedRed: 0.10, green: 0.72, blue: 0.48, alpha: 1.0),
            ghostSpeed: 5.3,
            pacmanSpeed: 6.0,
            frightenedDuration: 6.5,
            fruitName: "Fresa",
            fruitPoints: 300,
            fruitColor: .systemPink,
            grid: [
                "###################",
                "#o.......#.......o#",
                "#.##.###.#.###.##.#",
                "#.##.....#.....##.#",
                "#....###.#.###....#",
                "####.#.......#.####",
                "#....#.#####.#....#",
                "#.##.#   B   #.##.#",
                "#.##.# ##-## #.##.#",
                "     . #GGG# .     ",
                "#.##.# ##### #.##.#",
                "#.##.#       #.##.#",
                "#....#.#####.#....#",
                "####.#...#...#.####",
                "#........#........#",
                "#.##.###.P.###.##.#",
                "#o.#...........#.o#",
                "##.#.####.####.#.##",
                "#....#.......#....#",
                "#.##...#####...##.#",
                "###################"
            ]
        ),

        // LEVEL 3: Neon Labyrinth (Purple)
        LevelConfig(
            number: 3,
            nameES: "Laberinto",
            nameEN: "Labyrinth",
            wallColor: NSColor(calibratedRed: 0.65, green: 0.22, blue: 0.92, alpha: 1.0),
            ghostSpeed: 5.7,
            pacmanSpeed: 6.1,
            frightenedDuration: 5.5,
            fruitName: "Naranja",
            fruitPoints: 500,
            fruitColor: .systemOrange,
            grid: [
                "###################",
                "#o...#.......#...o#",
                "#.##.#.#####.#.##.#",
                "#....#...#...#....#",
                "####.###.#.###.####",
                "#........#........#",
                "#.##.#### ####.##.#",
                "#....#   B   #....#",
                "####.# ##-## #.####",
                "    .  #GGG#  .    ",
                "####.# ##### #.####",
                "#....#       #....#",
                "#.##.####.####.##.#",
                "#........#........#",
                "####.###.#.###.####",
                "#....#...P...#....#",
                "#.##.#.#####.#.##.#",
                "#o.#.#.......#.#.o#",
                "#..#...#####...#..#",
                "#.................#",
                "###################"
            ]
        ),

        // LEVEL 4: Cyber Fortress (Amber/Gold)
        LevelConfig(
            number: 4,
            nameES: "Fortaleza",
            nameEN: "Fortress",
            wallColor: NSColor(calibratedRed: 0.92, green: 0.58, blue: 0.12, alpha: 1.0),
            ghostSpeed: 6.1,
            pacmanSpeed: 6.3,
            frightenedDuration: 4.5,
            fruitName: "Manzana",
            fruitPoints: 700,
            fruitColor: .systemGreen,
            grid: [
                "###################",
                "#........#........#",
                "#o######.#.######o#",
                "#.#......#......#.#",
                "#.#.####.#.####.#.#",
                "#...#.........#...#",
                "###.#.### ###.#.###",
                "  #.#    B    #.#  ",
                "###.#  ##-##  #.###",
                "    .  #GGG#  .    ",
                "###.#  #####  #.###",
                "  #.#         #.#  ",
                "###.#.#######.#.###",
                "#...#....#....#...#",
                "#.#.####.#.####.#.#",
                "#.#......P......#.#",
                "#o######.#.######o#",
                "#....#...#...#....#",
                "#.##.#.#####.#.##.#",
                "#.................#",
                "###################"
            ]
        ),

        // LEVEL 5: Final Citadel (Crimson)
        LevelConfig(
            number: 5,
            nameES: "Ciudadela",
            nameEN: "Citadel",
            wallColor: NSColor(calibratedRed: 0.90, green: 0.18, blue: 0.28, alpha: 1.0),
            ghostSpeed: 6.5,
            pacmanSpeed: 6.5,
            frightenedDuration: 3.5,
            fruitName: "Melón",
            fruitPoints: 1000,
            fruitColor: .systemTeal,
            grid: [
                "###################",
                "#o...#...#...#...o#",
                "#.##.#.#.#.#.#.##.#",
                "#......#...#......#",
                "#.####.#####.####.#",
                "#....#.......#....#",
                "####.#.## ##.#.####",
                "   #.#   B   #.#   ",
                "####.# ##-## #.####",
                "    .  #GGG#  .    ",
                "####.# ##### #.####",
                "   #.#       #.#   ",
                "####.#.#####.#.####",
                "#....#...#...#....#",
                "#.####.#.#.#.####.#",
                "#......#.P.#......#",
                "#.##.#.#.#.#.#.##.#",
                "#o...#...#...#...o#",
                "#.######.#.######.#",
                "#.................#",
                "###################"
            ]
        )
    ]
}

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
        ),

        // LEVEL 6: Glacier (Ice Cyan)
        LevelConfig(
            number: 6,
            nameES: "Glaciar",
            nameEN: "Glacier",
            wallColor: NSColor(calibratedRed: 0.14, green: 0.80, blue: 0.96, alpha: 1.0),
            ghostSpeed: 6.7,
            pacmanSpeed: 6.6,
            frightenedDuration: 3.3,
            fruitName: "Uvas",
            fruitPoints: 1200,
            fruitColor: .systemPurple,
            grid: [
                "###################",
                "#o.......#.......o#",
                "#.######.#.######.#",
                "#.#.............#.#",
                "#.#.###.###.###.#.#",
                "#...#...#.#...#...#",
                "###.#.#.   .#.#.###",
                "  #.#.#  B  #.#.#  ",
                "###.#. ##-## .#.###",
                "    .  #GGG#  .    ",
                "###.#. ##### .#.###",
                "  #.#.       .#.#  ",
                "###.#.#######.#.###",
                "#...#....#....#...#",
                "#.#.####.#.####.#.#",
                "#.#......P......#.#",
                "#o#.####.#.####.#o#",
                "#...#....#....#...#",
                "#.##.#.#####.#.##.#",
                "#.................#",
                "###################"
            ]
        ),

        // LEVEL 7: Neon Pink (Hot Magenta)
        LevelConfig(
            number: 7,
            nameES: "Neón Rosa",
            nameEN: "Neon Pink",
            wallColor: NSColor(calibratedRed: 0.96, green: 0.22, blue: 0.68, alpha: 1.0),
            ghostSpeed: 6.9,
            pacmanSpeed: 6.7,
            frightenedDuration: 3.0,
            fruitName: "Campana",
            fruitPoints: 1500,
            fruitColor: .systemYellow,
            grid: [
                "###################",
                "#o...#.......#...o#",
                "#.##.#.#####.#.##.#",
                "#.##.#.......#.##.#",
                "#....###.#.###....#",
                "####.....#.....####",
                "#....###   ###....#",
                "#.##.#   B   #.##.#",
                "#.##.# ##-## #.##.#",
                "    .  #GGG#  .    ",
                "#.##.# ##### #.##.#",
                "#.##.#       #.##.#",
                "#....###.#.###....#",
                "####.....#.....####",
                "#....###.#.###....#",
                "#.##.#...P...#.##.#",
                "#o.#.#.#####.#.#.o#",
                "##.#...........#.##",
                "#..#####.#.#####..#",
                "#........#........#",
                "###################"
            ]
        ),

        // LEVEL 8: Toxic (Electric Lime)
        LevelConfig(
            number: 8,
            nameES: "Tóxico",
            nameEN: "Toxic",
            wallColor: NSColor(calibratedRed: 0.52, green: 0.92, blue: 0.16, alpha: 1.0),
            ghostSpeed: 7.1,
            pacmanSpeed: 6.8,
            frightenedDuration: 2.8,
            fruitName: "Llave",
            fruitPoints: 2000,
            fruitColor: .systemTeal,
            grid: [
                "###################",
                "#........#........#",
                "#o##.###.#.###.##o#",
                "#....#.......#....#",
                "####.#.#####.#.####",
                "#....#...#...#....#",
                "#.##.###   ###.##.#",
                "#.##.#   B   #.##.#",
                "####.# ##-## #.####",
                "    .  #GGG#  .    ",
                "####.# ##### #.####",
                "#.##.#       #.##.#",
                "#.##.###.#.###.##.#",
                "#....#...#...#....#",
                "####.#.#####.#.####",
                "#....#...P...#....#",
                "#o##.###.#.###.##o#",
                "#........#........#",
                "#.######.#.######.#",
                "#.................#",
                "###################"
            ]
        ),

        // LEVEL 9: Volcano (Lava Orange-Red)
        LevelConfig(
            number: 9,
            nameES: "Volcán",
            nameEN: "Volcano",
            wallColor: NSColor(calibratedRed: 0.98, green: 0.36, blue: 0.12, alpha: 1.0),
            ghostSpeed: 7.3,
            pacmanSpeed: 6.9,
            frightenedDuration: 2.5,
            fruitName: "Rubí",
            fruitPoints: 2500,
            fruitColor: .systemRed,
            grid: [
                "###################",
                "#o.......#.......o#",
                "#.##.###.#.###.##.#",
                "#.##.#.......#.##.#",
                "#....#.#####.#....#",
                "#.##.#...#...#.##.#",
                "#.##.###   ###.##.#",
                "#....#   B   #....#",
                "####.# ##-## #.####",
                "    .  #GGG#  .    ",
                "####.# ##### #.####",
                "#....#       #....#",
                "#.##.#.#####.#.##.#",
                "#.##.#...#...#.##.#",
                "#....###.#.###....#",
                "#.##.....P.....##.#",
                "#o.#.#########.#.o#",
                "#..#.....#.....#..#",
                "#.##.###.#.###.##.#",
                "#........#........#",
                "###################"
            ]
        ),

        // LEVEL 10: Infinity (Royal Gold)
        LevelConfig(
            number: 10,
            nameES: "Infinito",
            nameEN: "Infinity",
            wallColor: NSColor(calibratedRed: 1.00, green: 0.80, blue: 0.16, alpha: 1.0),
            ghostSpeed: 7.5,
            pacmanSpeed: 7.0,
            frightenedDuration: 2.2,
            fruitName: "Corona",
            fruitPoints: 5000,
            fruitColor: .systemYellow,
            grid: [
                "###################",
                "#o...#...#...#...o#",
                "#.##.#.#.#.#.#.##.#",
                "#....#.#...#.#....#",
                "####.#.#####.#.####",
                "#....#.......#....#",
                "#.##.###   ###.##.#",
                "#....#   B   #....#",
                "####.# ##-## #.####",
                "    .  #GGG#  .    ",
                "####.# ##### #.####",
                "#....#       #....#",
                "#.##.###.#.###.##.#",
                "#....#...#...#....#",
                "####.#.#####.#.####",
                "#....#.#.P.#.#....#",
                "#.##.#.#.#.#.#.##.#",
                "#o...#...#...#...o#",
                "#.######.#.######.#",
                "#.................#",
                "###################"
            ]
        )
    ]
}

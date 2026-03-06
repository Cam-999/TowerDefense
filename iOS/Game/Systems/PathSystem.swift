import SpriteKit

enum PathSystem {
    // Waypoints snapped to exact 48pt cell centers (col*48+24, row*48+24)
    // so the 40pt-wide road fits entirely within each marked cell — no buffer needed.
    //
    //  Left column:  col 2  → x = 2*48+24 = 120
    //  Right column: col 6  → x = 6*48+24 = 312
    //  Rows (uniform 3-row spacing): 14, 11, 8, 5, 2
    //    row 14 → y = 696   row 11 → y = 552
    //    row  8 → y = 408   row  5 → y = 264   row 2 → y = 120
    static let waypoints: [CGPoint] = [
        CGPoint(x:   0, y: 696),   // entry off left,  row 14
        CGPoint(x: 312, y: 696),   // col 6, row 14
        CGPoint(x: 312, y: 552),   // col 6, row 11
        CGPoint(x: 120, y: 552),   // col 2, row 11
        CGPoint(x: 120, y: 408),   // col 2, row 8
        CGPoint(x: 312, y: 408),   // col 6, row 8
        CGPoint(x: 312, y: 264),   // col 6, row 5
        CGPoint(x: 120, y: 264),   // col 2, row 5
        CGPoint(x: 120, y: 120),   // col 2, row 2
        CGPoint(x: 390, y: 120),   // exit off right,  row 2
    ]

    /// Grid cells the path occupies. Because waypoints are cell-center aligned,
    /// the 40pt road fits within each cell — no perpendicular buffer required.
    static var pathCells: Set<GridCoord> = {
        var cells = Set<GridCoord>()
        let cellSize: CGFloat = 48

        for i in 0..<(waypoints.count - 1) {
            let a = waypoints[i]
            let b = waypoints[i + 1]
            let steps = Int(a.distance(to: b) / cellSize) + 2
            for s in 0...steps {
                let t = steps == 0 ? 0.0 : CGFloat(s) / CGFloat(steps)
                let pt = CGPoint(x: a.x + (b.x - a.x) * t,
                                 y: a.y + (b.y - a.y) * t)
                cells.insert(GridCoord(col: Int(pt.x / cellSize),
                                       row: Int(pt.y / cellSize)))
            }
        }
        return cells
    }()

    static func moveActions(speed: CGFloat) -> [SKAction] {
        var actions: [SKAction] = []
        for i in 0..<(waypoints.count - 1) {
            let dist     = waypoints[i].distance(to: waypoints[i + 1])
            let duration = TimeInterval(dist / speed)
            actions.append(.move(to: waypoints[i + 1], duration: duration))
        }
        return actions
    }
}

struct GridCoord: Hashable {
    let col: Int
    let row: Int
}

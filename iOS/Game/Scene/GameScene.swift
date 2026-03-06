import SpriteKit

final class GameScene: SKScene {
    // MARK: - State (set before didMove)
    let gameState: GameState
    let appState: AppState

    // MARK: - Systems
    private(set) var waveSystem: WaveSystem!

    // MARK: - Grid
    static let cols = 9
    static let rows = 18
    var grid: [[GridCell]] = []

    // MARK: - Node layers
    private let towerLayer      = SKNode()
    private let enemyLayer      = SKNode()
    private let projectileLayer = SKNode()

    var placedTowers: [TowerNode]           = []
    var activeProjectiles: [ProjectileNode] = []

    private var lastUpdateTime: TimeInterval?

    // Ghost placement preview
    private let ghostBase  = SKShapeNode(circleOfRadius: 16)
    private let ghostRange = SKShapeNode()
    private var ghostCell: GridCoord?

    // MARK: - Init

    init(gameState: GameState, appState: AppState) {
        self.gameState = gameState
        self.appState  = appState
        super.init(size: CGSize(width: 390, height: 844))
    }

    required init?(coder: NSCoder) { fatalError() }

    // MARK: - didMove

    override func didMove(to view: SKView) {
        backgroundColor = .tdBackground
        physicsWorld.gravity  = .zero
        physicsWorld.contactDelegate = self

        addChild(towerLayer)
        addChild(enemyLayer)
        addChild(projectileLayer)

        setupGrid()
        addChild(PathNode(waypoints: PathSystem.waypoints))

        waveSystem = WaveSystem(scene: self, gameState: gameState)
        waveSystem.onWaveComplete    = { [weak self] in self?.handleWaveComplete() }
        waveSystem.onEnemyReachedEnd = { [weak self] in self?.handleEnemyReachedEnd() }

        setupGhost()
    }

    private func setupGhost() {
        ghostBase.fillColor   = SKColor(white: 1, alpha: 0.18)
        ghostBase.strokeColor = SKColor(white: 1, alpha: 0.6)
        ghostBase.lineWidth   = 2
        ghostBase.isHidden    = true
        ghostBase.zPosition   = 50

        ghostRange.fillColor   = .clear
        ghostRange.strokeColor = SKColor(white: 1, alpha: 0.25)
        ghostRange.lineWidth   = 1
        ghostRange.isHidden    = true
        ghostRange.zPosition   = 49

        addChild(ghostRange)
        addChild(ghostBase)
    }

    // MARK: - Grid

    private func setupGrid() {
        grid = (0..<GameScene.rows).map { row in
            (0..<GameScene.cols).map { col in
                var cell = GridCell(column: col, row: row)
                if PathSystem.pathCells.contains(GridCoord(col: col, row: row)) {
                    cell.state = .path
                }
                return cell
            }
        }
    }

    // MARK: - Update

    override func update(_ currentTime: TimeInterval) {
        let dt = currentTime - (lastUpdateTime ?? currentTime)
        lastUpdateTime = currentTime

        // Move projectiles
        for proj in activeProjectiles { proj.update(deltaTime: dt) }
        activeProjectiles.removeAll { $0.parent == nil }

        // Fire towers
        let enemies = waveSystem?.activeEnemies ?? []
        for tower in placedTowers {
            guard tower.canFire(at: currentTime) else { continue }
            if let target = TargetingSystem.target(for: tower, enemies: enemies) {
                tower.aimAt(target: target)
                tower.didFire(at: currentTime)
                fireProjectile(from: tower, at: target, enemies: enemies)
            }
        }
    }

    private func fireProjectile(from tower: TowerNode, at target: EnemyNode, enemies: [EnemyNode]) {
        let ignoresArmor = tower.towerType.ignoresArmor || gameState.hasUpgrade("dmg4")
        let proj = ProjectileSystem.fire(
            from: tower,
            at: target,
            in: self,
            gameState: gameState,
            allEnemies: enemies
        ) { [weak self] enemy, damage in
            guard let self else { return }
            enemy.takeDamage(damage, ignoresArmor: ignoresArmor)
            if enemy.isDead {
                Task { @MainActor in
                    self.gameState.earnGold(enemy.enemyType.goldReward)
                }
            }
        }
        activeProjectiles.append(proj)
    }

    // MARK: - Wave events

    private func handleWaveComplete() {
        Task { @MainActor in
            gameState.waveInProgress = false
            gameState.applyInterest()
            if gameState.wave < 100 {
                gameState.shopIsOpen = true
            } else {
                // Won the game — treat as victory via game over screen
                appState.phase = .gameOver
            }
        }
    }

    private func handleEnemyReachedEnd() {
        Task { @MainActor in
            gameState.loseLife()
            if gameState.lives <= 0 {
                appState.phase = .gameOver
            }
        }
    }

    // MARK: - Tower placement (called from GameScene+Touches)

    // MARK: - Ghost preview

    func updateGhost(at scenePoint: CGPoint) {
        let cell = TowerPlacementSystem.cellFor(scenePoint: scenePoint)
        guard cell.row >= 0, cell.row < grid.count,
              cell.col >= 0, cell.col < grid[cell.row].count else {
            hideGhost(); return
        }

        let placeable = grid[cell.row][cell.col].isPlaceable
        let center    = TowerPlacementSystem.sceneCenterFor(cell: cell)
        let type      = gameState.selectedTowerType ?? .cannon
        let range     = type.range

        ghostBase.position   = center
        ghostBase.isHidden   = false
        ghostBase.fillColor  = placeable
            ? SKColor(red: 0.1, green: 0.8, blue: 0.3, alpha: 0.25)
            : SKColor(red: 0.9, green: 0.1, blue: 0.1, alpha: 0.25)
        ghostBase.strokeColor = placeable
            ? SKColor(red: 0.2, green: 1.0, blue: 0.4, alpha: 0.8)
            : SKColor(red: 1.0, green: 0.2, blue: 0.2, alpha: 0.8)

        ghostRange.path      = CGPath(ellipseIn: CGRect(
            x: center.x - range, y: center.y - range,
            width: range * 2,    height: range * 2), transform: nil)
        ghostRange.position  = .zero
        ghostRange.isHidden  = !placeable
        ghostRange.strokeColor = type.color.withAlphaComponent(0.3)

        ghostCell = placeable ? cell : nil
    }

    func hideGhost() {
        ghostBase.isHidden  = true
        ghostRange.isHidden = true
        ghostCell = nil
    }

    func placeTower(at scenePoint: CGPoint) {
        guard let type = gameState.selectedTowerType else { return }
        let cell = TowerPlacementSystem.cellFor(scenePoint: scenePoint)
        guard cell.row >= 0, cell.row < grid.count,
              cell.col >= 0, cell.col < grid[cell.row].count else { return }
        guard grid[cell.row][cell.col].isPlaceable else { return }

        // Mark occupied immediately so rapid taps can't double-place
        grid[cell.row][cell.col].state = .tower(type)

        Task { @MainActor in
            guard gameState.purchase(tower: type) else {
                grid[cell.row][cell.col].state = .empty  // revert if can't afford
                return
            }
            let center = TowerPlacementSystem.sceneCenterFor(cell: cell)
            let tower  = TowerNode(type: type, gameState: gameState)
            tower.position = center
            towerLayer.addChild(tower)
            placedTowers.append(tower)
        }
    }
}

import SpriteKit

enum ProjectileSystem {
    /// Fire a projectile from `tower` toward `target`.
    /// Returns the projectile node added to `scene`.
    @discardableResult
    static func fire(
        from tower: TowerNode,
        at target: EnemyNode,
        in scene: SKScene,
        gameState: GameState,
        allEnemies: [EnemyNode],
        onHit: @escaping (EnemyNode, CGFloat) -> Void
    ) -> ProjectileNode {
        let proj = ProjectileNode(towerType: tower.towerType, startPosition: tower.position, target: target)
        scene.addChild(proj)

        let baseDamage = tower.towerType.baseDamage * CGFloat(gameState.globalDamageMultiplier)
        let finalDamage = applyCrit(damage: baseDamage, gameState: gameState)

        // Missile: tracking movement
        if tower.towerType == .missile && gameState.hasUpgrade("sp3") {
            proj.trackingSpeed = 300
        }

        let towerType    = tower.towerType
        let effectiveRange = tower.effectiveRange
        let splashRadius = towerType.splashRadius * (gameState.hasUpgrade("sp4") ? 1.5 : 1.0)

        proj.onReachTarget = { [weak scene] hitPoint in
            guard let scene else { return }
            // AoE
            if splashRadius > 0 {
                let victims = TargetingSystem.allInRange(allEnemies, from: hitPoint, radius: splashRadius)
                for v in victims { onHit(v, finalDamage) }
            } else {
                onHit(target, finalDamage)
            }

            // Tesla chain
            if towerType == .tesla {
                let chainCount = gameState.hasUpgrade("sp2") ? 4 : towerType.chainCount
                let chained = TargetingSystem.allInRange(allEnemies, from: hitPoint, radius: effectiveRange)
                    .filter { $0 !== target }
                    .prefix(chainCount)
                for enemy in chained {
                    let chainDmg = finalDamage * 0.6
                    onHit(enemy, chainDmg)
                    drawChainLightning(from: hitPoint, to: enemy.position, in: scene)
                }
            }

            // Frost slow
            if towerType == .frost {
                let factor = gameState.hasUpgrade("sp1") ? 0.25 : towerType.slowFactor
                let duration = gameState.hasUpgrade("sp1") ? 3.0 : towerType.slowDuration
                if !target.enemyType.slowImmune {
                    target.applySlowEffect(factor: factor, duration: duration)
                }
            }

            proj.removeFromParent()
        }

        return proj
    }

    private static func applyCrit(damage: CGFloat, gameState: GameState) -> CGFloat {
        guard gameState.hasUpgrade("sp5") else { return damage }
        if Double.random(in: 0...1) < 0.15 { return damage * 3.0 }
        return damage
    }

    private static func drawChainLightning(from a: CGPoint, to b: CGPoint, in scene: SKScene) {
        let path = CGMutablePath()
        path.move(to: a)
        path.addLine(to: b)
        let line = SKShapeNode(path: path)
        line.strokeColor = .tdAccentPurple
        line.lineWidth = 2
        scene.addChild(line)
        line.run(.sequence([.wait(forDuration: 0.15), .removeFromParent()]))
    }
}

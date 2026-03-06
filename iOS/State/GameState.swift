import Foundation
import Combine

@MainActor
final class GameState: ObservableObject {
    @Published var wave: Int = 0
    @Published var gold: Int = 150
    @Published var lives: Int = 20
    @Published var score: Int = 0
    @Published var selectedTowerType: TowerType? = .cannon
    @Published var ownedUpgrades: Set<UpgradeID> = []
    @Published var shopIsOpen: Bool = false
    @Published var waveInProgress: Bool = false

    // Computed upgrade effects
    var globalDamageMultiplier: Double {
        var mult = 1.0
        for id in ownedUpgrades {
            if let def = UpgradeCatalog.all.first(where: { $0.id == id }) {
                if case .globalDamageBoost(let m) = def.effect { mult *= m }
                if case .overcharge(let m) = def.effect { mult *= m }
            }
        }
        if hasUpgrade("def4") && lives <= 3 { mult *= 2.0 }
        return mult
    }

    var globalFireRateMultiplier: Double {
        var mult = 1.0
        for id in ownedUpgrades {
            if let def = UpgradeCatalog.all.first(where: { $0.id == id }) {
                if case .fireRateBoost(let m) = def.effect { mult *= m }
            }
        }
        return mult
    }

    var globalRangeMultiplier: Double {
        var mult = 1.0
        for id in ownedUpgrades {
            if let def = UpgradeCatalog.all.first(where: { $0.id == id }) {
                if case .rangeBoost(let m) = def.effect { mult *= m }
            }
        }
        return mult
    }

    var goldBonusMultiplier: Double {
        var mult = 1.0
        for id in ownedUpgrades {
            if let def = UpgradeCatalog.all.first(where: { $0.id == id }) {
                if case .goldBonus(let m) = def.effect { mult *= m }
            }
        }
        return mult
    }

    var towerCostDiscount: Double {
        hasUpgrade("eco4") ? 0.85 : 1.0
    }

    func hasUpgrade(_ id: UpgradeID) -> Bool { ownedUpgrades.contains(id) }

    func effectiveCost(for type: TowerType) -> Int {
        Int(Double(type.cost) * towerCostDiscount)
    }

    func canAfford(_ type: TowerType) -> Bool {
        gold >= effectiveCost(for: type)
    }

    func purchase(tower type: TowerType) -> Bool {
        let cost = effectiveCost(for: type)
        guard gold >= cost else { return false }
        gold -= cost
        return true
    }

    func earnGold(_ base: Int) {
        let earned = Int(Double(base) * goldBonusMultiplier)
        gold += earned
        score += earned
    }

    func loseLife() {
        lives = max(0, lives - 1)
    }

    func applyInterest() {
        guard hasUpgrade("eco3") else { return }
        gold += Int(Double(gold) * 0.05)
    }

    func reset() {
        wave = 0
        gold = 150
        lives = 20
        score = 0
        selectedTowerType = .cannon
        ownedUpgrades = []
        shopIsOpen = false
        waveInProgress = false
    }
}

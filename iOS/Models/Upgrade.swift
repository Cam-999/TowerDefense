import Foundation

typealias UpgradeID = String

enum UpgradeCategory: String, CaseIterable, Identifiable {
    case damage   = "Damage"
    case fireRate = "Fire Rate"
    case range    = "Range"
    case economy  = "Economy"
    case defense  = "Defense"
    case special  = "Special"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .damage:   "bolt.fill"
        case .fireRate: "timer"
        case .range:    "scope"
        case .economy:  "dollarsign.circle.fill"
        case .defense:  "shield.fill"
        case .special:  "sparkles"
        }
    }
}

enum UpgradeEffect {
    case globalDamageBoost(multiplier: Double)
    case armorPierce
    case overcharge(multiplier: Double)
    case fireRateBoost(multiplier: Double)
    case turboTesla
    case rangeBoost(multiplier: Double)
    case goldBonus(multiplier: Double)
    case interest(rate: Double)
    case bargainBin(discount: Double)
    case salvage(refundRate: Double)
    case extraLives(count: Int)
    case shieldGenerator
    case lastStand
    case cryoBurst
    case chainLightningII
    case seekerMissiles
    case splashMaster(radiusBonus: Double)
    case critHit(chance: Double, multiplier: Double)
    case deathNova
}

struct UpgradeDefinition: Identifiable {
    let id: UpgradeID
    let name: String
    let description: String
    let category: UpgradeCategory
    let cost: Int
    let effect: UpgradeEffect
    let icon: String
    var requires: UpgradeID? = nil
}

enum UpgradeCatalog {
    static let all: [UpgradeDefinition] = damage + fireRate + range + economy + defense + special

    // MARK: Damage (6)
    static let damage: [UpgradeDefinition] = [
        .init(id: "dmg1", name: "Sharpened Tips",    description: "+15% global damage",         category: .damage,   cost: 80,  effect: .globalDamageBoost(multiplier: 1.15), icon: "bolt.fill"),
        .init(id: "dmg2", name: "Steel Core",        description: "+20% global damage",         category: .damage,   cost: 120, effect: .globalDamageBoost(multiplier: 1.20), icon: "wrench.and.screwdriver.fill", requires: "dmg1"),
        .init(id: "dmg3", name: "Titanium Alloy",    description: "+25% global damage",         category: .damage,   cost: 180, effect: .globalDamageBoost(multiplier: 1.25), icon: "wrench.fill", requires: "dmg2"),
        .init(id: "dmg4", name: "Armor Pierce",      description: "All towers ignore armor",    category: .damage,   cost: 200, effect: .armorPierce,                         icon: "shield.slash.fill"),
        .init(id: "dmg5", name: "Overcharge I",      description: "+30% damage, -10% rate",    category: .damage,   cost: 150, effect: .overcharge(multiplier: 1.30),         icon: "exclamationmark.triangle.fill"),
        .init(id: "dmg6", name: "Overcharge II",     description: "+50% damage, -15% rate",    category: .damage,   cost: 250, effect: .overcharge(multiplier: 1.50),         icon: "exclamationmark.2", requires: "dmg5"),
    ]

    // MARK: Fire Rate (4)
    static let fireRate: [UpgradeDefinition] = [
        .init(id: "fr1",  name: "Quick Loader",      description: "+20% fire rate",             category: .fireRate, cost: 100, effect: .fireRateBoost(multiplier: 1.20), icon: "bolt.fill"),
        .init(id: "fr2",  name: "Rapid Reload",      description: "+20% fire rate",             category: .fireRate, cost: 150, effect: .fireRateBoost(multiplier: 1.20), icon: "bolt.circle.fill", requires: "fr1"),
        .init(id: "fr3",  name: "Turbo Tesla",       description: "Tesla fires 2x faster",      category: .fireRate, cost: 160, effect: .turboTesla,                    icon: "bolt.badge.clock.fill"),
        .init(id: "fr4",  name: "Hair Trigger",      description: "+25% fire rate",             category: .fireRate, cost: 200, effect: .fireRateBoost(multiplier: 1.25), icon: "bolt.horizontal.fill", requires: "fr2"),
    ]

    // MARK: Range (3)
    static let range: [UpgradeDefinition] = [
        .init(id: "rng1", name: "Extended Barrel",   description: "+20% range",                 category: .range,    cost: 90,  effect: .rangeBoost(multiplier: 1.20), icon: "scope"),
        .init(id: "rng2", name: "Long Barrel",       description: "+20% range",                 category: .range,    cost: 140, effect: .rangeBoost(multiplier: 1.20), icon: "binoculars.fill", requires: "rng1"),
        .init(id: "rng3", name: "Satellite Link",    description: "+30% range all towers",      category: .range,    cost: 220, effect: .rangeBoost(multiplier: 1.30), icon: "antenna.radiowaves.left.and.right", requires: "rng2"),
    ]

    // MARK: Economy (5)
    static let economy: [UpgradeDefinition] = [
        .init(id: "eco1", name: "Gold Fever",        description: "+25% gold from kills",       category: .economy,  cost: 100, effect: .goldBonus(multiplier: 1.25), icon: "dollarsign.circle.fill"),
        .init(id: "eco2", name: "Gold Rush",         description: "+25% gold from kills",       category: .economy,  cost: 150, effect: .goldBonus(multiplier: 1.25), icon: "banknote.fill", requires: "eco1"),
        .init(id: "eco3", name: "Interest",          description: "+5% gold each wave start",   category: .economy,  cost: 200, effect: .interest(rate: 0.05),        icon: "chart.line.uptrend.xyaxis"),
        .init(id: "eco4", name: "Bargain Bin",       description: "Towers cost 15% less",       category: .economy,  cost: 120, effect: .bargainBin(discount: 0.15),  icon: "tag.fill"),
        .init(id: "eco5", name: "Salvage",           description: "Sell towers for 75%",        category: .economy,  cost: 80,  effect: .salvage(refundRate: 0.75),   icon: "arrow.3.trianglepath"),
    ]

    // MARK: Defense (4)
    static let defense: [UpgradeDefinition] = [
        .init(id: "def1", name: "Extra Lives",       description: "+3 lives",                   category: .defense,  cost: 150, effect: .extraLives(count: 3), icon: "heart.fill"),
        .init(id: "def2", name: "More Lives",        description: "+3 lives",                   category: .defense,  cost: 200, effect: .extraLives(count: 3), icon: "heart.circle.fill", requires: "def1"),
        .init(id: "def3", name: "Shield Generator",  description: "Block 1 leak per wave",      category: .defense,  cost: 250, effect: .shieldGenerator,     icon: "shield.fill"),
        .init(id: "def4", name: "Last Stand",        description: "Double dmg below 3 lives",   category: .defense,  cost: 300, effect: .lastStand,            icon: "figure.stand"),
    ]

    // MARK: Special (6)
    static let special: [UpgradeDefinition] = [
        .init(id: "sp1",  name: "Cryo Burst",        description: "Frost slows 75% for 3s",     category: .special,  cost: 180, effect: .cryoBurst,                                icon: "snowflake"),
        .init(id: "sp2",  name: "Chain Lightning II", description: "Tesla chains to 4 enemies",  category: .special,  cost: 220, effect: .chainLightningII,                         icon: "cloud.bolt.fill"),
        .init(id: "sp3",  name: "Seeker Missiles",   description: "Missiles track faster",       category: .special,  cost: 200, effect: .seekerMissiles,                           icon: "paperplane.fill"),
        .init(id: "sp4",  name: "Splash Master",     description: "+50% AoE radius",             category: .special,  cost: 180, effect: .splashMaster(radiusBonus: 0.50),           icon: "burst.fill"),
        .init(id: "sp5",  name: "Crit Hit",          description: "15% chance for 3x damage",   category: .special,  cost: 250, effect: .critHit(chance: 0.15, multiplier: 3.0),    icon: "die.face.5.fill"),
        .init(id: "sp6",  name: "Death Nova",        description: "Enemies explode on death",    category: .special,  cost: 300, effect: .deathNova,                                icon: "sparkles"),
    ]
}

import SpriteKit

extension GameScene {
    func startWave(_ waveNumber: Int) {
        guard waveNumber >= 1, waveNumber <= 100 else { return }
        let config = WaveData.all[waveNumber - 1]
        Task { @MainActor in
            gameState.wave = waveNumber
            gameState.waveInProgress = true
            gameState.gold += config.goldBonus
        }
        waveSystem.beginWave(config)
    }
}

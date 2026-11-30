//
//  SoundPlayer.swift
//  MotoRuta
//
//  Reproduce los efectos de sonido (basado en el SoundPlayer de
//  Space Invaders).
//

import Foundation
import AVFoundation

final class SoundPlayer {
    static let shared = SoundPlayer()

    enum Efecto: String {
        case motor     // al arrancar el inclinómetro
        case claxon    // al tocar la moto en la pantalla principal
        case alerta    // al pasar el límite seguro de inclinación
    }

    private var players: [Efecto: AVAudioPlayer] = [:]

    private init() {
        try? AVAudioSession.sharedInstance().setCategory(.ambient)
    }

    func play(_ efecto: Efecto) {
        if players[efecto] == nil {
            players[efecto] = cargar(efecto.rawValue, ext: "wav")
        }
        guard let player = players[efecto] else { return }
        player.stop()
        player.currentTime = 0
        player.play()
    }

    func stop() {
        players.values.forEach { $0.stop() }
    }

    private func cargar(_ nombre: String, ext: String) -> AVAudioPlayer? {
        guard let url = Bundle.main.url(forResource: nombre, withExtension: ext),
              let player = try? AVAudioPlayer(contentsOf: url) else {
            print("No se encontró \(nombre).\(ext) en la app")
            return nil
        }
        player.volume = 0.8
        player.prepareToPlay()
        return player
    }
}

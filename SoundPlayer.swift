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
        do {
            // .playback suena aunque el iPhone esté en modo silencio
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Error al configurar el audio: \(error.localizedDescription)")
        }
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
        guard let url = Bundle.main.url(forResource: nombre, withExtension: ext) else {
            print("No se encontró \(nombre).\(ext) en la app")
            return nil
        }
        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.volume = 1.0
            player.prepareToPlay()
            return player
        } catch {
            print("No se pudo cargar \(nombre).\(ext): \(error.localizedDescription)")
            return nil
        }
    }
}

//
//  InclinometroModel.swift
//  MotoRuta
//
//  Lee el sensor de movimiento (CoreMotion) para calcular cuántos
//  grados se inclina la moto en las curvas. El teléfono va montado
//  en vertical sobre el manubrio.
//

import Foundation
import Combine
import CoreMotion

@MainActor
final class InclinometroModel: ObservableObject {
    @Published var angulo: Double = 0          // + derecha, - izquierda
    @Published var maxIzquierda: Double = 0
    @Published var maxDerecha: Double = 0
    @Published var sensorDisponible = false

    /// A partir de este ángulo se avisa con un sonido de alerta.
    let limiteSeguro: Double = 45

    private let motion = CMMotionManager()
    private var activo = false
    private var desfase: Double = 0            // se ajusta al calibrar

    var maximo: Double { max(maxIzquierda, maxDerecha) }
    var enZonaPeligro: Bool { abs(angulo) >= limiteSeguro }

    func iniciar() {
        activo = true
        sensorDisponible = motion.isDeviceMotionAvailable
        if sensorDisponible && !motion.isDeviceMotionActive {
            motion.deviceMotionUpdateInterval = 1.0 / 30.0
            motion.startDeviceMotionUpdates()
        }
    }

    func detener() {
        activo = false
        motion.stopDeviceMotionUpdates()
    }

    // Se llama 30 veces por segundo desde la vista (igual que tick()
    // en Space Invaders).
    func tick() {
        guard activo, sensorDisponible, let crudo = anguloCrudo() else { return }
        // Filtro paso bajo: suaviza las vibraciones del motor.
        let nuevo = angulo * 0.8 + (crudo - desfase) * 0.2
        actualizar(nuevo)
    }

    /// En el simulador (Appetize) no hay sensor: el ángulo se simula
    /// arrastrando la moto con el dedo.
    func simular(_ grados: Double) {
        guard !sensorDisponible else { return }
        actualizar(grados)
    }

    /// Toma la posición actual como "moto derecha" (0°).
    func calibrar() {
        guard let crudo = anguloCrudo() else { return }
        desfase = crudo
        angulo = 0
    }

    func reiniciarMaximos() {
        maxIzquierda = 0
        maxDerecha = 0
    }

    private func anguloCrudo() -> Double? {
        guard let g = motion.deviceMotion?.gravity else { return nil }
        // Con el teléfono vertical, la gravedad apunta hacia -y.
        // Al inclinarse, aparece una componente en x.
        return atan2(g.x, -g.y) * 180 / .pi
    }

    private func actualizar(_ valor: Double) {
        angulo = min(70, max(-70, valor))
        if angulo < 0 {
            maxIzquierda = max(maxIzquierda, -angulo)
        } else {
            maxDerecha = max(maxDerecha, angulo)
        }
    }
}

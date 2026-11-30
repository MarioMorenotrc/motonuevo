//
//  InclinometroView.swift
//  MotoRuta
//
//  Pantalla del sensor: muestra la inclinación en tiempo real y
//  permite guardar la rodada con el ángulo máximo alcanzado.
//

import SwiftUI
import Combine

@MainActor
struct InclinometroView: View {
    @StateObject private var modelo = InclinometroModel()
    @Environment(\.scenePhase) private var fase
    @State private var mostrarFormulario = false
    private let reloj = Timer.publish(every: 1.0 / 30.0, on: .main, in: .common).autoconnect()

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text("\(Int(abs(modelo.angulo).rounded()))°")
                    .font(.system(size: 64, weight: .bold, design: .rounded))
                    .foregroundStyle(modelo.enZonaPeligro ? .red : .primary)
                Text(textoLado)
                    .font(.headline)
                    .foregroundStyle(modelo.enZonaPeligro ? .red : .secondary)

                ZStack(alignment: .bottom) {
                    Image("carretera")
                        .resizable()
                        .scaledToFill()
                    Image("moto_frente")
                        .resizable()
                        .scaledToFit()
                        .frame(height: 200)
                        .rotationEffect(.degrees(modelo.angulo), anchor: .bottom)
                        .padding(.bottom, 10)
                }
                .frame(height: 280)
                .frame(maxWidth: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .contentShape(Rectangle())
                // Gesto DOBLE TAP: reinicia los máximos
                .onTapGesture(count: 2) { modelo.reiniciarMaximos() }
                // Gesto DRAG: simula la inclinación si no hay sensor
                .gesture(
                    DragGesture()
                        .onChanged { valor in modelo.simular(Double(valor.translation.width) / 3) }
                        .onEnded { _ in withAnimation { modelo.simular(0) } }
                )

                HStack(spacing: 12) {
                    TarjetaDato(titulo: "Máx. izquierda", valor: "\(Int(modelo.maxIzquierda))°", icono: "arrow.left")
                    TarjetaDato(titulo: "Máx. derecha", valor: "\(Int(modelo.maxDerecha))°", icono: "arrow.right")
                }

                Text(modelo.sensorDisponible
                     ? "Monta el iPhone vertical en el manubrio y presiona Calibrar con la moto derecha. Doble toque para reiniciar los máximos."
                     : "Este dispositivo no tiene sensor de movimiento (por ejemplo, el simulador). Arrastra la moto a los lados para simular. Doble toque para reiniciar.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                HStack {
                    Button("Calibrar") { modelo.calibrar() }
                        .disabled(!modelo.sensorDisponible)
                    Button("Reiniciar máximos") { modelo.reiniciarMaximos() }
                }
                .buttonStyle(.bordered)

                Button {
                    mostrarFormulario = true
                } label: {
                    Label("Guardar rodada", systemImage: "square.and.arrow.down")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }
            .padding()
        }
        .navigationTitle("Inclinómetro")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if fase == .active {
                modelo.iniciar()
                SoundPlayer.shared.play(.motor)
            }
        }
        .onDisappear { modelo.detener() }
        .onChange(of: fase) { _, nuevaFase in
            if nuevaFase == .active { modelo.iniciar() } else { modelo.detener() }
        }
        .onReceive(reloj) { _ in modelo.tick() }
        .onChange(of: modelo.enZonaPeligro) { _, peligro in
            if peligro { SoundPlayer.shared.play(.alerta) }
        }
        .sheet(isPresented: $mostrarFormulario) {
            NavigationStack {
                FormularioRodadaView(inclinacionInicial: modelo.maximo)
            }
        }
    }

    private var textoLado: String {
        if modelo.enZonaPeligro { return "¡Inclinación peligrosa!" }
        if abs(modelo.angulo) < 2 { return "Moto derecha" }
        return modelo.angulo < 0 ? "Inclinado a la izquierda" : "Inclinado a la derecha"
    }
}

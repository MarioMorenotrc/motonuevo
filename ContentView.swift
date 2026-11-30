//
//  ContentView.swift
//  MotoRuta
//
//  Pantalla principal: resumen de las rodadas y menú de navegación.
//

import SwiftUI
import SwiftData

@MainActor
struct ContentView: View {
    @Query private var rodadas: [Rodada]
    @State private var escalaMoto: CGFloat = 1

    private var totalKm: Double { rodadas.reduce(0) { $0 + $1.kilometros } }
    private var record: Double { rodadas.map(\.inclinacionMax).max() ?? 0 }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Gesto TAP: toca la moto para sonar el claxon
                    Image("moto_lado")
                        .resizable()
                        .scaledToFit()
                        .frame(height: 150)
                        .scaleEffect(escalaMoto)
                        .onTapGesture { tocarClaxon() }
                    Text("Toca la moto para sonar el claxon")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    HStack(spacing: 12) {
                        TarjetaDato(titulo: "Rodadas", valor: "\(rodadas.count)", icono: "list.bullet")
                        TarjetaDato(titulo: "Kilómetros", valor: String(format: "%.0f", totalKm), icono: "map.fill")
                        TarjetaDato(titulo: "Récord", valor: "\(Int(record))°", icono: "rosette")
                    }

                    NavigationLink {
                        InclinometroView()
                    } label: {
                        BotonMenu(titulo: "Inclinómetro",
                                  subtitulo: "Mide cuánto te inclinas en las curvas",
                                  icono: "speedometer", color: .orange)
                    }

                    NavigationLink {
                        RodadasListView()
                    } label: {
                        BotonMenu(titulo: "Mis rodadas",
                                  subtitulo: "Consulta, edita o elimina tus registros",
                                  icono: "list.bullet.rectangle", color: .blue)
                    }

                    NavigationLink {
                        FormularioRodadaView()
                    } label: {
                        BotonMenu(titulo: "Nueva rodada",
                                  subtitulo: "Registra una rodada con foto",
                                  icono: "plus.circle.fill", color: .green)
                    }
                }
                .padding()
            }
            .navigationTitle("MotoRuta")
        }
        .tint(.orange)
    }

    private func tocarClaxon() {
        SoundPlayer.shared.play(.claxon)
        withAnimation(.spring(response: 0.2, dampingFraction: 0.4)) { escalaMoto = 1.15 }
        withAnimation(.spring().delay(0.2)) { escalaMoto = 1 }
    }
}

struct TarjetaDato: View {
    let titulo: String
    let valor: String
    let icono: String

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icono).foregroundStyle(.orange)
            Text(valor).font(.title2.bold())
            Text(titulo).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
    }
}

struct BotonMenu: View {
    let titulo: String
    let subtitulo: String
    let icono: String
    let color: Color

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icono)
                .font(.title)
                .foregroundStyle(.white)
                .frame(width: 54, height: 54)
                .background(color, in: RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 2) {
                Text(titulo).font(.headline).foregroundStyle(.primary)
                Text(subtitulo).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right").foregroundStyle(.secondary)
        }
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}

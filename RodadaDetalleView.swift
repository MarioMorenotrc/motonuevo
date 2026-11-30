//
//  RodadaDetalleView.swift
//  MotoRuta
//
//  Detalle de una rodada: foto (con zoom por pellizco), datos,
//  botones para editar y eliminar.
//

import SwiftUI
import SwiftData

@MainActor
struct RodadaDetalleView: View {
    @Environment(\.modelContext) private var contexto
    @Environment(\.dismiss) private var cerrar
    let rodada: Rodada

    @State private var editando = false
    @State private var confirmarBorrado = false
    @State private var zoom: CGFloat = 1

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let datos = rodada.foto, let imagen = UIImage(data: datos) {
                    Image(uiImage: imagen)
                        .resizable()
                        .scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .scaleEffect(zoom)
                        // Gesto PELLIZCO: hacer zoom a la foto
                        .gesture(
                            MagnifyGesture()
                                .onChanged { valor in zoom = min(max(valor.magnification, 1), 4) }
                                .onEnded { _ in withAnimation(.spring()) { zoom = 1 } }
                        )
                        .zIndex(1)
                    Text("Pellizca la foto para hacer zoom")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Image("moto_lado")
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity)
                        .frame(height: 140)
                }

                Text(rodada.titulo).font(.title.bold())

                HStack(spacing: 24) {
                    Gauge(value: min(rodada.inclinacionMax, 70), in: 0...70) {
                        Text("Incl.")
                    } currentValueLabel: {
                        Text("\(Int(rodada.inclinacionMax))°")
                    }
                    .gaugeStyle(.accessoryCircular)
                    .tint(rodada.inclinacionMax >= 45 ? .red : .orange)

                    VStack(alignment: .leading, spacing: 6) {
                        Label(rodada.fecha.formatted(date: .long, time: .omitted), systemImage: "calendar")
                        Label(String(format: "%.1f km", rodada.kilometros), systemImage: "map")
                        Label("Inclinación máx. \(Int(rodada.inclinacionMax))°", systemImage: "speedometer")
                    }
                }

                if !rodada.notas.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Notas").font(.headline)
                        Text(rodada.notas)
                    }
                }

                Button(role: .destructive) {
                    confirmarBorrado = true
                } label: {
                    Label("Eliminar rodada", systemImage: "trash")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .padding(.top)
            }
            .padding()
        }
        .navigationTitle("Detalle")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Editar") { editando = true }
            }
        }
        .sheet(isPresented: $editando) {
            NavigationStack {
                FormularioRodadaView(rodada: rodada)
            }
        }
        .confirmationDialog("¿Eliminar esta rodada?", isPresented: $confirmarBorrado, titleVisibility: .visible) {
            Button("Eliminar", role: .destructive) { eliminar() }
            Button("Cancelar", role: .cancel) { }
        } message: {
            Text("Esta acción no se puede deshacer.")
        }
    }

    private func eliminar() {
        // Primero se cierra la pantalla y luego se borra el registro,
        // para que la vista no intente mostrar un objeto ya eliminado.
        let registro = rodada
        let ctx = contexto
        cerrar()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            ctx.delete(registro)
            try? ctx.save()
        }
    }
}

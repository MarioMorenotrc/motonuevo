//
//  RodadasListView.swift
//  MotoRuta
//
//  Lista de rodadas guardadas. Desliza una fila (swipe) para borrarla.
//

import SwiftUI
import SwiftData

@MainActor
struct RodadasListView: View {
    @Environment(\.modelContext) private var contexto
    @Query(sort: \Rodada.fecha, order: .reverse) private var rodadas: [Rodada]
    @State private var busqueda = ""

    private var filtradas: [Rodada] {
        if busqueda.isEmpty { return rodadas }
        return rodadas.filter { $0.titulo.localizedCaseInsensitiveContains(busqueda) }
    }

    var body: some View {
        List {
            ForEach(filtradas) { rodada in
                NavigationLink {
                    RodadaDetalleView(rodada: rodada)
                } label: {
                    FilaRodada(rodada: rodada)
                }
            }
            // Gesto SWIPE: deslizar a la izquierda para eliminar
            .onDelete(perform: borrar)
        }
        .overlay {
            if rodadas.isEmpty {
                ContentUnavailableView("Sin rodadas",
                                       systemImage: "map",
                                       description: Text("Guarda tu primera rodada desde el inclinómetro o con el botón +."))
            }
        }
        .searchable(text: $busqueda, prompt: "Buscar rodada")
        .navigationTitle("Mis rodadas")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    FormularioRodadaView()
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
    }

    private func borrar(_ indices: IndexSet) {
        let aBorrar = indices.map { filtradas[$0] }
        for rodada in aBorrar {
            contexto.delete(rodada)
        }
        try? contexto.save()
    }
}

struct FilaRodada: View {
    let rodada: Rodada

    var body: some View {
        HStack(spacing: 12) {
            Group {
                if let datos = rodada.foto, let imagen = UIImage(data: datos) {
                    Image(uiImage: imagen).resizable().scaledToFill()
                } else {
                    Image("moto_lado").resizable().scaledToFit().padding(6)
                }
            }
            .frame(width: 60, height: 60)
            .background(Color.orange.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 3) {
                Text(rodada.titulo).font(.headline)
                Text(rodada.fecha.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(String(format: "%.1f km · %d°", rodada.kilometros, Int(rodada.inclinacionMax)))
                    .font(.caption)
            }
        }
    }
}

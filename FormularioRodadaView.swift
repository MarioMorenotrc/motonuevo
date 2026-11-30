//
//  FormularioRodadaView.swift
//  MotoRuta
//
//  Formulario para registrar una rodada nueva o editar una existente.
//  Incluye validaciones y selección de foto desde la galería.
//

import SwiftUI
import SwiftData
import PhotosUI

@MainActor
struct FormularioRodadaView: View {
    @Environment(\.modelContext) private var contexto
    @Environment(\.dismiss) private var cerrar

    private let rodada: Rodada?   // nil = rodada nueva

    @State private var titulo: String
    @State private var fecha: Date
    @State private var kmTexto: String
    @State private var inclinacion: Double
    @State private var notas: String
    @State private var fotoData: Data?
    @State private var fotoSeleccionada: PhotosPickerItem?
    @State private var mensajeError: String?

    init(rodada: Rodada? = nil, inclinacionInicial: Double = 0) {
        self.rodada = rodada
        _titulo = State(initialValue: rodada?.titulo ?? "")
        _fecha = State(initialValue: rodada?.fecha ?? .now)
        if let rodada {
            _kmTexto = State(initialValue: String(format: "%.1f", rodada.kilometros))
        } else {
            _kmTexto = State(initialValue: "")
        }
        _inclinacion = State(initialValue: rodada?.inclinacionMax ?? inclinacionInicial.rounded())
        _notas = State(initialValue: rodada?.notas ?? "")
        _fotoData = State(initialValue: rodada?.foto)
    }

    var body: some View {
        Form {
            Section("Foto de la rodada") {
                if let fotoData, let imagen = UIImage(data: fotoData) {
                    Image(uiImage: imagen)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 200)
                        .frame(maxWidth: .infinity)
                        .clipped()
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                PhotosPicker(selection: $fotoSeleccionada, matching: .images) {
                    Label(fotoData == nil ? "Elegir de la galería" : "Cambiar foto",
                          systemImage: "photo.on.rectangle")
                }
                if fotoData != nil {
                    Button("Quitar foto", role: .destructive) {
                        fotoData = nil
                        fotoSeleccionada = nil
                    }
                }
            }

            Section("Datos") {
                TextField("Nombre (ej. Ruta a Valle de Bravo)", text: $titulo)
                DatePicker("Fecha", selection: $fecha, in: ...Date.now, displayedComponents: .date)
                TextField("Kilómetros recorridos", text: $kmTexto)
                    .keyboardType(.decimalPad)
                VStack(alignment: .leading) {
                    Text("Inclinación máxima: \(Int(inclinacion))°")
                    Slider(value: $inclinacion, in: 0...70, step: 1)
                }
            }

            Section("Notas") {
                TextField("Clima, acompañantes, estado del camino…", text: $notas, axis: .vertical)
                    .lineLimit(3...6)
            }

            if let mensajeError {
                Section {
                    Label(mensajeError, systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(.red)
                }
            }
        }
        .navigationTitle(rodada == nil ? "Nueva rodada" : "Editar rodada")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancelar") { cerrar() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Guardar") { guardar() }
            }
        }
        .onChange(of: fotoSeleccionada) { _, nuevo in
            Task { await cargarFoto(nuevo) }
        }
    }

    // MARK: - Validación y guardado

    private var kilometros: Double? {
        let limpio = kmTexto
            .trimmingCharacters(in: .whitespaces)
            .replacingOccurrences(of: ",", with: ".")
        return Double(limpio)
    }

    private func validar() -> String? {
        let nombre = titulo.trimmingCharacters(in: .whitespacesAndNewlines)
        if nombre.isEmpty { return "Escribe un nombre para la rodada." }
        if nombre.count > 40 { return "El nombre debe tener máximo 40 caracteres." }
        guard let km = kilometros else { return "Los kilómetros deben ser un número (ej. 85.5)." }
        if km <= 0 { return "Los kilómetros deben ser mayores a 0." }
        if km > 2000 { return "Revisa los kilómetros: el máximo por rodada es 2000." }
        if fecha > .now { return "La fecha no puede ser futura." }
        return nil
    }

    private func guardar() {
        if let error = validar() {
            mensajeError = error
            return
        }
        guard let km = kilometros else { return }
        let nombre = titulo.trimmingCharacters(in: .whitespacesAndNewlines)
        let notasLimpias = notas.trimmingCharacters(in: .whitespacesAndNewlines)

        if let rodada {
            rodada.titulo = nombre
            rodada.fecha = fecha
            rodada.kilometros = km
            rodada.inclinacionMax = inclinacion
            rodada.notas = notasLimpias
            rodada.foto = fotoData
        } else {
            let nueva = Rodada(titulo: nombre, fecha: fecha, kilometros: km,
                               inclinacionMax: inclinacion, notas: notasLimpias, foto: fotoData)
            contexto.insert(nueva)
        }

        do {
            try contexto.save()
            cerrar()
        } catch {
            mensajeError = "No se pudo guardar: \(error.localizedDescription)"
        }
    }

    private func cargarFoto(_ item: PhotosPickerItem?) async {
        guard let item else { return }
        if let datos = try? await item.loadTransferable(type: Data.self),
           let imagen = UIImage(data: datos) {
            // Se comprime a JPEG para ocupar menos espacio.
            fotoData = imagen.jpegData(compressionQuality: 0.7)
            mensajeError = nil
        } else {
            mensajeError = "No se pudo cargar la foto seleccionada."
        }
    }
}

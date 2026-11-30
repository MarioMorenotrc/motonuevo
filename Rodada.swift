//
//  Rodada.swift
//  MotoRuta
//
//  Modelo de datos (SwiftData). Cada rodada es un registro que se
//  guarda en el iPhone y sigue ahí aunque se cierre la app.
//

import Foundation
import SwiftData

@Model
final class Rodada {
    var titulo: String
    var fecha: Date
    var kilometros: Double
    var inclinacionMax: Double   // grados medidos con el inclinómetro
    var notas: String
    // La foto se guarda como Data; externalStorage evita que la base
    // de datos crezca demasiado con imágenes grandes.
    @Attribute(.externalStorage) var foto: Data?

    init(titulo: String,
         fecha: Date = .now,
         kilometros: Double,
         inclinacionMax: Double,
         notas: String = "",
         foto: Data? = nil) {
        self.titulo = titulo
        self.fecha = fecha
        self.kilometros = kilometros
        self.inclinacionMax = inclinacionMax
        self.notas = notas
        self.foto = foto
    }
}

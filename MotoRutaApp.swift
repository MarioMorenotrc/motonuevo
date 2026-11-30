//
//  MotoRutaApp.swift
//  MotoRuta
//
//  Punto de entrada de la app. Crea el contenedor de SwiftData
//  para que las rodadas se guarden en el dispositivo.
//

import SwiftUI
import SwiftData

@main
struct MotoRutaApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: Rodada.self)
    }
}

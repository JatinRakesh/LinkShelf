//
//  main.swift
//  MyApp
//
//  Created by Jatin Rakesh on 26/6/26.
//

import SwiftUI
import Foundation

#if canImport(KeyboardShortcuts)
import KeyboardShortcuts

extension KeyboardShortcuts.Name {
    static let openLinkShelf = Self("openLinkShelf")
}
#endif

@main
struct LinkShelfApp: App {
    var body: some Scene {
        Window("LinkShelf", id: "main") {
            ContentView()
                .frame(minWidth: 750, minHeight: 430)
                .background(HotkeyInstaller())
        }
    }
}

#if canImport(KeyboardShortcuts)
struct HotkeyInstaller: View {
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Color.clear
            .onAppear {
                KeyboardShortcuts.onKeyUp(for: .openLinkShelf) {
                    openWindow(id: "main")
                    NSApp.activate(ignoringOtherApps: true)
                }
            }
    }
}
#else
struct HotkeyInstaller: View {
    var body: some View {
        Color.clear
    }
}
#endif

//
//  linkstore.swift
//  MyApp
//
//  Created by Jatin Rakesh on 26/6/26.
//
import Foundation
import Combine
import SwiftUI

@MainActor
final class LinkStore: ObservableObject {
    @Published var links: [SavedLink] = [] {
        didSet {
            save()
        }
    }

    private let storageKey = "savedLinks"

    init() {
        load()

        if links.isEmpty {
            links = [
                SavedLink(
                    urlString: "https://www.google.com",
                    note: "search stuff, summon answers, Cat Videos??"
                ),
                SavedLink(
                    urlString: "https://developer.apple.com",
                    note: "Apple docs for SwiftUI/macOS things"
                )
            ]
        }
    }

    func addLink() {
        links.append(SavedLink())
    }

    func delete(_ link: SavedLink) {
        links.removeAll { $0.id == link.id }
    }

    func normalizedURL(from text: String) -> URL? {
        var trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmed.isEmpty else {
            return nil
        }

        if !trimmed.contains("://") {
            trimmed = "https://" + trimmed
        }

        return URL(string: trimmed)
    }

    private func save() {
        do {
            let data = try JSONEncoder().encode(links)
            UserDefaults.standard.set(data, forKey: storageKey)
        } catch {
            print("failed to save links:", error)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else {
            return
        }

        do {
            links = try JSONDecoder().decode([SavedLink].self, from: data)
        } catch {
            print("failed to load links:", error)
            links = []
        }
    }
}

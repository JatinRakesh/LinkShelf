
import SwiftUI
import AppKit

#if canImport(KeyboardShortcuts)
import KeyboardShortcuts
#endif

struct ContentView: View {
    @StateObject private var store = LinkStore()
    @Environment(\.openURL) private var openURL

    @State private var copiedMessage: String? = nil
    @State private var showingTipJar = false

    var body: some View {
        ZStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 16) {
                header

                shortcutSection

                Divider()

                columnTitles

                List {
                    ForEach($store.links) { $link in
                        linkRow(link: $link)
                    }
                }
                .listStyle(.plain)
            }
            .sheet(isPresented: $showingTipJar) {
                TipJarView()
            }
            .padding(20)

            if let copiedMessage {
                copiedToast(message: copiedMessage)
                    .padding(.top, 14)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: copiedMessage)
    }
    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("LinkShelf")
                    .font(.largeTitle)
                    .bold()

                Text("your tiny shortcut-powered link portal thingy")
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button {
                showingTipJar = true
            } label: {
                Label("Tip Jar", systemImage: "heart")
            }

            Button {
                store.addLink()
            } label: {
                Label("Add Link", systemImage: "plus")
            }
            .keyboardShortcut("n", modifiers: [.command])
        }
    }

    private var shortcutSection: some View {
        HStack(spacing: 12) {
            Image(systemName: "keyboard")
                .font(.title3)

            Text("Open LinkShelf shortcut:")
                .font(.headline)

            #if canImport(KeyboardShortcuts)
            KeyboardShortcuts.Recorder(
                "",
                name: .openLinkShelf
            )
            #else
            Text("KeyboardShortcuts package is not installed.")
                .foregroundStyle(.secondary)
            #endif

            Spacer()
        }
        .padding(12)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var columnTitles: some View {
        HStack {
            Text("Link")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text("Where it goes / note")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text("")
                .frame(width: 170)
        }
        .padding(.horizontal, 6)
    }

    private func linkRow(link: Binding<SavedLink>) -> some View {
        HStack(spacing: 12) {
            TextField("https://example.com", text: link.urlString)
                .textFieldStyle(.roundedBorder)
                .frame(maxWidth: .infinity)

            TextField("what is this link for?", text: link.note)
                .textFieldStyle(.roundedBorder)
                .frame(maxWidth: .infinity)

            Button("Open") {
                if let url = store.normalizedURL(from: link.wrappedValue.urlString) {
                    openURL(url)
                }
            }

            Button {
                copyLink(link.wrappedValue.urlString)
            } label: {
                Image(systemName: "doc.on.doc")
            }
            .help("Copy link")

            Button {
                store.delete(link.wrappedValue)
            } label: {
                Image(systemName: "trash")
            }
            .help("Delete link")
            .buttonStyle(.borderless)
        }
        .padding(.vertical, 6)
    }

    private func copyLink(_ rawLink: String) {
        guard let url = store.normalizedURL(from: rawLink) else {
            showCopiedMessage("nothing to copy bru >.<")
            return
        }

        let finalLink = url.absoluteString

        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(finalLink, forType: .string)

        showCopiedMessage("link copied :3")
    }

    private func showCopiedMessage(_ message: String) {
        copiedMessage = message

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
            copiedMessage = nil
        }
    }

    private func copiedToast(message: String) -> some View {
        Text(message)
            .font(.headline)
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .background(.ultraThinMaterial)
            .clipShape(Capsule())
            .shadow(radius: 8)
    }
}

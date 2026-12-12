import SwiftUI
import Foundation
import Combine

struct Release: Codable, Hashable, Identifiable {
    var id: String { version + "-" + build }
    let version: String
    let build: String
    let created: String
    let notes: String
}
struct CatalogApp: Codable, Hashable, Identifiable {
    let id: String
    let name: String
    let symbol: String
    let description: String
    let minimumOS: String
    let fileSize: String
    let updated: String
    let releases: [Release]
    var latest: Release? { releases.first }
}

@MainActor final class LocalCatalog: ObservableObject {
    @Published private(set) var apps: [CatalogApp] = []
    @Published private(set) var error: String?
    @Published private(set) var refreshed: Date?
    @Published private(set) var loading = false
    func reload() {
        loading = true
        defer { loading = false }
        do {
            guard let url = Bundle.main.url(forResource: "Catalog", withExtension: "json") else {
                throw CocoaError(.fileNoSuchFile)
            }
            apps = try JSONDecoder().decode([CatalogApp].self, from: Data(contentsOf: url))
            refreshed = Date()
            error = nil
        } catch { self.error = error.localizedDescription }
    }
}

struct AppGlyph: View {
    let app: CatalogApp
    var body: some View {
        Image(systemName: app.symbol)
            .font(.system(size: 24, weight: .medium))
            .foregroundStyle(.white)
            .frame(width: 50, height: 50)
            .background(Color.accentColor.gradient, in: RoundedRectangle(cornerRadius: 12))
            .accessibilityHidden(true)
    }
}
struct AppRow: View {
    let app: CatalogApp
    var body: some View {
        HStack(spacing: 12) {
            AppGlyph(app: app)
            VStack(alignment: .leading, spacing: 4) {
                Text(app.name).font(.headline)
                Text("Version \(app.latest?.version ?? "Unknown") · Sample").font(.subheadline).foregroundStyle(.secondary)
            }
        }.padding(.vertical, 3)
    }
}
struct CatalogView: View {
    @ObservedObject var catalog: LocalCatalog
    @State private var query = ""
    private var filtered: [CatalogApp] {
        catalog.apps.filter { query.isEmpty || $0.name.localizedCaseInsensitiveContains(query) || $0.description.localizedCaseInsensitiveContains(query) }
    }
    var body: some View {
        NavigationStack {
            List {
                Section {
                    if let error = catalog.error {
                        Text(error).foregroundStyle(.secondary)
                        Button("Reload") { catalog.reload() }
                    } else if filtered.isEmpty {
                        Text("No apps found").foregroundStyle(.secondary)
                    } else {
                        ForEach(filtered) { app in
                            NavigationLink(value: app) { AppRow(app: app) }
                        }
                    }
                } header: { Text("Apps") } footer: { Text("Offline reconstruction. All catalog entries are fictional and stored on this device.") }
            }
            .navigationTitle("AppShack")
            .searchable(text: $query, prompt: "Search Apps")
            .navigationDestination(for: CatalogApp.self) { AppDetail(app: $0) }
            .refreshable { catalog.reload() }
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button { catalog.reload() } label: { Label("Reload", systemImage: "arrow.clockwise") } } }
        }
    }
}
struct AppDetail: View {
    let app: CatalogApp
    var body: some View {
        List {
            Section {
                HStack(spacing: 12) {
                    AppGlyph(app: app)
                    VStack(alignment: .leading) {
                        Text(app.name).font(.title2.bold())
                        Text("Version \(app.latest?.version ?? "Unknown")").foregroundStyle(.secondary)
                    }
                }
                Text("Installation unavailable in offline mode").font(.footnote).foregroundStyle(.secondary)
            }
            Section("Description") { Text(app.description) }
            Section("Information") {
                LabeledContent("Build", value: app.latest?.build ?? "Unknown")
                LabeledContent("Created At", value: app.releases.last?.created ?? "Unknown")
                LabeledContent("Last Updated At", value: app.updated)
                LabeledContent("Minimum OS Build", value: app.minimumOS)
                LabeledContent("File Size", value: app.fileSize)
            }
            Section { NavigationLink("Version History") { VersionHistory(app: app) } }
        }.navigationTitle(app.name).navigationBarTitleDisplayMode(.inline)
    }
}
struct VersionHistory: View {
    let app: CatalogApp
    var body: some View {
        List(app.releases) { release in
            Section {
                LabeledContent("Build", value: release.build)
                LabeledContent("Created At", value: release.created)
                Text(release.notes)
            } header: { Text("Version \(release.version)") }
        }.navigationTitle("Version History")
    }
}
struct UpdatesView: View {
    @ObservedObject var catalog: LocalCatalog
    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(spacing: 10) {
                        Image(systemName: "checkmark.circle").font(.system(size: 42)).foregroundStyle(.secondary)
                        Text("No Updates Available").font(.headline)
                        Text("Offline catalog only. This app does not inspect or update installed apps.").font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
                    }.frame(maxWidth: .infinity).padding(.vertical, 28)
                }
                if let date = catalog.refreshed { Section("Local Catalog") { LabeledContent("Last Reload") { Text(date, style: .time) } } }
            }.navigationTitle("Updates").refreshable { catalog.reload() }
             .toolbar { ToolbarItem(placement: .topBarTrailing) { Button { catalog.reload() } label: { Label("Reload", systemImage: "arrow.clockwise") } } }
        }
    }
}
@main struct AppShackOffline: App {
    @StateObject private var catalog = LocalCatalog()
    var body: some Scene {
        WindowGroup {
            TabView {
                CatalogView(catalog: catalog).tabItem { Label("Apps", systemImage: "square.grid.2x2") }
                UpdatesView(catalog: catalog).tabItem { Label("Updates", systemImage: "arrow.down.circle") }
            }.task { catalog.reload() }
        }
    }
}

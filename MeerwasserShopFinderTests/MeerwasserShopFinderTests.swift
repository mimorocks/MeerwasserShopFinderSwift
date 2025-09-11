//
//  MeerwasserShopFinderTests.swift
//  MeerwasserShopFinderTests
//
//  Created by Michel Mohrmann on 09.09.25.
//
//
import Testing
import CoreData
@testable import MeerwasserShopFinder

struct MeerwasserShopFinderTests {

    @Test func example() async throws {
        // Write your test here and use APIs like `#expect(...)` to check expected conditions.
    }

    @Test("Alle Seeded-Shop-Webseiten sind erreichbar")
    func testAllSeededShopWebsitesReachability() async throws {
        let context = PersistenceController.preview.container.viewContext
        let fetch = NSFetchRequest<NSManagedObject>(entityName: "ShopItem")
        // Hole Shops mit Website
        let results = try context.fetch(fetch)
        let websites = results.compactMap { $0.value(forKey: "website") as? String }
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        for rawURL in websites {
            // Ergänze https://, falls nicht vorhanden
            let urlString: String
            if rawURL.lowercased().hasPrefix("http") {
                urlString = rawURL
            } else {
                urlString = "https://" + rawURL
            }
            guard let url = URL(string: urlString) else {
                #expect(false, "Ungültige URL: \(rawURL)")
                continue
            }
            let (data, response): (Data, URLResponse)
            do {
                (data, response) = try await URLSession.shared.data(from: url, delegate: nil)
            } catch {
                #expect(false, "Fehler beim Laden von \(urlString): \(error.localizedDescription)")
                continue
            }
            if let http = response as? HTTPURLResponse {
                #expect(http.statusCode == 200, "URL \(urlString) antwortete mit Status \(http.statusCode)")
            } else {
                #expect(false, "Keine HTTP-Antwort von \(urlString)")
            }
        }
    }
}

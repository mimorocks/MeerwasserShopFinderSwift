//
//  ContentView.swift
//  MeerwasserShopFinder
//
//  Created by Michel Mohrmann on 09.09.25.
//

import SwiftUI
import CoreData
import MapKit
import Foundation
#if os(iOS)
import UIKit
#elseif os(macOS)
import AppKit
#endif

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext

    @State private var searchText: String = ""
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 51.1657, longitude: 10.4515),
        span: MKCoordinateSpan(latitudeDelta: 6.0, longitudeDelta: 6.0)
    )
    @State private var selectedShop: ShopItem? = nil
    @State private var cameraPosition = MapCameraPosition.region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 51.1657, longitude: 10.4515), // Approx center of Germany
            span: MKCoordinateSpan(latitudeDelta: 7.0, longitudeDelta: 7.0)       // Show whole Germany
        )
    )
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \ShopItem.name, ascending: true)],
        animation: .default)
    private var shops: FetchedResults<ShopItem>

    private var filteredShops: [ShopItem] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if q.isEmpty { return Array(shops) }
        return shops.filter { shop in
            let haystack = [shop.name, shop.town, shop.street, shop.zip, shop.email, shop.phone]
                .compactMap { $0?.lowercased() }
                .joined(separator: " ")
            return haystack.contains(q.lowercased())
        }
    }

    private var shopsWithCoordinates: [ShopItem] {
        filteredShops.filter { $0.latitude != nil && $0.longitude != nil }
    }

    var body: some View {
        NavigationStack {
            Map(position: $cameraPosition) {
                ForEach(shopsWithCoordinates, id: \.self) { shop in
                    Annotation(shop.name ?? "Shop", coordinate: CLLocationCoordinate2D(
                        latitude: shop.latitude,
                        longitude: shop.longitude
                    )
                    ) {
                        VStack(spacing: 2) {
                            Image(systemName: "mappin.circle.fill")
                                .symbolRenderingMode(.palette)
                                .foregroundStyle(.red, Color.white.opacity(0.8))
                                .font(.title)
                                .onTapGesture { selectedShop = shop }
                                .accessibilityLabel(Text(shop.name ?? "Shop"))
                                .accessibilityAddTraits(.isButton)
//                            Text(shop.name ?? "Shop")
//                                .font(.caption)
//                                .foregroundColor(.white)
//                                .fixedSize()
//                                .padding(.horizontal, 6)
//                                .padding(.vertical, 3)
//                                .background(
//                                    RoundedRectangle(cornerRadius: 6)
//                                        .fill(Color.black.opacity(0.55))
//                                )
//                                .overlay(
//                                    RoundedRectangle(cornerRadius: 6)
//                                        .stroke(Color.white.opacity(0.8), lineWidth: 0.5)
//                                )
//                                .shadow(color: Color.black.opacity(0.2), radius: 1, x: 0, y: 1)
//                                .onTapGesture { selectedShop = shop }
//                                .accessibilityAddTraits(.isButton)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea(.all)
            .navigationTitle("Meerwasser Shops")
            #if os(iOS)
            .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .automatic), prompt: Text(""))
            #else
            .searchable(text: $searchText, prompt: Text(""))
            #endif
            .sheet(item: $selectedShop) { shop in
                ShopDetailView(shop: shop)
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        let email = "support@thallos.de"
                        let subject = "Allgemein Anfrage MeerwasserShopFinder"
                        let subjectEncoded = subject.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                        let urlString = "mailto:\(email)?subject=\(subjectEncoded)"
                        if let url = URL(string: urlString) {
                            #if os(iOS)
                            UIApplication.shared.open(url)
                            #elseif os(macOS)
                            NSWorkspace.shared.open(url)
                            #endif
                        }
                    }) {
                        Label("Kontakt", systemImage: "envelope.fill")
                    }
                    .accessibilityLabel("Kontakt aufnehmen")
                }
            }
        }
    }
}

struct ShopDetailView: View {
    let shop: ShopItem
    @State private var cameraPosition: MapCameraPosition = .automatic
    
    // Helper to create a safe phone URL (tel://) from raw input
    private func phoneURL(_ raw: String) -> URL? {
        let allowed = Set("0123456789+ ")
        let filtered = String(raw.filter { allowed.contains($0) }).replacingOccurrences(of: " ", with: "")
        return URL(string: "tel://\(filtered)")
    }
    
    // Helper to create an Apple Maps URL for navigation.
    // Prefers coordinates when available; otherwise falls back to textual address.
    private func mapsURL(street: String, zip: String, town: String) -> URL? {
        if let lat = shop.latitude as NSNumber?, let lon = shop.longitude as NSNumber? {
            // Use coordinates for precise navigation; driving directions by default
            let urlStr = "maps://?daddr=\(lat.doubleValue),\(lon.doubleValue)&dirflg=d"
            return URL(string: urlStr)
        } else {
            let address = "\(street), \(zip) \(town)"
            let encoded = address.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? address
            // Use Apple Maps HTTP URL as a safe fallback
            let urlStr = "http://maps.apple.com/?q=\(encoded)"
            return URL(string: urlStr)
        }
    }

    private var offeringFlags: [(String, Bool)] {
        [
            ("Ladenlokal", shop.ladenlokal),
            ("Süßwasser", shop.suesswasser),
            ("Meerwasser", shop.meerwasser),
            ("Aquarien", shop.aquarien),
            ("Terraristik", shop.terraristik),
            ("Beleuchtung", shop.beleuchtung),
            ("Technik", shop.technik),
            ("Fische", shop.fische),
            ("Steinkorallen", shop.steinkorallen),
            ("Weichkorallen", shop.weichkorallen),
            ("Futtertiere", shop.futtertiere)
        ].filter { $0.1 }
    }

    private var metrics: [(String, Int64?)] {
        [
            ("Ladenfläche gesamt (m²)", shop.ladenflaecheSumme),
            ("Ladenfläche Meerwasser (m²)", shop.ladenflaecheMeerwasser),
            ("Ladenfläche Sonstiges (m²)", shop.ladenflaecheSonstiges),
            ("Schaubecken MW Anzahl", shop.gesamtSchaubeckenMWAnzahl),
            ("Schaubecken MW Liter", shop.gesamtSchaubeckenLiterMW),
            ("Schaubecken Süß Anzahl", shop.gesamtSchaubeckenSuessAnzahl),
            ("Schaubecken Süß Liter", shop.gesamtSchaubeckenLiterSuess),
            ("Verkaufsbecken MW Anzahl", shop.gesamtVerkaufsbeckenMWAnzahl),
            ("Verkaufsbecken MW Liter", shop.gesamtVerkaufsbeckenLiterMW),
            ("Verkaufsbecken Süß Anzahl", shop.gesamtVerkaufsbeckenSuessAnzahl),
            ("Verkaufsbecken Süß Liter", shop.gesamtVerkaufsbeckenLiterSuess)
        ]
    }

    private var imagesStrings: [String] {
        let imgs = [shop.bild1, shop.bild2, shop.bild3, shop.bild4, shop.bild5, shop.bild6, shop.bild7, shop.bild8, shop.bild9, shop.bild10]
            .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        if imgs.isEmpty, let small = shop.smallimage?.trimmingCharacters(in: .whitespacesAndNewlines), !small.isEmpty {
            return [small]
        }
        return imgs
    }

    private func imageView(for nameOrURL: String) -> some View {
        let trimmed = nameOrURL.trimmingCharacters(in: .whitespacesAndNewlines)
        
        #if os(macOS)
        if trimmed.lowercased().hasPrefix("http") || trimmed.lowercased().hasPrefix("www.") {
            let urlStr = trimmed.lowercased().hasPrefix("http") ? trimmed : "https://\(trimmed)"
            if let url = URL(string: urlStr) {
                return AnyView(AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                    case .success(let img):
                        img.resizable().scaledToFill()
                    case .failure(_):
                        Image(systemName: "photo").resizable().scaledToFit().foregroundColor(.secondary)
                    @unknown default:
                        Image(systemName: "photo").resizable().scaledToFit().foregroundColor(.secondary)
                    }
                })
            }
        }
        else if NSImage(named: trimmed) != nil {
            return AnyView(Image((trimmed as NSString).deletingPathExtension).resizable().scaledToFill())
        }
        #else
        if trimmed.lowercased().hasPrefix("http") || trimmed.lowercased().hasPrefix("www.") {
            let urlStr = trimmed.lowercased().hasPrefix("http") ? trimmed : "https://\(trimmed)"
            if let url = URL(string: urlStr) {
                return AnyView(AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                    case .success(let img):
                        img.resizable().scaledToFill()
                    case .failure(_):
                        Image(systemName: "photo").resizable().scaledToFit().foregroundColor(.secondary)
                    @unknown default:
                        Image(systemName: "photo").resizable().scaledToFit().foregroundColor(.secondary)
                    }
                })
            }
        }
        else if UIImage(named: trimmed) != nil {
            return AnyView(Image((trimmed as NSString).deletingPathExtension).resizable().scaledToFill())
        }
        #endif
        return AnyView(Image(systemName: "photo").resizable().scaledToFit().foregroundColor(.secondary))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Title
                Text(shop.name ?? "").font(.title).bold()

                // Address with navigation link to Apple Maps
                if let street = shop.street, let zip = shop.zip, let town = shop.town {
                    let firstLine = street
                    let secondLine = "\(zip) \(town)"
                    if let url = mapsURL(street: street, zip: zip, town: town) {
                        Link(destination: url) {
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: "map")
                                    .foregroundColor(.blue)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(firstLine)
                                        .foregroundColor(.blue)
                                    Text(secondLine)
                                        .foregroundColor(.blue)
                                    Text("Route öffnen")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        .accessibilityLabel(Text("Adresse, Route in Karten öffnen"))
                    } else {
                        Text(firstLine)
                        Text(secondLine)
                    }
                }

                // Contact section
                Group {
                    if let phone = shop.phone, !phone.isEmpty, let url = phoneURL(phone) {
                        Link("Telefon: \(phone)", destination: url)
                    }
                    if let mobile = shop.mobile, !mobile.isEmpty, let url = phoneURL(mobile) {
                        Link("Mobil: \(mobile)", destination: url)
                    }
                    if let fax = shop.fax, !fax.isEmpty {
                        Text("Fax: \(fax)")
                    }
                    if let email = shop.email, !email.isEmpty, let url = URL(string: "mailto:\(email)") {
                        Link("E-Mail: \(email)", destination: url)
                    }
                    if let website = shop.website?.trimmingCharacters(in: .whitespacesAndNewlines), !website.isEmpty {
                        let urlString = website.lowercased().hasPrefix("http") ? website : "https://\(website)"
                        if let url = URL(string: urlString) {
                            Link("Website", destination: url)
                        }
                    }
                }

                // Opening hours
                if let opening = shop.openinghours, !opening.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Öffnungszeiten").font(.headline)
                        Text(opening).font(.body)
                    }
                }

                // Offerings flags
                if !offeringFlags.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Angebot").font(.headline)
                        ForEach(offeringFlags, id: \.0) { label, _ in
                            HStack(spacing: 8) {
                                Image(systemName: "checkmark.circle.fill").foregroundColor(.green)
                                Text(label)
                            }
                        }
                    }
                }

                // Metrics
                let nonZeroMetrics = metrics.compactMap { (label, value) in
                    if let value = value, value != 0 {
                        return (label, value)
                    } else {
                        return nil
                    }
                }
                if !nonZeroMetrics.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Kennzahlen").font(.headline)
                        ForEach(Array(nonZeroMetrics.enumerated()), id: \.0) { _, pair in
                            HStack {
                                Text(pair.0)
                                Spacer()
                                Text("\(pair.1)")
                            }
                        }
                    }
                }

                // Text sections
                if let bemerkungen = shop.bemerkungen, !bemerkungen.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Bemerkungen").font(.headline)
                        Text(bemerkungen)
                    }
                }
                if let eigenerText = shop.eigenerText, !eigenerText.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Beschreibung").font(.headline)
                        Text(eigenerText)
                    }
                }
                if let sonstige = shop.sonstigeSortimente, !sonstige.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Sonstige Sortimente").font(.headline)
                        Text(sonstige)
                    }
                }

                // Images gallery
                if !imagesStrings.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Bilder").font(.headline)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(Array(imagesStrings.enumerated()), id: \.0) { _, str in
                                    imageView(for: str)
                                        .frame(width: 220, height: 140)
                                        .clipped()
                                        .cornerRadius(8)
                                        .shadow(radius: 1)
                                }
                            }
                        }
                    }
                }

                // Map
                if let lat = shop.latitude as NSNumber?, let lon = shop.longitude as NSNumber? {
                    let region = MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: lat.doubleValue, longitude: lon.doubleValue), span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02))
                
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Karte").font(.headline)
                        Map(position: $cameraPosition) {
                            Marker(shop.name ?? "", coordinate: region.center).tint(.red)
                        }
                        .onAppear {
                            cameraPosition = .region(region)
                        }
                        .frame(height: 220)
                        .cornerRadius(8)
                    }
                }

                Spacer(minLength: 8)
                
                Text("Geschlossen? Neue Öffnungszeiten? Sonstiges Feedback? Gib uns Bescheid!")
                
                Button(action: {
                    let email = "support@thallos.de"
                    let subject = "Feedback zu " + (shop.name ?? "Meerwasser Shop")
                    let subjectEncoded = subject.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                    let urlString = "mailto:\(email)?subject=\(subjectEncoded)"
                    if let url = URL(string: urlString) {
                        #if os(iOS)
                        UIApplication.shared.open(url)
                        #elseif os(macOS)
                        NSWorkspace.shared.open(url)
                        #endif
                    }
                }) {
                    HStack {
                        Image(systemName: "envelope.fill")
                        Text("Feedback senden")
                    }
                    .padding(10)
                    .frame(maxWidth: .infinity)
                    .background(Color.accentColor.opacity(0.12))
                    .foregroundColor(.accentColor)
                    .cornerRadius(8)
                }
                .accessibilityLabel("Feedback senden an support@thallos.de")
            }
            .padding()
        }
    }
}

#Preview {
    ContentView().environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}

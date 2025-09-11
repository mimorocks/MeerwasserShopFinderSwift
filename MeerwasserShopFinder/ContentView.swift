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
            #if os(macOS)
            .popover(item: $selectedShop) { shop in
                ShopDetailView(shop: shop)
            }
            #else
            .sheet(item: $selectedShop) { shop in
                ShopDetailView(shop: shop)
            }
            #endif
            .toolbar {
                #if os(iOS)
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
                #elseif os(macOS)
                ToolbarItem(placement: .automatic) {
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
                #endif
            }
        }
    }
}

#Preview {
    ContentView().environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}

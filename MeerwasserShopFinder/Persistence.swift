//
//  Persistence.swift
//  MeerwasserShopFinder
//
//  Created by Michel Mohrmann on 09.09.25.
//

import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    @MainActor
    static let preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext
        // Seed preview with sample shops
        Self.seedIfNeeded(context: viewContext)
        return result
    }()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "MeerwasserShopFinder")
        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        container.viewContext.automaticallyMergesChangesFromParent = true
        // Reseed on each app start: clear existing ShopItem entries then seed defaults
        Self.clearShopItems(context: container.viewContext)
        Self.seedIfNeeded(context: container.viewContext)
    }

    static func clearShopItems(context: NSManagedObjectContext) {
        let fetch = NSFetchRequest<NSFetchRequestResult>(entityName: "ShopItem")
        let deleteReq = NSBatchDeleteRequest(fetchRequest: fetch)
        do {
            try context.execute(deleteReq)
            try context.save()
        } catch {
            print("Failed to clear ShopItem: \(error)")
        }
    }

    static func seedIfNeeded(context: NSManagedObjectContext) {
        let fetch = NSFetchRequest<NSFetchRequestResult>(entityName: "ShopItem")
        fetch.fetchLimit = 1
        do {
            let count = try context.count(for: fetch)
            if count == 0 {
                // Insert provided sample data
                @discardableResult
                func addShop(index: Int64, lat: Double, lon: Double, name: String, street: String, zip: String, town: String, phone: String?, fax: String?, email: String?, website: String? = nil, opening: String? = nil, ladenflaecheMeerwasser: Int64? = nil, mobile: String? = nil) -> NSManagedObject? {
                    guard let entity = NSEntityDescription.entity(forEntityName: "ShopItem", in: context) else { return nil }
                    let item = NSManagedObject(entity: entity, insertInto: context)
                    item.setValue(index, forKey: "index")
                    item.setValue(lat, forKey: "latitude")
                    item.setValue(lon, forKey: "longitude")
                    item.setValue(name, forKey: "name")
                    item.setValue(street, forKey: "street")
                    item.setValue(zip, forKey: "zip")
                    item.setValue(town, forKey: "town")
                    item.setValue(phone, forKey: "phone")
                    item.setValue(fax, forKey: "fax")
                    item.setValue(email, forKey: "email")
                    item.setValue(website, forKey: "website")
                    item.setValue(opening, forKey: "openinghours")
                    if let lm = ladenflaecheMeerwasser { item.setValue(lm, forKey: "ladenflaecheMeerwasser") }
                    item.setValue(mobile, forKey: "mobile")
                    return item
                }
                _ = addShop(index: 2, lat: 52.404998, lon: 9.712708, name: "MEGA-ZOO Hannover", street: "Schulenburger Landstrasse 120", zip: "30165", town: "Hannover", phone: "+49 511 35384964", fax: "+49 511 35384965", email: "hannover@megazoo.com", website: nil, opening: "Mo-Fr: 09.30 - 20.00 Uhr\nSa: 09.30 - 20.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 3, lat: 53.487445, lon: 10.204518, name: "MEGA-ZOO Hamburg-Bergedorf", street: "Stuhlrohrstrasse 10", zip: "21029", town: "Hamburg", phone: "+49 40 72542059", fax: "+49 40 72542063", email: "hamburg@megazoo.com", website: nil, opening: "Mo-Fr: 09.30 - 20.00 Uhr\nSa: 09.30 - 20.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 4, lat: 52.368567, lon: 13.558185, name: "MEGA-ZOO Waltersdorf", street: "Am Rondell 6", zip: "12529", town: "Schönefeld / OT Waltersdorf", phone: "+49 30 63311747", fax: "+49 30 63311748", email: "waltersdorf@megazoo.com", website: nil, opening: "Mo-Fr: 09.30 - 20.00 Uhr\nSa: 09.30 - 20.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 5, lat: 53.804212, lon: 9.980024, name: "MEGA-ZOO Henstedt-Ulzburg", street: "Gutenbergstrasse 5", zip: "24558", town: "Henstedt-Ulzburg", phone: "+49 41 937547893", fax: "+49 41 937547894", email: "henstedt@megazoo.com", website: nil, opening: "Mo-Fr: 09.30 - 20.00 Uhr\nSa: 09.30 - 20.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 6, lat: 51.273709, lon: 12.590631, name: "Nautilus Aquaristik", street: "Lange Strasse 49", zip: "04683", town: "Naunhof", phone: "+49 34293 44947", fax: "+49 34293 44948", email: "nautilus-aquaristik@t-online.de", website: "www.nautilus-aquaristik.de", opening: "Mo-Fr: 13.00 - 18.00 Uhr\nSa: 09.00 - 14.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 7, lat: 52.388227, lon: 13.216539, name: "Rent-The-Aqua-Men", street: "Lindenstrasse 44", zip: "14532", town: "Stahnsdorf", phone: "+49 3329 699007", fax: "+49 3329 699008", email: "zurek@rent-the-aqua-men.de", website: "http://www.rent-the-aqua-men.de", opening: "Mo-Fr: 15.00 - 19.30\nSa: 10.00 - 16.00 Uhr", ladenflaecheMeerwasser: 0, mobile: "+49 160 94829642")

                // Added entries as requested
                _ = addShop(index: 8, lat: 53.192711, lon: 8.756541, name: "Mrutzek Meeresaquaristik GmbH", street: "Böcklerallee 2", zip: "27721", town: "Ritterhude", phone: "+49 4292 4712170", fax: "+49 4292 4712167", email: "mrutzek@meeresaquaristik.de", website: "www.meeresaquaristik.de", opening: "Mo-Di: 15.00 - 18.00 Uhr\nDo-Fr: 15.00 - 19.00 Uhr\nSa: 10.00 - 14.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 9, lat: 52.24663, lon: 9.05385, name: "aquaPro2000 GmbH", street: "Steinberger Strasse 13c", zip: "31675", town: "Bückeburg", phone: "+49 5722 8888620", fax: nil, email: "info@AquaPro2000.de", website: "www.aquaPro2000.de", opening: "Di-Sa: 10.00 - 18.00 Uhr\nMi: 14.00 - 18.00", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 10, lat: 51.446659, lon: 7.364259, name: "korallenfarm joe & Co", street: "Westfalenstrasse 106", zip: "58453", town: "Witten - Annen", phone: "+49 2302 9885801", fax: "+49 2302 9885802", email: "korallenfarm.jw@t-online.de", website: "www.Korallenfarm.de", opening: "Di-Mi: 15.00 - 19.00 Uhr\nFr: 14.30 - 19.00 Uhr\nSa: 10.30 - 17.00 Uhr", ladenflaecheMeerwasser: 0, mobile: "+49 171 7778722")
                _ = addShop(index: 11, lat: 53.675378, lon: 9.806052, name: "aqzeno", street: "Ossenpadd 26", zip: "25495", town: "Kummerfeld", phone: "+49 4101 775362", fax: "", email: "websales@aqzeno.de", website: "http://www.meerwasser-aquaristik.de", opening: "Fr: 14.00 - 19.00 Uhr\nSa: 10.00 - 16.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 12, lat: 50.878574, lon: 6.69921, name: "hr Meerwasseraquaristik", street: "Rosenweg 10", zip: "50171", town: "Kerpen", phone: "+49 2237 51986", fax: nil, email: "hr-ko-ra@t-online.de", website: "www.hr-meerwasseraquaristik.de", opening: "Mi: 18.00 - 20.00 Uhr\nFr: 18.00 - 20.00Uhr\nSa: 11.00 - 16.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 13, lat: 50.99192, lon: 6.682431, name: "Meerwasser Boettcher", street: "Ohmstrasse 22", zip: "50129", town: "Bergheim-Oberaussem", phone: "+49 2271 996316", fax: "+49 2271 996315", email: "jonny@meerwasser-boettcher.de", website: "www.meerwasser-boettcher.de", opening: "Sa: 10.00 - 16.00 Uhr", ladenflaecheMeerwasser: 0)
                // Geschlossen
//                _ = addShop(index: 15, lat: 49.890861, lon: 8.673338, name: "MeWaStore", street: "Kastanienallee 68", zip: "64287", town: "Darmstadt", phone: "+49 6151 9711279", fax: "+49 6151 9674806", email: "info@mewastore.de", website: "www.mewastore.de", opening: "Mo-Fr: 15.00 - 19.00 Uhr\nMi: geschlossen\nSa: 11.00 - 16.00 Uhr", ladenflaecheMeerwasser: 0)
                // Geschlossen
//                _ = addShop(index: 16, lat: 50.048114, lon: 8.233091, name: "ZOOPALAST", street: "Äppelallee 33", zip: "65203", town: "Wiesbaden", phone: "+49 611 71670", fax: "+49 611 602209", email: "service@zoopalast.net", website: "www.zoopalast.net", opening: "Mo-Sa: 10.00 - 19.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 17, lat: 49.681791, lon: 7.798784, name: "Preis Aquaristik", street: "Hauptstrasse 7", zip: "67808", town: "Bayerfeld", phone: "+49 6362 8395", fax: "+49 6362 8313", email: "PREIS.Aquaristik@t-online.de", website: "www.PREIS-aquaristik.de", opening: "Mo-Fr: 15.00 - 18.00 Uhr\nMi: geschlossen\nSa: 10.00 - 14.00 Uhr", ladenflaecheMeerwasser: 0)
                // Geschlossen
//                _ = addShop(index: 19, lat: 48.958663, lon: 8.295203, name: "Mini-Meer", street: "Rheinaustrasse 100", zip: "76287", town: "Rheinstetten", phone: "+49 7242 933697", fax: "+49 7242 933698", email: "MiniMeer@aol.com", website: "www.Mini-Meer.de", opening: "Fr: 16.00 - 19.00 Uhr\nSa: 10.00 - 14.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 19, lat: 48.054283, lon: 12.108793, name: "HP-Aquaristik", street: "Hauptstr. 7", zip: "83539", town: "Pfaffing", phone: "+49 8076 8887888", fax: nil, email: "info@hp-aquaristik.de", website: "www.hp-aquaristik.de", opening: "Mo,Do,Fr: 09.00 - 12.00 / 14.00 - 18.00 Uhr\nSa: 09.00 - 13.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 21, lat: 48.111275, lon: 11.708141, name: "Aquaristik-Center-Ost", street: "Wasserburger Landstrasse 260", zip: "81827", town: "München", phone: "+49 89 43707070", fax: "+49 89 43707080", email: "info@Aquaristik-Center-Ost.de", website: "www.Aquaristik-Center-Ost.de", opening: "Mo,Di,Mi,Fr: 10.00 - 19.00 Uhr\nDo: 14.00 - 20.00\nSa: 10.00 - 16.00 Uhr", ladenflaecheMeerwasser: 0, mobile: "+49 172 8627711")
                do {
                    if let i = addShop(index: 23, lat: 49.46362, lon: 11.169595, name: "Trans Marine", street: "Schupfer Straße 4", zip: "90482", town: "Nürnberg", phone: "+49 911 3677125", fax: nil, email: "TransMarine@t-online.de", website: "www.transmarine.de", opening: "Di-Fr: 10.00 - 18.00 Uhr\nSa: 10.00 - 14.00 Uhr", ladenflaecheMeerwasser: 0) {
                        i.setValue("transmarine1.jpg", forKey: "bild1")
                        i.setValue("transmarine2.jpg", forKey: "bild2")
                        i.setValue("transmarine3.jpg", forKey: "bild3")
                        i.setValue("transmarine4.jpg", forKey: "bild4")
                    }
                }
                _ = addShop(index: 24, lat: 49.582991, lon: 11.009027, name: "Fischers Riffgrotte", street: "Strümpellstrasse 12", zip: "91052", town: "Erlangen", phone: "+49 9131 160880", fax: nil, email: "riffgrotte@t-online.de", website: "www.riffgrotte.de", opening: "Do: 17.00 - 20.00 Uhr\nFr: 14.00 - 20.00 Uhr\nSa: 10.00 - 15.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 25, lat: 50.247136, lon: 10.971304, name: "Korallen - Zucht", street: "Ketschendorferstrasse 88", zip: "96450", town: "Coburg", phone: "+49 9561 329785", fax: nil, email: "info@korallen-zucht.de", website: "www.korallen-zucht.de", opening: "Mo: 07.30 - 12.00\nDi-Fr: 07.30 - 18.00 Uhr\nSa: 10.00 - 13.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 26, lat: 53.050811, lon: 9.146424, name: "Seepferdchen und Meer", street: "Bremer Straße 91", zip: "27374", town: "Jeddingen", phone: "+49 05195 93010", fax: nil, email: "info@seepferdchen24.de", website: "https://www.seepferdchen-und-meer.de", opening: "Do: 14.00 - 18.00 Uhr\nSa: 10.00 - 14.00 Uhr", ladenflaecheMeerwasser: 0)
                // Geschlossen - keine Info auffindbar
//                _ = addShop(index: 27, lat: 53.462057, lon: 9.793983, name: "Meeresaquaristik & Angelcenter Neu Wulmstorf", street: "Hauptstrasse 71", zip: "21629", town: "Neu Wulmstorf", phone: "+49 40 7006838", fax: "+49 40 7003279", email: "info@meeresaquaristik-eggert.de", website: "https://www.meeresaquaristik-eggert.de", opening: "Mo-Fr: 10.00 - 18.00 Uhr\nSa: 9.00 - 14.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 28, lat: 53.463126, lon: 9.79622, name: "Zierfische Gottschalk", street: "Hauptstrasse 50", zip: "21629", town: "Neu Wulmstorf", phone: "+49 40 70012077", fax: "+49 40 70012077", email: "info@zierfische-gottschalk.de", website: "www.zierfische-gottschalk.de", opening: "Mo-Mi: 10.00 - 18.30 Uhr\nMo-Mi: 10.00 - 19.00 Uhr\nSa: 9.30 - 14.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 29, lat: 53.58439, lon: 10.116621, name: "Aquarium Tonndorf", street: "Stein-Hardenberg-Strasse 9-13", zip: "22045", town: "Hamburg", phone: "+49 40 662646", fax: nil, email: "info@aquarium-tonndorf.de", website: "https://www.aquarium-tonndorf.de", opening: "Mo-Fr: 12.00 - 20.00 Uhr\nSa: 10.00 - 18.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 30, lat: 52.43108, lon: 9.71253, name: "Schreiber Aquaristik", street: "Weidenbruch 33A", zip: "30851", town: "Langenhagen", phone: "+49 511 781947", fax: "+49 511 783371", email: "info@schreiber-aquaristik.de", website: "https://www.schreiber-aquaristik.de", opening: "Mo-Fr: 10.00 - 18.30 Uhr\nSa: 10.00 - 16.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 31, lat: 52.339005, lon: 9.765161, name: "Meerwasseraquaristik Haase", street: "Helenenstrasse 7", zip: "30519", town: "Hannover", phone: "+49 511 3006681", fax: "+49 3212 1109621", email: "info@meerwasseraquaristik-haase.de", website: "www.meerwasseraquaristik-haase.de", opening: "Mi,Fr: 15.00 - 20.00 Uhr\nSa: 12.00 - 16.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 33, lat: 51.999302, lon: 10.365905, name: "Meeresaquaristik Schrader", street: "Zum Sölg 1", zip: "38704", town: "Liebenburg", phone: "+49 5346 4278", fax: nil, email: "info@meeresaquaristik-schrader.de", website: "meeresaquaristik-schrader.de", opening: "Mo,Di,Do,Fr: 15.00 - 19.00 Uhr\nSa: 10.00 - 15.00 Uhr", ladenflaecheMeerwasser: 0)
                do {
                    if let i = addShop(index: 34, lat: 51.570728, lon: 10.216736, name: "Meeresaquaristik Lemke", street: "Hauptstrasse 66", zip: "37434", town: "Rollshausen", phone: nil, fax: nil, email: "info@acrofarm.de", website: "https://www.acrofarm.de", opening: "Do-Fr: 16.30 - 19.00 Uhr\nSa: 10.00 - 14.00 Uhr", ladenflaecheMeerwasser: 30) {
                        i.setValue(true, forKey: "ladenlokal")
                        i.setValue(true, forKey: "meerwasser")
                        i.setValue(true, forKey: "aquarien")
                        i.setValue(true, forKey: "terraristik")
                        i.setValue(true, forKey: "beleuchtung")
                        i.setValue(true, forKey: "technik")
                        i.setValue(true, forKey: "fische")
                        i.setValue(true, forKey: "steinkorallen")
                        i.setValue(true, forKey: "weichkorallen")
                        i.setValue(false, forKey: "futtertiere")
                        i.setValue(1, forKey: "gesamtSchaubeckenMWAnzahl")
                        i.setValue(600, forKey: "gesamtSchaubeckenLiterMW")
                        i.setValue(6500, forKey: "gesamtVerkaufsbeckenLiterMW")
                        i.setValue("Wir sind spezialisiert auf farbige Steinkorallen. In unserer Verkaufsanlage präsentieren wir ständig eine große Auswahl farbiger Steinkorallen, teilweise aus eigener Nachzucht.", forKey: "eigenerText")
                    }
                }
                _ = addShop(index: 36, lat: 48.258519, lon: 8.851971, name: "Kölle-Zoo GmbH Balingen", street: "Wasserwiesen 32", zip: "72336", town: "Balingen", phone: "+49 7433 999080", fax: nil, email: nil, website: "https://www.koelle-zoo.de", opening: "Mo-Fr: 10.00 - 19.00 Uhr\nSa: 09:00 - 18.00", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 36, lat: 50.098909, lon: 8.590294, name: "Kölle-Zoo Frankfurt", street: "Mainzer Landstraﬂe 681", zip: "65933", town: "Frankfurt-Griesheim", phone: "+49 69 35356310", fax: "+49 69 353563169", email: nil, website: "https://www.koelle-zoo.de", opening: "Mo-Sa: 10.00 - 20.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 37, lat: 49.406282, lon: 8.658682, name: "Kölle-Zoo Heidelberg", street: "Eppelheimer-Strasse 38-40", zip: "69115", town: "Heidelberg", phone: "+49 6221 137590", fax: "+49 6221 1375969", email: nil, website: "https://www.koelle-zoo.de", opening: "Mo-Sa: 10.00 - 20.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 38, lat: 49.152001, lon: 9.211949, name: "Kölle-Zoo Heilbronn", street: "Gottlieb-Daimler-Strasse 9", zip: "74076", town: "Heilbronn", phone: "+49 7131 92290", fax: "+49 7131 922929", email: nil, website: "https://www.koelle-zoo.de", opening: "Mo-Sa: 10.00 - 20.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 39, lat: 49.019409, lon: 8.465778, name: "Kölle-Zoo Karlsruhe", street: "Am Storrenacker 3", zip: "76139", town: "Karlsruhe", phone: "+49 721 625250", fax: "+49 721 6252525", email: nil, website: "https://www.koelle-zoo.de", opening: "Mo-Sa: 10.00 - 20.00 Uhr", ladenflaecheMeerwasser: 0)
                do {
                    if let i = addShop(index: 40, lat: 49.487887, lon: 8.352751, name: "Kölle-Zoo Ludwighafen-Oggersheim", street: "Oderstraﬂe 3b", zip: "67071", town: "Ludwigshafen-Oggersheim", phone: "+49 621 54930230", fax: "+49 621 54930259", email: nil, website: "https://www.koelle-zoo.de", opening: "Mo-Sa: 10.00 - 20.00 Uhr", ladenflaecheMeerwasser: 0) {
                        i.setValue("koelles1.jpg", forKey: "bild1")
                        i.setValue("koelles2.jpg", forKey: "bild2")
                    }
                }
                do {
                    if let i = addShop(index: 41, lat: 48.150038, lon: 11.442309, name: "Kölle-Zoo München", street: "Stockacher Strasse 5", zip: "67071", town: "München", phone: "+49 89 88951840", fax: "+49 89 889518469", email: nil, website: "https://www.koelle-zoo.de", opening: "Mo-Sa: 10.00 - 20.00 Uhr", ladenflaecheMeerwasser: 0) {
                        i.setValue("koellem1.jpg", forKey: "bild1")
                        i.setValue("koellem2.jpg", forKey: "bild2")
                    }
                }
                _ = addShop(index: 42, lat: 51.933311, lon: 7.632681, name: "Kölle-Zoo Münster", street: "Robert-Bosch-Strasse 2-4", zip: "48153", town: "Münster", phone: "+49 251 27077730", fax: "+49 251 27077731", email: nil, website: "https://www.koelle-zoo.de", opening: "Mo-Sa: 10.00 - 20.00 Uhr", ladenflaecheMeerwasser: 0)
                do {
                    if let i = addShop(index: 43, lat: 49.434966, lon: 11.040248, name: "Kölle-Zoo Nürnberg", street: "Konstanzenstrasse 86-88", zip: "90439", town: "Nürnberg", phone: "+49 911 2492130", fax: "+49 911 24921369", email: nil, website: "https://www.koelle-zoo.de", opening: "Mo-Sa: 9.00 - 20.00 Uhr", ladenflaecheMeerwasser: 200) {
                        i.setValue(1800, forKey: "ladenflaecheSonstiges")
                        i.setValue(true, forKey: "ladenlokal")
                        i.setValue(true, forKey: "meerwasser")
                        i.setValue(true, forKey: "aquarien")
                        i.setValue(true, forKey: "terraristik")
                        i.setValue(true, forKey: "beleuchtung")
                        i.setValue(true, forKey: "technik")
                        i.setValue(true, forKey: "fische")
                        i.setValue(true, forKey: "steinkorallen")
                        i.setValue(true, forKey: "weichkorallen")
                        i.setValue(true, forKey: "futtertiere")
                        i.setValue(4, forKey: "gesamtSchaubeckenMWAnzahl")
                        i.setValue(1200, forKey: "gesamtSchaubeckenLiterMW")
                        i.setValue(10000, forKey: "gesamtVerkaufsbeckenLiterMW")
                        i.setValue(7, forKey: "gesamtSchaubeckenMWAnzahl")
                        i.setValue(1000, forKey: "gesamtSchaubeckenLiterSuess")
                        i.setValue(25000, forKey: "gesamtVerkaufsbeckenLiterSuess")
                        i.setValue("Hunde und Katzen Zubehör + Nahrung\nVogel und Nager Zubehör + Nahrung\nOriginal Handselektierte Japankoi + Zubehör und Technik\nLebendgestein im einzelkreislauf\nNachzuchtkorallen der Firma Wendel.", forKey: "sonstigeSortimente")
                        i.setValue("Der Kölle-Zoo in Nürnberg liegt verkehrsgünstig in Nürnberg-St. Leonhard in der Konstanzenstraße/ Ecke Geisseestraße gegenüber Max Bahr und ist montags bis samstags von 10 bis 20 Uhr geöffnet. Kostenlose Parkplätze befinden sich direkt am Haus.\nIm Erlebnis-Zoofachmarkt in der Konstanzenstraße tummeln sich rund 20.000 Tiere der unterschiedlichsten Arten in exotischem Ambiente auf rund 2.000 m².\nDer Nürnberger Fachmarkt mit Tierarztpraxis, Hundeboutique und Japankoi-Schauteich bietet in der Terraristik ein besonderes Hightlight: Die exklusiven Piebald-Königspythons. Das umfassende Tierfutter- und Zubehörangebot lässt keine Wünsche offen. Die Terraristik ist neben Aquaristik, Gartenteich, Hund, Katze, Vogel und Kleintiere eines der vielen Fachgebiete des Kölle-Zoo.\nUnsere Meerwasser Anlage erreicht durch die Filterung mit hochmodernen Papierfiltern und Amalgam UV Tauchstrahler ein bisher in Franken noch nie da gewesenes Niveau.", forKey: "eigenerText")
                        i.setValue("koellen1.jpg", forKey: "bild1")
                        i.setValue("koellen2.jpg", forKey: "bild2")
                        i.setValue("koellen3.jpg", forKey: "bild3")
                    }
                }
                _ = addShop(index: 44, lat: 48.842562, lon: 9.137725, name: "Kölle-Zoo Stuttgart-Zuffenhausen", street: "Schwieberdinger Strasse 230", zip: "70435", town: "Stuttgart-Zuffenhausen", phone: "+49 711 9809980", fax: "+49 711 98099888", email: nil, website: "https://www.koelle-zoo.de", opening: "Mo-Sa: 9.00 - 20.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 46, lat: 48.080050, lon: 8.501728, name: "Kölle-Zoo GmbH Villingen-Schwenningen", street: "Neuer Markt 10", zip: "78052", town: "Villingen-Schwenningen", phone: "+49 7721 408430", fax: nil, email: nil, website: "https://www.koelle-zoo.de", opening: "Mo-Fa: 10.00 - 19.00 Uhr\nSa: 10.00 - 18.00", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 45, lat: 47.590681, lon: 7.593289, name: "Kölle-Zoo Weil am Rhein", street: "Hauptstrasse 435", zip: "79576", town: "Weil am Rhein", phone: "+49 7621 570030", fax: "+49 7621 5700369", email: nil, website: "https://www.koelle-zoo.de", opening: "Mo-Sa: 9.00 - 20.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 46, lat: 49.896473, lon: 8.612754, name: "Kölle-Zoo Weiterstadt", street: "Robert-Koch-Strasse 1a", zip: "64331", town: "Weiterstadt", phone: "+49 6151 137380", fax: "+49 6151 1373879", email: nil, website: "https://www.koelle-zoo.de", opening: "Mo-Sa: 10.00 - 20.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 46, lat: 49.821822, lon: 9.981269, name: "Kölle-Zoo GmbH & Co. KG Würzburg", street: "Mainfrankenhöhe 6 / Im IKEA-Homepark", zip: "97078", town: "Würzburg", phone: "+49 931 2995490", fax: nil, email: nil, website: "https://www.koelle-zoo.de", opening: "Mo-Sa: 10.00 - 20.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 47, lat: 52.474831, lon: 13.322837, name: "Berliner Seewasser Center", street: "Südwestkorso 11a", zip: "12161", town: "Berlin", phone: "+49 30 8219614", fax: nil, email: "Kontakt@Berliner-Seewasser-Center.de", website: "www.berliner-seewasser-center.de", opening: "Mo-Fr: 12.00 - 18.30 Uhr\nDi: geschlossen\nSa: 10.00 - 14.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 48, lat: 51.606534, lon: 7.513237, name: "MEGAZOO Lünen", street: "Kupferstrasse 62", zip: "44532", town: "Lünen", phone: "+49 2306 928010", fax: nil, email: "luenen@megazoo.de", website: "https://www.megazoo.de/d-west/filialen/luenen", opening: "Mo-Fr: 9.30 - 19.00 Uhr\nSa: 9.30 - 16.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 49, lat: 51.442242, lon: 6.747504, name: "MEGAZOO Duisburg", street: "Albertstrasse 6", zip: "47059", town: "Duisburg", phone: "+49 203 932124", fax: nil, email: "duisburg@megazoo.de", website: "www.megazoo.de/d-west/filialen/duisburg", opening: "Mo-Fr: 9.30 - 20.00 Uhr\nSa: 10.00 - 19.00 Uhr", ladenflaecheMeerwasser: 0)
                // vermutlich kein Ladenlokal mehr ?
//                _ = addShop(index: 50, lat: 51.153529, lon: 7.063742, name: "Aquaristik Stratmann", street: "Neuenhofer Strasse 15a", zip: "42657", town: "Solingen", phone: "+49 212 811866", fax: nil, email: "info@aquaristik-stratmann.de", website: "www.aquaristik-stratmann.de", opening: "Mo,Mi,Do,Fr: 12.00 - 19.00 Uhr\nDi: 15.00 - 19.00 Uhr\nSa: 11.00 - 17.00 Uhr", ladenflaecheMeerwasser: 0)
                do {
                    if let i = addShop(index: 51, lat: 48.846583, lon: 9.133007, name: "Whitecorals Vertriebs GmbH", street: "Daimlerstrasse 27", zip: "70825", town: "Korntal-Münchingen", phone: "+49 711 50875454", fax: "+49 711 50875494", email: "info@whitecorals.de", website: "www.whitecorals.com", opening: "Mo-Fr: 14.00 - 19.00 Uhr\nSa: 10.00 - 16.00 Uhr", ladenflaecheMeerwasser: 150) {
                        i.setValue(250, forKey: "ladenflaecheSonstiges")
                        i.setValue(true, forKey: "ladenlokal")
                        i.setValue(true, forKey: "meerwasser")
                        i.setValue(true, forKey: "aquarien")
                        i.setValue(false, forKey: "terraristik")
                        i.setValue(true, forKey: "beleuchtung")
                        i.setValue(true, forKey: "technik")
                        i.setValue(true, forKey: "fische")
                        i.setValue(true, forKey: "steinkorallen")
                        i.setValue(true, forKey: "weichkorallen")
                        i.setValue(false, forKey: "futtertiere")
                        i.setValue(1, forKey: "gesamtSchaubeckenMWAnzahl")
                        i.setValue(500, forKey: "gesamtSchaubeckenLiterMW")
                        i.setValue(20000, forKey: "gesamtVerkaufsbeckenLiterMW")
                        i.setValue("Spezialist für seltene LPS und SPS Korallen, Zoanthus Krustenanemonen, Muscheln, Acanthastrea, Scolymia, Wirbellose mit einer riesigen Auswahl und wöchentlichen Großimporten. Frisches und speziell gehältertes Premium Lebendgestein immer vorrätig.\nMeerwasser-Technik: NYOS Sortiment, Abschäumer, Wirbelbettfilter, Kalkreaktoren, Lampen und Leuchten, Strömungspumpen, Frostfutter.\nAquarien Anlagen: Planung, Konzeption und Pflege von kleinen Anlagen bis hin zu großen Schaubecken.", forKey: "sonstigeSortimente")
                        i.setValue("Whitecorals.com - Premium Meerwasseraquaristik - Online-Shop für Korallenraritäten und exklusiver Importeur für Ultra-Korallen aus der ganzen Welt!\nWhitecorals ist ihr europäischer Top Lieferant für die seltenen Korallen dieser Welt. Während der letzten Jahre konnten wir ausgedehnte Lieferbeziehungen zu den Top-Korallen Exporteuren dieser Welt aufbauen. Deshalb können wir Sie stets mit handselektierte, qualitativ hochwertigen Korallen versorgen. Testen Sie uns und überzeugen sich von unserer Qualität. Wir garantieren lebende Ankunft oder Sie erhalten Ihr Geld zurück.", forKey: "eigenerText")
                    }
                }
                _ = addShop(index: 53, lat: 48.486374, lon: 10.850307, name: "Aquarubin Aquaristikcenter", street: "Aggensteinstrasse 8", zip: "86462", town: "Langweid", phone: "+49 8230 278424", fax: "+49 8230 278425", email: "info@aquarubin.de", website: "www.aquarubin.de", opening: "Mo,Di: 18.00 - 20.00 Uhr\nMo-Fr: 18.00 - 20.00 Uhr\nMi: geschlossen\nSa: 10.00 - 15.00 Uhr", ladenflaecheMeerwasser: 0)
                // Geschlossen
//                _ = addShop(index: 56, lat: 51.171732, lon: 6.635479, name: "Aquaristikcenter Neuss", street: "Lüttenglehnerstrasse 54", zip: "41472", town: "Neuss", phone: "+49 2131 980810", fax: "+49 2131 980811", email: "info@aquaristikcenter-neuss.de", website: "https://www.aquaristikcenter-neuss.de", opening: "Mo - Fr: 9.00 - 18.30 Uhr\nSa: 9.00 - 16.00 Uhr", ladenflaecheMeerwasser: 0)
                // Geschlossen
//                _ = addShop(index: 57, lat: 51.171642, lon: 6.635463, name: "planet fish", street: "Dorfstrasse 20", zip: "41540", town: "Dormagen", phone: "+49 2133 26107", fax: "+49 2133 26108", email: "info@planet-fish.de", website: "https://www.jonas-aquaristik.de", opening: "Mo - Fr: 12.00 - 19.00 Uhr\nSa: 9.00 - 18.00 Uhr", ladenflaecheMeerwasser: 0)
                // geschlossen
//                _ = addShop(index: 57, lat: 51.662308, lon: 6.644974, name: "CTN Aquaristik Wesel", street: "Am Spaltmannsfeld 6", zip: "46485", town: "Wesel", phone: "+49 281 83535", fax: "+49 281 83333", email: "info@ctn-wesel.de", website: "https://www.ctn-wesel.de", opening: "Mo - Fr: 10.00 - 18.30 Uhr\nSa: 10.00 - 16.00 Uhr", ladenflaecheMeerwasser: 0)
//                _ = addShop(index: 58, lat: 51.491538, lon: 6.801315, name: "Zoo Zajac GmbH", street: "Konrad-Adenauer-Ring 6", zip: "47167", town: "Duisburg", phone: "+49 203 450450", fax: "+49 203 4504545", email: "info@zajac.de", website: "https://www.zajac.de", opening: "Mo - Fr: 10.00 - 20.00 Uhr\nSa: 9.00 - 20.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 59, lat: 50.949966, lon: 6.955917, name: "Aqua Tropica", street: "Hansaring 102 – 104", zip: "50670", town: "Köln", phone: "+49 221 1395454", fax: "+49 221 13994832", email: "info@aquatropica.de", website: "https://www.aquatropica.de", opening: "Mo - Fr: 11.30 - 19.30 Uhr\nSa: 10.00 - 18.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 59, lat: 50.806877, lon: 6.159623, name: "Aquatop Grohs und Heuser GmbH", street: "St.-Jobser-Strasse 57", zip: "52146", town: "Würselen", phone: "+49 2405 407070", fax: "+49 2405 4070750", email: "info@aquatop-aachen.de", website: "https://www.aquatop-aachen.de", opening: "Mo - Fr: 10.00 - 20.00 Uhr\nSa: 9.30 - 18.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 60, lat: 50.737657, lon: 7.081729, name: "ZOO & Co. Bonn GmbH", street: "Bornheimer Straße 164", zip: "53119", town: "Bonn", phone: "+49 228 18035116", fax: "+49 228 18035118", email: "info@zooundco-bonn.de", website: "https://www.zooundco-bonn.de", opening: "Mo - Fr: 9.30 - 20.00 Uhr\nSa: 9.30 - 20.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 61, lat: 52.100645, lon: 7.616669, name: "Meerwasser Aquaristik Bartelt", street: "Lohesch 47", zip: "49525", town: "Lengerich", phone: "+49 5481 9455501", fax: "+49 5481 9455508", email: "Joerg@meerwasser-bartelt.de", website: "https://www.meerwasser-bartelt.de", opening: "Mo - Fr: 17.00 - 19.00 Uhr\nSa: 10.00 - 13.00 Uhr", ladenflaecheMeerwasser: 0, mobile: "+49 151 27520652")
                do {
                    if let i = addShop(index: 63, lat: 54.173239, lon: 10.188494, name: "Meerwasser-Center-Nettelsee", street: "Dorfstrasse 21", zip: "24250", town: "Nettelsee", phone: nil, fax: "+49 4302 964451", email: "mail@meerwassercenter.com", website: "https://www.meerwasser-bartelt.de", opening: "Di,Do,Fr: 14.00 - 19.00 Uhr\nSa: 10.00 - 14.00 Uhr", ladenflaecheMeerwasser: 0) {
                        i.setValue(15000, forKey: "gesamtVerkaufsbeckenLiterMW")
                    }
                }
                do {
                    if let i = addShop(index: 64, lat: 51.375191, lon: 10.133193, name: "Meerwasser & Zoofachgeschäft Schneider", street: "Petristraße 12", zip: "37308", town: "Heiligenstadt", phone: "+49 3606 602362", fax: "+49 3606 602362", email: "mail@meerwassercenter.com", website: "https://www.meerwasser-schneider.de", opening: "Di,Do,Fr: 9.00 - 18.00 Uhr\nSa: 9.00 - 12.00 Uhr", ladenflaecheMeerwasser: 0) {
                        i.setValue(5000, forKey: "gesamtVerkaufsbeckenLiterMW")
                    }
                }
                do {
                    if let i = addShop(index: 64, lat: 47.712415, lon: 10.328787, name: "Korallen-Center Kempten", street: "Duracherstraße 34", zip: "87437", town: "Kempten", phone: "+49 171 4768411", fax: "+49 3606 602362", email: "info@korallen-Riff.info", website: "http://www.korallen-riff.info", opening: "Mo - Do: 18.00 - 20.00 Uhr\nFr: 14.00 - 18.00 Uhr\nSa: 10.00 - 13.00 Uhr", ladenflaecheMeerwasser: 0) {
                        i.setValue(4000, forKey: "gesamtVerkaufsbeckenLiterMW")
                        i.setValue(10, forKey: "gesamtSchaubeckenMWAnzahl")
                    }
                }
                _ = addShop(index: 65, lat: 47.990051, lon: 7.856311, name: "Unter Wasser", street: "Schwarzwaldstraße 20", zip: "79102", town: "Freiburg", phone: "+49 761 5564844", fax: "+49 761 5565935", email: "info@unter-wasser-freiburg.de", website: "https://www.unter-wasser-freiburg.de", opening: "Mo - Fr: 10.00 - 19.00 Uhr\nSa: 10.00 - 16.00 Uhr", ladenflaecheMeerwasser: 0)
                // Geschlossen
//                _ = addShop(index: 66, lat: 51.029263, lon: 13.802535, name: "Zoo Kaiser", street: "Enderstraße 59", zip: "01277", town: "Dresden", phone: "+49 351 4121456", fax: "+49 351 2502624", email: "info@aquaristik-kaiser.de", website: "https://www.aquaristik-kaiser.de", opening: "Mo - Sa: 9.30 - 20.00 Uhr", ladenflaecheMeerwasser: 0)
                // Geschlossen
//                _ = addShop(index: 67, lat: 51.014754, lon: 13.677287, name: "Meeresspiegel", street: "Coschützer Straße 75", zip: "01705", town: "Freital", phone: "+49 351 6464933", fax: "+49 351 6464933", email: "info@meeresspiegel-aquaristik.de", website: "https://www.meeresspiegel-aquaristik.de", opening: "Mo,Di,Do,Fr: 13.00 - 18.00 Uhr\nSa: 10.00 - 14.00 Uhr", ladenflaecheMeerwasser: 0)
                // Geschlossen
//                do {
//                    if let i = addShop(index: 69, lat: 51.517014, lon: 14.755441, name: "Aquaristik-Service Meyer", street: "Am Berge 14", zip: "02957", town: "Krauschwitz", phone: "+49 35771 55536", fax: nil, email: "info@meeresaquaristik-meyer.com", website: "https://www.meeresaquaristik-meyer.com", opening: "Mi - Fr: 13.00 - 18.00 Uhr\nSa: 10.00 - 13.00 Uhr", ladenflaecheMeerwasser: 0) {
//                        i.setValue(5500, forKey: "gesamtVerkaufsbeckenLiterMW")
//                    }
//                }
                do {
                    if let i = addShop(index: 70, lat: 53.992087, lon: 12.04277, name: "Meerwasseraquaristik Rüttgardt", street: "Am Mühlenberg 1", zip: "18059", town: "Ziesendorf", phone: "+49 382 0771665", fax: nil, email: "meerwasser-ruettgardt@t-online.de", website: "http://meerwasser-aquarien.de", opening: "Mo - Fr: 16.00 - 20.00 Uhr\nSa: 10.00 - 14.00 Uhr", ladenflaecheMeerwasser: 0) {
                        i.setValue(27000, forKey: "gesamtVerkaufsbeckenLiterMW")
                        i.setValue(700, forKey: "gesamtSchaubeckenLiterMW")
                    }
                }
                // Geschlossen
//                do {
//                    if let i = addShop(index: 71, lat: 51.083543, lon: 13.449352, name: "Myriff-Aquaristik", street: "Alter Viehweg 8", zip: "01665", town: "Triebischtal", phone: "+49 35245 18403", fax: nil, email: "myriff@gmx.de", website: "https://www.myriff.de", opening: "nach Vereibarung", ladenflaecheMeerwasser: 0) {
//                        i.setValue(5000, forKey: "gesamtVerkaufsbeckenLiterMW")
//                    }
//                }
                // Geschlossen
//                do {
//                    if let i = addShop(index: 72, lat: 52.042028, lon: 11.588801, name: "MZM Meerwasserzentrum", street: "Mühlenbreite 1", zip: "39171", town: "Sülzetal", phone: "+49 09205 45547", fax: "+49 09205 21529", email: "info@meerwasserzentrum-md.de", website: "https://www.meerwasserzentrum-md.de", opening: "Mo - Do: 16.00 - 19.00 Uhr\nFr: 14.00 - 19.00 Uhr\nSa: 10.00 - 14.00 Uhr", ladenflaecheMeerwasser: 0) {
//                        i.setValue(10000, forKey: "gesamtVerkaufsbeckenLiterMW")
//                    }
//                }
                // gschlossen? keine Info mehr aufindbar
//                _ = addShop(index: 73, lat: 51.430842, lon: 11.983997, name: "Meerwasserweb", street: "Merseburger Straße 402", zip: "06132", town: "Halle", phone: "+49 345 6858554", fax: "+49 345 6858557", email: "info@meerwasserweb.de", website: "https://www.meerwasserweb.de", opening: "Mo - Fr: 14.00 - 19.00 Uhr\nSa: 9.00 - 14.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 75, lat: 49.471844, lon: 7.251567, name: "Aquaristik-Service St. Wendel", street: "Fasanenweg 8", zip: "66606", town: "St. Wendel", phone: "+49 178 3427735", fax: "+49 6856 892717", email: "info@aquaristik-service-st-wendel.de", website: "https://www.aquarienbau-saar.de", opening: "Mo,Mi,Do,Fr: 17.00 - 20.00 Uhr\nSa: 10.00 - 16.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 77, lat: 49.406094, lon: 6.914161, name: "Zoofachgeschäft Silbermann", street: "Saarbrückerstraße 37", zip: "66822", town: "Lebach", phone: "+49 6881 2594", fax: "+49 6881 1709", email: "info@aquaristik-silbermann.de", website: "https://www.zoo-silbermann.de", opening: "Mo - Fr: 9.00 - 19.00 Uhr\nSa: 9.00 - 16.00 Uhr", ladenflaecheMeerwasser: 0)
                // Geschlossen
//                _ = addShop(index: 78, lat: 49.915952, lon: 8.182336, name: "AQUATROP Zoofachgeschäft", street: "Am Schäferbrunnen 19", zip: "55268", town: "Nieder-Olm", phone: "+49 6136 3300", fax: "+49 6136 7858", email: "grawitz@aquatrop.com", website: "https://www.aquatrop.de", opening: "Mo,Di,Do,Fr: 10.00 - 18.00 Uhr\nMi: 14.00 - 18.00 Uhr\nSa: 10.00 - 14.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 79, lat: 50.015825, lon: 8.284243, name: "Seewasser Lerbs", street: "General-Mudra-Straße 33", zip: "55252", town: "Mz-Kastel", phone: "+49 6134 22925", fax: "+49 6134 287939", email: "info@seewasser-lerbs.de", website: "https://www.seewasser-lerbs.de", opening: "Di - Fr: 10.00 - 17.00 Uhr\nSa: 9.00 - 14.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 80, lat: 48.98673, lon: 8.253232, name: "marine art", street: "Kehlstraße 6", zip: "76776", town: "Neuburg", phone: "+49 7273 919170", fax: "+49 7273 919171", email: "info@marineart.de", website: "https://www.marineart.de", opening: "Mo,Fr: 15.00 - 19.00 Uhr\nDo: 15.00 - 21.00 Uhr\nSa: 10.00 - 14.00 Uhr", ladenflaecheMeerwasser: 0)
                do {
                    if let i = addShop(index: 81, lat: 51.584929, lon: 7.034659, name: "BURDA´S TIERWELT GmbH", street: "Buschgrundstraße 29", zip: "45894", town: "Gelsenkirchen", phone: "+49 209 30545", fax: "+49 209 394275", email: "burdas-tierwelt@t-online.de", website: "https://www.burdas-tierwelt.de", opening: "Mo - Fr: 9.30 - 19.00 Uhr\nSa: 9.30 - 16.00 Uhr", ladenflaecheMeerwasser: 0) {
                        i.setValue(30000, forKey: "gesamtVerkaufsbeckenLiterMW")
                    }
                }
                _ = addShop(index: 82, lat: 51.66099, lon: 8.440247, name: "WuW Aquaristik", street: "Westenfeld 5", zip: "59590", town: "Geseke-Ehringhausen", phone: "+49 2942 5335", fax: "+49 2942 5330", email: "info@wuw-aquaristik.de ", website: "https://www.wuw-aquaristik.de", opening: "Mo - Fr: 17.00 - 20.00 Uhr\nSa (Oktober bis April): 14.00 - 16.00 Uhr\nSa (Mai bis September): 12.30 - 14.00 Uhr", ladenflaecheMeerwasser: 0)
                // Geschlossen
//                _ = addShop(index: 83, lat: 51.439016, lon: 7.025096, name: "ZOO - BECKE e.K.", street: "Rellinghauser Strasse 186", zip: "45136", town: "Essen", phone: "+49 201 252211", fax: nil, email: "INFO@ZOO-BECKE.DE", website: "https://www.zoo-becke.de", opening: "Mo - Do: 10.00 - 19.00 Uhr\nFr: 9.30 - 19.00 Uhr\nSa: 9.30 - 16.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 85, lat: 52.410712, lon: 9.456632, name: "Tropical Dreams", street: "Lise-Meitner-Straße 12", zip: "31515", town: "Wunstorf", phone: "+49 5031 176392", fax: "+49 5031 176391", email: "martin@tropical-dreams.de", website: "https://www.tropical-dreams.de", opening: "Mo - Fr: 13.30 - 18.30 Uhr\nSa: 10.00 - 14.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 86, lat: 47.672461, lon: 9.159572, name: "Aquaristik- Pascal", street: "Reichenauerstraße 55", zip: "78467", town: "Konstanz", phone: "+49 7531 361555", fax: "+49 7531 361551", email: "info@aquaristik-pascal.de", website: "https://www.aquaristik-pascal.de", opening: "Di - Fr: 12.30 - 19.00 Uhr\nSa: 9.30 - 16.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 87, lat: 49.077506, lon: 8.378722, name: "Zoafanatics", street: "Benzstraße 6", zip: "76344", town: "Eggenstein", phone: "+49 151 29110904", fax: nil, email: nil, website: "http://www.zoafanatics.de", opening: "nach Vereinbarung", ladenflaecheMeerwasser: 0)
                do {
                    if let i = addShop(index: 89, lat: 53.136271, lon: 8.228851, name: "aquadesign GmbH", street: "Stedinger Strasse 83", zip: "26135", town: "Oldenburg", phone: "+49 441 43950", fax: "+49 441 4860876", email: "info@aquadesign.de", website: "https://www.aquadesign.de", opening: "Mo - Fr: 10.00 - 19.00 Uhr\nSa: 10.00 - 16.00 Uhr", ladenflaecheMeerwasser: 0) {
                        i.setValue(25000, forKey: "gesamtVerkaufsbeckenLiterMW")
                    }
                }
                _ = addShop(index: 91, lat: 53.509455, lon: 10.479332, name: "Aquaristik Schwarzenbek", street: "Rudolf-Kinau-Straße 9", zip: "21493", town: "Schwarzenbek", phone: "+49 4151 8668867", fax: "+49 4151 8668868", email: "aquaristik-schwarzenbek@web.de", website: "http://www.aquaristik-schwarzenbek.de", opening: "Mo, Mi, Fr: 17.00 - 20.00 Uhr\nSa: 10.00 - 16.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 92, lat: 50.605495, lon: 8.793929, name: "Holly Aquaristik", street: "Karlsbader Straße 3a", zip: "35418", town: "Großen-Buseck", phone: "+49 6408 7961", fax: "+49 6408 940705", email: "info@hollyaquaristik.de", website: "https://www.hollyaquaristik.de", opening: "Mo,Di,Do,Fr: 15.00 - 19.00 Uhr\nSa: 10.00 - 14.00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 94, lat: 52.320455, lon: 9.796414, name: "Das Futterhaus", street: "Karlsruher Strasse 8", zip: "30880", town: "Laatzen", phone: "+49 511 8485450", fax: nil, email: "fh1361@futterhaus.de", website: "https://www.futterhaus.de", opening: "Mo - Fr: 9.00 - 19.00 Uhr\nSa: 9.00 - 18.00 Uhr", ladenflaecheMeerwasser: 0)
                // geschlossen
//                do {
//                    if let _ = addShop(index: 96, lat: 48.255538, lon: 11.613214, name: "Natural Reef Design - Meerwasseconcept Store", street: "Robert-Bosch-Strasse 12", zip: "85221", town: "Dachau", phone: "+49 89 3118846", fax: "+49 5363 3115074", email: "borisbielan@aol.com", website: "https://www.natural-reef-design.com", opening: "Mi, Fr: 12.30 - 18.00 Uhr\nDo: 12.30 - 20.00 Uhr\nSa: 10.00 - 14.00 Uhr", ladenflaecheMeerwasser: 100) {
//                        // no additional fields
//                    }
//                }
                _ = addShop(index: 97, lat: 48.552431, lon: 11.266331, name: "AQUARISTIKSHOP & HEIMTIERBEDARF MAIR", street: "Augsburger Straße 24", zip: "86529", town: "Schrobenhausen", phone: "+49 8252 881280", fax: "+49 8252 881281", email: "kontakt@aqua-pond24.de", website: "https://www.aqua-pond24.de", opening: "Mo, Di, Do, Fr: 09.30 - 13.00 Uhr / 14:00 - 18:30 \nSa: 09.30 - 13.00 Uhr", ladenflaecheMeerwasser: 0)
//                _ = addShop(index: 98, lat: 53.143806, lon: 8.909632, name: "Meerwasser-Outlet", street: "Hauptstraße 78", zip: "28865", town: "Lilienthal", phone: nil, fax: nil, email: "Info@meerwasser-outlet.de", website: "https://www.meerwasser-outlet.de", opening: "Mo, Mi: 11.00 - 19.00 Uhr\nDo. 15:00 - 20:00\nFr. 12:00 - 20:00\nSa: 11.00 - 18.00 Uhr", ladenflaecheMeerwasser: 0, mobile: "+49 173 2403068")
//                do {
//                    if let i = addShop(index: 99, lat: 48.554807, lon: 9.261298, name: "Korallen-Outlet GbR", street: "Industriestrasse 32", zip: "72585", town: "Riederich", phone: "+49 7123 3077460", fax: "+49 7123 3077461", email: "Info@korallen-outlet.de", website: "https://www.korallen-outlet.de/", opening: "Mo-Fr: 13.00 - 18.00 Uhr\nSa. 10:00 - 16:00 Uhr", ladenflaecheMeerwasser: 425) {
//                        i.setValue(3, forKey: "gesamtSchaubeckenMWAnzahl")
//                        i.setValue(4750, forKey: "gesamtSchaubeckenLiterMW")
//                        i.setValue(15000, forKey: "gesamtVerkaufsbeckenLiterMW")
//                    }
//                }
                _ = addShop(index: 101, lat: 52.013758, lon: 8.772575, name: "Annas Meerwasserwelt", street: "Wellbrede 4", zip: "32791", town: "Lage", phone: "+49 5232 921836", fax: "+49 170 4800119", email: "mail@annas-meerwasserwelt.de", website: "https://www.annas-meerwasserwelt.de", opening: "Sa. 10:00 - 16:00 Uhr", ladenflaecheMeerwasser: 0)
                // geschlossen
//                _ = addShop(index: 102, lat: 49.390941, lon: 12.127234, name: "Aquaristik & Zoo Singer", street: "Böttgerstrasse 46", zip: "92521", town: "Schwarzenfeld", phone: "+49 5232 921836", fax: "+49 170 4800119", email: "aquaristik.singer@t-online.de", website: "https://www.aquaristik-singer.de", opening: "Mo.-Di./Do.-Fr.: 09.00 - 18.30 Uhr\nSa. (Sep.-Mai): 09:00 - 15:30 Uhr\nSa. (Jun.-Aug.): 09:00 - 13:00 Uhr", ladenflaecheMeerwasser: 0)
                _ = addShop(index: 103, lat: 51.493595, lon: 9.382727, name: "Terra-Tropic Zoo - Joachim Bete", street: "Neue Strasse 4", zip: "34369", town: "Hofgeismar", phone: "+49 5671 7799123", fax: "+49 5671 7799124", email: nil, website: "https://www.terra-tropiczoo.de", opening: "Di.-Fr.: 10.00 - 13.00 Uhr / 14.30 - 18.00 Uhr\nSa.: 10:00 - 14:00 Uhr", ladenflaecheMeerwasser: 0)
                // geschlossen
//                do {
//                    if let i = addShop(index: 104, lat: 53.078160, lon: 8.942580, name: "CoralSea-Systems UG", street: "Schevemoorer Landstraße 12", zip: "28325", town: "Bremen", phone: "+49 421 84740443", fax: "+49 421 17537855", email: "shop@coralsea.de", website: "https://www.coralsea-systems.de", opening: "Mo.,Di.,Do.,Fr.: 14.00 - 19.00 Uhr\nSa.: 10.00 - 16.00 Uhr", ladenflaecheMeerwasser: 300) {
//                        i.setValue(12000, forKey: "gesamtVerkaufsbeckenLiterMW")
//                    }
//                }
                do {
                    if let i = addShop(index: 105, lat: 53.605894, lon: 10.077231, name: "Atlantis Aquarium GmbH", street: "Maimoorweg 44", zip: "22179", town: "Hamburg", phone: "+49 40 63707087", fax: "+49 40 63707091", email: "info@atlantis-aquarium.de", website: nil, opening: "Mo-Fr: 12.00 - 20.00 Uhr\nSa: 10.00 - 16.00 Uhr", ladenflaecheMeerwasser: 300) {
                        i.setValue(250, forKey: "gesamtSchaubeckenMWAnzahl")
                    }
                }

                try context.save()
            }
        } catch {
            print("Seeding check failed: \(error)")
        }
    }
}

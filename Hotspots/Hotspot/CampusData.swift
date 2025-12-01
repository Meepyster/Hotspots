import Foundation
import CoreLocation

struct CampusLocation: Identifiable {
  let id = UUID()
  let name: String
  let latitude: Double
  let longitude: Double
  
  var coordinate: CLLocationCoordinate2D {
    CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
  }
}

struct CampusData {
  static let locations: [CampusLocation] = [
    CampusLocation(name: "The Old Well", latitude: 35.91206, longitude: -79.05124),
    CampusLocation(name: "The Pit", latitude: 35.91014, longitude: -79.04858),
    CampusLocation(name: "Morehead-Patterson Bell Tower", latitude: 35.90862, longitude: -79.04922),
    CampusLocation(name: "Morehead Planetarium", latitude: 35.91393, longitude: -79.05051),
    CampusLocation(name: "Carolina Union", latitude: 35.91022, longitude: -79.04771),
    CampusLocation(name: "Lenoir Dining Hall", latitude: 35.91058, longitude: -79.04872),
    CampusLocation(name: "Coker Arboretum", latitude: 35.91379, longitude: -79.04906),
    CampusLocation(name: "Forest Theatre", latitude: 35.91341, longitude: -79.04489),
    CampusLocation(name: "Polk Place (The Quad)", latitude: 35.91062, longitude: -79.05038),
    CampusLocation(name: "McCorkle Place", latitude: 35.91308, longitude: -79.05176),

    CampusLocation(name: "Davis Library", latitude: 35.91093, longitude: -79.04792),
    CampusLocation(name: "Wilson Library", latitude: 35.90954, longitude: -79.04979),
    CampusLocation(name: "Undergraduate Library", latitude: 35.90976, longitude: -79.04904),
    CampusLocation(name: "Health Sciences Library", latitude: 35.90572, longitude: -79.05293),

    CampusLocation(name: "Dean Smith Center", latitude: 35.89948, longitude: -79.04383),
    CampusLocation(name: "Kenan Memorial Stadium", latitude: 35.90693, longitude: -79.04789),
    CampusLocation(name: "Carmichael Arena", latitude: 35.90964, longitude: -79.04527),
    CampusLocation(name: "Boshamer Stadium", latitude: 35.90620, longitude: -79.04306),
    CampusLocation(name: "Woollen Gym", latitude: 35.90959, longitude: -79.04591),
    CampusLocation(name: "Rams Head Rec Center", latitude: 35.90572, longitude: -79.04626),
    CampusLocation(name: "Hooker Fields", latitude: 35.90987, longitude: -79.04383),

    CampusLocation(name: "Sitterson Hall", latitude: 35.90996, longitude: -79.05330),
    CampusLocation(name: "Phillips Hall", latitude: 35.91087, longitude: -79.05274),
    CampusLocation(name: "Carroll Hall", latitude: 35.91023, longitude: -79.05191),
    CampusLocation(name: "Peabody Hall", latitude: 35.91066, longitude: -79.05363),
    CampusLocation(name: "FedEx Global Education Center", latitude: 35.90804, longitude: -79.05401),
    CampusLocation(name: "Kenan-Flagler Business School", latitude: 35.89967, longitude: -79.04621),
    CampusLocation(name: "Genome Sciences Building", latitude: 35.90751, longitude: -79.05070),
    CampusLocation(name: "Murray Hall", latitude: 35.90963, longitude: -79.05173),
    
    CampusLocation(name: "Ackland Art Museum", latitude: 35.91256, longitude: -79.05504),
    CampusLocation(name: "Memorial Hall", latitude: 35.91122, longitude: -79.05206)
  ]
}

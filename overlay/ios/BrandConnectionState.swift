import Foundation

/// Presentation only. A remembered encryption session does not mean a peer is reachable.
enum BrandConnectionState {
    enum Route { case nearby, internet, offline }

    static func privateStatus(route: Route, secured: Bool, connecting: Bool = false) -> String {
        switch route {
        case .offline: return secured ? "brand.dm.status.encrypted_offline" : "brand.dm.status_out_of_range"
        case .internet: return "brand.dm.status_internet"
        case .nearby:
            if secured { return "brand.dm.status_encrypted_in_range" }
            return connecting ? "brand.dm.status_connecting" : "brand.dm.status_in_range"
        }
    }
}

enum BrandRadioState: String {
    case unavailable, denied, off, starting, ready, peers

    var titleKey: String { "brand.diagnostic.\(rawValue)" }
    var helpKey: String { "brand.diagnostic.\(rawValue).help" }

    static func resolve(available: Bool, authorized: Bool, enabled: Bool?, peers: Int) -> Self {
        if !available { return .unavailable }
        if !authorized { return .denied }
        guard let enabled else { return .starting }
        if !enabled { return .off }
        return peers > 0 ? .peers : .ready
    }
}

import SwiftUI
import Capacitor

public struct CapacitorView: UIViewControllerRepresentable {
    public func makeUIViewController(context: Context) -> CAPBridgeViewController {
        CadenceBridgeViewController() // registers the app's own plugins (AppSignIn.swift)
    }

    public func updateUIViewController(_ vc: CAPBridgeViewController, context: Context) {}
}

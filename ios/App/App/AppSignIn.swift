import AuthenticationServices
import Capacitor
import UIKit

// Signing in with Google inside the app (the website's src/lib/app-signin-data.ts).
// Google won't sign in inside the app's own web view, so the website's /app-signin page opens in
// Apple's sign-in window (ASWebAuthenticationSession). When that page goes to the app's link
// (app.mydailycadence.cadence://signin#…), the window closes itself and hands the link back here,
// so nothing depends on the phone reopening the app. The link carries the session sealed for this
// app only (see app-signin.ts on the website).

@objc(AppSignInPlugin)
public class AppSignInPlugin: CAPPlugin, CAPBridgedPlugin, ASWebAuthenticationPresentationContextProviding {
    public let identifier = "AppSignInPlugin"
    public let jsName = "AppSignIn"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "start", returnType: CAPPluginReturnPromise)
    ]

    private var session: ASWebAuthenticationSession?

    /// start({ url, callbackScheme }) → { url } once the page goes to callbackScheme://…
    @objc func start(_ call: CAPPluginCall) {
        guard let raw = call.getString("url"), let url = URL(string: raw),
              url.scheme == "https",
              let scheme = call.getString("callbackScheme"), !scheme.isEmpty
        else {
            call.reject("A sign-in page and the app's link are needed.")
            return
        }
        DispatchQueue.main.async {
            self.session?.cancel()
            let session = ASWebAuthenticationSession(url: url, callbackURLScheme: scheme) { result, error in
                self.session = nil
                if let result {
                    call.resolve(["url": result.absoluteString])
                } else if let error = error as? ASWebAuthenticationSessionError, error.code == .canceledLogin {
                    call.reject("Google sign-in was cancelled.", "CANCELLED")
                } else {
                    call.reject(error?.localizedDescription ?? "Sign-in didn't work. Please try again.")
                }
            }
            session.presentationContextProvider = self
            session.prefersEphemeralWebBrowserSession = false
            self.session = session
            if !session.start() {
                self.session = nil
                call.reject("Couldn't open the sign-in window. Please try again.")
            }
        }
    }

    public func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        bridge?.viewController?.view.window ?? ASPresentationAnchor()
    }
}

/// The app's web view, with the app's own plugins registered.
class CadenceBridgeViewController: CAPBridgeViewController {
    override open func capacitorDidLoad() {
        bridge?.registerPluginInstance(AppSignInPlugin())
        bridge?.registerPluginInstance(PhoneCalendarPlugin()) // PhoneCalendar.swift
    }
}

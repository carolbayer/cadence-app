import Capacitor
import EventKit
import Foundation

// Meetings from your calendar (the website's src/lib/calendar-meetings.ts and
// src/components/calendar-meetings.tsx). Reads the calendars already on the phone (Google,
// Outlook, iCloud) so Home can offer meetings with the agent's contacts to count as See touches.
// Read only: nothing is written to the calendar, and the events go only to the Cadence page in
// this app, which keeps them on the phone (only the meetings the agent approves are saved).
//
// status() → { state }, requestAccess() → { state }: "granted", "prompt" or "denied".
// events({ from, to }) → { events: [{ id, title, start, end, allDay, attendees: [{ name, email, isMe }] }] }
// for at most 31 days, cancelled events left out.

@objc(PhoneCalendarPlugin)
public class PhoneCalendarPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "PhoneCalendarPlugin"
    public let jsName = "PhoneCalendar"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "status", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "requestAccess", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "events", returnType: CAPPluginReturnPromise),
    ]

    private let store = EKEventStore()

    private func state() -> String {
        let status = EKEventStore.authorizationStatus(for: .event)
        switch status {
        case .notDetermined:
            return "prompt"
        case .restricted, .denied:
            return "denied"
        default:
            if #available(iOS 17.0, *) {
                return status == .fullAccess ? "granted" : "denied"
            }
            return status == .authorized ? "granted" : "denied"
        }
    }

    @objc func status(_ call: CAPPluginCall) {
        call.resolve(["state": state()])
    }

    /// Asks the phone once; after that iOS answers without asking (changed in the phone's Settings).
    @objc func requestAccess(_ call: CAPPluginCall) {
        let done: (Bool, Error?) -> Void = { _, _ in
            call.resolve(["state": self.state()])
        }
        if #available(iOS 17.0, *) {
            store.requestFullAccessToEvents(completion: done)
        } else {
            store.requestAccess(to: .event, completion: done)
        }
    }

    @objc func events(_ call: CAPPluginCall) {
        guard state() == "granted" else {
            call.reject("Calendar access isn't allowed.", "DENIED")
            return
        }
        guard let from = Self.date(call.getString("from")), let to = Self.date(call.getString("to")),
              from < to, to.timeIntervalSince(from) <= 31 * 24 * 3600
        else {
            call.reject("A from and to date, at most 31 days apart, are needed.")
            return
        }
        let iso = ISO8601DateFormatter()
        let predicate = store.predicateForEvents(withStart: from, end: to, calendars: nil)
        let events: [[String: Any]] = store.events(matching: predicate)
            .filter { $0.status != .canceled }
            .map { event in
                let people: [[String: Any]] = (event.attendees ?? []).map { p in
                    let link = p.url.absoluteString
                    let email = link.lowercased().hasPrefix("mailto:") ? String(link.dropFirst(7)) : ""
                    return [
                        "name": p.name ?? "",
                        "email": email.removingPercentEncoding ?? email,
                        "isMe": p.isCurrentUser,
                    ]
                }
                return [
                    "id": event.calendarItemIdentifier,
                    "title": event.title ?? "",
                    "start": iso.string(from: event.startDate),
                    "end": iso.string(from: event.endDate),
                    "allDay": event.isAllDay,
                    "attendees": people,
                ]
            }
        call.resolve(["events": events])
    }

    /// An ISO date from the page, with or without fractional seconds (JavaScript's toISOString has them).
    private static func date(_ s: String?) -> Date? {
        guard let s else { return nil }
        let plain = ISO8601DateFormatter()
        if let d = plain.date(from: s) { return d }
        let fractional = ISO8601DateFormatter()
        fractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return fractional.date(from: s)
    }
}

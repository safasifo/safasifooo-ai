import CoreLocation
import Foundation

/// The only owner of Core Location. Samples are passed on unchanged.
final class LocationService: NSObject, CLLocationManagerDelegate {
  private let manager = CLLocationManager()
  private var waiting: [CheckedContinuation<Void, Never>] = []
  private(set) var last: CLLocation?
  var onFix: ((CLLocation) -> Void)?

  /// Must be created on the main thread, which Core Location calls back on.
  override init() {
    super.init()
    manager.delegate = self
    manager.desiredAccuracy = kCLLocationAccuracyBestForNavigation
    manager.distanceFilter = kCLDistanceFilterNone
    manager.activityType = .automotiveNavigation
    manager.pausesLocationUpdatesAutomatically = false
  }

  var permission: PermissionState {
    switch manager.authorizationStatus {
    case .notDetermined: return .notDetermined
    case .authorizedAlways, .authorizedWhenInUse:
      return manager.accuracyAuthorization == .fullAccuracy ? .granted : .reduced
    default: return .denied
    }
  }

  @MainActor
  func request() async {
    guard manager.authorizationStatus == .notDetermined else { return }
    await withCheckedContinuation { c in
      waiting.append(c)
      manager.requestWhenInUseAuthorization()
    }
  }

  func start() { DispatchQueue.main.async { self.manager.startUpdatingLocation() } }
  func stop() {
    DispatchQueue.main.async {
      self.manager.stopUpdatingLocation()
      self.last = nil
    }
  }

  func locationManagerDidChangeAuthorization(_ m: CLLocationManager) {
    guard m.authorizationStatus != .notDetermined else { return }
    let w = waiting
    waiting = []
    w.forEach { $0.resume() }
  }

  func locationManager(_ m: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    for l in locations {
      // Core Location first replays a cached position. A negative accuracy
      // marks an invalid coordinate.
      guard l.horizontalAccuracy >= 0, -l.timestamp.timeIntervalSinceNow < 10 else { continue }
      last = l
      onFix?(l)
    }
  }

  func locationManager(_ m: CLLocationManager, didFailWithError error: Error) {
    // "Location unknown" is temporary and the next sample follows by itself.
  }
}

extension CLLocation {
  /// Unknown speed and course stay unknown. They are never zero.
  var native: NativeFix {
    NativeFix(
      utcUs: SurveyClock.us(timestamp),
      lat: coordinate.latitude,
      lon: coordinate.longitude,
      haccM: horizontalAccuracy,
      altitudeM: verticalAccuracy > 0 ? altitude : nil,
      speedMps: speed >= 0 ? speed : nil,
      courseDeg: course >= 0 ? course : nil)
  }

  func record(segment: String) -> [String: Any] {
    var d: [String: Any] = [
      "seg": segment, "utcUs": SurveyClock.us(timestamp),
      "lat": coordinate.latitude, "lon": coordinate.longitude, "hacc": horizontalAccuracy,
    ]
    if verticalAccuracy > 0 { d["alt"] = altitude }
    if speed >= 0 { d["speed"] = speed }
    if course >= 0 { d["course"] = course }
    return d
  }
}

import SwiftUI
import MapKit

// MARK: - Location Tracking View
struct LocationTrackingView: View {
    @StateObject private var locationManager = LocationManager()
    @State private var mapView = MKMapView()
    
    var body: some View {
        ZStack {
            // Map View
            MapViewRepresentable(
                region: $locationManager.region,
                pathCoordinates: locationManager.pathCoordinates,
                currentLocation: locationManager.location
            )
            .ignoresSafeArea()
            
            // Control Panel
            VStack {
                Spacer()
                
                controlPanel
                    .padding(.horizontal, 20)
                    .padding(.bottom, 50)
            }
            
            // Status Overlay
            VStack {
                statusBar
                    .padding(.top, 10)
                
                Spacer()
            }
        }
        .navigationTitle("Location Tracking")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            locationManager.requestLocationPermission()
        }
    }
    
    // MARK: - Status Bar
    private var statusBar: some View {
        VStack(spacing: 8) {
            HStack {
                // Location Status
                HStack(spacing: 8) {
                    Circle()
                        .fill(locationManager.isTracking ? .green : .red)
                        .frame(width: 12, height: 12)
                    
                    Text(locationManager.isTracking ? "Tracking Active" : "Tracking Stopped")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.black.opacity(0.7))
                .cornerRadius(20)
                
                Spacer()
                
                // Points Count
                HStack(spacing: 8) {
                    Image(systemName: "point.3.connected.trianglepath.dotted")
                        .foregroundColor(.white)
                    
                    Text("\(locationManager.pathCoordinates.count) points")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.black.opacity(0.7))
                .cornerRadius(20)
            }
            .padding(.horizontal, 20)
            
            // Authorization Status
            if locationManager.authorizationStatus != .authorizedWhenInUse {
                HStack {
                    Image(systemName: "location.slash")
                        .foregroundColor(.red)
                    
                    Text("Location access required")
                        .font(.caption)
                        .foregroundColor(.red)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.white.opacity(0.9))
                .cornerRadius(20)
            }
        }
    }
    
    // MARK: - Control Panel
    private var controlPanel: some View {
        VStack(spacing: 16) {
            // Main Controls
            HStack(spacing: 20) {
                // Start/Stop Button
                Button(action: {
                    if locationManager.isTracking {
                        locationManager.stopTracking()
                    } else {
                        locationManager.startTracking()
                    }
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: locationManager.isTracking ? "stop.fill" : "play.fill")
                            .font(.title2)
                        
                        Text(locationManager.isTracking ? "Stop" : "Start")
                            .font(.headline)
                            .fontWeight(.semibold)
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(locationManager.isTracking ? Color.red : Color.green)
                    .cornerRadius(25)
                }
                
                // Clear Path Button
                Button(action: {
                    locationManager.clearPath()
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "trash.fill")
                            .font(.title2)
                        
                        Text("Clear")
                            .font(.headline)
                            .fontWeight(.semibold)
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(Color.orange)
                    .cornerRadius(25)
                }
            }
            
            // Location Info
            if let location = locationManager.location {
                locationInfoCard(location: location)
            }
        }
        .padding(.vertical, 20)
        .padding(.horizontal, 20)
        .background(Color.white.opacity(0.95))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
    }
    
    // MARK: - Location Info Card
    private func locationInfoCard(location: CLLocation) -> some View {
        VStack(spacing: 8) {
            Text("Current Location")
                .font(.headline)
                .fontWeight(.semibold)
            
            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Latitude")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(String(format: "%.6f", location.coordinate.latitude))
                        .font(.system(.body, design: .monospaced))
                        .fontWeight(.medium)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Longitude")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(String(format: "%.6f", location.coordinate.longitude))
                        .font(.system(.body, design: .monospaced))
                        .fontWeight(.medium)
                }
            }
            
            if location.speed >= 0 {
                HStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Speed")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(String(format: "%.1f m/s", location.speed))
                            .font(.system(.body, design: .monospaced))
                            .fontWeight(.medium)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Accuracy")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(String(format: "%.1f m", location.horizontalAccuracy))
                            .font(.system(.body, design: .monospaced))
                            .fontWeight(.medium)
                    }
                }
            }
        }
    }
}

// MARK: - Map View Representable
struct MapViewRepresentable: UIViewRepresentable {
    @Binding var region: MKCoordinateRegion
    let pathCoordinates: [CLLocationCoordinate2D]
    let currentLocation: CLLocation?
    
    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView()
        mapView.delegate = context.coordinator
        mapView.showsUserLocation = true
        mapView.userTrackingMode = .none
        mapView.mapType = .standard
        
        return mapView
    }
    
    func updateUIView(_ mapView: MKMapView, context: Context) {
        // Update region
        mapView.setRegion(region, animated: true)
        
        // Update polyline
        updatePolyline(mapView: mapView)
        
        // Update current location annotation
        updateCurrentLocationAnnotation(mapView: mapView)
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    // MARK: - Coordinator
    class Coordinator: NSObject, MKMapViewDelegate {
        var parent: MapViewRepresentable
        
        init(_ parent: MapViewRepresentable) {
            self.parent = parent
        }
        
        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let polyline = overlay as? MKPolyline {
                let renderer = MKPolylineRenderer(polyline: polyline)
                renderer.strokeColor = .systemBlue
                renderer.lineWidth = 4.0
                renderer.alpha = 0.8
                return renderer
            }
            return MKOverlayRenderer()
        }
        
        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            if annotation is MKUserLocation {
                return nil
            }
            
            let identifier = "CurrentLocationAnnotation"
            var annotationView = mapView.dequeueReusableAnnotationView(withIdentifier: identifier)
            
            if annotationView == nil {
                annotationView = MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: identifier)
                annotationView?.canShowCallout = true
            } else {
                annotationView?.annotation = annotation
            }
            
            return annotationView
        }
    }
    
    // MARK: - Helper Methods
    private func updatePolyline(mapView: MKMapView) {
        // Remove existing polylines
        mapView.removeOverlays(mapView.overlays.filter { $0 is MKPolyline })
        
        // Add new polyline if we have coordinates
        guard pathCoordinates.count > 1 else { return }
        
        let polyline = MKPolyline(coordinates: pathCoordinates, count: pathCoordinates.count)
        mapView.addOverlay(polyline)
    }
    
    private func updateCurrentLocationAnnotation(mapView: MKMapView) {
        // Remove existing current location annotation
        mapView.removeAnnotations(
            mapView.annotations.filter { $0.title == "Current Location" }
        )
        
        // Add new current location annotation
        guard let location = currentLocation else { return }
        
        let annotation = MKPointAnnotation()
        annotation.coordinate = location.coordinate
        annotation.title = "Current Location"
        mapView.addAnnotation(annotation)
    }
}

// MARK: - Preview
struct LocationTrackingView_Previews: PreviewProvider {
    static var previews: some View {
        LocationTrackingView()
    }
}

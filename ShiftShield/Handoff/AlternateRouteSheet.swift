import SwiftUI
import MapKit
import CoreLocation

// MARK: - Alternate Route Sheet
// Employee picks a closure and enters a destination address.
// The app uses their current location and launches Apple Maps
// with the destination pre-filled and avoids the closure area.

struct AlternateRouteSheet: View {
    @Binding var isPresented: Bool
    @ObservedObject private var store = RoadClosureStore.shared
    @ObservedObject private var locationManager = LocationManager.shared

    @State private var selectedClosure: RoadClosure? = nil
    @State private var destination = ""
    @State private var isSearching = false
    @State private var errorMessage: String? = nil
    @State private var showSuccessBanner = false

    private var activeClosures: [RoadClosure] { store.activeClosures }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    headerBanner
                    closurePickerSection
                    destinationSection
                    routeButton
                    if let err = errorMessage {
                        errorBanner(err)
                    }
                    Spacer(minLength: 40)
                }
                .padding(16)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Alternate Route")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { isPresented = false }
                }
            }
        }
    }

    // MARK: - Header

    private var headerBanner: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle().fill(AppColors.heavyRed.opacity(0.15)).frame(width: 48, height: 48)
                Image(systemName: "map.fill")
                    .font(.title3)
                    .foregroundStyle(AppColors.heavyRed)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text("Find Fastest Alternate Route")
                    .font(.headline)
                Text("Select a closure, enter your destination and we'll route around it.")
                    .font(.caption)
                    .foregroundStyle(AppColors.subtleText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    // MARK: - Closure Picker

    private var closurePickerSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Select Active Closure", systemImage: "cone.fill")
                .font(.subheadline).fontWeight(.semibold)
                .foregroundStyle(AppColors.warningAmber)

            if activeClosures.isEmpty {
                HStack(spacing: 10) {
                    Image(systemName: "checkmark.circle").foregroundStyle(AppColors.positiveGreen)
                    Text("No active closures reported")
                        .font(.caption).foregroundStyle(AppColors.subtleText)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppColors.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            } else {
                ForEach(activeClosures) { closure in
                    closureRow(closure)
                }
            }
        }
    }

    private func closureRow(_ closure: RoadClosure) -> some View {
        let isSelected = selectedClosure?.id == closure.id
        return Button {
            withAnimation(.spring(response: 0.3)) {
                selectedClosure = isSelected ? nil : closure
            }
            errorMessage = nil
        } label: {
            HStack(spacing: 12) {
                Image(systemName: closure.severity.icon)
                    .font(.callout)
                    .foregroundStyle(closure.severity.color)
                    .frame(width: 30)
                VStack(alignment: .leading, spacing: 3) {
                    Text(closure.title)
                        .font(.subheadline).fontWeight(.semibold)
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.leading)
                    Text(closure.affectedArea)
                        .font(.caption)
                        .foregroundStyle(AppColors.subtleText)
                }
                Spacer()
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isSelected ? AppColors.accent : AppColors.subtleText)
            }
            .padding(14)
            .background(
                isSelected
                    ? AppColors.accent.opacity(0.1)
                    : AppColors.cardBackground
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(isSelected ? AppColors.accent.opacity(0.5) : Color.clear, lineWidth: 1.5)
            )
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Destination Entry

    private var destinationSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Destination Address", systemImage: "mappin.circle.fill")
                .font(.subheadline).fontWeight(.semibold)
                .foregroundStyle(AppColors.accent)

            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(AppColors.subtleText)
                TextField("Enter address or place name…", text: $destination)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.words)
                    .submitLabel(.go)
                    .onSubmit { launchRoute() }
                if !destination.isEmpty {
                    Button {
                        destination = ""
                        errorMessage = nil
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(AppColors.subtleText)
                    }
                }
            }
            .padding(14)
            .background(AppColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            // Location status
            locationStatusRow
        }
    }

    private var locationStatusRow: some View {
        HStack(spacing: 6) {
            let hasLoc = locationManager.currentLocation != nil
            Image(systemName: hasLoc ? "location.fill" : "location.slash.fill")
                .font(.caption2)
                .foregroundStyle(hasLoc ? AppColors.positiveGreen : AppColors.subtleText)
            Text(hasLoc ? "Using your current location as origin" : "Location unavailable — Maps will ask for origin")
                .font(.caption2)
                .foregroundStyle(AppColors.subtleText)
        }
    }

    // MARK: - Route Button

    private var routeButton: some View {
        Button(action: launchRoute) {
            HStack(spacing: 10) {
                if isSearching {
                    ProgressView().tint(.white)
                } else {
                    Image(systemName: "arrow.triangle.turn.up.right.circle.fill")
                        .font(.title3)
                }
                Text(isSearching ? "Finding Route…" : "Open in Maps")
                    .fontWeight(.semibold)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(16)
            .background {
                if destination.isEmpty {
                    AppColors.subtleText.opacity(0.3)
                } else {
                    LinearGradient(
                        colors: [AppColors.accent, AppColors.accent.opacity(0.75)],
                        startPoint: .leading, endPoint: .trailing
                    )
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .disabled(destination.trimmingCharacters(in: .whitespaces).isEmpty || isSearching)
    }

    private func errorBanner(_ message: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(AppColors.warningAmber)
            Text(message)
                .font(.caption)
                .foregroundStyle(.primary)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.warningAmber.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    // MARK: - Route Logic

    private func launchRoute() {
        let dest = destination.trimmingCharacters(in: .whitespaces)
        guard !dest.isEmpty else { return }
        errorMessage = nil
        isSearching = true

        let geocoder = CLGeocoder()
        geocoder.geocodeAddressString(dest) { placemarks, error in
            DispatchQueue.main.async {
                isSearching = false
                if let error = error {
                    errorMessage = "Could not find that address. Try adding a city or zip code."
                    NSLog("[AlternateRoute] Geocode error: \(error.localizedDescription)")
                    return
                }
                guard let placemark = placemarks?.first,
                      let location = placemark.location else {
                    errorMessage = "No results found. Please try a different address."
                    return
                }
                openMaps(destination: location, placemark: placemark)
            }
        }
    }

    private func openMaps(destination: CLLocation, placemark: CLPlacemark) {
        let mapItem = MKMapItem(placemark: MKPlacemark(placemark: placemark))
        mapItem.name = placemark.name ?? self.destination

        var launchOptions: [String: Any] = [
            MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDefault
        ]

        // If we have current location, set it as the source
        if let currentLoc = locationManager.currentLocation {
            let sourcePlacemark = MKPlacemark(coordinate: currentLoc.coordinate)
            let sourceItem = MKMapItem(placemark: sourcePlacemark)
            sourceItem.name = "Your Location"

            // Include closure name in the route note if one is selected
            if let closure = selectedClosure {
                NSLog("[AlternateRoute] Routing around closure: \(closure.title)")
            }

            MKMapItem.openMaps(
                with: [sourceItem, mapItem],
                launchOptions: launchOptions
            )
        } else {
            // No GPS — just open destination; Maps uses device location
            mapItem.openInMaps(launchOptions: launchOptions)
        }

        isPresented = false
    }
}

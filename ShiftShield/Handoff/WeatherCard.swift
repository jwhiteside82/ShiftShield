import SwiftUI

struct WeatherCard: View {
    @StateObject private var wm = WeatherManager.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            Divider().padding(.horizontal, 16)
            if wm.isLoading {
                loadingState
            } else if let wx = wm.weather {
                weatherContent(wx)
            } else if let err = wm.error {
                errorState(err)
            } else {
                permissionState
            }
        }
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .onAppear { wm.requestWeather() }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Label(wm.locationName.isEmpty ? "Local Forecast" : wm.locationName,
                  systemImage: "location.fill")
                .font(.headline)
                .foregroundStyle(.primary)
            Spacer()
            Button {
                wm.requestWeather()
            } label: {
                Image(systemName: "arrow.clockwise")
                    .font(.caption)
                    .foregroundStyle(AppColors.accent)
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
    }

    // MARK: - Weather Content

    private func weatherContent(_ wx: ShiftWeather) -> some View {
        VStack(spacing: 14) {
            HStack(alignment: .top, spacing: 16) {
                mainTempBlock(wx)
                Spacer()
                detailGrid(wx)
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)

            operationalNote(wx)
                .padding(.horizontal, 18)
                .padding(.bottom, 14)
        }
    }

    private func mainTempBlock(_ wx: ShiftWeather) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: wx.symbolName)
                    .font(.system(size: 36))
                    .foregroundStyle(iconColor(wx.symbolName))
                Text("\(Int(wx.tempF))°")
                    .font(.system(size: 48, weight: .thin))
            }
            Text(wx.condition)
                .font(.caption)
                .foregroundStyle(AppColors.subtleText)
            Text("H:\(Int(wx.highF))°  L:\(Int(wx.lowF))°")
                .font(.caption2)
                .foregroundStyle(AppColors.subtleText)
        }
    }

    private func detailGrid(_ wx: ShiftWeather) -> some View {
        VStack(alignment: .trailing, spacing: 8) {
            detailRow(icon: "thermometer.medium", label: "Feels", value: "\(Int(wx.feelsLikeF))°F")
            detailRow(icon: "wind", label: "Wind", value: "\(Int(wx.windMph)) mph")
            detailRow(icon: "humidity", label: "Humidity", value: "\(Int(wx.humidity))%")
            detailRow(icon: "cloud.rain", label: "Precip", value: "\(Int(wx.precipChance))%")
            detailRow(icon: "sun.max", label: "UV Index", value: "\(wx.uvIndex)")
        }
    }

    private func detailRow(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption2)
                .foregroundStyle(AppColors.accent)
                .frame(width: 14)
            Text(label)
                .font(.caption2)
                .foregroundStyle(AppColors.subtleText)
            Text(value)
                .font(.caption2)
                .fontWeight(.semibold)
        }
    }

    // MARK: - Operational Note

    private func operationalNote(_ wx: ShiftWeather) -> some View {
        let note = buildNote(wx)
        return HStack(spacing: 8) {
            Image(systemName: "shield.lefthalf.filled")
                .font(.caption)
                .foregroundStyle(AppColors.warningAmber)
            Text(note)
                .font(.caption)
                .foregroundStyle(AppColors.subtleText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(10)
        .background(AppColors.warningAmber.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func buildNote(_ wx: ShiftWeather) -> String {
        var notes: [String] = []
        if wx.tempF >= 95 { notes.append("Extreme heat — ensure crew hydration & cooling.") }
        else if wx.tempF <= 20 { notes.append("Extreme cold — monitor crew for hypothermia risk.") }
        if wx.windMph >= 35 { notes.append("High winds — caution on scene approaches.") }
        if wx.precipChance >= 60 { notes.append("High precip chance — wet road conditions expected.") }
        if wx.uvIndex >= 8 { notes.append("High UV — apply SPF during extended outdoor scenes.") }
        if notes.isEmpty { notes.append("Conditions nominal — dress appropriately for the field.") }
        return notes.joined(separator: " ")
    }

    // MARK: - States

    private var loadingState: some View {
        HStack {
            Spacer()
            ProgressView().tint(AppColors.accent)
            Spacer()
        }
        .padding(30)
    }

    private func errorState(_ msg: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle")
                .foregroundStyle(AppColors.warningAmber)
            Text(msg)
                .font(.caption)
                .foregroundStyle(AppColors.subtleText)
        }
        .padding(18)
    }

    private var permissionState: some View {
        VStack(spacing: 10) {
            Image(systemName: "location.slash")
                .font(.largeTitle)
                .foregroundStyle(AppColors.subtleText)
            Text("Location needed for forecast")
                .font(.caption)
                .foregroundStyle(AppColors.subtleText)
            Button("Allow Location") { wm.requestWeather() }
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(AppColors.accent)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
    }

    // MARK: - Helper

    private func iconColor(_ symbol: String) -> Color {
        if symbol.contains("sun") { return .orange }
        if symbol.contains("cloud") { return .gray }
        if symbol.contains("rain") || symbol.contains("drizzle") { return .blue }
        if symbol.contains("snow") { return Color(white: 0.7) }
        if symbol.contains("thunder") { return .yellow }
        return AppColors.accent
    }
}

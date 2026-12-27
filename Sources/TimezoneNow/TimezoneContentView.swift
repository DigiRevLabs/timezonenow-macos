import AppKit
import SwiftUI
import TimezoneCore

struct TimezoneContentView: View {
    @ObservedObject var store: TimezoneStore
    let isWindowMode: Bool
    var isFloating: Binding<Bool>? = nil
    var onOpenMainWindow: (() -> Void)? = nil

    @State private var showAddCity = false
    @State private var searchQuery = ""
    @State private var copiedMessage: String?

    var body: some View {
        ZStack {
            RadialGradient(
                colors: [TZTheme.accent.opacity(0.12), Color.clear],
                center: .top,
                startRadius: 10,
                endRadius: 240
            )
            .ignoresSafeArea()

            VStack(spacing: 14) {
                headerRow
                scrubberCard
                cityList
                if showAddCity {
                    addCityPanel
                        .transition(.opacity.combined(with: .move(edge: .top)))
                }
                footerRow
            }
            .padding(.horizontal, 18)
            .padding(.top, isWindowMode ? 10 : 16)
            .padding(.bottom, 16)
        }
        .frame(width: 360)
        .background(TZTheme.background)
        .foregroundStyle(TZTheme.textPrimary)
        .animation(.easeOut(duration: 0.2), value: showAddCity)
    }

    private var headerRow: some View {
        HStack(spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "globe")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(TZTheme.accent)
                VStack(alignment: .leading, spacing: 1) {
                    Text("TIMEZONENOW")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .tracking(1.5)
                        .foregroundStyle(TZTheme.textPrimary.opacity(0.9))
                    Link("by DigiRevLabs", destination: URL(string: "https://digirevlabs.com")!)
                        .font(.system(size: 9, weight: .medium, design: .monospaced))
                        .foregroundStyle(TZTheme.accent.opacity(0.85))
                }
            }

            Spacer()

            Button {
                store.use24HourFormat.toggle()
            } label: {
                Text(store.use24HourFormat ? "24H" : "12H")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundStyle(TZTheme.accent)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 4)
                    .background(TZTheme.accent.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            }
            .buttonStyle(.plain)
            .help("Toggle 12-hour / 24-hour clock")

            if isWindowMode, let isFloating {
                Button {
                    isFloating.wrappedValue.toggle()
                } label: {
                    Image(systemName: isFloating.wrappedValue ? "pin.fill" : "pin")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(isFloating.wrappedValue ? TZTheme.accent : TZTheme.textMuted)
                        .frame(width: 24, height: 24)
                        .background(isFloating.wrappedValue ? TZTheme.accent.opacity(0.14) : Color.white.opacity(0.05))
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                }
                .buttonStyle(.plain)
                .help(isFloating.wrappedValue ? "Unpin from top" : "Pin window on top")
            } else if let onOpenMainWindow {
                Button(action: onOpenMainWindow) {
                    Image(systemName: "macwindow")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(TZTheme.textMuted)
                        .frame(width: 24, height: 24)
                        .background(Color.white.opacity(0.05))
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                }
                .buttonStyle(.plain)
                .help("Open TimezoneNow window")
            }
        }
    }

    private var scrubberCard: some View {
        VStack(spacing: 8) {
            HStack {
                Text("TIME SCRUBBER")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .tracking(1.4)
                    .foregroundStyle(TZTheme.textMuted)

                Spacer()

                Text(store.scrubOffsetLabel)
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundStyle(store.isScrubbing ? TZTheme.accent : TZTheme.workGreen)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2)
                    .background((store.isScrubbing ? TZTheme.accent : TZTheme.workGreen).opacity(0.14))
                    .clipShape(Capsule())

                if store.isScrubbing {
                    Button("Now") {
                        store.resetToNow()
                    }
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(TZTheme.textPrimary)
                    .buttonStyle(.plain)
                }
            }

            Slider(value: $store.scrubMinutes, in: -720...720, step: 15)
                .tint(TZTheme.accent)
                .controlSize(.small)
        }
        .padding(11)
        .background(TZTheme.surface)
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(TZTheme.border, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private var cityList: some View {
        VStack(spacing: 6) {
            ForEach(store.snapshots) { item in
                cityRow(item)
            }
        }
    }

    private func cityRow(_ item: CityTimeSnapshot) -> some View {
        HStack(spacing: 10) {
            Image(systemName: item.isDaytime ? "sun.max.fill" : "moon.stars.fill")
                .font(.system(size: 12))
                .foregroundStyle(item.isDaytime ? TZTheme.sunAmber : TZTheme.nightIndigo)
                .frame(width: 22)

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(item.city.name)
                        .font(.system(size: 13, weight: .semibold))
                    if item.isWorkingHours {
                        Circle()
                            .fill(TZTheme.workGreen)
                            .frame(width: 6, height: 6)
                            .help("Working hours (9am–6pm)")
                    }
                }
                Text("\(item.abbreviation) • \(item.utcOffsetLabel) • \(item.dayDeltaLabel)")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(TZTheme.textMuted)
            }

            Spacer()

            Text(item.formattedTime)
                .font(.system(size: 15, weight: .bold, design: .monospaced))
                .monospacedDigit()
                .foregroundStyle(TZTheme.textPrimary)

            if store.pinnedCities.count > 1 {
                Button {
                    store.removeCity(item.city)
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(TZTheme.textMuted.opacity(0.6))
                        .frame(width: 18, height: 18)
                }
                .buttonStyle(.plain)
                .help("Remove \(item.city.name)")
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(TZTheme.surface)
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(TZTheme.border, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .contentShape(Rectangle())
        .onTapGesture {
            copyToClipboard(item.copyLine, label: "Copied \(item.city.name)")
        }
        .help("Click to copy \(item.city.name) time")
    }

    private var addCityPanel: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField("Search city (e.g. Berlin, Sydney...)", text: $searchQuery)
                .textFieldStyle(.plain)
                .font(.system(size: 12))
                .padding(.horizontal, 9)
                .padding(.vertical, 6)
                .background(TZTheme.background)
                .overlay(
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .stroke(TZTheme.border, lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))

            ScrollView {
                LazyVStack(spacing: 4) {
                    ForEach(filteredAvailableCities) { city in
                        Button {
                            store.addCity(city)
                            searchQuery = ""
                            showAddCity = false
                        } label: {
                            HStack {
                                Text(city.name)
                                    .font(.system(size: 12, weight: .medium))
                                Text(city.region)
                                    .font(.system(size: 10))
                                    .foregroundStyle(TZTheme.textMuted)
                                Spacer()
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 12))
                                    .foregroundStyle(TZTheme.accent)
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 5)
                            .background(Color.white.opacity(0.03))
                            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .frame(maxHeight: 130)
        }
        .padding(10)
        .background(TZTheme.surface)
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(TZTheme.border, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private var filteredAvailableCities: [WorldCity] {
        let query = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let available = store.availableCitiesToAdd
        guard !query.isEmpty else { return available }
        return available.filter {
            $0.name.lowercased().contains(query) || $0.region.lowercased().contains(query)
        }
    }

    private var footerRow: some View {
        HStack(spacing: 10) {
            if let copiedMessage {
                Text(copiedMessage)
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .foregroundStyle(TZTheme.workGreen)
            } else {
                Button {
                    copyToClipboard(store.formattedSummaryForClipboard(), label: "Copied all times")
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "doc.on.doc")
                            .font(.system(size: 10))
                        Text("Copy All")
                            .font(.system(size: 11, weight: .medium))
                    }
                    .foregroundStyle(TZTheme.textMuted)
                }
                .buttonStyle(.plain)
                .help("Copy all pinned city times to clipboard")
            }

            Spacer()

            Button {
                showAddCity.toggle()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: showAddCity ? "minus.circle" : "plus.circle")
                        .font(.system(size: 11))
                    Text("City")
                        .font(.system(size: 11, weight: .medium))
                }
                .foregroundStyle(showAddCity ? TZTheme.accent : TZTheme.textMuted)
            }
            .buttonStyle(.plain)

            Button {
                NSApplication.shared.terminate(nil)
            } label: {
                Image(systemName: "power")
                    .font(.system(size: 11))
                    .foregroundStyle(TZTheme.textMuted)
            }
            .buttonStyle(.plain)
            .help("Quit TimezoneNow")
            .keyboardShortcut("q", modifiers: .command)
        }
    }

    private func copyToClipboard(_ text: String, label: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        copiedMessage = label
        Task {
            try? await Task.sleep(for: .seconds(1.8))
            if copiedMessage == label {
                copiedMessage = nil
            }
        }
    }
}


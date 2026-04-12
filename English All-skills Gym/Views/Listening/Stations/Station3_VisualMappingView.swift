import SwiftUI

// MARK: - Station 3: Visual Mapping View

struct Station3_VisualMappingView: View {
    let drill: ListeningDrill
    let audioPlayer: ListeningAudioPlayer
    @Binding var dropMappings: [String: String]
    let onDrop: (String, String) -> Void

    @State private var draggingLabel: MapLabel?

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Instruction
                instructionHeader

                // Audio Controls
                audioControlsSection

                // Map with drop zones
                mapSection

                // Draggable labels
                labelsSection
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 16)
        }
        .onAppear {
            ScreenLogger.log("Station3_VisualMappingView")
        }
    }

    // MARK: - Instruction Header

    private var instructionHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("listening.visualMapping").localized()
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(Color.App.textPrimary)

            Text("listening.vmInstruction".localized())
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(Color.App.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Audio Controls

    private var audioControlsSection: some View {
        HStack(spacing: 20) {
            Button(action: { audioPlayer.rewind(seconds: 5) }) {
                Image(systemName: "gobackward.5")
                    .font(.system(size: 20))
                    .foregroundColor(Color.App.textSecondary)
                    .frame(width: 40, height: 40)
                    .background(Color.App.surface)
                    .clipShape(Circle())
            }

            Button(action: {
                if audioPlayer.isPlaying {
                    audioPlayer.togglePlayPause()
                } else {
                    audioPlayer.playSegment(start: drill.startTime, end: drill.endTime)
                }
            }) {
                ZStack {
                    Circle()
                        .fill(Color(hex: ListeningStationType.visualMapping.colorHex))
                        .frame(width: 56, height: 56)

                    Image(systemName: audioPlayer.isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                }
            }

            Button(action: {
                let newRate: Float = audioPlayer.playbackRate == 1.0 ? 0.75 : 1.0
                audioPlayer.setPlaybackRate(newRate)
            }) {
                Text(audioPlayer.playbackRate == 0.75 ? "0.75×" : "1×")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(Color.App.textSecondary)
                    .frame(width: 40, height: 40)
                    .background(Color.App.surface)
                    .clipShape(Circle())
            }
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity)
        .background(Color.App.surface)
        .cornerRadius(20)
    }

    // MARK: - Map Section

    private var mapSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("listening.map").localized()
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(Color.App.textSecondary)
                .textCase(.uppercase)

            GeometryReader { geometry in
                ZStack {
                    // Map background image or placeholder
                    if let assetName = drill.mapImageAsset {
                        Image(assetName)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    } else {
                        // Placeholder if no image asset
                        Circle()
                            .fill(Color(hex: ListeningStationType.visualMapping.colorHex).opacity(0.1))
                    }

                    // Drop zones (percentage-positioned)
                    if let zones = drill.dropZones {
                        ForEach(zones) { zone in
                            DropZoneView(
                                zone: zone,
                                isFilled: dropMappings[zone.id] != nil,
                                droppedLabelText: droppedLabelText(for: zone.id),
                                geometrySize: geometry.size
                            )
                            .dropDestination(for: String.self) { items, _ in
                                guard let labelID = items.first else { return false }
                                onDrop(labelID, zone.id)
                                return true
                            }
                        }
                    }
                }
            }
            .frame(height: 240)
            .background(Color(hex: ListeningStationType.visualMapping.colorHex).opacity(0.05))
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.App.textSecondary.opacity(0.2), lineWidth: 1)
            )
        }
    }

    // MARK: - Labels Section

    private var labelsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("listening.labels").localized()
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(Color.App.textSecondary)
                .textCase(.uppercase)

            if let labels = drill.labels {
                FlowLayout(spacing: 10) {
                    ForEach(labels) { label in
                        let isUsed = dropMappings.values.contains(label.id)
                        DraggableLabelView(
                            label: label,
                            isUsed: isUsed
                        )
                        .draggable(label.id) {
                            HStack {
                                Image(systemName: "tag.fill")
                                Text(label.text)
                            }
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12).padding(.vertical, 8)
                            .background(Color(hex: ListeningStationType.visualMapping.colorHex))
                            .cornerRadius(8)
                        }
                    }
                }
                .padding(16)
                .background(Color.App.surface)
                .cornerRadius(16)
            }
        }
    }

    // MARK: - Helpers

    private func droppedLabelText(for zoneID: String) -> String? {
        guard let labelID = dropMappings[zoneID] else { return nil }
        return drill.labels?.first(where: { $0.id == labelID })?.text
    }
}

// MARK: - Drop Zone View

private struct DropZoneView: View {
    let zone: DropZone
    let isFilled: Bool
    let droppedLabelText: String?
    let geometrySize: CGSize

    var body: some View {
        let x = CGFloat(zone.xPercent) * geometrySize.width
        let y = CGFloat(zone.yPercent) * geometrySize.height

        VStack(spacing: 4) {
            if let text = droppedLabelText {
                Text(text)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 6).padding(.vertical, 3)
                    .background(Color(hex: ListeningStationType.visualMapping.colorHex))
                    .cornerRadius(6)
            } else {
                Image(systemName: "plus.circle.dashed")
                    .font(.system(size: 16))
                    .foregroundColor(Color.App.textSecondary.opacity(0.5))
            }
        }
        .frame(width: 80, height: 40)
        .background(
            Circle()
                .fill(isFilled
                      ? Color(hex: ListeningStationType.visualMapping.colorHex).opacity(0.2)
                      : Color.App.textSecondary.opacity(0.1))
        )
        .overlay(
            Circle()
                .stroke(
                    isFilled
                    ? Color(hex: ListeningStationType.visualMapping.colorHex)
                    : Color.App.textSecondary.opacity(0.3),
                    style: StrokeStyle(lineWidth: 1.5, dash: isFilled ? [] : [4])
                )
        )
        .position(x: x, y: y)
    }
}

// MARK: - Draggable Label View

private struct DraggableLabelView: View {
    let label: MapLabel
    let isUsed: Bool

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "tag.fill")
                .font(.system(size: 11))
            Text(label.text)
                .font(.system(size: 14, weight: .semibold))
        }
        .foregroundColor(isUsed ? Color.App.textSecondary : Color.App.textPrimary)
        .padding(.horizontal, 12).padding(.vertical, 8)
        .background(isUsed ? Color.App.background : Color.App.surface)
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(
                    isUsed ? Color.App.textSecondary.opacity(0.2) : Color.App.textSecondary.opacity(0.3),
                    lineWidth: 1
                )
        )
        .opacity(isUsed ? 0.5 : 1.0)
    }
}

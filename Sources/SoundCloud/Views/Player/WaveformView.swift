import SwiftUI
import SoundCloudCore

struct WaveformView: View {
    let samples: [Float]
    let progress: Double
    let onSeek: (Double) -> Void

    var body: some View {
        GeometryReader { geo in
            Canvas { context, size in
                let barWidth: CGFloat = 2
                let gap: CGFloat = 1
                let totalBars = Int(size.width / (barWidth + gap))
                let step = max(1, samples.count / max(totalBars, 1))
                let progressX = size.width * progress

                for i in 0..<totalBars {
                    let sampleIndex = min(i * step, samples.count - 1)
                    let sample = samples.isEmpty ? 0.3 : CGFloat(samples[sampleIndex])
                    let barHeight = max(2, sample * size.height * 0.9)
                    let x = CGFloat(i) * (barWidth + gap)
                    let y = (size.height - barHeight) / 2

                    let rect = CGRect(x: x, y: y, width: barWidth, height: barHeight)
                    let color = x <= progressX ? Theme.accent : Color.gray.opacity(0.4)
                    context.fill(Path(roundedRect: rect, cornerRadius: 1), with: .color(color))
                }
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let fraction = max(0, min(1, value.location.x / geo.size.width))
                        onSeek(fraction)
                    }
            )
        }
    }
}

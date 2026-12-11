import SwiftUI

/// Thẻ lật: mặt trước chữ Nhật cỡ lớn; mặt sau furigana, nghĩa, romaji, một câu ví dụ.
struct FlashcardFace: View {
    let word: Word
    let isFlipped: Bool
    let onListen: () -> Void

    var body: some View {
        ZStack {
            front
                .opacity(isFlipped ? 0 : 1)
                .accessibilityHidden(isFlipped)
            back
                .opacity(isFlipped ? 1 : 0)
                .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
                .accessibilityHidden(!isFlipped)
        }
        .rotation3DEffect(.degrees(isFlipped ? 180 : 0), axis: (x: 0, y: 1, z: 0), perspective: Metrics.perspective)
    }

    private var front: some View {
        card {
            VStack(spacing: Spacing.md) {
                Spacer(minLength: 0)
                Text(verbatim: word.written)
                    .shoTextStyle(word.written.count > Metrics.longWordLength ? .kanjiCard : .kanjiHero)
                    .foregroundStyle(Color.sho.textPrimary)
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
        }
    }

    private var back: some View {
        card {
            VStack(spacing: Spacing.md) {
                Spacer(minLength: 0)
                FuriganaText(
                    word.furigana.map { FuriganaSegment($0.text, reading: $0.reading) },
                    baseStyle: .kanjiCard, readingStyle: .kanaReading, alignment: .center)
                VStack(spacing: Spacing.xxs) {
                    Text(verbatim: word.meanings.joined)
                        .shoTextStyle(.uiHeadline)
                        .foregroundStyle(Color.sho.textPrimary)
                    Text(verbatim: word.romaji)
                        .shoTextStyle(.uiCallout)
                        .foregroundStyle(Color.sho.textSecondary)
                }
                .multilineTextAlignment(.center)
                if let example = word.examples.first {
                    VStack(spacing: Spacing.xxs) {
                        Text(verbatim: example.text)
                            .shoTextStyle(.jpCaption)
                            .foregroundStyle(Color.sho.textSoft)
                        if let translation = example.translation.current {
                            Text(verbatim: translation)
                                .shoTextStyle(.uiCaption)
                                .foregroundStyle(Color.sho.textSecondary)
                        }
                    }
                    .multilineTextAlignment(.center)
                    .padding(.top, Spacing.xs)
                }
                Spacer(minLength: 0)
            }
        }
    }

    private func card(@ViewBuilder _ content: () -> some View) -> some View {
        let shape = RoundedRectangle(cornerRadius: Radius.pad, style: .continuous)
        return content()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.horizontal, Spacing.xlPlus)
            .padding(.vertical, Spacing.xxl)
            .overlay(alignment: .topTrailing) {
                ShoIconButton(.listen, variant: .ghost, accessibilityLabel: "Listen", action: onListen)
                    .padding(Spacing.xs)
            }
            .sunMotif(
                .onLight, diameter: Metrics.sunDiameter, alignment: .bottomLeading,
                insets: EdgeInsets(top: 0, leading: -Metrics.sunOverhang, bottom: -Metrics.sunOverhang, trailing: 0))
            .background(shape.fill(Color.sho.bgSurface))
            .clipShape(shape)
            .overlay(shape.strokeBorder(Color.sho.borderDefault, lineWidth: Metrics.borderWidth))
            .shoShadow(.floating)
    }
}

private enum Metrics {
    static let perspective: CGFloat = 0.45
    static let longWordLength = 3
    static let sunDiameter: CGFloat = 120
    static let sunOverhang: CGFloat = 40
    static let borderWidth: CGFloat = 1
}

#Preview {
    @Previewable @State var isFlipped = false
    let word = Word(
        id: "w-ki", written: "木", reading: "き", furigana: [ReadingSegment("木", reading: "き")],
        partOfSpeech: "noun", jlpt: .n5, meanings: Localized(["en": ["tree", "wood"]]), characters: ["木"],
        examples: [])
    FlashcardFace(word: word, isFlipped: isFlipped, onListen: {})
        .frame(height: 380)
        .padding()
        .onTapGesture { withAnimation(.easeInOut(duration: 0.4)) { isFlipped.toggle() } }
        .shoScreenBackground()
}

import Testing

@testable import MyDaru

struct StrokeCheckPlaceholderTests {
    @Test func completeOnlyWhenAllStrokesDrawn() {
        #expect(!StrokeCheckPlaceholder.isComplete(drawnStrokes: 3, expectedStrokes: 4))
        #expect(StrokeCheckPlaceholder.isComplete(drawnStrokes: 4, expectedStrokes: 4))
        #expect(StrokeCheckPlaceholder.isComplete(drawnStrokes: 5, expectedStrokes: 4))
    }

    @Test func missingStrokeDataNeedsOneStroke() {
        #expect(!StrokeCheckPlaceholder.isComplete(drawnStrokes: 0, expectedStrokes: 0))
        #expect(StrokeCheckPlaceholder.isComplete(drawnStrokes: 1, expectedStrokes: 0))
    }

    @Test func accuracyIsFixedWhenComplete() {
        #expect(StrokeCheckPlaceholder.accuracy(drawnStrokes: 4, expectedStrokes: 4) == StrokeCheckPlaceholder.accuracy)
        #expect(StrokeCheckPlaceholder.accuracy(drawnStrokes: 1, expectedStrokes: 4) == nil)
    }
}

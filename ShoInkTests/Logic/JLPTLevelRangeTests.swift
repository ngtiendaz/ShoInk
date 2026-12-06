import Testing

@testable import ShoInk

struct JLPTLevelRangeTests {
    @Test func singleLevel() {
        #expect(JLPTLevel.rangeLabel([.n5, .n5]) == "N5")
    }

    @Test func rangeGoesFromEasiestToHardest() {
        #expect(JLPTLevel.rangeLabel([.n1, .n3, .n2]) == "N3–N1")
    }

    @Test func emptyHasNoLabel() {
        #expect(JLPTLevel.rangeLabel([JLPTLevel]()) == nil)
    }
}

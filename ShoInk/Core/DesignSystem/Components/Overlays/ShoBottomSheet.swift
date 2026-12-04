import SwiftUI
import UIKit

/// Bottom sheet dính sát đáy màn hình (Notebook › chi tiết từ). Sheet hệ thống của iOS 26 ở độ cao vừa
/// luôn "nổi" cách mép màn hình, nên dùng lớp phủ riêng: nền mờ Sumi 30% (chạm để đóng), tấm Washi bo
/// 2 góc trên `Radius.pad`, grabber, kéo xuống để đóng. Nền tấm tràn qua vùng home indicator; nội dung
/// vẫn nằm trong safe area. Màn gọi nên ẩn tab bar khi sheet mở (`.hidesTabBar(item != nil)`).
///
///     .shoBottomSheet(item: $viewModel.presentedWord) { item in WordDetailSheet(...) }
struct ShoBottomSheetModifier<Item: Identifiable, SheetContent: View>: ViewModifier {
    @Binding var item: Item?
    /// Chiều cao tấm = tỉ lệ chiều cao vùng an toàn của màn.
    let heightFraction: CGFloat
    let sheetContent: (Item) -> SheetContent

    @GestureState private var dragOffset: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .overlay {
                GeometryReader { proxy in
                    ZStack(alignment: .bottom) {
                        if item != nil {
                            Color.sho.textPrimary.opacity(Metrics.dimOpacity)
                                .ignoresSafeArea()
                                .onTapGesture(perform: dismiss)
                                .accessibilityLabel(Text("Close"))
                                .accessibilityAddTraits(.isButton)
                                .transition(.opacity)
                        }
                        if let item {
                            panel(item, height: proxy.size.height * heightFraction)
                                .transition(reduceMotion ? .opacity : .move(edge: .bottom))
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                }
                .ignoresSafeArea(.keyboard)
                .animation(reduceMotion ? .easeInOut(duration: Metrics.fadeDuration) : .snappy, value: item != nil)
            }
            .onChange(of: item != nil) { _, isPresented in
                guard isPresented else { return }
                // Đang gõ ở ô tìm kiếm → hạ bàn phím để tấm không bị che.
                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
            }
    }

    private func panel(_ item: Item, height: CGFloat) -> some View {
        let shape = UnevenRoundedRectangle(
            topLeadingRadius: Radius.pad, topTrailingRadius: Radius.pad, style: .continuous)
        return VStack(spacing: 0) {
            grabber
            sheetContent(item)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(height: height)
        .frame(maxWidth: .infinity)
        .background {
            shape.fill(Color.sho.bgApp)
                .shoShadow(.raised)
                .ignoresSafeArea(edges: .bottom)
        }
        .offset(y: max(dragOffset, 0))
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape, dismiss)
    }

    /// Vạch kéo + vùng kéo 28pt: kéo xuống quá `dismissThreshold` thì đóng.
    private var grabber: some View {
        Capsule()
            .fill(Color.sho.borderDefault)
            .frame(width: Metrics.grabberWidth, height: Metrics.grabberHeight)
            .frame(maxWidth: .infinity)
            .frame(height: Metrics.grabberArea)
            .contentShape(Rectangle())
            .gesture(
                DragGesture()
                    .updating($dragOffset) { value, state, _ in state = value.translation.height }
                    .onEnded { value in
                        if value.translation.height > Metrics.dismissThreshold
                            || value.predictedEndTranslation.height > Metrics.dismissThreshold * 2
                        {
                            dismiss()
                        }
                    }
            )
            .accessibilityHidden(true)
    }

    private func dismiss() {
        item = nil
    }
}

private enum Metrics {
    static let dimOpacity: Double = 0.3
    static let fadeDuration: Double = 0.2
    static let grabberWidth: CGFloat = 36
    static let grabberHeight: CGFloat = 5
    static let grabberArea: CGFloat = 28
    static let dismissThreshold: CGFloat = 80
}

extension View {
    /// Trình bày bottom sheet dính đáy khi `item` khác `nil`. Xem `ShoBottomSheetModifier`.
    func shoBottomSheet<Item: Identifiable, SheetContent: View>(
        item: Binding<Item?>,
        heightFraction: CGFloat = 0.62,
        @ViewBuilder content: @escaping (Item) -> SheetContent
    ) -> some View {
        modifier(ShoBottomSheetModifier(item: item, heightFraction: heightFraction, sheetContent: content))
    }
}

#Preview {
    struct Demo: Identifiable { let id = 1 }
    return Color.sho.bgApp
        .ignoresSafeArea()
        .shoBottomSheet(item: .constant(Demo())) { _ in
            Text(verbatim: "Sheet content")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
}

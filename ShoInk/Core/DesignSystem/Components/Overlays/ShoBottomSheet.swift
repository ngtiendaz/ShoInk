import SwiftUI
import UIKit

/// Bottom sheet dính sát đáy màn hình (Learn › chi tiết bài). Sheet hệ thống của iOS 26 ở độ cao vừa
/// luôn "nổi" cách mép màn hình, nên dùng lớp phủ riêng: nền mờ Sumi 30% (chạm để đóng), tấm Washi bo
/// 2 góc trên `Radius.pad`, grabber, kéo xuống ở bất kỳ đâu trên tấm để đóng (nền mờ nhạt dần theo tay, thả chưa
/// đủ thì bật về bằng lò xo). Nền tấm tràn qua vùng home indicator; nội dung
/// vẫn nằm trong safe area. Màn gọi nên ẩn tab bar khi sheet mở (`.hidesTabBar(item != nil)`).
///
///     .shoBottomSheet(item: $viewModel.presentedWord) { item in WordDetailSheet(...) }
struct ShoBottomSheetModifier<Item: Identifiable, SheetContent: View>: ViewModifier {
    @Binding var item: Item?
    /// Chiều cao tấm = tỉ lệ chiều cao vùng an toàn của màn; `nil` = cao vừa đúng nội dung (không cuộn).
    let heightFraction: CGFloat?
    let sheetContent: (Item) -> SheetContent

    /// Độ kéo hiện tại (dương = kéo xuống). `@State` thay vì `@GestureState` để khi thả: bật về có hiệu ứng,
    /// còn khi đóng thì tấm trượt tiếp từ chỗ đang kéo xuống (không giật về 0 rồi mới trượt).
    @State private var dragOffset: CGFloat = 0
    @State private var panelHeight: CGFloat = 0
    /// Nội dung đang hiển thị — tách khỏi `item`: khi `item` về `nil` (✕, nền mờ, kéo, hay màn gọi tự đóng)
    /// tấm vẫn giữ nội dung cũ và **trượt xuống bằng offset** từ đúng chỗ đang đứng, xong mới gỡ khỏi màn.
    @State private var displayed: Item?
    /// Tăng mỗi lần mở → lần đóng cũ (đang trượt dở) không gỡ nhầm tấm vừa mở lại.
    @State private var presentationToken = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var animation: Animation {
        reduceMotion ? .easeInOut(duration: Metrics.fadeDuration) : Metrics.spring
    }

    /// Nền mờ nhạt dần theo độ kéo.
    private var dimOpacity: Double {
        guard panelHeight > 0 else { return Metrics.dimOpacity }
        return Metrics.dimOpacity * Double(1 - min(max(dragOffset, 0) / panelHeight, 1))
    }

    func body(content: Content) -> some View {
        content
            .overlay {
                GeometryReader { proxy in
                    ZStack(alignment: .bottom) {
                        if displayed != nil {
                            // Độ mờ đi theo vị trí tấm (kéo / trượt đóng) nên không cần transition khi gỡ.
                            Color.sho.textPrimary.opacity(dimOpacity)
                                .ignoresSafeArea()
                                .onTapGesture(perform: dismiss)
                                .accessibilityLabel(Text("Close"))
                                .accessibilityAddTraits(.isButton)
                                .transition(.asymmetric(insertion: .opacity, removal: reduceMotion ? .opacity : .identity))
                        }
                        if let displayed {
                            panel(displayed, height: heightFraction.map { proxy.size.height * $0 })
                                // Mở: trượt lên từ đáy. Đóng: đã trượt khỏi màn bằng offset → gỡ ngay, không hiệu ứng.
                                .transition(
                                    reduceMotion
                                        ? .opacity
                                        : .asymmetric(insertion: .move(edge: .bottom), removal: .identity))
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                }
                .ignoresSafeArea(.keyboard)
            }
            .onAppear { displayed = item }
            .onChange(of: item?.id) { _, newID in
                if newID != nil { present() } else { slideOut() }
            }
    }

    private func present() {
        guard let item else { return }
        presentationToken += 1
        // Đang gõ ở ô tìm kiếm → hạ bàn phím để tấm không bị che.
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        var instant = Transaction()
        instant.disablesAnimations = true
        withTransaction(instant) { dragOffset = 0 }
        withAnimation(animation) { displayed = item }
    }

    /// Trượt tấm từ vị trí hiện tại (kể cả đang kéo dở) xuống hết chiều cao, nền mờ nhạt theo, trong cùng một
    /// hiệu ứng; xong mới gỡ tấm khỏi màn.
    private func slideOut() {
        guard displayed != nil else { return }
        let token = presentationToken
        let finish: () -> Void = {
            guard token == presentationToken, item == nil else { return }
            var instant = Transaction()
            instant.disablesAnimations = true
            withTransaction(instant) {
                displayed = nil
                dragOffset = 0
            }
        }
        if reduceMotion {
            withAnimation(animation) { displayed = nil }
            return
        }
        withAnimation(Metrics.closeAnimation) {
            dragOffset = max(panelHeight, Metrics.minimumCloseDistance) + Metrics.closeOvershoot
        } completion: {
            finish()
        }
    }

    private func panel(_ item: Item, height: CGFloat?) -> some View {
        let shape = UnevenRoundedRectangle(
            topLeadingRadius: Radius.pad, topTrailingRadius: Radius.pad, style: .continuous)
        return VStack(spacing: 0) {
            grabber
            sheetContent(item)
                .frame(maxWidth: .infinity, maxHeight: height == nil ? nil : .infinity)
        }
        .frame(height: height)
        .fixedSize(horizontal: false, vertical: height == nil)
        .frame(maxWidth: .infinity)
        .background {
            shape.fill(Color.sho.bgApp)
                .shoShadow(.raised)
                .ignoresSafeArea(edges: .bottom)
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { panelHeight = $0 }
        .offset(y: dragOffset)
        // Kéo được ở cả tấm (không chỉ vạch kéo); chạm nút bên trong vẫn hoạt động.
        .simultaneousGesture(dragGesture)
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape, dismiss)
    }

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: Metrics.dragMinimum)
            .onChanged { value in
                let translation = value.translation.height
                // Kéo lên: có lực cản, chỉ nhích nhẹ.
                dragOffset = translation >= 0 ? translation : translation * Metrics.upwardResistance
            }
            .onEnded { value in
                if value.translation.height > Metrics.dismissThreshold
                    || value.predictedEndTranslation.height > Metrics.dismissThreshold * 2
                {
                    dismiss()
                } else {
                    withAnimation(animation) { dragOffset = 0 }
                }
            }
    }

    /// Vạch kéo (vùng 28pt) — gợi ý kéo xuống để đóng.
    private var grabber: some View {
        Capsule()
            .fill(Color.sho.borderDefault)
            .frame(width: Metrics.grabberWidth, height: Metrics.grabberHeight)
            .frame(maxWidth: .infinity)
            .frame(height: Metrics.grabberArea)
            .contentShape(Rectangle())
            .accessibilityHidden(true)
    }

    /// ✕ / nền mờ / kéo đủ xa → báo màn gọi đóng; `onChange(of: item)` lo phần trượt xuống.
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
    static let dragMinimum: CGFloat = 8
    static let upwardResistance: CGFloat = 0.15
    /// Lò xo mượt, không nảy quá: mở / bật về.
    static let spring: Animation = .spring(response: 0.38, dampingFraction: 0.9)
    /// Đóng: trượt xuống, nhanh dần đều rồi chậm lại — không nảy.
    static let closeAnimation: Animation = .smooth(duration: 0.3)
    static let minimumCloseDistance: CGFloat = 400
    /// Trượt thêm một chút để bóng của tấm cũng ra khỏi màn.
    static let closeOvershoot: CGFloat = 40
}

extension View {
    /// Trình bày bottom sheet dính đáy khi `item` khác `nil`. Xem `ShoBottomSheetModifier`.
    /// `heightFraction: nil` → tấm cao vừa nội dung (Learn › Lesson sheet).
    func shoBottomSheet<Item: Identifiable, SheetContent: View>(
        item: Binding<Item?>,
        heightFraction: CGFloat? = 0.62,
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

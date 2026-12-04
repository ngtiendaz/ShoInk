import SwiftUI
import UIKit

extension View {
    /// Chạm ra ngoài ô nhập ở bất kỳ đâu trong cửa sổ → ẩn bàn phím. Gắn một lần ở gốc app (RootView).
    /// Dùng tap recognizer của UIKit trên window, không nuốt chạm (`cancelsTouchesInView = false`), nên nút,
    /// danh sách, cử chỉ khác vẫn chạy bình thường; chạm vào chính ô nhập thì bỏ qua.
    func dismissesKeyboardOnTapOutside() -> some View {
        background(KeyboardDismissInstaller().frame(width: 0, height: 0).allowsHitTesting(false))
    }
}

private struct KeyboardDismissInstaller: UIViewRepresentable {
    func makeUIView(context: Context) -> InstallerView {
        InstallerView()
    }

    func updateUIView(_ uiView: InstallerView, context: Context) {}

    final class InstallerView: UIView {
        private let dismisser = KeyboardDismisser()

        override func didMoveToWindow() {
            super.didMoveToWindow()
            guard let window else { return }
            dismisser.attach(to: window)
        }
    }
}

/// Giữ tap recognizer và làm delegate (không subclass UIGestureRecognizer).
private final class KeyboardDismisser: NSObject, UIGestureRecognizerDelegate {
    private lazy var recognizer: UITapGestureRecognizer = {
        let recognizer = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        recognizer.cancelsTouchesInView = false
        recognizer.delaysTouchesBegan = false
        recognizer.delaysTouchesEnded = false
        recognizer.delegate = self
        return recognizer
    }()

    func attach(to window: UIWindow) {
        guard recognizer.view !== window else { return }
        recognizer.view?.removeGestureRecognizer(recognizer)
        window.addGestureRecognizer(recognizer)
    }

    @objc private func dismissKeyboard() {
        recognizer.view?.endEditing(true)
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        // Chạm vào ô nhập (hoặc bên trong nó) thì giữ bàn phím.
        var view = touch.view
        while let current = view {
            if current is UITextField || current is UITextView { return false }
            view = current.superview
        }
        return true
    }

    func gestureRecognizer(
        _ gestureRecognizer: UIGestureRecognizer,
        shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer
    ) -> Bool {
        true
    }
}

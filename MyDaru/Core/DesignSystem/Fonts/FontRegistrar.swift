import CoreText
import Foundation
import os

/// Đăng ký các font OFL đóng gói trong app (Shippori Mincho, Klee One, Zen Kaku Gothic New).
/// Gọi được nhiều lần (app init, `#Preview`) — chỉ đăng ký một lần.
enum FontRegistrar {

    private static let logger = Logger(subsystem: "Daz.MyDaru", category: "FontRegistrar")
    private static var didRegister = false

    static func registerAll() {
        guard !didRegister else { return }
        didRegister = true

        let bundles = [Bundle.main, Bundle(for: BundleToken.self)]
        let urls = Set(bundles.flatMap { $0.urls(forResourcesWithExtension: "ttf", subdirectory: nil) ?? [] })
        guard !urls.isEmpty else {
            logger.error("No bundled .ttf fonts found.")
            return
        }
        for url in urls {
            var error: Unmanaged<CFError>?
            if !CTFontManagerRegisterFontsForURL(url as CFURL, .process, &error) {
                let cfError = error?.takeRetainedValue()
                // Đã đăng ký trước đó (vd. Preview reload) thì bỏ qua.
                if let cfError, CFErrorGetCode(cfError) == CTFontManagerError.alreadyRegistered.rawValue {
                    continue
                }
                logger.error(
                    "Cannot register \(url.lastPathComponent, privacy: .public): \(String(describing: cfError), privacy: .public)"
                )
            }
        }
    }
}

private final class BundleToken {}

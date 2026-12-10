import SwiftUI

/// Sheet "New notebook" (`NotebookAll.html` ③): Cancel + tiêu đề, xem trước bìa cập nhật ngay trên mặt trời Sun tint,
/// ô Name (bắt buộc) · Cover color (4 màu da), nút "Create notebook" (xám khi tên trống). Bỏ ô tên Nhật (2026-12-10).
/// Bàn phím **đè lên** nút Create (không đẩy nội dung); chạm ra ngoài ô nhập → ẩn bàn phím.
struct NewNotebookSheet: View {
    @Bindable var viewModel: NotebookListViewModel
    @FocusState private var isNameFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            header
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    preview
                    field("Name") {
                        TextField("e.g. Kanji practice", text: $viewModel.draft.name)
                            .shoTextStyle(.uiBodyLarge)
                            .focused($isNameFocused)
                            .submitLabel(.done)
                            .onSubmit { isNameFocused = false }
                    }
                    colorPicker
                    if viewModel.createError != nil {
                        Text("Couldn't create the notebook. Please try again.")
                            .shoTextStyle(.uiCaption)
                            .foregroundStyle(Color.sho.textAccent)
                    }
                }
                .padding(.horizontal, Spacing.screen)
                .padding(.bottom, Spacing.xl)
            }
            .scrollDismissesKeyboard(.interactively)
            ShoButton("Create notebook", style: .primary, fullWidth: true, isLoading: viewModel.isSaving) {
                Task { await viewModel.create() }
            }
            .disabled(!viewModel.canCreate)
            .padding(.horizontal, Spacing.screen)
            .padding(.bottom, Spacing.md)
        }
        // Bàn phím nổi đè lên nút Create thay vì đẩy cả sheet lên.
        .ignoresSafeArea(.keyboard, edges: .bottom)
        // Chạm vào chỗ trống (ngoài ô nhập) → ẩn bàn phím; nút / ô màu vẫn nhận chạm như thường.
        .contentShape(Rectangle())
        .onTapGesture { isNameFocused = false }
        .onAppear { isNameFocused = true }
    }

    private var header: some View {
        ZStack {
            Text("New notebook")
                .shoTextStyle(.jpTitle)
                .foregroundStyle(Color.sho.textPrimary)
            HStack {
                Button("Cancel", action: viewModel.cancelCreating)
                    .shoTextStyle(.uiBodyStrong)
                    .foregroundStyle(Color.sho.textSecondary)
                Spacer()
            }
        }
        .padding(.horizontal, Spacing.screen)
        .padding(.top, Spacing.xl)
        .padding(.bottom, Spacing.xs)
    }

    private var preview: some View {
        let draft = viewModel.draft
        return ZStack {
            SunMotif(.onLight, diameter: Metrics.sunDiameter)
            LeatherNotebookCover(
                name: draft.trimmedName.isEmpty ? String(localized: "New notebook") : draft.trimmedName,
                japaneseName: nil, cover: draft.cover, scale: Metrics.previewScale)
            .animation(.snappy, value: draft.cover)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Spacing.xs)
    }

    private func field<Input: View>(_ title: LocalizedStringKey, @ViewBuilder input: () -> Input) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xsPlus) {
            Text(title)
                .shoTextStyle(.uiOverline)
                .foregroundStyle(Color.sho.textSecondary)
                .padding(.horizontal, Spacing.xxs)
            input()
                .foregroundStyle(Color.sho.textPrimary)
                .tint(Color.sho.textBrand)
                .padding(.horizontal, Spacing.md)
                .frame(height: Metrics.fieldHeight)
                .background(
                    RoundedRectangle(cornerRadius: Radius.md, style: .continuous).fill(Color.sho.bgSurface))
                .overlay(
                    RoundedRectangle(cornerRadius: Radius.md, style: .continuous)
                        .strokeBorder(Color.sho.borderDefault, lineWidth: ShoBorder.hairline))
        }
    }

    private var colorPicker: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("Cover color")
                .shoTextStyle(.uiOverline)
                .foregroundStyle(Color.sho.textSecondary)
                .padding(.horizontal, Spacing.xxs)
            HStack(spacing: Spacing.mdMinus) {
                ForEach(UserNotebook.Cover.allCases, id: \.self) { cover in
                    let isSelected = viewModel.draft.cover == cover
                    Button {
                        viewModel.draft.cover = cover
                    } label: {
                        Circle()
                            .fill(cover.leather)
                            .frame(width: Metrics.swatch, height: Metrics.swatch)
                            .overlay {
                                if isSelected {
                                    ShoIconView(.check, size: ShoSize.iconMedium)
                                        .foregroundStyle(Color.sho.onLeather)
                                }
                            }
                            .padding(Metrics.ringGap)
                            .overlay(
                                Circle().strokeBorder(
                                    isSelected ? Color.sho.textPrimary : .clear, lineWidth: Metrics.ringWidth))
                    }
                    .buttonStyle(ShoPressableButtonStyle())
                    .accessibilityLabel(Text(cover.title))
                    .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
                    .sensoryFeedback(.selection, trigger: isSelected)
                }
            }
        }
    }

    private enum Metrics {
        static let sunDiameter: CGFloat = 180
        static let previewScale: CGFloat = 1.2
        static let fieldHeight: CGFloat = 50
        static let swatch: CGFloat = 44
        static let ringGap: CGFloat = 4
        static let ringWidth: CGFloat = 2
    }
}

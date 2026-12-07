# ShoInk — Git rules

Áp dụng cho cả người và agent (Claude) khi làm việc trong repo.

> **Cập nhật 2026-12-07:** dự án có **2 vai trò** — **BA** (docs + design) và **Developer** (code).
> Agent **không bao giờ tự commit / push**: mọi commit + push đều phải **hỏi chủ dự án trước** (§4).

## 1. Vai trò

| Vai trò | Làm gì | Không làm gì | Nhánh làm việc |
|---|---|---|---|
| **BA** | Viết / sửa spec, docs (`ShoInk/Docs/**`, `*.md`), design (`ShoInk/Docs/design/**`, `ShoInk/Docs/brand/**`, Figma) | **Không sửa code** (`*.swift`, `*.xcodeproj`, `Assets.xcassets`, `Resources/**`, test…) | Nhánh riêng `docs/update-<chủ-đề>` |
| **Developer** | Code theo đợt trong `ROADMAP.md` | — | Nhánh phase hiện tại (vd. `feature/phase_1_frontend`) |

Không rõ việc đang làm thuộc vai trò nào → hỏi chủ dự án.

## 2. Nhánh

| Nhánh | Vai trò | Ai được commit/push |
|---|---|---|
| `main` | Bản phát hành | **Chỉ khi chủ dự án đồng ý** |
| `develop` | Nhánh tích hợp | **Chỉ khi chủ dự án đồng ý** |
| `release/*`, `hotfix/*` và nhánh dùng để đẩy code lên sau này | Phát hành / sửa gấp | **Chỉ khi chủ dự án đồng ý** |
| Nhánh phase: `feature/phase_1_frontend`, `feature/phase-2-data`, `feature/phase-3-backend`, `feature/phase-4-release` (cột "Nhánh" trong `ROADMAP.md`) | Nhánh làm việc của Developer cho cả phase | Developer — **sau khi hỏi** (§4) |
| `docs/update-<chủ-đề>` (vd. `docs/update-learn-spec`, `docs/update-journal-design`) | Nhánh làm việc của BA | BA — **sau khi hỏi** (§4) |

### 2.1 Developer (giữ như cũ)

- Mỗi **phase** chỉ có **một nhánh làm việc** (chốt 2026-12-06). Mọi đợt (B*, C*, D*, E*) commit **thẳng lên nhánh phase** — **không tự tạo nhánh mới** cho từng đợt / task.
- Chỉ tạo nhánh khi **bắt đầu một phase mới**, đúng tên trong cột "Nhánh" của `ROADMAP.md`, từ `develop`.
- **Không** tạo `feature/<đợt>_…`, `refactor/…`, `chore/…`, `fixbug/…` — kể cả refactor, sửa lỗi: commit lên nhánh phase hiện tại.
- Đang đứng ở `main`/`develop` khi bắt đầu task → chuyển sang nhánh phase hiện tại; nhánh phase chưa có → hỏi chủ dự án.

### 2.2 BA

- BA làm trên nhánh riêng `docs/update-<chủ-đề>` (kebab-case, tiếng Anh), **tách từ nhánh phase đang phát triển** (hiện tại `feature/phase_1_frontend`):
  ```bash
  git fetch origin
  git switch -c docs/update-<chủ-đề> origin/feature/phase_1_frontend
  ```
- Chỉ sửa docs / spec / design. Phát hiện cần sửa code → ghi vào docs (vd. ROADMAP, spec) để Developer làm, **không tự sửa code**.
- **Trước mỗi lần commit hoặc push**, BA **bắt buộc rebase** lên nhánh phase mới nhất để đảm bảo docs dựa trên code mới:
  ```bash
  git fetch origin
  git rebase origin/feature/phase_1_frontend
  ```
  - Có conflict → dừng, báo chủ dự án, không tự chọn bên nào với file code.
  - Sau rebase, nhánh `docs/update-…` đã push trước đó phải push bằng `git push --force-with-lease` — **chỉ được dùng trên nhánh `docs/update-…` của chính BA**, không bao giờ trên nhánh phase / `develop` / `main`.
- Xong chủ đề → hỏi chủ dự án để merge (hoặc mở PR) `docs/update-…` vào nhánh phase.

## 3. Commit

- **Title: 1 dòng, tiếng Anh, ngắn gọn (≤ 72 ký tự)**, mô tả tổng thể thay đổi. Dạng mệnh lệnh, không dấu chấm cuối.
- Có thể thêm tiền tố mã đợt: `feat(B2): add ShoButton and ShoChip components`. Commit của BA dùng tiền tố `docs:` / `design:`.
- Body (tuỳ chọn): gạch đầu dòng chi tiết nếu thay đổi lớn.
- Mỗi commit = **một task rõ ràng**. Nhiều commit nhỏ là bình thường — dễ kiểm soát, dễ revert.
- Không commit file bí mật (`.env`, key, `settings.local.json`), file rác (`.DS_Store`, `xcuserdata/`).

Ví dụ title:

```
feat(B1): add typography, spacing and radius tokens
fix: correct stroke order animation timing on Word screen
refactor(B4): split Router into per-tab navigation paths
docs: update Learn flashcard spec
design: add Journal empty state screen
```

## 4. Hỏi trước khi commit + push (bắt buộc, cả BA và Developer)

Làm xong task **không tự động commit hay push**. Agent phải hỏi chủ dự án bằng một câu hỏi có **2 lựa chọn: Yes / No**, nội dung câu hỏi ghi rõ:

- **Nhánh** sẽ commit + push (vd. `feature/phase_1_frontend`, `docs/update-learn-spec`).
- **Nội dung**: commit title dự kiến + tóm tắt file thay đổi.
- (BA) có rebase / `--force-with-lease` hay không.

Ví dụ:

> **Commit + push lên `feature/phase_1_frontend`?**
> Title: `feat(B16): add quiz result screen` — sửa `Features/Learn/QuizResultView.swift`, `QuizViewModel.swift`, `Localizable.xcstrings`.
> → **Yes** / **No**

- **Yes** → mới commit và push.
- **No** → không commit, không push; giữ thay đổi trong working tree, chờ góp ý.

Câu trả lời Yes chỉ áp dụng cho **đúng lần commit đó** — task sau phải hỏi lại.

## 5. Luôn phải hỏi chủ dự án trước

- Tạo bất kỳ nhánh mới nào (trừ nhánh phase mới khi chủ dự án đã cho bắt đầu phase, và nhánh `docs/update-…` khi BA bắt đầu chủ đề mới — vẫn báo tên nhánh trong câu hỏi commit).
- Bất kỳ commit, push, merge, rebase nào trên `main`, `develop`, `release/*`, `hotfix/*` hoặc nhánh dùng để đẩy code phát hành.
- Merge `docs/update-…` vào nhánh phase; mở / merge Pull Request.
- `push --force`, xoá nhánh, viết lại lịch sử (`rebase`, `reset --hard`) trên nhánh đã push — ngoại lệ duy nhất: rebase + `--force-with-lease` trên nhánh `docs/update-…` của BA (§2.2), vẫn nêu trong câu hỏi commit.

## 6. Luồng chuẩn

**Developer**
1. Bắt đầu phase → tạo nhánh phase (tên trong `ROADMAP.md`) từ `develop`.
2. Mỗi đợt / task → làm trên nhánh phase → build sạch, test qua → **hỏi Yes/No** → Yes thì commit (title 1 dòng tiếng Anh) + push.
3. Xong phase → báo chủ dự án → được đồng ý mới mở PR vào `develop`.
4. `develop` → `main` chỉ khi phát hành, do chủ dự án quyết định.

**BA**
1. Tạo `docs/update-<chủ-đề>` từ nhánh phase mới nhất.
2. Sửa docs / spec / design (không sửa code).
3. `git fetch` + `git rebase origin/<nhánh phase>` → **hỏi Yes/No** → Yes thì commit + push (`--force-with-lease` nếu nhánh đã push trước đó).
4. Xong chủ đề → hỏi chủ dự án để merge vào nhánh phase.

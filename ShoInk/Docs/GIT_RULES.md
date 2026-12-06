# ShoInk — Git rules

Áp dụng cho cả người và agent (Claude) khi làm việc trong repo.

## 1. Nhánh

> **Chốt 2026-12-06:** mỗi **phase** chỉ có **một nhánh làm việc** (vd. `feature/phase_1_frontend`). Mọi đợt
> (B*, C*, D*, E*) commit **thẳng lên nhánh phase đó** — **không tự tạo nhánh mới** cho từng đợt / từng task.

| Nhánh | Vai trò | Ai được commit/push |
|---|---|---|
| `main` | Bản phát hành | **Chỉ khi chủ dự án đồng ý** |
| `develop` | Nhánh tích hợp | **Chỉ khi chủ dự án đồng ý** |
| `release/*`, `hotfix/*` và nhánh dùng để đẩy code lên sau này | Phát hành / sửa gấp | **Chỉ khi chủ dự án đồng ý** |
| Nhánh phase: `feature/phase_1_frontend`, `feature/phase-2-data`, `feature/phase-3-backend`, `feature/phase-4-release` (cột "Nhánh" trong `ROADMAP.md`) | Nhánh làm việc của cả phase | Agent **tự commit + push** khi xong task |

### Tạo nhánh

- Chỉ tạo nhánh khi **bắt đầu một phase mới**, đúng tên trong cột "Nhánh" của `ROADMAP.md`.
- **Không** tạo nhánh `feature/<đợt>_…`, `refactor/…`, `chore/…`, `fixbug/…` cho từng đợt / task — kể cả refactor, sửa lỗi, tài liệu: tất cả commit lên nhánh phase hiện tại.
- Muốn tách nhánh riêng vì lý do đặc biệt → **hỏi chủ dự án trước**.

## 2. Commit

- **Title: 1 dòng, tiếng Anh, ngắn gọn (≤ 72 ký tự)**, mô tả tổng thể thay đổi. Dạng mệnh lệnh, không dấu chấm cuối.
- Có thể thêm tiền tố mã đợt: `feat(B2): add ShoButton and ShoChip components`.
- Body (tuỳ chọn): gạch đầu dòng chi tiết nếu thay đổi lớn.
- Mỗi commit = **một task rõ ràng**. Nhiều commit nhỏ trên nhánh phase là bình thường — dễ kiểm soát, dễ revert.
- Không commit file bí mật (`.env`, key, `settings.local.json`), file rác (`.DS_Store`, `xcuserdata/`).

Ví dụ title:

```
feat(B1): add typography, spacing and radius tokens
fix: correct stroke order animation timing on Word screen
chore: move docs into ShoInk/Docs
refactor(B4): split Router into per-tab navigation paths
```

## 3. Quyền của agent

**Được tự làm (không cần hỏi)** trên **nhánh phase hiện tại**:
- Build sạch + chạy test xong task → **commit và push luôn** lên nhánh phase.

**Phải hỏi chủ dự án trước:**
- Tạo bất kỳ nhánh mới nào (trừ nhánh của phase mới, đúng tên trong `ROADMAP.md`, khi chủ dự án đã cho bắt đầu phase đó).
- Bất kỳ commit, push, merge, rebase nào trên `main`, `develop`, `release/*`, `hotfix/*` hoặc nhánh dùng để đẩy code phát hành.
- Mở / merge Pull Request.
- `push --force`, xoá nhánh, viết lại lịch sử (`rebase`, `reset --hard`) trên nhánh đã push.

Nếu đang đứng ở `main`/`develop` khi bắt đầu task → chuyển sang nhánh phase hiện tại (không tạo nhánh mới); nhánh phase chưa có → hỏi chủ dự án.

## 4. Luồng chuẩn

1. Bắt đầu phase → tạo nhánh phase (tên trong `ROADMAP.md`) từ `develop`.
2. Mỗi đợt / task → làm trên nhánh phase → build sạch, test qua → commit (title 1 dòng tiếng Anh) → push.
3. Xong phase → báo chủ dự án → được đồng ý mới mở PR vào `develop`.
4. `develop` → `main` chỉ khi phát hành, do chủ dự án quyết định.

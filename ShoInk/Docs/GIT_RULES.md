# ShoInk — Git rules

Áp dụng cho cả người và agent (Claude) khi làm việc trong repo.

## 1. Nhánh

| Nhánh | Vai trò | Ai được commit/push |
|---|---|---|
| `main` | Bản phát hành | **Chỉ khi chủ dự án đồng ý** |
| `develop` | Nhánh tích hợp | **Chỉ khi chủ dự án đồng ý** |
| `release/*`, `hotfix/*` và nhánh dùng để đẩy code lên sau này | Phát hành / sửa gấp | **Chỉ khi chủ dự án đồng ý** |
| `feature/*`, `refactor/*`, `chore/*`, `fixbug/*` | Nhánh làm việc | Agent **tự commit + push** khi xong task |

### Cách đặt tên nhánh

```
<loại>/<mã-đợt>_<mô-tả-ngắn>
```

- `<loại>`: một trong
  - `feature/` — tính năng mới, màn hình mới
  - `refactor/` — sắp xếp lại code, không đổi hành vi
  - `chore/` — cấu hình, tài liệu, dọn dẹp, dependency
  - `fixbug/` — sửa lỗi
- `<mã-đợt>`: mã trong `ROADMAP.md` (B0, B5, C4…), hoặc `phase-1`… cho nhánh cả phase. Bỏ qua nếu không thuộc đợt nào.
- `<mô-tả-ngắn>`: tiếng Anh, chữ thường, nối bằng `-`.

Ví dụ:

```
feature/phase-1_frontend
feature/B5_today-screen
refactor/B4_router-per-tab
chore/B0_cleanup
fixbug/writing-pad-stroke-offset
```

## 2. Commit

- **Title: 1 dòng, tiếng Anh, ngắn gọn (≤ 72 ký tự)**, mô tả tổng thể thay đổi. Dạng mệnh lệnh, không dấu chấm cuối.
- Có thể thêm tiền tố mã đợt: `feat(B2): add ShoButton and ShoChip components`.
- Body (tuỳ chọn): gạch đầu dòng chi tiết nếu thay đổi lớn.
- Mỗi commit = **một task rõ ràng**. Nhiều commit nhỏ trên nhánh feature là bình thường — dễ kiểm soát, dễ revert.
- Không commit file bí mật (`.env`, key, `settings.local.json`), file rác (`.DS_Store`, `xcuserdata/`).

Ví dụ title:

```
feat(B1): add typography, spacing and radius tokens
fix: correct stroke order animation timing on Word screen
chore: move docs into ShoInk/Docs
refactor(B4): split Router into per-tab navigation paths
```

## 3. Quyền của agent

**Được tự làm (không cần hỏi)** trên nhánh `feature/*`, `refactor/*`, `chore/*`, `fixbug/*`:
- Tạo nhánh mới theo quy tắc trên (tách từ `develop`).
- Build sạch + chạy test xong task → **commit và push luôn** lên nhánh đó.

**Phải hỏi chủ dự án trước:**
- Bất kỳ commit, push, merge, rebase nào trên `main`, `develop`, `release/*`, `hotfix/*` hoặc nhánh dùng để đẩy code phát hành.
- Mở / merge Pull Request.
- `push --force`, xoá nhánh, viết lại lịch sử (`rebase`, `reset --hard`) trên nhánh đã push.

Nếu đang đứng ở `main`/`develop` khi bắt đầu task → tạo nhánh làm việc trước rồi mới code.

## 4. Luồng chuẩn

1. `develop` → tạo `feature/<đợt>_<mô-tả>`.
2. Làm task → build sạch, test qua → commit (title 1 dòng tiếng Anh) → push.
3. Xong đợt/phase → báo chủ dự án → được đồng ý mới mở PR vào `develop`.
4. `develop` → `main` chỉ khi phát hành, do chủ dự án quyết định.

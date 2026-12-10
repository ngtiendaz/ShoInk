# ShoInk — Kế hoạch Backend & nguồn dữ liệu (đề xuất 2026-12-10)

> Bổ sung cho `PIVOT_PLAN.md` §7–§8 và `DATA_SOURCES.md`. **Đề xuất, chờ chủ dự án duyệt** (các mục ❓ ở §9).
> Nguyên tắc giữ nguyên: nội dung **lõi** đóng gói offline; dữ liệu học của người dùng ở **CloudKit private** (BE không đọc);
> BE chỉ lo **nội dung động, AI, gói trả phí**.

---

## 1. Bức tranh tổng thể

```
                            ┌─────────── build-time (máy dev, Python) ───────────┐
 KanjiVG, JMdict, KANJIDIC2, │ tools/build_data → characters.json, words.json,      │──► đóng gói trong app
 Kanjium, Tatoeba, JLPT list │ dictionary.sqlite (FTS5), course_n5 pack             │    (Resources/BundledData)
 WordNet-Ja, Wiktionary      └──────────────────────────────────────────────────────┘

 Admin (web) ── soạn / AI sinh nháp / duyệt ──► Supabase Postgres ──publish──► Content pack (JSON + audio)
                                                                              trên Storage/CDN + manifest
 iOS app ── GET manifest ──► tải pack mới (Daily Reading, level sau) ──► cache trên máy (offline)
         ── Sign in with Apple ──► Supabase Auth (JWT)
         ── /ai/* (chat, dịch, gọi thoại, chấm phát âm) ──► Edge Functions ──► LLM / Live voice (giữ key, quota)
         ── StoreKit 2 ──► App Store ──► Server Notifications V2 ──► Edge Function ──► bảng entitlement
         ── tiến độ, SRS, sổ tay, streak ──► SwiftData + CloudKit private (không qua BE)
```

Ba luồng dữ liệu tách bạch:

| Luồng | Ở đâu | Cập nhật bằng cách nào |
|---|---|---|
| **A. Nội dung lõi** (nét chữ, từ điển, N5) | Trong app | Script build → phát hành theo bản app |
| **B. Nội dung động** (Daily Reading, level N4+, bài bổ sung) | BE → pack tĩnh trên CDN → cache máy | Admin publish, app tự tải theo manifest |
| **C. Dữ liệu người dùng** | CloudKit private | App ghi trực tiếp; BE chỉ biết tài khoản + gói + quota AI |

---

## 2. Công nghệ đề xuất

| Phần | Đề xuất | Lý do | Phương án khác |
|---|---|---|---|
| BE chính | **Supabase** (Postgres + Auth + Storage + Edge Functions) | Một dịch vụ đủ: DB quan hệ cho admin, Auth hỗ trợ Sign in with Apple native (xác thực identity token, không cần Services ID), Storage + CDN cho pack, Edge Functions (TypeScript/Deno) cho AI proxy + webhook. Có Swift SDK. 1 người vận hành được | Cloudflare Workers + D1 + R2 (rẻ, nhanh, nhưng tự lo auth/admin); Firebase (NoSQL, kém hợp cho nội dung có quan hệ) |
| Web admin | **Next.js** (Vercel) + Supabase client, đăng nhập role `admin` | Form soạn bài, xem trước furigana, nút "AI draft" | Giai đoạn đầu dùng tạm Supabase Studio + script |
| Phân phối nội dung | **Pack JSON tĩnh** (+ audio m4a) trên Storage/CDN, có `manifest.json` (version + SHA256) | App không gọi DB lúc đọc → rẻ, nhanh, offline tốt, dễ rollback | API đọc trực tiếp từ DB (đắt hơn, khó offline) |
| LLM (chat, dịch, sinh nháp) | **Gemini Flash-Lite / Flash** qua Edge Function | Rẻ, tiếng Nhật tốt, đã nhắc trong pivot; đổi nhà cung cấp được sau lớp proxy | OpenAI, Claude |
| Gọi thoại realtime | **Gemini Live API** với **ephemeral token**: BE cấp token ngắn hạn (khoá model + cấu hình), app kết nối WebSocket thẳng | Không lộ API key, độ trễ thấp, BE không phải chuyển tiếp audio. ⚠️ Ephemeral token đang *preview* | OpenAI Realtime (cũng có client secret ngắn hạn) |
| TTS cho bài đọc | Sinh sẵn lúc publish bằng **Google Cloud TTS / Azure Neural** `ja-JP`, lưu m4a trong pack | Giọng tốt, đọc cả bài; từ lẻ vẫn dùng `AVSpeechSynthesizer` trên máy (miễn phí, offline) | Không dùng VOICEVOX (điều khoản nhân vật/giọng) |
| Tách từ / furigana (admin + build) | **Sudachi** (sudachipy, Apache-2.0) hoặc MeCab + UniDic | Tự động furigana, kiểm tra từ/kanji có đúng level | `cutlet` cho romaji (đã có trong DATA_SOURCES) |

---

## 3. Dữ liệu lấy từ đâu, bằng cách nào

### 3.1 Nội dung lõi — build-time (đợt C1, C8, C9)
Chi tiết nguồn + map trường đã có ở `DATA_SOURCES.md`. Tóm tắt:

| Dữ liệu | Nguồn | Cách lấy | Đầu ra |
|---|---|---|---|
| Thứ tự nét kanji + kana | KanjiVG (CC BY-SA 3.0) | `gh release download` → parse SVG, sort nét | `characters.json` |
| Nghĩa/âm kanji | KANJIDIC2 qua jmdict-simplified (CC BY-SA 4.0) | tải release JSON | `characters.json` |
| Level kanji | kanji-data `jlpt_new` (MIT) | raw JSON | `characters.json` |
| Từ vựng + nghĩa + ví dụ | JMdict (jmdict-examples-eng, CC BY-SA 4.0) + Tatoeba (CC BY 2.0 FR) | tải release hằng tuần, **pin version + SHA256** (`sources.lock.json`) | `words.json` + `dictionary.sqlite` |
| Level từ | JLPT list cộng đồng (Waller CC BY / stephenmk CC BY-SA) | CSV, join theo `jmdict_seq` | trường `jlpt` |
| Pitch accent, kotowaza, 四字熟語 | Kanjium (CC BY-SA 4.0) | raw TSV | `words`, `phrases` |
| Đồng nghĩa / trái nghĩa | **Japanese WordNet** (giấy phép kiểu BSD: dùng mọi mục đích, giữ license, ghi link) | tải SQLite bản phát hành, map qua lemma | bảng `synonyms` trong `dictionary.sqlite` |
| Từ điển offline | JMdict đầy đủ → lọc ~20–30k mục (common + JLPT + có ví dụ) | SQLite **FTS5**: index kanji/kana/romaji + gloss EN (tra ngược) | `dictionary.sqlite` (ước 15–25 MB) |
| ❌ Không lấy | Tần suất Halpern (EDRDG), NHK/báo, đề JLPT, Minna/Genki, mnemonic WaniKani | — | — |

Quy trình: `fetch.py` (tải vào `.cache/`, khoá version) → `parse_*.py` → `join.py` → `validate.py` (JSON Schema + assert nghiệp vụ) → `emit.py`. Chạy lại được bất cứ lúc nào, output ổn định để diff được.

### 3.2 Lộ trình N5 (unit, lesson, ngữ pháp, quiz, câu test xếp lớp) — đợt C8
- **Nguồn:** tự viết. Thứ tự chủ đề tham khảo giáo trình phổ biến nhưng **không chép** nội dung.
- **Cách làm:**
  1. Danh sách đầu vào cố định: ~700 từ N5 (JLPT list), ~100 kanji N5, ~100 điểm ngữ pháp N5 (tự liệt kê).
  2. Chia unit theo chủ đề (Greetings, Family, Food…) — script gom từ theo nhãn chủ đề + chỉnh tay.
  3. **AI sinh nháp** giải thích ngữ pháp, câu ví dụ, câu hỏi quiz/placement — prompt ràng buộc *chỉ dùng từ + kanji đã học tới lesson đó*.
  4. **Kiểm tra tự động** (tách từ Sudachi): từ ngoài danh sách cho phép, kanji vượt level, câu quá dài → cảnh báo.
  5. **Duyệt tay** (cần người giỏi tiếng Nhật — ❓ §9) → publish.
- **Nơi soạn:** ban đầu là file YAML/JSON trong repo (`content/course/n5/*.yaml`) + script kiểm tra — chưa cần BE. Khi có admin (D2) thì chuyển vào DB, export ra cùng định dạng pack.
- N5 **đóng gói trong app** (offline, miễn phí); N4+ tải qua pack (premium).

### 3.3 Daily Reading — nội dung động (đợt D2)
- **Nguồn:** tự viết hoặc AI sinh nháp + duyệt; không lấy báo thật.
- **Pipeline trong admin:**
  1. Chọn level + chủ đề → **AI draft** (đoạn 4–10 câu, giới hạn từ vựng theo level).
  2. Tự động: tách câu, tách từ, sinh furigana (Sudachi), bản dịch EN từng câu (LLM), danh sách từ đáng lưu (map `words.id` của từ điển), cảnh báo từ/kanji vượt level.
  3. Biên tập viên sửa trực tiếp (văn bản, furigana, dịch) → **duyệt**.
  4. **Publish:** sinh audio TTS cả bài + từng câu, đóng thành pack `reading-YYYY-WW.json` (+ audio), cập nhật `manifest.json`.
- App: `ReadingRepository` tải manifest khi mở Daily, tải pack chưa có, cache; offline dùng cache.

### 3.4 Audio
| Loại | Cách |
|---|---|
| Từ lẻ, câu ví dụ trong từ điển | `AVSpeechSynthesizer` `ja-JP` đọc theo kana, trên máy (như hiện nay) |
| Bài đọc, câu nghe-viết trong lesson | TTS cloud sinh sẵn lúc build/publish → m4a nhỏ (~24 kbps) trong pack |
| Gọi thoại AI | Gemini Live (audio realtime) |

### 3.5 Dữ liệu người dùng
Không đổi: SwiftData + CloudKit private (tiến độ, SRS, sổ tay, streak, kết quả test, cài đặt). BE chỉ lưu: tài khoản (Apple `sub`), gói trả phí, bộ đếm quota AI, báo cáo nội dung AI. Level ước tính tính trên máy, gửi kèm request AI khi cần.

---

## 4. Mô hình dữ liệu BE (Postgres)

| Bảng | Trường chính | Ghi chú |
|---|---|---|
| `profiles` | `id` (= auth user), `apple_sub`, `created_at`, `locale` | Không lưu tiến độ học |
| `entitlements` | `user_id`, `product_id`, `status`, `expires_at`, `original_transaction_id`, `app_account_token` | Cập nhật từ App Store Server Notifications V2 |
| `ai_usage` | `user_id`, `day`, `chat_messages`, `voice_seconds`, `pron_checks` | Quota theo ngày/tháng |
| `content_items` | `id`, `kind` (reading / lesson / grammar / question), `level`, `status` (draft → review → published), `body` jsonb, `version`, `author`, `reviewed_by` | Mọi nội dung động |
| `packs` | `id`, `kind`, `level`, `version`, `url`, `sha256`, `size`, `published_at` | Mỗi lần publish = 1 bản ghi; rollback = trỏ manifest về bản trước |
| `ai_reports` | `user_id`, `conversation_excerpt`, `reason`, `created_at` | Nút báo cáo câu trả lời AI |
| `audit_log` | `actor`, `action`, `target`, `at` | Thao tác admin |

Bảo mật: Row Level Security — người dùng chỉ đọc `entitlements`/`ai_usage` của mình; chỉ role `admin`/`editor` được ghi `content_items`.

---

## 5. API (REST, `/v1`, JWT của Supabase Auth)

| Method | Path | Mô tả |
|---|---|---|
| GET | `/v1/content/manifest` | Danh sách pack: `{id, kind, level, version, url, sha256, size, minAppVersion, premium}` — có thể là file tĩnh trên CDN |
| GET | *(CDN)* `packs/<id>-<version>.json` | Tải pack; pack premium cần signed URL (`/v1/content/packs/{id}/url`) |
| GET | `/v1/me` | Gói hiện tại, quota còn lại |
| POST | `/v1/ai/chat` | Chat (SSE stream). Body: `messages`, `level`, `scenario?`, `focusWords?` |
| POST | `/v1/ai/translate` | EN → JA theo level + furigana + danh sách từ (thay Journal cũ) |
| POST | `/v1/ai/voice/session` | Trả **ephemeral token** Gemini Live (khoá model, system prompt, thời lượng theo quota) |
| POST | `/v1/ai/pronunciation` | Premium: audio + câu mẫu → nhận xét |
| POST | `/v1/ai/reports` | Báo cáo câu trả lời AI |
| POST | `/v1/appstore/notifications` | Webhook App Store Server Notifications V2 (xác minh JWS) |

App: thêm vào `Core/Networking` (`APIClient`, `Endpoint`, `AppError` — đợt D3); repository mới: `ContentPackRepository` (manifest + cache), `ReadingRepository`, `AIRepository`, `SubscriptionService` (StoreKit 2).

Quy tắc AI: mọi request đi qua Edge Function → kiểm tra JWT, quota, gói; system prompt cố định theo persona "Daru — bạn học/thầy" + level; lọc nội dung; chỉ log số lượng (không lưu nội dung hội thoại lâu dài, trừ khi bị báo cáo).

---

## 6. Môi trường & vận hành
- 2 project Supabase: **dev** và **prod**; app chọn theo build configuration (đợt D6).
- Secrets (key LLM, TTS, App Store) chỉ ở env của Edge Function, không bao giờ nằm trong app.
- Migration SQL trong repo (`backend/supabase/migrations`), Edge Functions trong `backend/supabase/functions`, admin trong `backend/admin`.
- Theo dõi: log Edge Functions, cảnh báo khi chi phí AI/ngày vượt ngưỡng.
- Chi phí giai đoạn đầu (ước, cần kiểm tra bảng giá khi chốt): Supabase gói Pro cỡ vài chục USD/tháng; LLM text rất rẻ mỗi tin; **gọi thoại realtime là khoản lớn nhất** → giới hạn phút theo gói.

---

## 7. Lộ trình triển khai (khớp ROADMAP)

| Bước | Việc | Cần BE? |
|---|---|---|
| **C1** | `tools/build_data`: KanjiVG + JMdict + KANJIDIC2 + Kanjium + JLPT → `characters/words.json` | Không |
| **C9** | `dictionary.sqlite` FTS5 + WordNet-Ja + pitch | Không |
| **C8** | Nội dung N5 dạng YAML trong repo + script kiểm tra level + AI sinh nháp (script local) | Không |
| **D1** | Supabase dev/prod, schema §4, Auth Apple, manifest + pack tĩnh đầu tiên | Có |
| **D3/D4** | `APIClient`, Sign in with Apple thật → JWT Supabase | Có |
| **D2** | Web admin: Daily Reading (soạn, AI draft, kiểm tra, publish pack + TTS) → sau đó lesson N4 | Có |
| **D7** | AI proxy: chat → translate → voice (ephemeral token) → chấm phát âm | Có |
| **D8** | StoreKit 2 + webhook + entitlement + khoá pack premium | Có |

Thứ tự hợp lý: **C1 → C9 → C8** (app chạy offline đầy đủ với N5, chưa cần server) → **D1 → D3/D4 → D2** → **D7** → **D8**.

---

## 8. License cần ghi trong Credits
KanjiVG (CC BY-SA 3.0), JMdict/KANJIDIC2 (EDRDG, CC BY-SA 4.0 — kiểm tra lại phiên bản trên edrdg.org), Kanjium (CC BY-SA 4.0), Tatoeba (CC BY 2.0 FR), Wiktionary (CC BY-SA 4.0), JLPT list (Waller CC BY / stephenmk CC BY-SA 4.0), kanji-data (MIT), **Japanese WordNet** (giấy phép riêng kiểu BSD — kèm file license + link trang dự án; đọc bản gốc `license.txt` trước khi phát hành), font OFL. File data phái sinh phát hành theo CC BY-SA; mã nguồn app không bị ảnh hưởng.

---

## 9. Câu hỏi cho chủ dự án
1. ❓ Chốt **Supabase** (đề xuất) hay Cloudflare / Firebase?
2. ❓ Nhà cung cấp AI: Gemini (đề xuất) cho cả chat + voice, hay tách?
3. ❓ Ai **duyệt nội dung tiếng Nhật** (ngữ pháp, bài đọc, câu test)? Cần người đọc tốt tiếng Nhật trước khi phát hành.
4. ❓ TTS cloud: Google hay Azure (so giọng `ja-JP` rồi chọn)?
5. ❓ Giai đoạn đầu soạn N5 bằng **file YAML trong repo** (nhanh, chưa cần admin) — đồng ý?
6. ❓ Vùng đặt server (US / EU / Tokyo) — ảnh hưởng độ trễ gọi thoại và privacy policy.

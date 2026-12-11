# MyDaru — Pivot: app học tiếng Nhật theo lộ trình (chốt 2026-12-09)

> **Tài liệu gốc cho hướng mới.** Khi mâu thuẫn với `PLAN.md`, `SCREEN_FLOWS.md` §0, `LEARN_PLAN.md` → **tài liệu này thắng**. Các tài liệu cũ vẫn mô tả đúng **code hiện tại** trên `feature/phase_1_frontend`.
> Nhánh docs: `docs/update-pivot-roadmap`. Linh vật: **Daruma "Daru" — đã chốt 2026-12-10** (§11).

---

## 0. Tóm tắt quyết định

| Chủ đề | Chốt |
|---|---|
| Định vị | **Lộ trình học tiếng Nhật N5→ cho người đã biết kana, học từ + kanji qua viết tay.** Không làm app "học tổng quát kiểu Duolingo", giữ luyện viết làm điểm khác biệt. |
| Thị trường | **Nước ngoài trước** (UI tiếng Anh). Việt Nam sau: chỉ đổi text (String Catalog) + data (nghĩa `vi`). |
| Không làm | **Luyện đề JLPT** (đề thi thử, chứng chỉ giả). **Journal** (bỏ, AI thay thế). |
| Tab bar | **Daily · Learn · AI · Dictionary · Notebook** (AI ở giữa). **Me** = avatar góc trên bên phải mọi màn gốc. |
| Điều hướng | Mỗi tab **1 navigation stack riêng**, back đúng thứ tự đã bấm; không nhảy tab (mở Lesson từ Daily = push trong stack Daily). |
| Learn | **Level → Unit (chủ đề) → Lesson → Checkpoint**. Test xếp lớp lúc đầu + test lại. Có ngữ pháp. |
| Luyện viết | Là **một dạng bài tập trong lesson**: kanji mới → Trace → Guided; lesson sau / checkpoint → **nghe viết** (Free, gồm viết kanji). |
| Luyện nói | Bản đầu: Speech-to-text Apple, chấm "đọc ra có khớp chữ không". Sau: AI nhận xét phát âm (Gemini Lite) = **premium** (icon khoá). |
| Notebook | Sổ tay người dùng tự tạo + **ôn SRS** + số liệu đã học / đang học / hay sai. |
| Daily | Streak, tiến trình, nút tiếp tục bài học, thẻ "N từ cần ôn", **Daily Reading** (tiếng Nhật đầy đủ, chạm câu xem dịch, chạm từ lưu sổ). |
| Nội dung đọc | Admin thêm qua **web admin + BE** (có thể dùng AI tạo rồi duyệt). **Không chép báo thật** (NHK…). |
| Đánh giá trình độ | **Ước tính / khuyến nghị**, không khẳng định; đo 4 mảng: Từ vựng · Kanji · Ngữ pháp · Đọc/Nghe. |
| Kiếm tiền | Freemium, **không quảng cáo**. N5 miễn phí; premium mở level sau, AI voice, chấm phát âm AI, chấm nét Strict… (§9). |
| Thứ tự làm | **Learn + Notebook** trước (2 trụ chính) → Dictionary → Daily → đánh giá level → AI (hiển thị tạm trước) → widget. |

---

## 1. Research tóm tắt (2026-12-09)

### 1.1 Đối thủ & chức năng cốt lõi
| Nhóm | App | Cốt lõi |
|---|---|---|
| Lộ trình + game hoá | Duolingo, LingoDeer, Renshuu | Cây bài, streak, XP, bài 3–5 phút |
| Kanji | WaniKani | Bộ thủ → kanji → từ, mnemonic, SRS, khoá theo level |
| Ngữ pháp | Bunpro | Ngữ pháp theo JLPT + SRS |
| Đọc báo | Todaii, NHK Easier | NHK Easy + furigana, chạm tra từ, lưu sổ |
| Từ điển (VN) | Mazii | Tra từ, dịch, kanji, ngữ pháp, AI chat; nhiều quảng cáo |
| Luyện thi (VN) | Migii, JLPT UP | Đề thi thử N5–N1 |
| Nội dung thật | Migaku, Satori Reader | Đọc/xem nội dung thật, tạo thẻ 1 chạm |
| Mascot + chibi | ForumFlash | Linh vật làm gương mặt app |

Không app nào phủ hết; review thường khuyên **ghép nhiều app**. Duolingo bị chê "hết cây vẫn chưa đọc/nói được".

### 1.2 Thói quen người học
- **Nước ngoài:** động lực văn hoá (anime/manga/J-POP 85,5% ở Tây Âu — Japan Foundation 2024); kanji là rào cản lớn nhất; cần thói quen hằng ngày. Streak giữ người quay lại nhưng **mất streak là lúc bỏ app nhiều nhất** → cần streak freeze.
- **Việt Nam:** động lực công cụ (JLPT để đi làm, thực tập sinh, du học); bám Minna, giải thích tiếng Việt, giá rẻ. Thị trường có Mazii/Migii. (Chưa có số liệu khảo sát riêng VN.)
- Người mới cần **lộ trình** (sợ không biết học gì tiếp); qua N4 cần **nội dung thật** + SRS.

### 1.3 Kiếm tiền (số liệu tham khảo)
- Duolingo FY2025: doanh thu 1,04 tỷ USD, ~81% từ subscription, **~9% người dùng trả tiền**; đã giảm upsell vì làm chậm tăng trưởng.
- RevenueCat 2026 (mọi ngành): hard paywall chuyển đổi 10,7% vs freemium 2,1%; giữ chân năm 1 tương đương. Mảng học tiếng Nhật ngách hay có **gói lifetime** (Bunpro, Migaku).

Nguồn: Clozemaster, Preply, Migaku blog, Tofugu, MOFA/Japan Foundation, Duolingo IR + shareholder letter Q4 2025, Motley Fool, RevenueCat SOSA 2026, EDRDG, KanjiVG mailing list, Kanjium README, jlpt.jp FAQ/policy.

---

## 2. Cấu trúc tab & điều hướng

```
┌──────────────────────────────── [avatar Me] ┐   ← góc trên phải mọi màn gốc
│                                              │
│  Daily   Learn   ( AI )   Dictionary  Notebook│   ← tab bar nổi, AI ở giữa
└──────────────────────────────────────────────┘
```

| Tab | Tiêu đề | Vai trò |
|---|---|---|
| Daily | 毎日 | Hôm nay: streak, tiến trình, tiếp tục bài, ôn SRS đến hạn, Daily Reading |
| Learn | 学ぶ | Lộ trình Level → Unit → Lesson → Checkpoint, test xếp lớp |
| AI | (tên chốt sau, gắn linh vật) | Chat tiếng Nhật, gọi thoại luyện nói, luyện viết với AI. **Trả phí** (§5.3) |
| Dictionary | 辞書 | Tra Anh⇄Nhật, chi tiết từ đầy đủ |
| Notebook | 手帳 | Sổ tay tự tạo + ôn SRS + số liệu từ |
| Me (avatar) | — | Hồ sơ, level ước tính, test lại, cài đặt, gói premium, widget (sau), credits, đăng xuất |

**Rule điều hướng (giữ + bổ sung):**
- Mỗi tab 1 `NavigationStack` riêng; đổi tab không mất stack; back đúng thứ tự bấm.
- **Không nhảy tab.** Cùng một màn (Lesson, Word detail, Review…) được push vào **stack của tab đang đứng**. Ví dụ "Continue lesson" ở Daily → push Lesson trong stack Daily.
- Tiến độ là **state chung ở Repository**, không phải state của tab: học xong ở Daily thì cây Learn cập nhật.
- Me mở bằng avatar → push (hoặc sheet — chốt khi làm UI) trong stack tab hiện tại.
- Tab bar chỉ hiện ở màn gốc (giữ như cũ).

---

## 3. Learn — lộ trình

### 3.1 Cấu trúc
```
N5 ─ Unit 1: Greetings ── L1 ─ L2 ─ L3 ─ [Checkpoint] ─ L4 ─ L5 ─ [Unit test]
   ├ Unit 2: Family ──── …
   └ …
N4 ─ …   (khoá premium)
```
- Màn gốc Learn: chọn/thấy level hiện tại → danh sách Unit (chủ đề, có % hoàn thành) → chạm Unit → **cây lesson dạng đường** (bài 1 → n, checkpoint xen giữa). Bài sau mở khi xong bài trước; có nút **"nhảy tới đây"** (làm test ngắn để bỏ qua).
- MVP nội dung: **chỉ N5** (đủ dùng), mở rộng sau.

### 3.2 Một lesson gồm các bước (theo thứ tự, có thể thiếu bước nếu không có nội dung)
| Bước | Mô tả | Ghi chú |
|---|---|---|
| 1. Thẻ từ mới | Flashcard: từ, cách đọc, nghĩa, nghe | Dùng lại Flashcards (B15) |
| 2. Ngữ pháp | 1 điểm ngữ pháp: giải thích ngắn + ví dụ | Mới |
| 3. Luyện viết | Kanji **mới**: Trace → Guided (Writing hiện có) | Lần đầu gặp kanji không bắt viết tự do |
| 4. Quiz | Trắc nghiệm 4 đáp án | Dùng lại QuizGenerator |
| 5. Nghe viết | Nghe audio → **viết tay** (Free, gồm kanji đã học) hoặc gõ kana | Lesson sau / checkpoint |
| 6. Luyện nói | Đọc to từ/câu → Speech-to-text Apple `ja-JP` → so khớp chữ | Free. Chấm phát âm AI = premium (khoá) |
| 7. Kết quả | Điểm, từ mới vào SRS, lưu sổ 1 chạm | |

- **Checkpoint / Unit test:** trộn quiz + nghe + đọc ngắn + nghe viết; điểm dùng cho ước tính level (§6).
- Từ trong lesson **tự động vào SRS** khi học xong lesson.

### 3.3 Test xếp lớp (placement)
- Lúc onboarding (sau chọn mục tiêu) — có thể bỏ qua = bắt đầu N5 Unit 1.
- Thích ứng ~15–20 câu (~5 phút): bắt đầu N5, đúng ≥ 80% → lên level kế, sai nhiều → dừng. Mỗi level trộn từ vựng, đọc kanji, ngữ pháp, đoạn đọc ngắn, 1 câu nghe.
- Ngân hàng câu test phải có **N5 + N4** dù lesson mới có N5; vượt N4 → "N4+ · nội dung đang bổ sung".
- Kết quả: đánh dấu lesson trước đó là "đã test qua"; từ của chúng vào SRS ở mức thấp (không tính là "vững").
- **Test lại** ở Me: cooldown 7 ngày; test cao lên → mở lộ trình; test thấp xuống → **không xoá tiến độ**, chỉ đổi khuyến nghị.

---

## 4. Notebook — sổ tay + ôn tập

- **Sổ tay tự tạo:** người dùng tạo/đặt tên/sửa/xoá sổ. Một từ có thể nằm ở nhiều sổ.
- **Lưu từ (ở mọi nơi có từ: lesson, Dictionary, Word detail, Daily Reading, AI):** bấm Lưu → **bottom sheet** danh sách sổ **cuộn ngang**: ô "+ Sổ mới" đầu tiên, sổ dùng gần nhất đứng đầu, sổ đã chứa từ có ✓ → chạm sổ để lưu/bỏ.
- **Học lại một sổ:** dùng chính **màn Lesson** (flashcard, quiz, viết, nghe, nói) với nguồn là từ trong sổ.
- **SRS:**
  - Từ học trong lesson → tự vào SRS.
  - Từ lưu tay → **không** tự vào; mỗi sổ có công tắc "Review this notebook with SRS".
  - Màn Review (Again/Hard/Good/Easy) giữ, mở từ Notebook **và** từ thẻ "N từ cần ôn" ở Daily (push trong stack tab đó).
- **Số liệu:** đã học (vững) · đang học · hay sai (tỉ lệ Again cao) — chạm để xem danh sách / ôn riêng.
- Ôn tự do không đổi tiến trình lộ trình.

---

## 5. Các tab còn lại

### 5.1 Daily
- Header: 毎日 + **streak** (🔥 + số; có **streak freeze**).
- **Tiến trình:** level/unit hiện tại, % unit, mục tiêu ngày (vd. 1 lesson hoặc 10 phút).
- **Continue lesson:** push màn Lesson ngay trong stack Daily.
- **Thẻ "N words to review"** → push Review trong stack Daily.
- **Daily Reading:** danh sách bài theo level người dùng. Màn đọc: **toàn tiếng Nhật** có furigana (bật/tắt); **chạm câu** → hiện bản dịch; **chạm từ** → popup nghĩa + Lưu (bottom sheet sổ tay); nghe đọc cả bài.
- Phiên 3 bước cũ (New word → Write → Copy) + con dấu: **câu hỏi mở** (§12).

### 5.2 Dictionary
- Tra **Anh → Nhật** (tìm ngược trong nghĩa tiếng Anh) và **Nhật → Anh** (kanji/kana/romaji).
- **Word detail** (dùng lại màn toàn màn hình đã có, mở rộng): nghĩa · cách đọc + pitch accent · nghe · thứ tự nét + "Luyện viết" · ví dụ · **đồng nghĩa / trái nghĩa** (ẩn mục khi không có data) · Lưu vào sổ.
- **Offline:** đóng gói bản rút gọn ~20–30k từ thông dụng (SQLite + full-text search), không cần mạng.

### 5.3 AI (làm sau Learn + Notebook, trước đó hiển thị tạm)
- Chat tiếng Nhật với AI (theo level + từ trong sổ), **gọi thoại** luyện nói, luyện viết câu (thay Journal: viết tiếng Anh → AI dịch theo level + furigana → chép tay / lưu từ).
- Kịch bản nhập vai (konbini, hỏi đường, tự giới thiệu…), chip gợi ý câu trả lời, transcript có furigana + chạm dịch + lưu từ, nhận xét sau cuộc gọi.
- **Thu phí:** chat chữ free giới hạn vài tin/ngày; gọi thoại premium (có thể tặng 1 lượt thử); giới hạn phút/tháng kể cả premium. Chi tiết chốt sau.
- Yêu cầu: qua BE (giữ API key, quota, xác thực receipt); nhãn rõ "AI"; bộ lọc nội dung + nút báo cáo; privacy ghi rõ gửi dữ liệu cho bên thứ ba. Persona = **bạn học / thầy**, không theo hướng companion tình cảm.

### 5.4 Me (avatar)
- Hồ sơ, **level ước tính** (§6) + nút test lại, mục tiêu ngày, cài đặt (chấm nét Gentle/Standard/Strict, âm thanh, nhắc học, furigana mặc định…), gói Premium, Credits & data licenses, đăng xuất.
- **Widget màn hình khoá** (mở rộng sau khi xong chức năng chính): app chỉ cung cấp widget + màn cấu hình (lấy từ sổ nào, đổi từ sau bao lâu) + hướng dẫn thêm; người dùng tự thêm từ màn hình khoá iOS.

---

## 6. Ước tính trình độ (chỉ ước tính / khuyến nghị)

- **4 mảng mỗi level:** Từ vựng · Kanji · Ngữ pháp · Đọc/Nghe.
- **% độ phủ** = số mục "vững" / tổng mục của level. "Vững" = khoảng ôn SRS ≥ 7 ngày. Đọc/Nghe = điểm checkpoint/unit test.
- **Khuyến nghị level L** khi mọi mảng của L ≥ 70%.
- Hiển thị: `Recommended: N4 · Vocab 72% · Kanji 65% · Grammar 80% · Reading 70%` — không dùng chữ "Your level is".
- Chỉ ước tính trong phạm vi nội dung app có (lộ trình mới N5 → không nói N2).
- Tính **trên máy** (BE không đọc được CloudKit private); AI cần level thì app gửi kèm.
- Thuật toán ở `Logic/LevelEstimator` (có test).

---

## 7. Dữ liệu, lưu trữ, backend

| Phần | Nằm ở | Ghi chú |
|---|---|---|
| Lộ trình N5 (unit, lesson, ngữ pháp, câu), từ điển rút gọn, nét KanjiVG | **Đóng gói trong app**, offline | Build bằng script (Phase 2) |
| Daily Reading, nội dung thêm sau (level mới, bài mới) | **BE**, app tải về + cache + version | Admin thêm qua web admin, có thể dùng AI tạo rồi duyệt |
| Dữ liệu người dùng: tiến độ lộ trình, SRS, sổ tay, streak, kết quả test, cài đặt | **SwiftData + CloudKit private** (giữ như đã chốt) | |
| AI chat/voice, quota, gói trả phí | **BE** | Token Sign in with Apple, xác thực giao dịch StoreKit 2 |

- **Thay đổi so với quyết định cũ:** trước đây "toàn bộ nội dung đóng gói, không cần server" → nay **cần BE + web admin** cho nội dung động và AI. Nội dung lõi vẫn offline.
- BE + web admin: công nghệ chốt sau (Phase 3). Tối thiểu: CRUD bài đọc (JA, bản dịch theo câu, level, từ vựng), CRUD lesson/unit mới, sinh nháp bằng AI → duyệt → publish; API đọc nội dung có version; proxy AI + quota; webhook App Store Server Notifications.

---

## 8. Nguồn data & license (dùng thương mại)

| Nguồn | Dùng cho | Thương mại |
|---|---|---|
| JMdict / KANJIDIC2 (EDRDG) | Từ điển, nghĩa, kanji | ✅ CC BY-SA, ghi nguồn, khuyến khích donate. ⚠️ **Không dùng số tần suất của Jack Halpern** khi chưa xin phép |
| KanjiVG | Thứ tự nét | ✅ CC BY-SA 3.0 (data sửa giữ license; code app không bị ảnh hưởng) |
| Kanjium | Pitch accent | ✅ CC BY-SA 4.0 |
| Tatoeba | Câu ví dụ | ✅ CC BY 2.0 FR, ghi nguồn; chất lượng không đều → duyệt tay |
| Wiktionary | Thành ngữ | ✅ CC BY-SA |
| Japanese WordNet (NICT) | Đồng nghĩa / trái nghĩa | ✅ license thoáng (kiểm tra lại trước khi phát hành) |
| JLPT word list cộng đồng (Tanos / J. Waller) | Phân level | ✅ CC BY (không có list chính thức từ 2010) |
| Nội dung tự viết / AI tạo + duyệt tay | Ngữ pháp, bài đọc, câu test | ✅ của mình |
| ❌ Đề JLPT thật / sách luyện thi chính thức | — | Bản quyền Japan Foundation + JEES |
| ❌ Giáo trình Minna / Genki | — | Chỉ tham khảo thứ tự chủ đề, không chép |
| ❌ NHK News Web Easy, báo thật | — | Bản quyền; không chép vào app thu phí |
| ❌ Mnemonic WaniKani, nhân vật/giọng VOICEVOX | — | Độc quyền / điều khoản riêng |

Mọi nguồn CC phải liệt kê ở màn Credits & data licenses.

---

## 9. Kiếm tiền

- **Freemium, không quảng cáo.** Gói tháng / năm + có thể **lifetime**. Giá tham khảo ~6–9 USD/tháng (chốt sau).
- **Free:** toàn bộ N5, Dictionary, Notebook + SRS, Daily Reading cấp thấp, luyện nói chấm khớp chữ, chat AI vài tin/ngày.
- **Premium:** level N4+, gọi thoại AI (có giới hạn phút), chấm phát âm AI, chấm nét Strict + thống kê chi tiết, Daily Reading đầy đủ, (sau) widget nâng cao.
- Paywall mềm: icon khoá tại chỗ (luyện nói AI, level sau), không chặn cả tab AI bằng paywall trống.

---

## 10. Thay đổi so với code hiện tại (cho Developer)

| Hiện tại | Hướng mới |
|---|---|
| Tab Daily · Learn · Notebook · Journal · Me | Daily · Learn · **AI** · **Dictionary** · Notebook; Me → avatar |
| Journal (màn 8–10, `JournalRepository`, route `.journal*`, mock, chuỗi) | **Bỏ** (ý tưởng dịch + chép tay chuyển vào AI) |
| Learn = bộ từ (deck) → Flashcards / Quiz (B15) | Learn = lộ trình; Flashcards + Quiz thành **bước trong Lesson** (dùng lại Logic + UI) |
| Writing Trace/Guided/Free | Giữ, thành bước "Luyện viết" / "Nghe viết" trong Lesson |
| Notebook = kho từ/ký tự/câu + Review | Sổ tay tự tạo + Review + số liệu |
| Word detail toàn màn hình | Giữ, mở rộng cho Dictionary (đồng nghĩa/trái nghĩa, lưu sổ qua bottom sheet) |
| Daily: phiên 3 bước, thẻ Từ/Câu mù, Recent | Streak, tiến trình, Continue lesson, ôn đến hạn, Daily Reading (phiên 3 bước: §12) |
| Onboarding chọn JLPT | Thêm mục tiêu + **test xếp lớp** |
| Nội dung 100% đóng gói | Lõi đóng gói + nội dung động từ BE |

---

## 11. Linh vật & icon — ĐÃ CHỐT (2026-12-10)

- **Daruma 3D tên "Daru"**, chữ **勉** trên bụng, ôm sách xanh. App icon = Daruma 3D (đã gắn `AppIcon.appiconset`), splash = Daruma nhảy vào mặt trời Shu (Lottie).
- Vai trò: **người dẫn đường** + gương mặt của tab AI (AI = "Daru"). Xuất hiện ở onboarding, streak, kết quả lesson / checkpoint, phản hồi quiz, trạng thái trống / lỗi / tải; không ở màn học chính, Me, cài đặt.
- 10 biểu cảm + quy tắc dùng: `DESIGN_SYSTEM.md` (mục Daruma) và `Docs/design/screens/OnboardingDaruma.html`. Ảnh hiện cắt từ bảng nhân vật (~300px) — cần bản xuất độ phân giải cao (@3x) trước khi phát hành; animation phức tạp (chớp mắt, nói) để sau, có thể dùng **Rive**.
- Ý tưởng chưa làm: tô mắt Daruma khi đạt level (truyền thống đặt mục tiêu / đạt mục tiêu).

---

## 12. Câu hỏi mở

1. Phiên 3 bước cũ (Word of the day → Write → Copy phrase) + con dấu 完: bỏ hẳn, hay giữ "từ của ngày" thành 1 thẻ nhỏ trong Daily?
2. Màn Copy the phrase (原稿用紙): giữ làm dạng bài trong lesson/AI hay bỏ?
3. Tên tab AI + tên linh vật.
4. Mục tiêu ngày: theo số lesson hay số phút?
5. Me mở dạng push hay sheet.
6. Giá, gói lifetime, số tin/ngày free, phút gọi/tháng.
7. Công nghệ BE + web admin, nhà cung cấp LLM / voice realtime.
8. Speech-to-text: chỉ Apple `SFSpeechRecognizer` (on-device `ja-JP`) hay thêm dịch vụ khác.

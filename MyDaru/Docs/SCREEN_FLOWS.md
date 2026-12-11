# MyDaru — Luồng màn hình & nghiệp vụ (đọc lại từ code, 2026-12-03)

> Tài liệu này mô tả **code đang chạy thực tế** trên nhánh `feature/phase_1_frontend` (ViewModel + Router + Mock repository), không phải thiết kế mong muốn. Phần cuối liệt kê chỗ lủng củng và đề xuất để chủ dự án quyết định.
> Sơ đồ dùng Mermaid (Obsidian/GitHub hiển thị được).

> **⚠️ Pivot 2026-12-09:** hướng mới (tab **Daily · Learn · AI · Dictionary · Notebook**, Me = avatar góc phải, bỏ Journal, Learn = lộ trình Level → Unit → Lesson → Checkpoint) đặc tả ở **`PIVOT_PLAN.md`** — **thắng tài liệu này khi mâu thuẫn**. Tài liệu này vẫn mô tả **code hiện tại**; viết lại sau khi code theo hướng mới. Rule điều hướng giữ: mỗi tab 1 stack riêng, back đúng thứ tự, không nhảy tab — màn dùng chung (Lesson, Review, Word detail) push vào stack của tab đang đứng.

> **Cập nhật 2026-12-04:** §0 là **cấu trúc tab mới + phiên 3 bước** (đã code + commit ở đợt `B13`, `a715021`). **§0 thay thế §1–§6 khi mâu thuẫn** — §1–§6 còn mô tả luồng cũ (tab Today · Review · Journal · Notebook · Me, phiên 4 bước có Review). Quyết định §7 #1–#5 đã chốt (xem cuối §7).

---

## 0. Cấu trúc tab mới — Daily · Learn · Notebook · Journal · Me (chốt 2026-12-04)

### 0.1 Vai trò từng tab

| Tab | Vai trò | Phase 1 (mock) làm gì |
|---|---|---|
| **Daily** 毎日 (đổi tên từ Today) | Tổng quan hôm nay: phần đang dở, nhiệm vụ hôm nay, từ mới, câu mới, chuỗi ngày học. Nút **Continue** đưa về đúng phần đang làm. | Header 毎日 + thanh **3 bước** (New word → Write → Copy), không còn nút "Continue" (bỏ 2026-12-06 — vào bước qua thẻ Từ / Câu), thẻ Từ + thẻ Câu dạng **thẻ mù** (úp mặt sau có con dấu 字 / 句 + "Tap to reveal"; chạm → lật 3D ra nội dung; chạm lần nữa → Word / Copy phrase; thẻ tự mở khi bước New word / Copy đã bắt đầu — **tạm tắt để test** (`DailyViewModel.autoRevealsStartedSteps = false`); không nút "Learn & write" / "Copy it out"), mục **Recent** (bộ từ Learn học gần đây / đang dở, tối đa 3, mới nhất trước; chạm → Deck trong tab Learn; ẩn khi chưa học bộ nào). Streak trong header, cùng dòng "Daily session · N min": chỉ 🔥 + số ngày — lửa sáng khi hôm nay đủ 3 bước, xám khi chưa. (2026-12-06: bỏ hàng "N words due" và thẻ lịch con dấu.) |
| **Learn** 学ぶ (mới, icon `square.stack`) | Học theo **bộ từ** (deck): **Flashcards** + **Quiz** trắc nghiệm 4 đáp án (chốt 2026-12-06, B15). Không thuộc phiên, chưa nối SRS. | Tổng quan known/learning/new + danh sách bộ → Deck detail → Flashcards / Quiz. Spec: `LEARN_PLAN.md`. |
| **Notebook** | Kho tra cứu & lưu trữ (từ, ký tự, câu; tìm kiếm; chi tiết; "Learn to write"). **Ôn tập (Review) nằm ở đây.** | Thứ tự (2026-12-06): ô tìm kiếm → 3 thẻ chọn mục (words / characters / phrases) → thẻ **`ReviewDueCard`** (chỉ hiện số: "N words due" nền Ai, hoặc "Nothing due" nền Paper; không liệt kê từ) — chạm cả thẻ push màn Review **trong stack Notebook**. |
| **Journal** | Viết nhật ký. | Giữ nguyên. |
| **Me** | JLPT, cài đặt, tài khoản. | Giữ nguyên. |

Mở app → tab Daily.

### 0.2 Phiên ngày 3 bước — Review **không** thuộc phiên

- `DailySession.StepKind = newWord, write, copy`. Phiên **hoàn thành** (con dấu, streak) khi đủ 3 bước.
- Viết xong / chép câu xong → đi tới bước chưa xong kế tiếp; đủ 3 bước → **Session complete** (fullScreenCover). Không còn "Continue to review".
- **Màn ăn mừng streak** (2026-12-06): khi bước cuối **vừa** làm phiên đủ 3 bước (giữ chuỗi hôm nay), fullScreenCover hiện màn streak trước (lửa bật lên trên mặt trời, số ngày đếm N−1 → N, hàng 7 ngày với ô hôm nay sáng sau cùng, "Streak kept!", nút Continue) rồi mới sang Session complete. Đường khác mở Session complete thì không hiện (`Router.continueSession(_:celebratesStreak:)`).
- Review là **ôn tự do**, chỉ mở từ Notebook (Daily không còn lối vào Review từ 2026-12-06). Ôn xong chỉ cộng số liệu ngày (`recordActivity`: số từ ôn, số chữ viết) — **không đổi bước phiên, không mở Session complete**; "Done"/Close = pop về Notebook.

```mermaid
flowchart TD
    Tabs["MainTabView (5 tab, stack riêng)"] --> Daily["Tab Daily"]
    Tabs --> Learn["Tab Learn (bộ từ → Flashcards / Quiz)"]
    Tabs --> Notebook["Tab Notebook"]
    Tabs --> Journal["Tab Journal"]
    Tabs --> Me["Tab Me"]

    Daily -- "thẻ Từ (Word card)" --> Word
    Daily -- "thẻ Câu (Phrase card)" --> Phrase
    Next{"bước chưa xong kế tiếp"}
    Next -- "New word" --> Word["Word"] --> Writing["Writing"]
    Next -- "Write" --> Writing
    Next -- "Copy" --> Phrase["Copy phrase"]
    Next -- "đủ 3 bước" --> SC["Session complete<br/>(fullScreenCover)"]
    Writing -- "xong" --> Next
    Phrase -- "Continue… / See today's seal" --> Next
    SC -- "Back to Daily" --> Daily
    SC -- "Write a journal entry" --> Journal

    Notebook -- "thẻ ReviewDueCard" --> RN["Review (push trong stack Notebook)"]
    RN -- "Done / Close (pop)" --> Notebook
    Notebook -- "chạm từ / ký tự" --> Sheet["Sheet chi tiết"] -- "Learn to write" --> W2["Writing (stack Notebook)"]
    Notebook -- "chạm câu" --> P2["Copy phrase (stack Notebook)"]
```

### 0.3 Đã sửa trong code (B13)

| Chỗ | Sửa |
|---|---|
| `AppTab` | `daily, learn, notebook, journal, me`; icon `.tabDaily` (`smallcircle.filled.circle`), `.tabLearn` (`square.stack`); bỏ `tabToday`, `tabReview`; thêm icon `.review` (`arrow.counterclockwise`). |
| `DailySession` | Bỏ bước `.review` (3 bước); `continueTitle(for:)` chỉ còn New word / Write / Copy / "See today's seal". MockData `todaySession.steps` bỏ review. |
| `SessionRepository` | `completeSession` → `summary(on:)` chỉ đọc; bỏ `markReviewDoneIfNothingDue`; bản ghi ngày ghi mỗi lần `updateStep` / `recordActivity`. |
| `Route` + `ScreenFactory` | Thêm `.review` (push); bỏ `.sessionComplete` (thành fullScreenCover ở `MainTabView`, cờ `Router.isSessionCompletePresented`). |
| `Router` | `continueSession` không có nhánh Review; `dismissSessionComplete()` / `dismissSessionComplete(thenOpen:in:)`. |
| Features | `Today` → `Daily` (`DailyView`, `DailyViewModel`, `DailyFactory`); `Features/Learn/LearnView` + `LearnFactory`; `ReviewViewModel` thành màn push (`finished(wordsReviewed:)`, `close()` = pop); `NotebookViewModel.reviewNow` = `push(.review)`; Phrase/Session complete "Back to Daily". |
| String Catalog | Thêm "Daily", "Learn", "Coming soon", "Nothing due", "Back to Daily"…; bỏ "Back to Today", "Continue to review". |
| Test (`MyDaruTests`) | Router, MockSessionRepository, luồng ViewModel theo phiên 3 bước + Review độc lập. |
| Chưa làm | Spec HTML `Main.dc.html` (tab bar), `Review.dc.html`, `Notebook.dc.html`; Figma Tab Bar (chỉ khi chủ dự án yêu cầu). §1–§6 tài liệu này chưa viết lại. |

### 0.4 Đã chốt 2026-12-04
1. Tiêu đề Daily **毎日**; Learn **学ぶ**.
2. Icon Learn `square.stack`.
3. "Lưu vào Notebook" vs "đưa vào danh sách học" (hiện cả hai = thẻ SRS) — chốt cùng Learn.
4. Ôn từ Notebook là ôn tự do, không đổi phiên.
5. Viết/chép xong **không** chuyển sang Review nữa; Review chỉ độc lập trong Notebook.

---

## 1. Khung app & điều hướng

```mermaid
flowchart TD
    Launch([Mở app]) --> Restore{"AppState.restore<br/>có profile?"}
    Restore -- không --> SignIn["0 · Sign in<br/>chọn N5…N1 → Sign in with Apple"]
    SignIn -- "lưu jlptLevel, đăng nhập" --> Tabs
    Restore -- có --> Tabs["MainTabView<br/>(5 tab, mỗi tab 1 NavigationStack riêng)"]
    Tabs --> TToday["Tab Today"]
    Tabs --> TReview["Tab Review"]
    Tabs --> TJournal["Tab Journal"]
    Tabs --> TNotebook["Tab Notebook"]
    Tabs --> TMe["Tab Me"]
    TMe -- "Sign out" --> SignIn
```

Quy tắc chung (`Router`, `MainTabView`):
- Mỗi tab giữ stack riêng; đổi tab không mất stack. Chạm lại tab đang mở → về màn gốc của tab đó.
- **Tab bar chỉ hiện ở màn gốc**; mọi màn được push đều ẩn tab bar. Màn gốc Review tự ẩn tab bar khi đang ôn.
- `push` luôn đẩy vào **tab đang chọn**. `replaceTop` = bỏ màn trên cùng rồi push. `open(route, in: tab)` = đặt stack của tab đó thành `[route]` rồi chuyển tab.
- Sign out → `router.reset()` (xoá mọi stack, về tab Today). Dữ liệu người dùng không bị xoá.

| Route | Màn | Push từ |
|---|---|---|
| `.word(id)` | 2 · Word of the day | Today |
| `.writing(wordId)` | 3 · Writing practice | Word |
| `.phrase(id)` | 4 · Copy the phrase | Today, hoặc **thay** Writing khi viết xong từ hôm nay |
| `.sessionComplete` | 7 · Session complete | Review (push), Phrase (`open … in: .review`) |
| `.journalNew` | 9 · New entry | Journal, Session complete (`open … in: .journal`) |
| `.journalEntry(id)` | 10 · Entry in Japanese | Journal, hoặc **thay** New entry sau khi dịch |
| `.journalCopy(entryId)` | Chép tay nhật ký (dùng lại màn 4) | Entry in Japanese |
| `.credits` | Credits & data licenses | Me |

---

## 2. Phiên học hằng ngày — 4 bước

`DailySession` của hôm nay có **từ của ngày** (`wordId`), **câu của ngày** (`phraseId`) và 4 bước, mỗi bước `notStarted → inProgress → done` (không bao giờ lùi lại):

| Bước | Thành `inProgress` khi | Thành `done` khi | Ai ghi |
|---|---|---|---|
| **New word** | — | Mở màn Word **của từ hôm nay** (ngay khi tải xong) | `WordViewModel.load` |
| **Write** | Mở màn Writing của từ hôm nay | Viết xong mỗi ký tự 3 lần | `WritingViewModel.load / finish` |
| **Copy** | Mở màn Phrase của câu hôm nay (lưu vị trí chữ đang chép) | Chép hết các chữ | `PhraseViewModel.load / finish` |
| **Review** | — (không có) | (a) ôn hết thẻ đến hạn trong tab Review, **hoặc** (b) tự động khi hôm nay không có thẻ nào đến hạn | `ReviewViewModel.finishSession`, `MockSessionRepository.markReviewDoneIfNothingDue` |

- Phiên **hoàn thành** khi cả 4 bước `done` (`DailySession.isComplete`).
- **Con dấu 完 / lịch sử / streak** chỉ được ghi khi `SessionCompleteViewModel.load()` gọi `sessions.completeSession` — tức là **chỉ khi màn Session complete được mở**.
- Thứ tự bước **không bị ép**: Today cho vào thẳng Word, Phrase (Copy it out) và Review. Thanh tiến trình chỉ đánh dấu "current" = bước đầu tiên chưa xong theo thứ tự cố định.

### 2.1 Sơ đồ luồng phiên (đúng như code hiện tại)

```mermaid
flowchart TD
    Today["1 · Today<br/>tiến trình 4 bước · thẻ Từ · thẻ Câu · hàng Review N due"]

    Today -- "Learn & write<br/>push .word" --> Word["2 · Word<br/>⚑ New word = done (nếu là từ hôm nay)<br/>Listen · Bookmark = thêm/bớt ôn tập"]
    Word -- "Back" --> Today
    Word -- "Start writing<br/>push .writing" --> Writing["3 · Writing<br/>⚑ Write = inProgress<br/>Trace/Guided/Free · mỗi ký tự 3 lần"]
    Writing -- "Close (mất tiến độ lặp)" --> Word
    Writing -- "xong tất cả ký tự" --> WIsToday{"từ hôm nay?"}
    WIsToday -- "không" --> Word
    WIsToday -- "có · ⚑ Write = done<br/>replaceTop .phrase" --> Phrase

    Today -- "Copy it out<br/>push .phrase" --> Phrase["4 · Copy the phrase<br/>⚑ Copy = inProgress, lưu vị trí chữ<br/>chép từng chữ trên ô 原稿用紙"]
    Phrase -- "Back" --> Prev["màn trước<br/>(Today hoặc Word)"]
    Phrase -- "chép hết chữ<br/>⚑ Copy = done" --> PDone{"phiên đủ 4 bước?"}
    PDone -- "chưa" --> PBtn1["Seal 完 · nút<br/>'Continue to review' / 'Back to Today'"]
    PDone -- "rồi" --> PBtn2["Seal 完 · nút<br/>'See today's seal' / 'Back to Today'"]
    PBtn1 -- "Continue to review<br/>popToRoot Today + select Review" --> ReviewTab
    PBtn2 -- "See today's seal<br/>open .sessionComplete in Review" --> SC
    PBtn1 -- "Back to Today" --> Today
    PBtn2 -- "Back to Today ⚠ không ghi con dấu" --> Today

    Today -- "hàng Review<br/>chuyển tab" --> ReviewTab["6 · Review (tab)<br/>thẻ đến hạn hôm nay"]
    ReviewTab --> RHas{"có thẻ đến hạn?"}
    RHas -- "không" --> REmpty["Trạng thái trống<br/>(bước Review đã tự done)"]
    RHas -- "có" --> RLoop["Viết theo trí nhớ → Reveal →<br/>Again / Hard / Good / Easy<br/>(lưu từng thẻ ngay)"]
    RLoop -- "Close giữa chừng<br/>(giữ phiên, quay lại tiếp)" --> Today
    RLoop -- "hết thẻ<br/>⚑ Review = done" --> RDone{"phiên đủ 4 bước?"}
    RDone -- "chưa" --> RFin["Trạng thái 'finished'<br/>Back to Today"]
    RDone -- "rồi · push .sessionComplete" --> SC
    RFin --> Today
    REmpty -- "Back to Today" --> Today

    SC["7 · Session complete<br/>⚑ completeSession → lịch sử + con dấu + streak<br/>thời gian · số chữ · số từ ôn · độ chính xác · mai có N thẻ"]
    SC -- "Back to Today<br/>(xoá stack Review, Today)" --> Today
    SC -- "Write a journal entry<br/>open .journalNew in Journal" --> JNew["9 · New entry"]
```

### 2.2 Stack thực tế của tab Today trong một phiên "đúng thứ tự"

```
[]                       Today
[word]                   Learn & write
[word, writing]          Start writing
[word, phrase]           Viết xong → replaceTop (Back từ Phrase về Word, không về Writing)
[]  + chuyển tab Review  Continue to review
tab Review: [] → [sessionComplete]   Ôn xong, phiên đủ 4 bước
tab Today: []            Back to Today
```

---

## 3. Tab Review (ôn tập SRS) — ngoài phiên

```mermaid
stateDiagram-v2
    [*] --> loading: chọn tab / lần đầu
    loading --> empty: 0 thẻ đến hạn
    loading --> reviewing: có thẻ
    reviewing --> reviewing: rate() → thẻ kế
    reviewing --> finished: hết thẻ (phiên ngày chưa đủ)
    reviewing --> SessionComplete: hết thẻ (phiên ngày đủ 4 bước)
    reviewing --> failed: lỗi
    finished --> loading: chọn lại tab
    empty --> loading: chọn lại tab
    note right of reviewing
      Tab bar ẩn. Close → về Today,
      phiên ôn giữ nguyên trong bộ nhớ.
      "Again" (1 phút) không quay lại trong phiên.
    end note
```

- Thẻ vào ôn tập từ: Bookmark ở Word (`source: dailyWord`), "Add N to review" ở nhật ký (`source: journal`). Thẻ mới **đến hạn ngay hôm nay**.
- Notebook "Review now" → chuyển sang tab Review.

---

## 4. Nhật ký

```mermaid
flowchart TD
    J["8 · Journal (tab)<br/>Tuần này / Trước đó"]
    J -- "Write today's entry<br/>push .journalNew" --> N["9 · New entry<br/>1–3 câu tiếng Anh · gợi ý chủ đề"]
    J -- "chạm 1 bài<br/>push .journalEntry" --> E
    N -- "Cancel (huỷ cả khi đang dịch)" --> J
    N -- "Translate (theo cấp JLPT)<br/>replaceTop .journalEntry" --> E["10 · Entry in Japanese<br/>furigana · Listen · chọn từ"]
    N -- "lỗi dịch" --> N
    E -- "Back" --> J
    E -- "✎ Edit English ⚠ = Back<br/>(về Journal, mất chữ)" --> J
    E -- "Add N to review<br/>(1 lần / bài)" --> E
    E -- "Copy by hand<br/>push .journalCopy" --> C["Chép tay (màn 4, chế độ nhật ký)<br/>⚑ recordActivity vào phiên hôm nay"]
    C -- "xong · dấu 書 · Done" --> E
    C -- "Back" --> E
```

---

## 5. Notebook & Me

- **Notebook** (tải lại mỗi lần chọn tab): số từ (= số thẻ ôn), số chữ (ký tự của các từ đó), số câu (câu của các ngày có con dấu); lịch tháng: `sealed` (có con dấu) · `started` (có bản ghi nhưng chưa đủ) · `missed` · `today` · `future`; danh sách từ đến hạn + "Review now".
- **Me**: hồ sơ + trạng thái đồng bộ; cấp JLPT, độ dài phiên (10/15/20), chấm nét Gentle/Standard/Strict, nhắc buổi sáng (Phase 1 chỉ lưu), âm thanh & rung; Credits; Sign out. Đổi cài đặt → lưu ngay.

---

## 6. Ai ghi dữ liệu gì

| Hành động | Session (bước) | `recordActivity` (chữ, từ ôn, độ chính xác) | Review cards | Journal | Lịch sử / con dấu |
|---|---|---|---|---|---|
| Mở Word (từ hôm nay) | New word = done | – | – | – | – |
| Bookmark ở Word | – | – | thêm / xoá thẻ | – | – |
| Viết xong Writing | Write = done (nếu từ hôm nay) | + số ký tự, 0.9 | – | – | – |
| Chép xong câu | Copy = done (nếu câu hôm nay) | + số chữ, 0.9 | – | – | – |
| Chép xong nhật ký | – | **+ số chữ, 0.9** | – | copiedByHand | – |
| Ôn xong tab Review | Review = done | + số chữ, số từ, TB độ chính xác | dueAt mới từng thẻ | – | – |
| Add N to review | – | – | thêm thẻ | addedToReview | – |
| Mở Session complete | – | – | – | – | **ghi bản ghi hôm nay** |

---

## 7. Chỗ lủng củng (cần quyết định)

| # | Vấn đề | Hậu quả | Đề xuất |
|---|---|---|---|
| **1** | Con dấu/lịch sử/streak chỉ ghi khi **mở màn Session complete**. | Chép câu là bước cuối mà bấm "Back to Today" → phiên đủ 4 bước nhưng **không có con dấu, streak không tăng**, Notebook không đóng dấu. Ngày làm dở không bao giờ có bản ghi → trạng thái `started` trên lịch không bao giờ xuất hiện từ app. | Ghi bản ghi ngày trong repository **mỗi khi** bước thay đổi (`updateStep`/`recordActivity`), con dấu = `isComplete`. Màn Session complete chỉ để **xem**. |
| **2** | Viết xong từ hôm nay **luôn** `replaceTop` sang Copy phrase. | Nếu câu đã chép rồi (làm Copy trước từ Today) → bị đưa vào chép lại cả câu từ đầu mới thấy nút tiếp. | Sau mỗi bước, đi tới **bước chưa xong kế tiếp** (một hàm `nextStep`); bước nào xong rồi thì bỏ qua. |
| **3** | Nút sau khi chép câu cứng là "Continue to review". | Review đã xong (đã ôn, hoặc không có thẻ) nhưng Write chưa xong → bị đưa sang tab Review trống. | Nút theo `nextStep`: "Continue: Write" / "Continue to review" / "See today's seal". |
| **4** | Phiên ngày trải trên **2 tab**: Word/Writing/Phrase là push trong tab Today; Review là đổi tab; Session complete bị push vào **stack tab Review** (kể cả khi người dùng không ôn gì). | Khó đoán "đang ở đâu" và Back đi đâu; tab Review vừa là công cụ SRS vừa là đuôi của phiên ngày. | Chọn 1: (a) Session complete trình bày dạng **fullScreenCover** từ bất kỳ đâu; (b) bước Review của phiên chạy **trong stack Today** (push `.review`), tab Review giữ làm ôn tự do. |
| **5** | Thanh 4 bước gợi ý thứ tự, nhưng Today không có **một nút "Tiếp tục"** theo bước hiện tại; 3 lối vào rời nhau. | Người dùng không biết nên bấm gì tiếp. | Thêm CTA chính "Continue · <bước hiện tại>"; hoặc ép thứ tự (khoá Copy/Review tới khi tới lượt). |
| **6** | Writing **không lưu tiến độ lặp** (3 lần/ký tự); Close là làm lại từ đầu. Copy thì lưu vị trí chữ. | Không nhất quán giữa 2 màn viết. | Lưu `progress` cho Write (số ký tự đã xong) giống Copy, hoặc chấp nhận làm lại và ghi rõ. |
| **7** | `minutesSoFar` **không bao giờ được cộng**. | "N min time today" ở Session complete luôn là số mock (hoặc 1). | Đo thời gian thực (thời gian màn học đang mở) và cộng trong `recordActivity`. |
| **8** | Chép tay nhật ký, luyện viết từ **không phải hôm nay** cũng cộng vào số liệu phiên hôm nay; hoạt động sau khi đã mở Session complete không vào lịch sử. | Số liệu "Session complete" lẫn hoạt động ngoài phiên, và lệch với lịch sử. | Quyết định: số liệu ngày = **mọi hoạt động trong ngày** (khi đó cập nhật lịch sử liên tục, xem #1) hay chỉ 4 bước. |
| **9** | Bút chì "Edit English" ở bài nhật ký = Back; vì New entry đã bị thay nên về **danh sách Journal**, mất câu tiếng Anh. | Nút nói "Edit" nhưng không sửa được. | Phase 1: ẩn nút; hoặc push lại New entry điền sẵn `sourceText` rồi dịch lại (ghi đè bài). |
| **10** | Từ của ngày **không tự vào ôn tập** — chỉ khi bấm Bookmark. Thẻ mới đến hạn ngay hôm nay; nếu bước Review đã tự `done` (lúc trước không có thẻ) thì giờ Today hiện "1 word due" nhưng bước Review vẫn ✓. | Notebook "words" chỉ đếm từ đã bookmark; trạng thái Review mâu thuẫn. | (a) Tự thêm từ hôm nay vào ôn tập khi viết xong, **đến hạn từ ngày mai**; (b) thẻ thêm hôm nay không tính vào bước Review hôm nay. |
| **11** | Review: "Again" (1 phút) không được hỏi lại trong cùng phiên; thẻ đó đến hạn lại ngay → mở lại tab Review lại có thẻ dù bước đã ✓. | Lệch với cách SRS thường làm. | Đưa thẻ "Again" về cuối hàng đợi của phiên (chờ C5 `SRSScheduler`). |
| **12** | Đổi cấp JLPT ở Me không ảnh hưởng từ/câu hôm nay (đã cố định trong phiên). | Người dùng đổi cấp mà Today không đổi, không có giải thích. | Ghi chú dưới mục cấp: "Applies from tomorrow's word" (hoặc tạo lại phiên nếu chưa bắt đầu bước nào). |

> **Đã chốt 2026-12-04:** #1–#5 theo đề xuất; #4 chọn (a) Session complete toàn màn hình — và với cấu trúc tab mới (§0) Review cũng chạy trong stack Daily như (b). Đã code trong B9 (đã commit cùng B13): bản ghi ngày ghi ở repository mỗi lần đổi bước (`SessionRepository.summary(on:)` chỉ đọc), `Router.continueSession`, nút "Continue: <bước>" ở Today/Phrase/Review, `fullScreenCover` cho Session complete. #6–#12 chưa xử lý.

### Luồng đề xuất (nếu đồng ý #1–#5)

```mermaid
flowchart TD
    Today["Today<br/>CTA: Continue · bước hiện tại"] --> Next{"nextStep(session)"}
    Next -- "New word" --> Word["Word"] --> Writing["Writing"]
    Next -- "Write" --> Writing
    Next -- "Copy" --> Phrase["Copy phrase"]
    Next -- "Review" --> Review["Review (push trong stack Today)"]
    Writing -- "xong" --> Next
    Phrase -- "xong" --> Next
    Review -- "xong / không có thẻ" --> Next
    Next -- "đủ 4 bước" --> SC["Session complete<br/>(fullScreenCover, chỉ hiển thị —<br/>con dấu đã ghi trong repository)"]
    SC -- "Back to Today" --> Today
    SC -- "Write a journal entry" --> JNew["Journal › New entry"]
```

Câu hỏi cho chủ dự án:
1. Ép thứ tự 4 bước (khoá bước sau) hay cho làm tự do nhưng có CTA "Continue"?
2. Bước Review của phiên ngày: push trong Today, hay giữ đổi sang tab Review?
3. Từ của ngày tự vào ôn tập (đến hạn ngày mai) hay vẫn phải bấm Bookmark?
4. Số liệu ngày (chữ đã viết, thời gian) tính mọi hoạt động trong ngày hay chỉ 4 bước?

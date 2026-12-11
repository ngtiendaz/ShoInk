# ShoInk — Kế hoạch tab Learn 学ぶ (Flashcards + Quiz)

> **⚠️ Pivot 2026-12-09:** Learn chuyển thành **lộ trình Level → Unit → Lesson → Checkpoint** (`PIVOT_PLAN.md` §3). Bộ từ (deck) bỏ khỏi màn gốc Learn; **Flashcards + Quiz + Logic (`QuizGenerator`, `FlashcardRound`, `QuizRun`, `StudyProgress`) được dùng lại làm bước trong Lesson** và để học lại một sổ tay. Tài liệu dưới đây mô tả code B15 hiện tại.

Ngày: 2026-12-06 · Đợt **B15** · Nhánh `feature/phase_1_frontend` (đã merge từ `feature/B15_learn-flashcard-quiz`) · Trạng thái: **đã code (2026-12-06), chờ duyệt** — build sạch, test Learn qua, đã chạy Simulator.
Chủ dự án chốt (2026-12-06): **chỉ làm 2 kiểu học — Flashcards và Quiz trắc nghiệm 4 đáp án**. Các kiểu khác (viết tay, ghép cặp, nghe, cloze, thứ tự nét…) để sau, xem §9.

## 1. Vai trò tab Learn (so với Daily và Review)

| | Daily 毎日 | **Learn 学ぶ** | Notebook › Review 復習 |
|---|---|---|---|
| Câu hỏi | "Hôm nay học gì?" | "Tôi muốn học một **bộ từ** cho thuộc" | "Từ nào sắp quên?" |
| Nhịp | 1 từ + 1 câu mỗi ngày | Tự chọn bộ, học bao lâu tuỳ ý | Theo lịch SRS |
| Cách học | Xem từ → viết → chép câu | **Lật thẻ** (Flashcards) · **trắc nghiệm** 4 đáp án (Quiz) | Viết lại theo trí nhớ, tự chấm Again/Hard/Good/Easy |

- Learn **không thuộc phiên ngày**: không đổi bước, không cho con dấu, không ghi `sessionHistory` (Phase 1).
- Learn **chưa đụng SRS** ở B15: kết quả học chỉ đổi trạng thái học của từ (§4). Nối "Known → thẻ SRS" và câu hỏi §0.4 #3 ("Lưu vào Notebook" vs "đưa vào danh sách học") để đợt sau (§9).

## 2. Luồng màn

```mermaid
flowchart TD
    Learn["Tab Learn (gốc)<br/>tổng quan + danh sách bộ từ"] -- "chạm bộ" --> Deck["Deck detail<br/>(push)"]
    Deck -- "Flashcards" --> FC["Flashcards (push, ẩn tab bar)"]
    Deck -- "Quiz" --> QZ["Quiz (push, ẩn tab bar)"]
    FC -- "Close / Done" --> Deck
    QZ -- "Close / Done" --> Deck
    FC -- "Keep practicing (N)" --> FC
    QZ -- "Try again" --> QZ
```

Route mới (`Route`): `.deck(id:)`, `.flashcards(deckId:)`, `.quiz(deckId:)` — push trong stack tab Learn. Tab bar chỉ hiện ở màn gốc (luật sẵn có).

## 3. Bố cục từng màn

### 3.1 Learn (gốc)
> **Thay bằng lộ trình chương → bài (2026-12-11, `design/screens/LearnPath.html`, DESIGN_SYSTEM.md › Learn).** Màn gốc không còn danh sách bộ từ; bộ từ vẫn mở được từ Notebook › By topic. Mô tả dưới đây là bản cũ (B15).

```
学ぶ  Learn                         ☀
DECKS
┌────────────────────────────────────┐
│ 自然  Nature              N5   ›    │   ← DeckCard: tên Nhật (JP/Title) + tên Anh + chip cấp
│ 4 words · 2 known                   │
│ ▓▓▓▓▓░░░░░                          │   ← ProgressBar = known / total
└────────────────────────────────────┘
… (các bộ khác)
```
- Kéo xuống để tải lại (`.shoRefreshable`, vòng ensō như Daily / Notebook / Journal).
- **Bỏ** khối tổng quan "Your progress" known / learning / new (chủ dự án, 2026-12-06).

### 3.2 Deck detail
```
‹  自然 · Nature
┌ thẻ đầu ───────────────────────────┐
│ 自然                     N5         │
│ Nature                              │
│ Trees, mountains, rivers and water. │
│ ▓▓▓▓░░░░  2 known · 1 learning · 1 new │
└────────────────────────────────────┘
┌──────────────┐ ┌──────────────┐
│ ▢ Flashcards │ │ ? Quiz       │     ← 2 thẻ chọn kiểu học (icon + tên + mô tả 1 dòng)
│ Flip & sort  │ │ 4 choices    │
└──────────────┘ └──────────────┘
WORDS
 木   き    tree, wood          [Known]
 山   やま  mountain            [Learning]
 …                                   ← WordRow + chip trạng thái (New không có chip); chạm → chi tiết từ toàn màn hình
```

### 3.3 Flashcards
```
✕        Flashcards          3 / 8
▓▓▓▓░░░░░░░░
┌────────────────────────────────────┐
│                                 🔊  │
│               木                    │   ← mặt trước: chữ Nhật (Kanji/Hero)
│          Tap to flip               │
└────────────────────────────────────┘
      (lật 3D → mặt sau: furigana, nghĩa, romaji, 1 câu ví dụ)
[ Still learning ]   [ Know ✓ ]          ← hoặc vuốt trái / phải
```
- Vuốt phải = **Know**, vuốt trái = **Still learning**; thẻ bay ra theo hướng vuốt.
- Hết lượt → **Round complete**: số Know / Still learning; `Keep practicing (N)` học lại thẻ Still learning (lượt mới, xáo lại); `Done` về Deck.
- Hết thẻ Still learning → "All cards known" + `Done`.
- Có nút Shuffle? **Không** ở B15 (thẻ luôn xáo khi bắt đầu).

### 3.4 Quiz
```
✕          Quiz              3 / 8
▓▓▓▓░░░░░░░░
┌────────────────────────────────────┐
│ WHAT DOES THIS MEAN?                │
│               山                    │   ← đề (tuỳ dạng câu hỏi, §5)
└────────────────────────────────────┘
[ river               ]
[ mountain            ]   ← 4 đáp án, chạm 1 lần
[ tree, wood          ]
[ water               ]
───────────────────────────────────────
✓ Correct!  やま · yama        [Continue]   ← thanh phản hồi sau khi chọn
```
- Chọn đúng: ô đúng viền Ai + nền Ai nhạt + ✓; đọc to cách đọc.
- Chọn sai: ô đã chọn viền Shu + nền Shu nhạt + ✕; ô đúng hiện ✓; câu đó **quay lại cuối lượt 1 lần**.
- Hết câu → **Quiz complete**: điểm `6 / 8 correct` (chỉ tính lần trả lời đầu), danh sách từ sai (chạm → chi tiết từ); `Try again` (câu hỏi mới) · `Done`.

## 4. Trạng thái học của từ (`StudyStatus`)

`new` (chưa có bản ghi) · `learning` · `known`. Luật (thuần, `Logic/StudyProgress`, có test):

| Kết quả | new | learning | known |
|---|---|---|---|
| Flashcard **Know** | known | known | known |
| Flashcard **Still learning** | learning | learning | learning |
| Quiz đúng (lần đầu) | learning | known | known |
| Quiz sai | learning | learning | learning |

Quiz đúng một lần chỉ đưa `new → learning` (nhận ra được ≠ thuộc); đúng lần nữa ở lượt sau mới `known`.

## 5. Quiz — sinh câu hỏi (`Logic/QuizGenerator`, có test)

4 dạng câu hỏi, xoay vòng theo từ (bỏ dạng không hợp với từ đó):

| Dạng | Đề | Đáp án | Bỏ khi |
|---|---|---|---|
| `meaning` | chữ Nhật (`written`) | nghĩa | — |
| `word` | nghĩa | chữ Nhật | — |
| `reading` | chữ Nhật | kana | từ toàn kana (`written == reading`) |
| `listening` | nút loa (đọc `reading`) | chữ Nhật | — |

**Đáp án nhiễu** lấy từ toàn bộ kho từ (không chỉ trong bộ), chấm điểm rồi chọn 3 cao nhất (ngẫu nhiên khi bằng điểm):
- +3 có chung ký tự với từ đúng (kanji trông/đọc giống, 木 ↔ 木陰);
- +2 cùng bộ từ; +2 cùng loại từ (`partOfSpeech`); +1 cùng cấp JLPT;
- loại bỏ phương án trùng chữ hiển thị với đáp án đúng hay với nhau.
Không đủ 3 phương án nhiễu → bỏ dạng đó cho từ ấy (thử dạng kế). Thứ tự 4 đáp án xáo ngẫu nhiên. Generator nhận `RandomNumberGenerator` để test cố định.

## 6. Dữ liệu (mock — cập nhật `DATA_SCHEMA.md`, `schemaVersion` 3)

- `content.decks[]`: `id` (`d-<slug>`), `japanese` (自然), `titles {lang}`, `descriptions {lang}`, `wordIds[]` (≥ 4 từ để Quiz đủ đáp án). Cấp hiển thị **tính** từ các từ (N5 hoặc N3–N1), không lưu.
- `user.studyProgress[]`: `wordId`, `status` (`learning` \| `known`), `updatedAt`. Không có bản ghi = `new`.
- Phase 2: bộ từ build bằng script (C1) theo JLPT + chủ đề; `studyProgress` lưu SwiftData/CloudKit.

Bộ mock (23 từ hiện có): **自然 Nature** (木 山 川 水) · **毎日 Everyday** (人 大人 大きい 今朝 駅 歩く 静か 上) · **季節 Seasons & life** N4 (人口 季節 約束 空気 冷たい) · **風景 Scenery** N3–N1 (木漏れ日 木陰 川沿い 山麓 火山 葉).

## 7. Code (MVVM + Repository)

| Lớp | File |
|---|---|
| Models | `Deck`, `StudyStatus` (+ `StudyOutcome`), `QuizQuestion` |
| Repository | `LearnRepository` (`decks()`, `deck(id:)`, `statuses(for:)`, `record(_:for:at:)`) + `MockLearnRepository` |
| Logic (test) | `StudyProgress`, `QuizGenerator`, `FlashcardRound` (hàng đợi lượt thẻ), `QuizRun` (lượt quiz, câu sai quay lại) |
| Features/Learn | `LearnView`/`LearnViewModel`, `Deck/DeckView`/`DeckViewModel`, `Flashcards/FlashcardsView`/`FlashcardsViewModel`, `Quiz/QuizView`/`QuizViewModel`, `Components/` (ChapterCard, LessonNode, LessonPathView, LessonSheet — lộ trình 2026-12-11; StudyModeCard, QuizOptionButton, FlashcardFace, StudySummaryCard) |
| App | `Route` +3 case, `ScreenFactory`, `LearnFactory`, `AppContainer.learn` |
| Test | `ShoInkTests/Logic/*` cho 4 file Logic; `MockLearnRepositoryTests` |

Component chỉ dùng trong Learn để trong `Features/Learn/Components`; dùng ở ≥ 2 feature mới chuyển vào DesignSystem.

## 8. Chuỗi UI (String Catalog)
"Your progress", "known", "learning", "new", "Decks", "%lld words", "Flashcards", "Quiz", "Flip through cards", "4 choices per word", "Tap to flip", "Know", "Still learning", "Round complete", "Keep practicing (%lld)", "All cards known", "What does this mean?", "Which word means this?", "How do you read this?", "Which word did you hear?", "Correct!", "Not quite", "Continue", "Quiz complete", "%lld / %lld correct", "Try again", "Done", "Missed words"…

## 9. Để sau (không làm ở B15)
1. Known → tự tạo thẻ SRS (Review) + chốt §0.4 #3.
2. Kiểu học: viết tay (Write), ghép cặp (Match), nghe, cloze, đoán nét tiếp theo, ghép bộ thủ.
3. Bộ từ tự sinh: Saved words, From my journal, Missed in review.
4. Ghi số liệu Learn vào thống kê ngày.
5. Spec HTML `Learn.dc.html` / Figma (chỉ khi chủ dự án yêu cầu).

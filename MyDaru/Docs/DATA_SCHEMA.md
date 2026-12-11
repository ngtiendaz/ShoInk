# MyDaru — Schema dữ liệu & file mock

File mock duy nhất của Phase 1: **`MyDaru/Resources/MockData/MockData.json`**.
Mọi mock repository (Word, Phrase, Review, Journal, Auth, Settings) đọc từ file này.

File gồm 3 phần, tương ứng 3 nơi dữ liệu sẽ nằm khi app chạy thật:

| Phần trong JSON | Dữ liệu thật sau này nằm ở | Ai tạo |
|---|---|---|
| `content` | `Resources/BundledData/` đóng gói trong app, chỉ đọc | Script cào/build data (C1) — **phải sinh đúng schema này** |
| `user` | SwiftData → CloudKit private DB (`iCloud.Daz.MyDaru`) | App ghi khi người dùng học |
| `mockBehavior` | Không có (chỉ dùng cho mock) | — |

## Quy ước chung
- Ngày: `YYYY-MM-DD`; thời điểm: ISO-8601 UTC (`2026-12-01T08:00:00Z`).
- **`anchorDate`** (`2026-12-01`) là "hôm nay" của bộ mock. Mock loader **dời mọi ngày** đi `(hôm nay − anchorDate)` ngày, để streak, thẻ đến hạn, lịch con dấu luôn trông như dữ liệu hiện tại.
- Nội dung học đa ngôn ngữ là map theo mã ngôn ngữ: `"meanings": {"en": [...]}`, luôn có `en` (xem ARCHITECTURE §3.13). Chữ Nhật để nguyên, không dịch.
- `schemaVersion` tăng khi đổi schema. **v2** (2026-12-03): `words[]` thêm `furigana[]`, bỏ `romaji`. **v3** (2026-12-06): thêm `content.decks[]`, `user.studyProgress[]`. **v4** (2026-12-11): thêm `content.chapters[]` (lộ trình Learn), `user.completedLessonIds[]`.

## `content` — nội dung học

### `characters[]`
| Trường | Kiểu | Ghi chú |
|---|---|---|
| `character` | string | 1 ký tự, khoá chính |
| `type` | `kanji` \| `hiragana` \| `katakana` | |
| `strokeCount` | int | |
| `strokes` | `[string]` \| null | Mỗi phần tử là path SVG `d` của 1 nét, **đúng thứ tự nét**, hệ toạ độ KanjiVG `viewBox 0 0 109 109`. `null` = chưa có dữ liệu nét (UI phải xử lý) |
| `meanings` | `{lang: [string]}` \| null | null với kana |
| `onyomi`, `kunyomi` | `[string]` | kunyomi dùng dấu `.` tách okurigana (`ある.く`) |
| `jlpt` | `N5`…`N1` \| null | |

### `words[]`
| Trường | Kiểu | Ghi chú |
|---|---|---|
| `id` | string | `w-<romaji>` trong mock; data thật dùng id JMdict |
| `written` / `reading` | string | `reading` là kana — **TTS luôn đọc trường này**. **Không lưu romaji**: app tính từ `reading` bằng `Logic/RomajiConverter` (Hepburn, trường âm viết đôi: `ookii`, `kuuki`) |
| `furigana[]` | `[{text, reading?}]` | Furigana **từng chữ**, vd. 木漏れ日 → `[{"text":"木","reading":"こ"},{"text":"漏","reading":"も"},{"text":"れ"},{"text":"日","reading":"び"}]`. Đoạn chỉ có kana **không có** `reading`; từ đọc ghép (今朝 → けさ, 大人 → おとな) là **một** đoạn. Ghép `text` phải = `written`, ghép `reading ?? text` phải = `reading` (script kiểm tra). Thiếu trường → app dùng 1 đoạn cả từ (`Word.fallbackFurigana`) |
| `partOfSpeech` | string | |
| `jlpt` | `N5`…`N1` | `DailyPicker` chọn từ theo cấp này |
| `meanings` | `{lang: [string]}` | |
| `characters` | `[string]` | Tách từ `written`, mỗi ký tự phải có trong `characters[]` |
| `pitchAccent` | int \| null | Kanjium, chưa dùng |
| `examples[]` | `{text, highlight, translations: {lang: string}}` | `highlight` là đoạn tô màu trong `text` |

### `phrases[]`
`id`, `text` (4–12 ký tự), `reading`, `romaji` (lưu sẵn vì có tách từ: `nana korobi ya oki`), `kind` (`kotowaza` \| `yojijukugo` \| `quote`), `meanings`, `explanations` (theo ngôn ngữ), `characters`.

### `decks[]` (từ v3, 2026-12-06 — tab Learn, `LEARN_PLAN.md`)
`id` (`d-<slug>`), `japanese` (tên Nhật, vd. 自然), `titles {lang}`, `descriptions {lang}`, `wordIds[]` (≥ 4 từ, mỗi id phải có trong `words[]`). Cấp JLPT hiển thị **tính** từ các từ, không lưu.

### `chapters[]` (từ v4, 2026-12-11 — lộ trình Learn, `design/screens/LearnPath.html`)
`id` (`ch-<level>-<n>`), `level` (`N5`…), `number` (từ 1), `japanese`, `titles {lang}`, `lessons[]` theo thứ tự học. Mỗi bài: `id`, `kind` (`lesson` \| `checkpoint` \| `chapterTest`), `japanese`, `titles {lang}`, `wordIds[]`, `grammar` (tuỳ chọn, chữ Nhật), `steps[]` (`newWords` \| `grammar` \| `writing` \| `quiz` \| `listenWrite` \| `speaking`), `minutes`, `deckId` (TẠM: chưa có màn Lesson, "Start" mở Flashcards của bộ này).

## `user` — dữ liệu người dùng (sẽ lưu CloudKit)

| Khối | Màn dùng | Nội dung |
|---|---|---|
| `profile` | Sign in, Me | `displayName`, `authProvider: apple`, `isSignedIn`, `syncStatus` (`synced` \| `syncing` \| `localOnly`) |
| `settings` | Me, Today, Writing, Journal | `jlptLevel`, `dailySessionMinutes`, `strokeChecking` (`gentle` \| `standard` \| `strict`), `morningReminder {enabled, time}`, `soundAndHaptics` |
| `todaySession` | Daily, Word, Writing, Phrase | `wordId`, `phraseId`, `steps[]` (`newWord` / `write` / `copy` — phiên 3 bước từ 2026-12-04 + `status`: `notStarted` \| `inProgress` \| `done`, có thể kèm `progress/total`), số liệu tạm |
| `sessionHistory[]` | Notebook (lịch con dấu), Today (streak), Session complete | Mỗi ngày đã học: `wordId`, `phraseId`, `minutes`, `charactersWritten`, `wordsReviewed`, `strokeAccuracy` (0–1), `sealEarned`. **Ngày không có bản ghi = bỏ lỡ.** Streak = số ngày `sealEarned` liên tiếp tính lùi từ hôm qua (cộng hôm nay nếu đã xong) |
| `studyProgress[]` | Learn (tổng quan, Deck, Flashcards, Quiz), Daily › Recent (`updatedAt` = lần học gần nhất) | Trạng thái học từng từ ở tab Learn: `wordId`, `status` (`learning` \| `known`), `updatedAt`. Không có bản ghi = `new`. Luật đổi trạng thái: `Logic/StudyProgress` |
| `completedLessonIds[]` (v4) | Learn (lộ trình) | Id bài đã học xong. Bài kế = bài đầu tiên chưa xong theo thứ tự chương → bài; các bài sau bị khoá (`Logic/LessonPath`) |
| `reviewCards[]` | Review, Notebook (Due for review), Today ("12 words due") | `wordId`, `source` (`dailyWord` \| `journal`), trạng thái SRS: `repetitions`, `easeFactor`, `intervalDays`, `dueAt`, `lastReviewedAt`, `lastRating` (`again` \| `hard` \| `good` \| `easy`), `lapses` (tuỳ chọn, mặc định 0 — số lần quên = bấm Again; ≥ 3 và chưa thuộc → nhóm Tricky ở Notebook), `lastStrokeAccuracy`. Đến hạn = `dueAt ≤ cuối ngày hôm nay` |
| `journalEntries[]` | Journal, Entry in Japanese | `sourceText` + `sourceLanguage`, `level` lúc dịch, `tokens[]` (`text`, `reading` nếu có furigana), `vocabulary[]` (`wordId` nullable, `written`, `reading`, `meanings`, `selected`), `addedToReview`, `copiedByHand` (→ dấu 書), `copiedAt` |

**Ôn tập không thuộc phiên (2026-12-04):** phiên đủ 3 bước là được con dấu; ôn thẻ (mở từ Notebook) chỉ cộng `wordsReviewed` / `charactersWritten` của ngày qua `recordActivity`. Bản ghi `sessionHistory` của hôm nay được ghi lại mỗi lần `updateStep` / `recordActivity` (luật bước Ôn tập cũ đã bỏ).

Không lưu số tổng (128 words, 312 characters…): Notebook **tính** từ `reviewCards` và `sessionHistory`.

## `mockBehavior`
- `translateResult`: kết quả trả về khi bấm *Translate to Japanese* (màn 9 → 10), giống thiết kế. Mock repository tạo `journalEntry` mới với `id`, `date` = hôm nay.
- `translateDelayMs`, `signInDelayMs`: độ trễ giả để thấy trạng thái loading.

## Bộ mock hiện có (để test)
- 54 ký tự, **28 có nét** (一 三 十 七 八 人 大 山 川 口 木 日 火 水 上 + 13 hiragana) — nét **vẽ tay gần đúng**, đúng thứ tự, chỉ để test ô viết; các kanji khác `strokes: null` để test trường hợp thiếu nét.
- 23 từ (N5 → N1), trong đó các từ viết được trọn nét: 木, 山, 川, 人, 大人, 人口, 火山, 水, 上, 大きい.
- 5 câu: 七転び八起き, 石の上にも三年, 一期一会, 十人十色, 猿も木から落ちる.
- Người dùng cấp **N2**, hôm nay đang ở bước *Copy* (3/6), **streak 5 ngày**, tháng 11 bỏ lỡ 4 ngày + 1 ngày không có dấu.
- 23 thẻ ôn, **12 thẻ đến hạn** (3 quá hạn), 11 thẻ tương lai.
- 3 bài nhật ký (2 đã chép tay có dấu 書, 1 chưa chép).

## Dự kiến v4 — pivot lộ trình (2026-12-09, chưa code)

Theo `PIVOT_PLAN.md`. Phác thảo để Developer chốt khi làm đợt B17–B22:

| Phần | Khoá | Ghi chú |
|---|---|---|
| `content.levels[]` | `id` (`n5`…), `order`, `title` | Level JLPT |
| `content.units[]` | `id`, `levelId`, `order`, `title{en}`, `topic` | Chủ đề trong level |
| `content.lessons[]` | `id`, `unitId`, `order`, `kind` (`lesson` / `checkpoint` / `unitTest`), `wordIds[]`, `kanji[]`, `grammarId?`, `steps[]` | `steps` = danh sách bước (`flashcards`, `grammar`, `writing`, `quiz`, `dictation`, `speaking`) |
| `content.grammar[]` | `id`, `levelId`, `pattern`, `explanation{en}`, `examples[]` | Tự viết |
| `content.placementQuestions[]` | `id`, `levelId`, `area` (`vocab`/`kanji`/`grammar`/`reading`/`listening`), `prompt`, `choices[]`, `answer` | Ngân hàng N5 + N4 |
| `content.words[]` | thêm `synonyms[]`, `antonyms[]`, `exampleIds[]` | Cho Dictionary |
| `content.readings[]` (mock; thật từ BE) | `id`, `levelId`, `title`, `sentences[] {ja, furigana[], translation{en}}`, `version` | Daily Reading |
| `user.courseProgress[]` | `lessonId`, `status` (`locked`/`available`/`done`/`testedOut`), `score`, `completedAt` | |
| `user.notebooks[]` | `id`, `name`, `createdAt`, `srsEnabled`, `lastUsedAt` | Sổ tay tự tạo |
| `user.notebookEntries[]` | `notebookId`, `wordId`, `addedAt` | Một từ nhiều sổ |
| `user.placementResults[]` | `takenAt`, `recommendedLevel`, `areaScores{}` | Cooldown 7 ngày |
| `user.journal*` | — | **Bỏ** cùng Journal |

## Khi thay bằng data thật
Nguồn dữ liệu, cách tải, map trường và license: xem [DATA_SOURCES.md](DATA_SOURCES.md).

1. Script C1 sinh `content` theo đúng schema trên vào `Resources/BundledData/` (có thể tách nhiều file: `characters.json`, `words.json`, `phrases.json`, giữ nguyên tên trường).
2. `BundledDataStore` thay mock cho phần `content`; phần `user` chuyển sang SwiftData + CloudKit (C6, D5).
3. Mock vẫn giữ cho `#Preview` và test.

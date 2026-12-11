# MyDaru — Nguồn dữ liệu & cách build (cho đợt C1)

Research ngày 2026-12-01. Mục tiêu: sinh `content` (`characters.json`, `words.json`, `phrases.json`) vào `Resources/BundledData/` **đúng schema trong [DATA_SCHEMA.md](DATA_SCHEMA.md)**.
Kiểm lại version/license trước khi phát hành.

## Join thử (số đo thật trên dữ liệu đã tải)
- Danh sách JLPT (stephenmk): **8.293 từ** → khớp JMdict theo `jmdict_seq`: **8.279** (bản `jmdict-eng-common` chỉ 7.719 → **phải dùng bản đầy đủ**).
- **7.369** từ có ví dụ Tatoeba sẵn trong JMdict; **7.801** từ có pitch accent (Kanjium).
- Các từ dùng **2.251 ký tự**; chỉ **6** không có trong KanjiVG (秭, 鱝, chữ Latin full-width `ＧＫＯｘ`) → loại các từ đó.

## Bảng nguồn theo schema

| Schema | Nguồn | License | Ghi chú |
|---|---|---|---|
| `characters.strokes` (kanji + kana) | [KanjiVG](https://github.com/KanjiVG/kanjivg/releases) `kanjivg-*-main.zip` (r20260714, 12,6 MB) | CC BY-SA 3.0 | viewBox 109 đúng schema. Bỏ biến thể `-Kaisho`, `-Hyougai`… |
| `characters` meanings/onyomi/kunyomi/strokeCount | KANJIDIC2 qua [jmdict-simplified](https://github.com/scriptin/jmdict-simplified/releases) `kanjidic2-en-*.json.zip` | CC BY-SA 4.0 | kun đã có `.`; **không dùng `misc.jlptLevel`** (thang cũ 1–4) |
| `characters.jlpt` | [davidluzgouveia/kanji-data](https://github.com/davidluzgouveia/kanji-data) `kanji.json`, trường `jlpt_new` | MIT | Không dùng trường `wk_*` (WaniKani) |
| `words` id/written/reading/POS/meanings | JMdict qua jmdict-simplified `jmdict-examples-eng-*.json.zip` (14 MB zip, 124 MB giải nén, 219k entry) | CC BY-SA 4.0 | Release hằng tuần. `id` = id JMdict |
| `words.jlpt` | [stephenmk/yomitan-jlpt-vocab](https://github.com/stephenmk/yomitan-jlpt-vocab) `original_data/n{1..5}.csv` | CC BY-SA 4.0 (gốc: Jonathan Waller, CC BY) | Cột `jmdict_seq,kana,kanji,waller_definition` → join thẳng theo id |
| `words.examples` | Có sẵn trong `jmdict-examples-eng` (`sense[].examples[]`, nguồn Tatoeba) | CC BY 2.0 FR | `highlight` = `example.text` (dạng đã chia trong câu) |
| `words.pitchAccent` | [Kanjium](https://github.com/mifunetoshiro/kanjium) `data/source_files/raw/accents.txt` (124k dòng) | CC BY-SA 4.0 | TSV `written\treading\taccent` |
| `phrases` (kotowaza) | Kanjium `data/source_files/kotowaza.txt` — 850 câu duy nhất, 815 câu dài 4–12 | CC BY-SA 4.0 | Có nghĩa EN, không có giải thích |
| `phrases` (yojijukugo) | Kanjium `yojijukugo.txt` (~3.075 dòng); JMdict tag `yoji` | CC BY-SA 4.0 | |
| `phrases.explanations` | Wiktionary qua [kaikki.org](https://kaikki.org/dictionary/Japanese/) (JSONL; `pos-proverb` 219 mục) | CC BY-SA 4.0 | Dùng dump, **không** cào HTML |
| `phrases` (quote) | Chưa có nguồn mở tốt | — | Tự curate |

Nguồn phụ / không dùng:
- **AnimCJK** (`graphicsJa.txt`, `graphicsJaKana.txt`): toạ độ 1024, trục Y lật, nét là outline → không khớp schema; license LGPL/Arphic. Chấm nét resample thẳng trên path KanjiVG.
- **kotowaza** (npm, MIT, sepTN) — đối chiếu nghĩa/JLPT câu.
- **jamsinclair/open-anki-jlpt-decks** (MIT) — đối chiếu cấp JLPT.
- **Tatoeba exports** (`downloads.tatoeba.org/exports/`) — chỉ cần nếu muốn chọn câu ví dụ khác; lọc tag `OK`, bỏ `@needs native check`.

## Cách tải
```bash
gh release download -R KanjiVG/kanjivg -p 'kanjivg-*-main.zip'
gh release download -R scriptin/jmdict-simplified -p 'jmdict-examples-eng-*.json.zip' -p 'kanjidic2-en-*.json.zip'
curl -LO https://raw.githubusercontent.com/davidluzgouveia/kanji-data/master/kanji.json
curl -LO https://raw.githubusercontent.com/mifunetoshiro/kanjium/master/data/source_files/raw/accents.txt
curl -LO https://raw.githubusercontent.com/mifunetoshiro/kanjium/master/data/source_files/kotowaza.txt
curl -LO https://raw.githubusercontent.com/mifunetoshiro/kanjium/master/data/source_files/yojijukugo.txt
# stephenmk/yomitan-jlpt-vocab: original_data/n1.csv … n5.csv
# kaikki: https://kaikki.org/dictionary/Japanese/pos-proverb/kaikki.org-dictionary-Japanese-by-pos-proverb.jsonl
```

## Map trường

### KanjiVG → `characters.strokes`
- File `kanji/{codepoint hex 5 chữ số}.svg` (歩 = `06b69.svg`, け = `0304d.svg`, カ = `030ab.svg`). Chỉ lấy file khớp `^[0-9a-f]{5}\.svg$`.
- Lấy mọi `<path id="kvg:XXXXX-sN" d="…">` trong `<g id="kvg:StrokePaths_XXXXX">`, **sort theo N** (`-s(\d+)$`), bỏ nhóm `StrokeNumbers`.
- `strokes = [d…]`, `strokeCount = len(strokes)`. Không có file → `strokes: null`.
- Parse bằng `lxml`/`xml.etree`, tắt resolve entity (file có DTD).

### KANJIDIC2 → `characters`
- `literal` → `character`; `misc.strokeCounts[0]` → đối chiếu với KanjiVG.
- `readingMeaning.groups[].readings`: `ja_on` → `onyomi`, `ja_kun` → `kunyomi`; `meanings[lang=en]` → `meanings.en`.
- Kana: `type` hiragana/katakana, `meanings: null`, `onyomi/kunyomi: []`, `jlpt: null`.

### JMdict → `words`
- `id` = `entry.id`.
- `written` = cột `kanji` của CSV JLPT; trống → từ thường viết kana → `written = reading`.
- `reading` = cột `kana` của CSV (khớp `kana[]` có `appliesToKanji` chứa `*` hoặc `written`).
- `partOfSpeech` = `sense[0].partOfSpeech` (vd `["v5k","vi"]`) → rút gọn: `v5*`/`v1` → verb, `adj-i` → i-adjective, `n` → noun… (bảng tag ở `tags` đầu file).
- `meanings.en` = gloss 1–3 sense đầu, chỉ sense có `appliesToKanji` khớp `written`.
- `examples`: chọn câu ngắn nhất 8–30 ký tự từ `sense[].examples[]`; `text` = câu `jpn`, `translations.en` = câu `eng`, `highlight` = `example.text`, assert nằm trong câu.
- `characters` = tách `written`.
- `jlpt`: từ nằm ở nhiều cấp → lấy cấp dễ nhất.

### Kanjium → `pitchAccent`
- Key `(written, reading)`; từ chỉ có kana thì cột reading trống (`カメラ\t\t1`).
- Nhiều accent (`"0,2"`) → lấy số đầu; không có → `null`.

### Kanjium/kaikki → `phrases`
- Dedupe `kotowaza.txt` theo cột câu (file lặp lại theo từng kanji). Lọc 4–12 ký tự.
- `meanings.en` = tách nghĩa theo `;`. `explanations.en` lấy gloss Wiktionary hoặc tự viết.
- `kind`: 4 chữ toàn kanji → `yojijukugo`, còn lại `kotowaza`; `quote` tự curate.

### Romaji
- Từ: tự viết bảng kana → Hepburn (~150 dòng), vì đã có `reading`.
- Câu: `cutlet` (MIT, cần `fugashi` + `unidic-lite`) hoặc romanization của kaikki. Tránh `pykakasi` (GPL-3).

## Bố cục tool đề xuất: `tools/build_data/`
```
fetch.py            # tải vào .cache/, pin version + SHA256 → sources.lock.json
parse_kanjivg.py  parse_kanjidic.py  parse_jmdict.py  parse_kanjium.py  parse_phrases.py
join.py             # JLPT seq → JMdict → ví dụ → accent; gom tập ký tự từ words + phrases
validate.py         # JSON Schema (Draft 2020-12) + assert nghiệp vụ
emit.py             # ghi Resources/BundledData/{characters,words,phrases}.json (sort key, ensure_ascii=False)
schemas/*.schema.json
requirements.txt    # lxml, jsonschema, cutlet, fugashi, unidic-lite
```

Assert nghiệp vụ:
- Mọi `words[].characters[]` và `phrases[].characters[]` có trong `characters`.
- `highlight in text`; `4 <= len(phrase.text) <= 12`.
- `strokeCount == len(strokes)` khi có nét; lệch KANJIDIC → cảnh báo.
- `jlpt ∈ {N5…N1}`; id không trùng.

Kích thước: ~8,3k từ, 1–2 ví dụ/từ, tối đa 3 sense; characters ~2,3k kanji + ~170 kana → `characters.json` ước 3–4 MB (làm tròn toạ độ 1 chữ số thập phân để giảm).

## License & Credits
Các file JSON bundle là sản phẩm phái sinh → **phát hành theo CC BY-SA**; mã nguồn app không bị ảnh hưởng. Màn "Credits & data licenses" phải ghi:
- KanjiVG — © Ulrich Apel, CC BY-SA 3.0
- JMdict, KANJIDIC2 — EDRDG, CC BY-SA 4.0
- Kanjium — CC BY-SA 4.0
- JLPT lists — Jonathan Waller (CC BY), qua stephenmk/yomitan-jlpt-vocab (CC BY-SA 4.0)
- kanji-data — David Luz Gouveia, MIT
- Tatoeba — CC BY 2.0 FR
- Wiktionary — CC BY-SA 4.0

Lưu ý: danh sách JLPT **không chính thức** (JLPT không công bố danh sách cho cấp mới).

### Bổ sung theo pivot (2026-12-09) — `PIVOT_PLAN.md` §8
- EDRDG: license cho phép thương mại; **không dùng số tần suất của Jack Halpern** (cấm thương mại nếu chưa xin phép); khuyến khích donate khi có doanh thu. Kiểm tra lại phiên bản CC BY-SA (3.0 hay 4.0) trên edrdg.org trước khi phát hành.
- Thêm cho Dictionary: **Japanese WordNet** (NICT) cho đồng nghĩa/trái nghĩa — kiểm tra license trước khi dùng.
- **Không dùng:** đề JLPT thật / sách luyện thi chính thức (Japan Foundation + JEES), nội dung giáo trình Minna / Genki, bài NHK News Web Easy hay báo thật, mnemonic WaniKani, nhân vật/giọng VOICEVOX.
- Ngữ pháp, bài đọc (Daily Reading), câu test xếp lớp: **tự viết** hoặc AI sinh nháp + duyệt tay → thuộc quyền của dự án.

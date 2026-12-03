"""Generate ShoInk MockData.json (Phase 1 fixture) and validate it.

Usage: python3 tools/dev/gen_mock.py ShoInk/Resources/MockData/MockData.json
"""
import json
import sys
from datetime import date, timedelta

ANCHOR = date(2026, 12, 1)


def iso(d: date, t: str = "08:00:00") -> str:
    return f"{d.isoformat()}T{t}Z"


# ---------------------------------------------------------------------------
# Characters. Strokes: SVG path "d" per stroke, KanjiVG coordinate space
# (viewBox 0 0 109 109), in correct Japanese stroke order. Hand-drawn
# approximations for mock only — replaced by real KanjiVG data in C1.
# strokes = None → no stroke data yet (UI must handle this case).
# ---------------------------------------------------------------------------
STROKES = {
    "一": ["M14,55 C40,53 70,53 95,54"],
    "三": ["M26,26 L82,26", "M32,54 L77,54", "M15,86 L95,86"],
    "十": ["M14,50 L95,50", "M54,14 L54,96"],
    "七": ["M14,54 L94,42", "M46,14 L46,82 C46,90 52,92 60,92 L92,92 L92,80"],
    "八": ["M42,26 C40,56 30,78 14,92", "M62,26 C66,56 78,78 95,90"],
    "人": ["M54,14 C50,50 36,76 14,92", "M54,44 C64,66 78,82 95,92"],
    "大": ["M15,40 L94,40", "M54,12 C52,52 38,78 14,94", "M56,46 C66,68 80,84 95,94"],
    "山": ["M54,14 L54,86", "M22,40 L22,86 L86,86", "M86,36 L86,90"],
    "川": ["M28,18 C28,50 24,74 14,92", "M54,24 L54,82", "M82,14 L82,96"],
    "口": ["M24,28 L28,86", "M24,28 L84,28 L80,86", "M28,82 L80,82"],
    "木": ["M16,38 L93,38", "M54,12 L54,98", "M53,40 C44,58 30,74 14,84", "M56,40 C66,58 80,72 95,82"],
    "日": ["M30,18 L30,92", "M30,18 L80,18 L80,92", "M30,55 L80,55", "M30,90 L80,90"],
    "火": ["M30,36 L38,54", "M80,30 L70,52", "M54,12 C52,52 38,78 14,94", "M56,56 C66,72 80,86 95,94"],
    "水": ["M54,12 L54,90 L44,84", "M18,40 L44,40 L18,74", "M82,30 L60,50", "M58,48 C68,70 82,84 95,92"],
    "上": ["M48,14 L48,88", "M48,50 L80,50", "M14,88 L95,88"],
    "い": ["M28,28 C24,56 26,80 38,84", "M74,34 C82,46 86,58 88,70"],
    "き": ["M30,28 L78,24", "M26,48 L82,42", "M46,12 C54,40 62,60 74,70", "M38,72 C34,84 48,90 76,90"],
    "く": ["M70,16 L30,54 L70,92"],
    "た": ["M18,36 L52,32", "M40,14 C36,44 28,70 16,90", "M60,50 L88,48", "M58,80 C66,88 80,88 92,86"],
    "の": ["M56,30 C44,70 30,86 22,74 C12,58 34,26 66,28 C92,30 96,72 70,90"],
    "れ": ["M34,12 L34,96", "M14,42 L42,36 C32,60 28,72 40,60 C52,46 66,40 66,60 C66,76 70,90 94,84"],
    "び": ["M20,36 L40,32 C30,60 26,86 52,88 C76,90 80,60 76,30 C80,48 86,56 94,60", "M80,14 L86,24", "M90,10 L96,20"],
    "か": ["M18,44 C40,40 62,36 70,40 C78,46 70,80 58,88", "M42,18 C40,46 32,72 18,90", "M84,34 C90,44 94,56 95,66"],
    "に": ["M24,20 C20,50 20,74 26,92", "M52,34 L82,30", "M50,72 C58,84 74,86 92,82"],
    "も": ["M48,12 C38,50 36,80 58,88 C76,92 84,72 82,54", "M28,36 L74,32", "M26,58 L72,54"],
    "ら": ["M40,14 L56,22", "M30,30 C28,50 26,62 30,64 C46,50 82,50 80,72 C78,90 56,94 36,90"],
    "ち": ["M18,34 L80,28", "M46,12 C40,40 34,56 32,62 C50,48 82,50 80,72 C78,90 56,94 36,90"],
    "る": ["M26,24 L72,20 L26,68 C46,52 84,54 82,74 C80,94 50,96 46,84 C44,74 62,76 64,88"],
}

# char: (strokeCount, meaning_en, onyomi, kunyomi, jlpt)
KANJI = {
    "一": (1, ["one"], ["イチ", "イツ"], ["ひと", "ひと.つ"], "N5"),
    "三": (3, ["three"], ["サン"], ["み", "みっ.つ"], "N5"),
    "十": (2, ["ten"], ["ジュウ", "ジッ"], ["とお", "と"], "N5"),
    "七": (2, ["seven"], ["シチ"], ["なな", "なな.つ", "なの"], "N5"),
    "八": (2, ["eight"], ["ハチ"], ["や", "やっ.つ", "よう"], "N5"),
    "人": (2, ["person"], ["ジン", "ニン"], ["ひと"], "N5"),
    "大": (3, ["big", "large"], ["ダイ", "タイ"], ["おお", "おお.きい"], "N5"),
    "山": (3, ["mountain"], ["サン"], ["やま"], "N5"),
    "川": (3, ["river"], ["セン"], ["かわ"], "N5"),
    "口": (3, ["mouth"], ["コウ", "ク"], ["くち"], "N5"),
    "木": (4, ["tree", "wood"], ["モク", "ボク"], ["き", "こ"], "N5"),
    "日": (4, ["day", "sun"], ["ニチ", "ジツ"], ["ひ", "か"], "N5"),
    "火": (4, ["fire"], ["カ"], ["ひ"], "N5"),
    "水": (4, ["water"], ["スイ"], ["みず"], "N5"),
    "上": (3, ["above", "up"], ["ジョウ"], ["うえ", "あ.げる", "のぼ.る"], "N5"),
    "今": (4, ["now"], ["コン", "キン"], ["いま"], "N5"),
    "気": (6, ["spirit", "mind", "air"], ["キ", "ケ"], [], "N5"),
    "年": (6, ["year"], ["ネン"], ["とし"], "N5"),
    "会": (6, ["meet", "meeting"], ["カイ", "エ"], ["あ.う"], "N5"),
    "朝": (12, ["morning"], ["チョウ"], ["あさ"], "N4"),
    "駅": (14, ["station"], ["エキ"], [], "N4"),
    "歩": (8, ["walk"], ["ホ", "ブ"], ["ある.く", "あゆ.む"], "N4"),
    "空": (8, ["sky", "empty"], ["クウ"], ["そら", "あ.く", "から"], "N4"),
    "石": (5, ["stone"], ["セキ", "シャク"], ["いし"], "N4"),
    "色": (6, ["color"], ["ショク", "シキ"], ["いろ"], "N4"),
    "季": (8, ["season"], ["キ"], [], "N3"),
    "節": (13, ["season", "node", "joint"], ["セツ", "セチ"], ["ふし"], "N3"),
    "静": (14, ["quiet"], ["セイ", "ジョウ"], ["しず", "しず.か"], "N3"),
    "約": (9, ["promise", "approximately"], ["ヤク"], [], "N3"),
    "束": (7, ["bundle"], ["ソク"], ["たば"], "N3"),
    "葉": (12, ["leaf"], ["ヨウ"], ["は"], "N3"),
    "冷": (7, ["cool", "cold"], ["レイ"], ["つめ.たい", "ひ.える"], "N3"),
    "転": (11, ["revolve", "roll", "fall"], ["テン"], ["ころ.ぶ", "ころ.がる"], "N3"),
    "起": (10, ["wake up", "rise"], ["キ"], ["お.きる", "お.こす"], "N3"),
    "期": (12, ["period", "time"], ["キ", "ゴ"], [], "N3"),
    "落": (12, ["fall", "drop"], ["ラク"], ["お.ちる", "お.とす"], "N3"),
    "陰": (11, ["shade", "shadow"], ["イン"], ["かげ"], "N2"),
    "沿": (8, ["run alongside"], ["エン"], ["そ.う"], "N2"),
    "漏": (14, ["leak"], ["ロウ"], ["も.る", "も.れる", "も.らす"], "N1"),
    "麓": (19, ["foot of a mountain"], ["ロク"], ["ふもと"], "N1"),
    "猿": (13, ["monkey"], ["エン"], ["さる"], "N1"),
}

KANA = {"い": 2, "き": 4, "く": 1, "た": 4, "の": 1, "れ": 2, "び": 3,
        "か": 3, "に": 3, "も": 3, "ら": 2, "ち": 2, "る": 1}

# ---------------------------------------------------------------------------
# Words. (id, written, reading, pos, jlpt, meanings_en,
#         example_ja, example_highlight, example_en)
# Romaji is not stored: the app computes it from `reading` (Logic/RomajiConverter).
# ---------------------------------------------------------------------------
WORDS = [
    ("w-komorebi", "木漏れ日", "こもれび", "noun", "N2",
     ["sunlight filtering through the leaves"],
     "公園の木漏れ日が気持ちいい。", "木漏れ日", "The sunlight through the trees in the park feels lovely."),
    ("w-kokage", "木陰", "こかげ", "noun", "N2", ["shade of a tree"],
     "木陰で少し休みましょう。", "木陰", "Let's rest a little in the shade of the tree."),
    ("w-kawazoi", "川沿い", "かわぞい", "noun", "N2", ["along the river", "riverside"],
     "川沿いを毎朝走っています。", "川沿い", "I run along the river every morning."),
    ("w-sanroku", "山麓", "さんろく", "noun", "N1", ["foot of a mountain"],
     "山麓に小さな村がある。", "山麓", "There is a small village at the foot of the mountain."),
    ("w-ki", "木", "き", "noun", "N5", ["tree", "wood"],
     "庭に大きい木があります。", "木", "There is a big tree in the garden."),
    ("w-yama", "山", "やま", "noun", "N5", ["mountain"],
     "週末に山へ行きます。", "山", "I'm going to the mountains this weekend."),
    ("w-kawa", "川", "かわ", "noun", "N5", ["river"],
     "川で魚を釣りました。", "川", "I caught a fish in the river."),
    ("w-hito", "人", "ひと", "noun", "N5", ["person", "people"],
     "あの人は先生です。", "人", "That person is a teacher."),
    ("w-otona", "大人", "おとな", "noun", "N5", ["adult", "grown-up"],
     "大人は一枚千円です。", "大人", "Adults are 1,000 yen each."),
    ("w-ookii", "大きい", "おおきい", "i-adjective", "N5", ["big", "large"],
     "大きい犬が好きです。", "大きい", "I like big dogs."),
    ("w-mizu", "水", "みず", "noun", "N5", ["water"],
     "水を一杯ください。", "水", "A glass of water, please."),
    ("w-ue", "上", "うえ", "noun", "N5", ["above", "on top of"],
     "机の上に本があります。", "上", "There is a book on the desk."),
    ("w-kesa", "今朝", "けさ", "noun", "N5", ["this morning"],
     "今朝は早く起きました。", "今朝", "I woke up early this morning."),
    ("w-eki", "駅", "えき", "noun", "N5", ["station"],
     "駅まで歩いて十分です。", "駅", "It's a ten-minute walk to the station."),
    ("w-aruku", "歩く", "あるく", "godan verb", "N5", ["to walk"],
     "毎日三十分歩きます。", "歩き", "I walk for thirty minutes every day."),
    ("w-shizuka", "静か", "しずか", "na-adjective", "N5", ["quiet", "calm"],
     "図書館は静かです。", "静か", "The library is quiet."),
    ("w-jinkou", "人口", "じんこう", "noun", "N4", ["population"],
     "この町の人口は少ないです。", "人口", "This town has a small population."),
    ("w-kisetsu", "季節", "きせつ", "noun", "N4", ["season"],
     "一番好きな季節は秋です。", "季節", "My favorite season is autumn."),
    ("w-yakusoku", "約束", "やくそく", "noun", "N4", ["promise", "appointment"],
     "友達と約束があります。", "約束", "I have plans with a friend."),
    ("w-kuuki", "空気", "くうき", "noun", "N4", ["air", "atmosphere"],
     "山の空気はきれいです。", "空気", "The mountain air is clean."),
    ("w-tsumetai", "冷たい", "つめたい", "i-adjective", "N4", ["cold (to the touch)"],
     "冷たい水を飲みたい。", "冷たい", "I want to drink cold water."),
    ("w-ha", "葉", "は", "noun", "N3", ["leaf"],
     "秋になると葉が赤くなる。", "葉", "In autumn the leaves turn red."),
    ("w-kazan", "火山", "かざん", "noun", "N3", ["volcano"],
     "日本には火山がたくさんある。", "火山", "Japan has many volcanoes."),
]

# Per-character furigana: (text, reading) — reading None for kana-only segments.
# Jukujikun (今朝 → けさ, 大人 → おとな) stays one segment.
FURIGANA = {
    "w-komorebi": [("木", "こ"), ("漏", "も"), ("れ", None), ("日", "び")],
    "w-kokage": [("木", "こ"), ("陰", "かげ")],
    "w-kawazoi": [("川", "かわ"), ("沿", "ぞ"), ("い", None)],
    "w-sanroku": [("山", "さん"), ("麓", "ろく")],
    "w-ki": [("木", "き")],
    "w-yama": [("山", "やま")],
    "w-kawa": [("川", "かわ")],
    "w-hito": [("人", "ひと")],
    "w-otona": [("大人", "おとな")],
    "w-ookii": [("大", "おお"), ("きい", None)],
    "w-mizu": [("水", "みず")],
    "w-ue": [("上", "うえ")],
    "w-kesa": [("今朝", "けさ")],
    "w-eki": [("駅", "えき")],
    "w-aruku": [("歩", "ある"), ("く", None)],
    "w-shizuka": [("静", "しず"), ("か", None)],
    "w-jinkou": [("人", "じん"), ("口", "こう")],
    "w-kisetsu": [("季", "き"), ("節", "せつ")],
    "w-yakusoku": [("約", "やく"), ("束", "そく")],
    "w-kuuki": [("空", "くう"), ("気", "き")],
    "w-tsumetai": [("冷", "つめ"), ("たい", None)],
    "w-ha": [("葉", "は")],
    "w-kazan": [("火", "か"), ("山", "ざん")],
}


def furigana_json(segments):
    return [{"text": t, "reading": r} if r else {"text": t} for t, r in segments]


PHRASES = [
    ("p-nanakorobi", "七転び八起き", "ななころびやおき", "nana korobi ya oki", "kotowaza",
     ["Fall seven times, stand up eight."],
     "Keep going, no matter how often you fail."),
    ("p-ishinoue", "石の上にも三年", "いしのうえにもさんねん", "ishi no ue ni mo sannen", "kotowaza",
     ["Even a stone gets warm if you sit on it for three years."],
     "Patience and persistence pay off in the end."),
    ("p-ichigo", "一期一会", "いちごいちえ", "ichigo ichie", "yojijukugo",
     ["One time, one meeting."],
     "Treasure every encounter — it will never happen the same way again."),
    ("p-juunin", "十人十色", "じゅうにんといろ", "juunin toiro", "yojijukugo",
     ["Ten people, ten colors."],
     "Everyone has their own tastes and ways of thinking."),
    ("p-saru", "猿も木から落ちる", "さるもきからおちる", "saru mo ki kara ochiru", "kotowaza",
     ["Even monkeys fall from trees."],
     "Even experts make mistakes."),
]


def build_content():
    chars = []
    for ch, (n, mean, on, kun, lv) in KANJI.items():
        chars.append({
            "character": ch, "type": "kanji", "strokeCount": n,
            "meanings": {"en": mean}, "onyomi": on, "kunyomi": kun, "jlpt": lv,
            "strokes": STROKES.get(ch),
        })
    for ch, n in KANA.items():
        chars.append({
            "character": ch, "type": "hiragana", "strokeCount": n,
            "meanings": None, "onyomi": [], "kunyomi": [], "jlpt": None,
            "strokes": STROKES.get(ch),
        })
    words = []
    for (wid, w, r, pos, lv, mean, exja, exhl, exen) in WORDS:
        words.append({
            "id": wid, "written": w, "reading": r, "furigana": furigana_json(FURIGANA[wid]),
            "partOfSpeech": pos, "jlpt": lv, "meanings": {"en": mean},
            "characters": list(w), "pitchAccent": None,
            "examples": [{"text": exja, "highlight": exhl, "translations": {"en": exen}}],
        })
    phrases = []
    for (pid, t, r, ro, kind, mean, expl) in PHRASES:
        phrases.append({
            "id": pid, "text": t, "reading": r, "romaji": ro, "kind": kind,
            "meanings": {"en": mean}, "explanations": {"en": expl},
            "characters": list(t),
        })
    return chars, words, phrases


# ---------------------------------------------------------------------------
# User data (what will live in SwiftData + CloudKit private DB).
# ---------------------------------------------------------------------------
MISSED = {4, 11, 19, 25}  # November days without a session


def build_user(words, phrases):
    word_ids = [w["id"] for w in words]
    phrase_ids = [p["id"] for p in phrases]
    history = []
    i = 0
    for day in range(1, 31):
        d = date(2026, 11, day)
        if day in MISSED:
            continue
        history.append({
            "date": d.isoformat(),
            "wordId": word_ids[i % len(word_ids)],
            "phraseId": phrase_ids[i % len(phrase_ids)],
            "minutes": 12 + (i * 7) % 6,
            "charactersWritten": 8 + (i * 3) % 6,
            "wordsReviewed": 6 + (i * 5) % 8,
            "strokeAccuracy": round(0.78 + ((i * 13) % 17) / 100, 2),
            "sealEarned": day != 7,  # Nov 7: session started but phrase not finished
        })
        i += 1
    # Last completed session matches design screen 7.
    history[-1].update({"minutes": 14, "charactersWritten": 10, "wordsReviewed": 12, "strokeAccuracy": 0.91})

    learned = list(dict.fromkeys(h["wordId"] for h in history))
    cards = []
    for n, wid in enumerate(learned):
        if n < 12:  # 12 due: 3 overdue (yesterday / 2 days ago), 9 due today
            due = ANCHOR - timedelta(days=2 if n < 1 else 1 if n < 3 else 0)
            reps, ease, interval, rating = 2 + n % 3, 2.5 - (n % 4) * 0.15, 1 + n % 4, ["good", "hard", "good", "again"][n % 4]
        else:
            due = ANCHOR + timedelta(days=1 + (n - 12) * 2)
            reps, ease, interval, rating = 4, 2.6, 6 + n, "easy"
        cards.append({
            "id": f"rc-{wid[2:]}", "wordId": wid, "source": "dailyWord",
            "addedAt": iso(ANCHOR - timedelta(days=28 - n)),
            "repetitions": reps, "easeFactor": round(ease, 2), "intervalDays": interval,
            "dueAt": iso(due, "00:00:00"),
            "lastReviewedAt": iso(due - timedelta(days=interval), "20:15:00"),
            "lastRating": rating, "lastStrokeAccuracy": round(0.7 + (n % 5) * 0.06, 2),
        })

    journal = [
        {
            "id": "j-20261124", "date": "2026-11-24", "sourceLanguage": "en", "level": "N2",
            "sourceText": "I went to eat ramen with a friend.",
            "tokens": [{"text": "友達", "reading": "ともだち"}, {"text": "と"}, {"text": "ラーメン"},
                       {"text": "を"}, {"text": "食", "reading": "た"}, {"text": "べに"},
                       {"text": "行", "reading": "い"}, {"text": "きました。"}],
            "vocabulary": [
                {"wordId": None, "written": "友達", "reading": "ともだち", "meanings": {"en": ["friend"]}, "selected": True},
                {"wordId": None, "written": "食べる", "reading": "たべる", "meanings": {"en": ["to eat"]}, "selected": False},
                {"wordId": None, "written": "行く", "reading": "いく", "meanings": {"en": ["to go"]}, "selected": False},
            ],
            "addedToReview": False, "copiedByHand": True, "copiedAt": iso(date(2026, 11, 24), "21:40:00"),
        },
        {
            "id": "j-20261126", "date": "2026-11-26", "sourceLanguage": "en", "level": "N2",
            "sourceText": "On rainy days I like reading at home.",
            "tokens": [{"text": "雨", "reading": "あめ"}, {"text": "の"}, {"text": "日", "reading": "ひ"},
                       {"text": "は"}, {"text": "家", "reading": "いえ"}, {"text": "で"},
                       {"text": "本", "reading": "ほん"}, {"text": "を"}, {"text": "読", "reading": "よ"},
                       {"text": "むのが"}, {"text": "好", "reading": "す"}, {"text": "きです。"}],
            "vocabulary": [
                {"wordId": None, "written": "雨", "reading": "あめ", "meanings": {"en": ["rain"]}, "selected": False},
                {"wordId": None, "written": "家", "reading": "いえ", "meanings": {"en": ["house", "home"]}, "selected": False},
                {"wordId": None, "written": "読む", "reading": "よむ", "meanings": {"en": ["to read"]}, "selected": False},
            ],
            "addedToReview": False, "copiedByHand": False, "copiedAt": None,
        },
        {
            "id": "j-20261129", "date": "2026-11-29", "sourceLanguage": "en", "level": "N2",
            "sourceText": "Work was busy, and I got a little tired.",
            "tokens": [{"text": "仕事", "reading": "しごと"}, {"text": "が"}, {"text": "忙", "reading": "いそが"},
                       {"text": "しくて、"}, {"text": "少", "reading": "すこ"}, {"text": "し"},
                       {"text": "疲", "reading": "つか"}, {"text": "れました。"}],
            "vocabulary": [
                {"wordId": None, "written": "仕事", "reading": "しごと", "meanings": {"en": ["work", "job"]}, "selected": False},
                {"wordId": None, "written": "忙しい", "reading": "いそがしい", "meanings": {"en": ["busy"]}, "selected": False},
                {"wordId": None, "written": "疲れる", "reading": "つかれる", "meanings": {"en": ["to get tired"]}, "selected": False},
            ],
            "addedToReview": False, "copiedByHand": True, "copiedAt": iso(date(2026, 11, 29), "22:05:00"),
        },
    ]

    # Canned result for the mock translate call (screens 9 → 10). Matches the design.
    translation = {
        "sourceLanguage": "en", "level": "N2",
        "sourceText": "This morning I walked to the station. The leaves were turning red, and the air was cold.",
        "tokens": [{"text": "今朝", "reading": "けさ"}, {"text": "、"}, {"text": "駅", "reading": "えき"},
                   {"text": "まで"}, {"text": "歩", "reading": "ある"}, {"text": "きました。"},
                   {"text": "葉", "reading": "は"}, {"text": "が"}, {"text": "赤", "reading": "あか"},
                   {"text": "くなっていて、"}, {"text": "空気", "reading": "くうき"}, {"text": "が"},
                   {"text": "冷", "reading": "つめ"}, {"text": "たかったです。"}],
        "vocabulary": [
            {"wordId": "w-kesa", "written": "今朝", "reading": "けさ", "meanings": {"en": ["this morning"]}, "selected": True},
            {"wordId": "w-eki", "written": "駅", "reading": "えき", "meanings": {"en": ["station"]}, "selected": True},
            {"wordId": "w-aruku", "written": "歩く", "reading": "あるく", "meanings": {"en": ["to walk"]}, "selected": False},
            {"wordId": "w-ha", "written": "葉", "reading": "は", "meanings": {"en": ["leaf"]}, "selected": False},
            {"wordId": "w-kuuki", "written": "空気", "reading": "くうき", "meanings": {"en": ["air"]}, "selected": True},
            {"wordId": "w-tsumetai", "written": "冷たい", "reading": "つめたい", "meanings": {"en": ["cold (to the touch)"]}, "selected": False},
        ],
    }

    today = {
        "date": ANCHOR.isoformat(), "wordId": "w-komorebi", "phraseId": "p-nanakorobi",
        "steps": [
            {"kind": "newWord", "status": "done"},
            {"kind": "write", "status": "done"},
            {"kind": "copy", "status": "inProgress", "progress": 3, "total": 6},
            {"kind": "review", "status": "notStarted"},
        ],
        "minutesSoFar": 8, "charactersWritten": 4, "wordsReviewed": 0, "strokeAccuracy": 0.88,
    }

    user = {
        "profile": {
            "id": "user-mock-001", "displayName": "Aki", "authProvider": "apple",
            "appleUserId": "mock.apple.000001", "isSignedIn": True,
            "syncStatus": "synced", "createdAt": iso(date(2026, 10, 30)),
        },
        "settings": {
            "jlptLevel": "N2", "dailySessionMinutes": 15, "strokeChecking": "standard",
            "morningReminder": {"enabled": True, "time": "07:30"},
            "soundAndHaptics": True,
        },
        "todaySession": today,
        "sessionHistory": history,
        "reviewCards": cards,
        "journalEntries": journal,
    }
    return user, translation


def validate(data):
    c = data["content"]
    chars = {x["character"]: x for x in c["characters"]}
    errors = []
    for ch in chars.values():
        s = ch["strokes"]
        if s is not None and len(s) != ch["strokeCount"]:
            errors.append(f"{ch['character']}: {len(s)} strokes != strokeCount {ch['strokeCount']}")
    for w in c["words"]:
        for ch in w["characters"]:
            if ch not in chars:
                errors.append(f"word {w['id']}: missing character {ch}")
        seg = w["furigana"]
        if "".join(x["text"] for x in seg) != w["written"]:
            errors.append(f"word {w['id']}: furigana text != written")
        if "".join(x.get("reading") or x["text"] for x in seg) != w["reading"]:
            errors.append(f"word {w['id']}: furigana reading != reading")
        ex = w["examples"][0]
        if ex["highlight"] not in ex["text"]:
            errors.append(f"word {w['id']}: highlight not in example")
    for p in c["phrases"]:
        for ch in p["characters"]:
            if ch not in chars:
                errors.append(f"phrase {p['id']}: missing character {ch}")
        if not 4 <= len(p["characters"]) <= 12:
            errors.append(f"phrase {p['id']}: length {len(p['characters'])} outside 4–12")
    wids = {w["id"] for w in c["words"]}
    pids = {p["id"] for p in c["phrases"]}
    u = data["user"]
    for h in u["sessionHistory"] + [u["todaySession"]]:
        if h["wordId"] not in wids or h["phraseId"] not in pids:
            errors.append(f"session {h['date']}: bad reference")
    for rc in u["reviewCards"]:
        if rc["wordId"] not in wids:
            errors.append(f"card {rc['id']}: bad wordId")
    for e in u["journalEntries"] + [data["mockBehavior"]["translateResult"]]:
        for v in e["vocabulary"]:
            if v["wordId"] is not None and v["wordId"] not in wids:
                errors.append(f"journal vocab {v['written']}: bad wordId")
    if len({rc["id"] for rc in u["reviewCards"]}) != len(u["reviewCards"]):
        errors.append("duplicate review card ids")
    return errors


def main(out):
    chars, words, phrases = build_content()
    user, translation = build_user(words, phrases)
    data = {
        "schemaVersion": 2,
        "anchorDate": ANCHOR.isoformat(),
        "content": {"characters": chars, "words": words, "phrases": phrases},
        "user": user,
        "mockBehavior": {
            "translateDelayMs": 1200,
            "translateResult": translation,
            "signInDelayMs": 600,
        },
    }
    errs = validate(data)
    if errs:
        print("\n".join(errs))
        sys.exit(1)
    with open(out, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
        f.write("\n")
    u = data["user"]
    due = sum(1 for rc in u["reviewCards"] if rc["dueAt"][:10] <= ANCHOR.isoformat())
    stroked = sum(1 for x in chars if x["strokes"])
    streak = 0
    d = ANCHOR - timedelta(days=1)
    earned = {h["date"] for h in u["sessionHistory"] if h["sealEarned"]}
    while d.isoformat() in earned:
        streak += 1
        d -= timedelta(days=1)
    print(f"OK: {len(chars)} chars ({stroked} with strokes), {len(words)} words, {len(phrases)} phrases, "
          f"{len(u['sessionHistory'])} sessions, {len(u['reviewCards'])} cards ({due} due), "
          f"{len(u['journalEntries'])} journal entries, streak {streak}")


if __name__ == "__main__":
    main(sys.argv[1])

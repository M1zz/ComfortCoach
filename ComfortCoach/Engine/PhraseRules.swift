import Foundation

/// Whitespace-insensitive view of a transcript.
///
/// Korean speech recognition spaces words inconsistently ("그럴 만해" vs "그럴만해"),
/// so matching happens on a space-stripped copy while `map` keeps the offsets
/// needed to highlight the original text. English keeps single spaces instead,
/// because there a phrase only counts when it lands on whole words.
struct NormalizedText {
    let original: String
    let stripped: String
    private let map: [Int]
    private let language: PracticeLanguage

    init(_ text: String, language: PracticeLanguage = .current) {
        let chars = Array(text)
        var strippedChars: [Character] = []
        var map: [Int] = []
        for (index, char) in chars.enumerated() {
            let isSeparator = char.isWhitespace || char.isPunctuation || char.isMathSymbol
            switch language {
            case .korean:
                if isSeparator { continue }
                strippedChars.append(char)
            case .english:
                if char == "'" || char == "\u{2019}" { continue }
                if isSeparator {
                    if strippedChars.isEmpty || strippedChars.last == " " { continue }
                    strippedChars.append(" ")
                } else {
                    strippedChars.append(Character(char.lowercased()))
                }
            }
            map.append(index)
        }
        self.original = text
        self.stripped = String(strippedChars)
        self.map = map
        self.language = language
    }

    var isEmpty: Bool { stripped.isEmpty }

    /// Maps a range in `stripped` back onto character offsets in `original`.
    func originalRange(forStripped range: Range<Int>) -> Range<Int>? {
        guard range.lowerBound >= 0, range.upperBound <= map.count, !range.isEmpty else { return nil }
        return map[range.lowerBound]..<(map[range.upperBound - 1] + 1)
    }

    func originalSubstring(forStripped range: Range<Int>) -> String {
        guard let mapped = originalRange(forStripped: range) else { return "" }
        let chars = Array(original)
        return String(chars[mapped.lowerBound..<mapped.upperBound])
    }

    /// All non-overlapping occurrences of `needle` in the stripped text.
    func occurrences(of needle: String) -> [Range<Int>] {
        let haystack = Array(stripped)
        let pattern = language == .korean ? Array(needle.filter { !$0.isWhitespace }) : Array(needle)
        guard !pattern.isEmpty, haystack.count >= pattern.count else { return [] }

        var results: [Range<Int>] = []
        var index = 0
        while index <= haystack.count - pattern.count {
            if Array(haystack[index..<(index + pattern.count)]) == pattern,
               isWholeWord(index..<(index + pattern.count), in: haystack) {
                results.append(index..<(index + pattern.count))
                index += pattern.count
            } else {
                index += 1
            }
        }
        return results
    }

    private func isWholeWord(_ range: Range<Int>, in chars: [Character]) -> Bool {
        guard language == .english else { return true }
        let startsClean = range.lowerBound == 0 || chars[range.lowerBound - 1] == " "
        let endsClean = range.upperBound == chars.count || chars[range.upperBound] == " "
        return startsClean && endsClean
    }

    /// The words just before a match, for phrases that are being disowned.
    func text(before range: Range<Int>, length: Int = 24) -> String {
        let chars = Array(stripped)
        return String(chars[max(0, range.lowerBound - length)..<range.lowerBound])
    }

    /// Looks a short distance past a match — used to cancel false positives such
    /// as "괜찮아질 거라는 말은 안 할게", where the trigger phrase is being disowned.
    func text(after range: Range<Int>, length: Int = 12) -> String {
        let chars = Array(stripped)
        let start = min(range.upperBound, chars.count)
        let end = min(start + length, chars.count)
        guard start < end else { return "" }
        return String(chars[start..<end])
    }

    /// Extends `range` to cover the nearest follower appearing within `maxGap`
    /// characters. Returns nil when none does.
    func extended(_ range: Range<Int>, toNearestOf followers: [String], within maxGap: Int) -> Range<Int>? {
        let chars = Array(stripped)
        let start = min(range.upperBound, chars.count)
        let end = min(start + maxGap, chars.count)
        guard start < end else { return nil }
        let window = Array(chars[start..<end])

        var best: Int?
        for follower in followers {
            let needle = Array(follower)
            guard !needle.isEmpty, window.count >= needle.count else { continue }
            for offset in 0...(window.count - needle.count) {
                let found = offset..<(offset + needle.count)
                guard Array(window[found]) == needle,
                      isWholeWord((start + found.lowerBound)..<(start + found.upperBound), in: chars)
                else { continue }
                let candidate = start + offset + needle.count
                if best == nil || candidate < best! { best = candidate }
                break
            }
        }
        guard let best else { return nil }
        return range.lowerBound..<best
    }
}

/// A literal phrase rule. `cancelIfFollowedBy` keeps common but benign uses of a
/// trigger word from being scored as mistakes.
struct PhrasePattern {
    let signal: Signal
    let keywords: [String]
    let weight: Int
    let rewrite: String?
    var cancelIfFollowedBy: [String] = []
    var cancelIfPrecededBy: [String] = []

    init(_ signal: Signal, weight: Int = 2, rewrite: String? = nil, cancelIfFollowedBy: [String] = [], cancelIfPrecededBy: [String] = [], _ keywords: [String]) {
        self.signal = signal
        self.keywords = keywords
        self.weight = weight
        self.rewrite = rewrite
        self.cancelIfFollowedBy = cancelIfFollowedBy
        self.cancelIfPrecededBy = cancelIfPrecededBy
    }
}

/// A stem-plus-ending rule.
///
/// Korean conjugates endlessly — 힘들었겠다 / 힘드셨겠네요 / 힘들지 / 힘들구나 are one
/// move, not four. Listing every surface form is hopeless, so these rules match
/// an emotion stem followed by an empathic ending a few characters later.
struct ProximityPattern {
    let signal: Signal
    let weight: Int
    let stems: [String]
    let followers: [String]
    let maxGap: Int
    let rewrite: String?

    init(_ signal: Signal, weight: Int = 3, maxGap: Int = 4, rewrite: String? = nil, stems: [String], followers: [String]) {
        self.signal = signal
        self.weight = weight
        self.stems = stems
        self.followers = followers
        self.maxGap = maxGap
        self.rewrite = rewrite
    }
}

enum PhraseRules {

    static let literal: [PhrasePattern] = helpful + harmful

    // MARK: - Proximity rules

    /// Words for what the other person is feeling. Paired with an empathic
    /// ending, naming one of these back is the strongest single comforting move.
    static let emotionStems: [String] = [
        "힘들", "힘드", "속상", "서운", "억울", "막막", "무섭", "무서", "외롭", "외로",
        "지치", "지쳤", "지칠", "답답", "허탈", "허무", "슬프", "슬펐", "슬퍼", "아프",
        "아팠", "아파", "버겁", "버거", "서럽", "서러", "지겹", "괴롭", "화나", "당황",
        "놀랐", "놀라", "겁나", "두렵", "두려", "그립", "고약", "끔찍", "벅차", "벅찼",
        "심란", "불안", "초조", "씁쓸", "먹먹", "착잡", "서글", "헛헛", "쓸쓸", "비참",
        "절망", "낙담", "상심", "허전", "황당", "참담", "곤란", "부담", "혼란", "길",
    ]

    /// Endings that turn a feeling word into an acknowledgement rather than a
    /// statement about yourself. "겠" covers 겠다/겠네/겠어/겠지/겠구나/겠네요 at once.
    static let empathicEndings: [String] = [
        "겠", "구나", "군요", "네요", "지", "을까", "었을", "았을", "잖", "세요", "셨", "만해", "만하",
    ]

    static let proximity: [ProximityPattern] = [
        ProximityPattern(.validation, weight: 3, maxGap: 4,
                         stems: emotionStems,
                         followers: empathicEndings),
        // "얼마나 …" is an intensifier that almost only shows up in acknowledgement.
        ProximityPattern(.validation, weight: 2, maxGap: 8,
                         stems: ["얼마나"],
                         followers: emotionStems + ["준비", "애썼", "노력"]),
        // Effort and endurance, acknowledged: "오래 걸렸겠다", "혼자 버텼겠네".
        ProximityPattern(.validation, weight: 2, maxGap: 6,
                         stems: ["오래", "혼자", "계속", "내내", "여태", "그동안", "여기까지"],
                         followers: ["겠", "구나", "군요", "네요", "었을", "았을"]),
        // Taking the blame off them: "네 탓 아니야", "나쁜 사람 되는 거 아니야".
        ProximityPattern(.validation, weight: 3, maxGap: 7,
                         stems: ["네잘못", "니잘못", "네탓", "니탓", "너때문", "나쁜사람",
                                 "이상한거", "유난", "잘못한거", "못된사람", "실수한거"],
                         followers: ["아니", "아냐", "안", "없"]),
        // "제일 …한 게 뭐야" — the most useful open question in the language.
        ProximityPattern(.curiosity, weight: 2, maxGap: 7,
                         stems: ["제일", "가장", "젤"],
                         followers: emotionStems + ["걱정", "마음", "신경", "어려", "무슨", "뭐"]),
        // Checking in, in any of its conjugations.
        ProximityPattern(.curiosity, weight: 2, maxGap: 6,
                         stems: ["요즘", "오늘", "지금", "밤엔", "밤에", "잠은", "몸은",
                                 "기분", "마음", "속은", "컨디션"],
                         followers: ["어때", "어떠", "어떻", "괜찮", "자", "들어", "지내"]),
    ]

    // MARK: - Helpful literals

    static let helpful: [PhrasePattern] = [
        PhrasePattern(.validation, weight: 3, [
            "그럴만해", "그럴만하", "그럴만도", "그럴수밖에", "그럴수있", "그럴수도있",
            "당연해", "당연하지", "당연한거", "당연히그렇", "그렇게느낄만", "느낄만해",
            "이해가돼", "이해돼", "이해가가", "충분히그럴", "그럴법",
            "네잘못아니", "니잘못아니", "너잘못아니", "잘못한거아니", "네탓아니", "니탓아니",
            "나쁜사람아니", "이상한거아니", "유난아니", "이유가있어야", "이유없이도",
            "급할거없", "천천히해도", "서두르지않아도",
            // "안 해도 돼 / 울어도 돼 / 안 치워도 돼" — permission, in one pattern.
            "도돼", "도되", "도괜찮", "도좋아", "도상관없",
        ]),
        // Reflecting their own framing back at them.
        PhrasePattern(.validation, weight: 2, [
            "그게제일", "그래서더", "그것때문에", "그부분이", "그말이", "그장면",
            "다른문제", "같이있을수있", "둘다맞", "둘다있을수", "그만큼",
            // Reflective endings. In Korean these are the sound of listening.
            "구나", "군요",
        ]),
        PhrasePattern(.curiosity, weight: 2, [
            "어떤게", "어떤부분", "어느부분", "무슨일", "어떤마음", "어떤생각", "어떤기분",
            "더얘기", "더말해", "더듣고", "얘기해줄", "말해줄래", "듣고싶", "말해도돼",
            "얘기해도돼", "제일힘든", "가장힘든", "뭐가제일", "뭐가가장", "제일마음",
            "제일걱정", "언제부터", "어떻게된", "어땠", "어떠셨", "뭐라고해", "뭐라해",
            "누구야", "언제야", "떠올라", "생각나", "기분이었", "심정", "무슨뜻",
            "뭐했", "어떻게지내",
        ]),
        PhrasePattern(.presence, weight: 3, [
            "옆에있", "곁에있", "같이있", "함께있", "여기있을", "기다릴게", "언제든",
            "내가갈게", "데리러", "같이가", "같이갈", "내가할게", "내가해줄", "도와줄게",
            "밥먹자", "밥사", "밥이라도", "커피", "술한잔", "한잔하", "산책", "같이먹",
            "얼굴보", "보러갈", "들를게", "안아", "손잡", "전화할게", "전화해", "연락할게",
            "연락해", "연락하고", "챙길게", "챙겨줄", "자다깨도", "늦게라도", "새벽에라도",
            "말안해도돼", "아무말안해도", "그냥있을게", "그냥들을게", "그냥옆에",
            "그냥같이", "평소처럼", "딴거하", "다른거하자", "같이보", "생각많이하고",
        ]),
        // Concrete timing turns a vague offer into a real one.
        PhrasePattern(.presence, weight: 1, [
            "내일", "오늘저녁", "오늘밤", "이따", "주말", "이번주", "모레", "다음주",
        ]),
        PhrasePattern(.ownUncertainty, weight: 2, [
            "무슨말을해야", "뭐라고해야", "뭐라해야", "위로가될지모르", "말이잘안나와",
            "어떤말도부족", "내가다알진", "내가다알지는", "다알수는없",
        ]),
    ]

    // MARK: - Harmful literals

    static let harmful: [PhrasePattern] = [
        // The lines the cases themselves warn about. Every quoted trap must be caught (see TrapTests).
        PhrasePattern(.minimizing, weight: 2, rewrite: "그 생각이 자꾸 드는구나",
                      cancelIfFollowedBy: ["말은안", "말안할", "말은하지", "라는말", "말안하"], [
            "최선을다했", "아무도안다쳤", "착한사람이", "실력좋잖", "잘하잖아",
        ]),
        PhrasePattern(.minimizing, weight: 2, rewrite: "지금은 다음 얘기 안 해도 돼",
                      cancelIfFollowedBy: ["말은안", "말안할", "말은하지", "라는말", "말안하"], [
            "다른길이있", "다른길도있", "더좋은사람만", "좋은사람만날", "좋은사람나타", "좋은경험이", "좋은경험했",
            "애들은다", "애들다그",
        ]),
        PhrasePattern(.minimizing, weight: 2, rewrite: "요즘은 어떤 순간이 제일 힘들어?", [
            "이제좀괜찮", "이제괜찮아졌", "이제괜찮지", "이제는괜찮",
        ]),
        PhrasePattern(.advising, weight: 2, rewrite: "지금 뭐가 제일 걱정돼?", [
            "한번더해봐", "다시해봐", "다시도전", "그만해도돼", "그만둬도돼",
            "쉬어야지", "좀쉬어", "푹쉬어", "운동해봐", "운동좀",
        ]),
        // Heavier than the helpful "연락해", which covers the same words.
        PhrasePattern(.advising, weight: 4, rewrite: "그동안 연락할까 말까 많이 고민했겠다", ["연락해봐", "연락해보"]),
        PhrasePattern(.minimizing, weight: 3,
                      rewrite: "지금은 안 괜찮은 게 당연해",
                      cancelIfFollowedBy: ["말은안", "말안할", "말은하지", "라는말", "말안하"],
                      [
                        "괜찮아질거", "괜찮아질꺼", "괜찮아질테", "다괜찮아", "좋아질거",
                        "잘될거", "나아질거", "괜찮을거",
                      ]),
        PhrasePattern(.minimizing, weight: 3, rewrite: "그만큼 힘들었다는 뜻이지", [
            "별거아니", "별일아니", "그정도면", "그렇게심각", "생각보다괜찮",
            "다들그래", "다그런거", "원래다", "누구나다", "흔한일", "대수롭",
        ]),
        PhrasePattern(.minimizing, weight: 2,
                      rewrite: "시간이 얼마나 걸리든 기다릴게",
                      [
                        "시간이약", "시간이해결", "시간지나면", "지나고나면", "나중엔웃",
                        "전화위복", "액땜", "더좋은일", "다음엔더좋", "새옹지마", "다지나가",
                      ]),
        PhrasePattern(.minimizing, weight: 2,
                      rewrite: "억지로 좋게 생각하지 않아도 돼",
                      [
                        "긍정적으로", "좋게생각", "밝게생각", "감사하게", "감사한걸",
                        "더나쁜상황", "더힘든사람", "그만해도다행", "그정도라다행",
                        "불행중다행",
                      ]),
        PhrasePattern(.minimizing, weight: 1,
                      rewrite: "힘내라는 말 대신 — 지금 제일 버거운 게 뭐야?",
                      [
                        "힘내", "기운내", "이겨내", "털고일어",
                      ]),
        PhrasePattern(.judging, weight: 3,
                      rewrite: "어떻게 하다 그렇게 됐어?",
                      [
                        "네잘못", "니잘못", "너때문", "네탓", "니탓", "자업자득",
                        "그러게", "내가뭐랬", "내가그랬", "그럴줄알았", "예상했",
                        "왜그렇게", "왜그러", "왜그랬", "왜안", "왜못", "왜하필",
                        "진작에", "미리좀", "애초에", "그러니까내가",
                      ]),
        PhrasePattern(.judging, weight: 3,
                      rewrite: "그렇게 느낄 만해",
                      [
                        "유난", "예민하", "오버하", "과민", "너무심각", "별걸다",
                        "이해가안", "납득이안", "정신차려", "마음먹기", "마음먹으면",
                        "의지가", "약해빠", "나약", "생각이많",
                      ]),
        PhrasePattern(.advising, weight: 2,
                      rewrite: "그냥 들어주면 될까, 아니면 같이 방법 생각해볼까?",
                      [
                        "해야해", "해야지", "해야돼", "해야된다", "해야한다", "해야될",
                        "하는게좋", "하는게나", "하면돼", "하면되잖", "이렇게해봐",
                        "방법은", "차라리", "다시시작", "새로시작", "해보는게",
                      ]),
        PhrasePattern(.advising, weight: 2, rewrite: "지금 뭐가 제일 걱정돼?", [
            "운동이라도", "여행이라도", "취미라도", "바쁘게지내", "다른일에집중",
            "생각을돌려", "다른거하면", "빨리잊", "빨리털", "술이라도마시",
        ]),
        PhrasePattern(.hijacking, weight: 3, rewrite: "네 얘기 더 해줘", [
            "나도예전에", "나도그랬", "나도한번", "나같은경우", "나같으면", "내경우엔",
            "내가예전에", "내친구도", "우리회사도", "우리집도", "저도예전에",
            "제친구도", "저같은경우", "우리애도", "내동생도",
        ]),
        PhrasePattern(.shuttingDown, weight: 3,
                      rewrite: "울어도 돼. 실컷 울어.",
                      [
                        "울지마", "그만울", "눈물닦", "그만해", "그만하자", "그만좀",
                        "생각하지마", "신경쓰지마", "잊어버려", "털어버려", "잊어야",
                        "이제그만", "언제까지그", "약한소리",
                      ]),
    ]
}

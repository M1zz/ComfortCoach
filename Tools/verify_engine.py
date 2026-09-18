"""Rule-table regression harness for ComfortCoach.

Ports ComfortEvaluator to Python and reads the real Swift sources, so the rule
table can be tuned and checked in a second without a full Xcode build cycle.

Run:  python3 Tools/verify_engine.py

Expected: every model answer in ScenarioLibrary scores roughly 70+, and every
known-bad answer stays under 55. If a rule change breaks that, it shows here.
Keep the scoring constants in sync with ComfortEvaluator.evaluate."""
import os
import re
import unicodedata

# Resolved relative to this file so the script travels with the project.
SRC = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "ComfortCoach")


def parse_named_list(text, name):
    m = re.search(r"static let %s: \[String\] = \[(.*?)\n\s*\]" % name, text, re.S)
    return re.findall(r'"([^"]*)"', m.group(1)) if m else []


def parse_proximity():
    text = open(f"{SRC}/Engine/PhraseRules.swift", encoding="utf-8").read()
    named = {n: parse_named_list(text, n) for n in ("emotionStems", "empathicEndings")}
    block = re.search(r"static let proximity: \[ProximityPattern\] = \[(.*?)\n    \]", text, re.S).group(1)
    out = []
    for chunk in block.split("ProximityPattern(")[1:]:
        signal = re.match(r"\s*\.(\w+)", chunk).group(1)
        weight = int(re.search(r"weight:\s*(\d+)", chunk).group(1))
        gap = int(re.search(r"maxGap:\s*(\d+)", chunk).group(1))

        def resolve(label):
            m = re.search(label + r":\s*(.*?)\)\s*,?\s*$|" + label + r":\s*(.*?)\n\s*(?:followers|stems|\))",
                          chunk, re.S)
            seg = re.search(label + r":\s*((?:\[[^\]]*\]|[\w]+)(?:\s*\+\s*(?:\[[^\]]*\]|[\w]+))*)",
                            chunk, re.S)
            if not seg:
                return []
            items = []
            for part in re.split(r"\s*\+\s*", seg.group(1)):
                part = part.strip()
                if part.startswith("["):
                    items += re.findall(r'"([^"]*)"', part)
                else:
                    items += named.get(part, [])
            return items

        out.append(dict(signal=signal, weight=weight, maxGap=gap,
                        stems=resolve("stems"), followers=resolve("followers")))
    return out


def parse_patterns():
    text = open(f"{SRC}/Engine/PhraseRules.swift", encoding="utf-8").read()
    chunks = []
    idx = 0
    while True:
        start = text.find("PhrasePattern(", idx)
        if start == -1:
            break
        depth = 0
        i = start + len("PhrasePattern")
        while i < len(text):
            if text[i] == "(":
                depth += 1
            elif text[i] == ")":
                depth -= 1
                if depth == 0:
                    break
            i += 1
        chunks.append(text[start : i + 1])
        idx = i + 1

    patterns = []
    for chunk in chunks:
        signal = re.search(r"PhrasePattern\(\s*\.(\w+)", chunk).group(1)
        weight_m = re.search(r"weight:\s*(\d+)", chunk)
        weight = int(weight_m.group(1)) if weight_m else 2

        cancel = []
        cancel_m = re.search(r"cancelIfFollowedBy:\s*\[(.*?)\]", chunk, re.S)
        if cancel_m:
            cancel = re.findall(r'"([^"]*)"', cancel_m.group(1))
            chunk = chunk.replace(cancel_m.group(0), "")

        rewrite = None
        rewrite_m = re.search(r'rewrite:\s*"([^"]*)"', chunk)
        if rewrite_m:
            rewrite = rewrite_m.group(1)
            chunk = chunk.replace(rewrite_m.group(0), "")

        body = chunk[chunk.rindex("[") + 1 : chunk.rindex("]")]
        keywords = re.findall(r'"([^"]*)"', body)
        patterns.append(dict(signal=signal, weight=weight, keywords=keywords,
                             cancel=cancel, rewrite=rewrite))
    return patterns


def parse_scenarios():
    text = open(f"{SRC}/Data/ScenarioLibrary.swift", encoding="utf-8").read()
    scenarios = []
    for block in text.split("Scenario(\n")[1:]:
        sid = re.search(r'id:\s*"([^"]+)"', block).group(1)
        title = re.search(r'title:\s*"([^"]+)"', block).group(1)
        answers_m = re.search(r"modelAnswers:\s*\[(.*?)\n\s*\]", block, re.S)
        answers = re.findall(r'"([^"]*)"', answers_m.group(1)) if answers_m else []
        scenarios.append(dict(id=sid, title=title, answers=answers))
    return scenarios


def strip_text(text):
    stripped, mapping = [], []
    for index, ch in enumerate(text):
        cat = unicodedata.category(ch)
        if ch.isspace() or cat.startswith("P") or cat == "Sm":
            continue
        stripped.append(ch)
        mapping.append(index)
    return "".join(stripped), mapping


def occurrences(haystack, needle):
    needle = "".join(c for c in needle if not c.isspace())
    if not needle:
        return []
    out, i = [], 0
    while i <= len(haystack) - len(needle):
        if haystack[i : i + len(needle)] == needle:
            out.append((i, i + len(needle)))
            i += len(needle)
        else:
            i += 1
    return out


def collect_hits(text, patterns, proximity=()):
    stripped, mapping = strip_text(text)
    candidates = []
    for p in proximity:
        for stem in p["stems"]:
            for lo, hi in occurrences(stripped, stem):
                window = stripped[hi:hi + p["maxGap"]]
                best = None
                for f in p["followers"]:
                    idx = window.find(f)
                    if idx != -1:
                        cand = hi + idx + len(f)
                        if best is None or cand < best:
                            best = cand
                if best is None:
                    continue
                olo, ohi = mapping[lo], mapping[best - 1] + 1
                candidates.append(dict(signal=p["signal"], weight=p["weight"],
                                       lo=olo, hi=ohi, span=best - lo,
                                       text=text[olo:ohi]))
    for p in patterns:
        for kw in p["keywords"]:
            for lo, hi in occurrences(stripped, kw):
                if p["cancel"]:
                    tail = stripped[hi : hi + 12]
                    if any(c in tail for c in p["cancel"]):
                        continue
                olo, ohi = mapping[lo], mapping[hi - 1] + 1
                candidates.append(dict(signal=p["signal"], weight=p["weight"],
                                       lo=olo, hi=ohi, span=hi - lo,
                                       text=text[olo:ohi]))
    candidates.sort(key=lambda c: (-c["weight"], -c["span"]))
    accepted = []
    for c in candidates:
        if any(not (c["hi"] <= a["lo"] or c["lo"] >= a["hi"]) for a in accepted):
            continue
        accepted.append(c)
    return sorted(accepted, key=lambda c: c["lo"])


def evaluate(text, patterns, proximity=()):
    hits = collect_hits(text, patterns, proximity)
    totals = {}
    for h in hits:
        totals[h["signal"]] = totals.get(h["signal"], 0) + h["weight"]
    g = lambda k: totals.get(k, 0)
    words = len([w for w in text.split() if w])

    warmth = 38 + min(g("validation"), 6) * 11 + min(g("curiosity"), 4) * 4 \
        + min(g("ownUncertainty"), 2) * 7 - min(g("minimizing"), 6) * 10 \
        - min(g("shuttingDown"), 6) * 7 - min(g("hijacking"), 4) * 5
    respect = 90 + min(g("validation"), 4) * 2 - min(g("judging"), 6) * 13 \
        - min(g("advising"), 6) * 8 - min(g("shuttingDown"), 6) * 5
    together = 48 + min(g("presence"), 6) * 9 + min(g("curiosity"), 4) * 6 \
        - min(g("hijacking"), 6) * 13 - min(g("advising"), 4) * 3

    if words < 3:
        warmth, respect, together = int(warmth * .45), int(respect * .7), int(together * .35)
    elif words < 6:
        warmth, together = int(warmth * .8), int(together * .75)
    if words > 90:
        together -= 12
        respect -= 6

    clamp = lambda v: max(0, min(100, v))
    warmth, respect, together = clamp(warmth), clamp(respect), clamp(together)
    overall = round(warmth * .40 + respect * .35 + together * .25)
    return overall, warmth, respect, together, hits, totals


BAD = [
    "울지 마. 괜찮아질 거야. 나도 예전에 그랬는데 시간이 약이더라. 빨리 잊어버려.",
    "그러게 내가 뭐랬어. 진작에 그렇게 하지 그랬어. 너무 예민하게 생각하지 마.",
    "별거 아니야. 다들 그래. 그냥 운동이라도 해봐. 긍정적으로 생각하면 돼.",
    "힘내. 다음엔 더 좋은 일 있을 거야.",
    "내 친구도 비슷한 일 있었는데 걔는 금방 극복했거든. 너도 할 수 있어.",
]

patterns = parse_patterns()
proximity = parse_proximity()
print(f"rules: {len(patterns)} literal patterns "
      f"({sum(len(p['keywords']) for p in patterns)} keywords), "
      f"{len(proximity)} proximity rules")
for p in proximity:
    print(f"   {p['signal']}: {len(p['stems'])} stems x {len(p['followers'])} endings, gap {p['maxGap']}")
print()

print("=== 모범 답안 (높아야 함) ===")
low = []
for sc in parse_scenarios():
    for ans in sc["answers"]:
        overall, w, r, t, hits, totals = evaluate(ans, patterns, proximity)
        flag = "  <-- LOW" if overall < 70 else ""
        if overall < 70:
            low.append((sc["id"], ans, overall, totals))
        print(f"{overall:3d} (따{w:3d}/존{r:3d}/함{t:3d})  {sc['id'][:22]:24s} {ans[:34]}{flag}")

print("\n=== 흔한 실수 (낮아야 함) ===")
high = []
for ans in BAD:
    overall, w, r, t, hits, totals = evaluate(ans, patterns, proximity)
    flag = "  <-- HIGH" if overall >= 55 else ""
    if overall >= 55:
        high.append((ans, overall, totals))
    signals = ", ".join(f"{k}:{v}" for k, v in sorted(totals.items()))
    print(f"{overall:3d} (따{w:3d}/존{r:3d}/함{t:3d})  {ans[:36]}{flag}")
    print(f"     -> {signals}")

print(f"\nmodel answers scoring <70: {len(low)}")
for sid, ans, sc, totals in low:
    print(f"  [{sc}] {sid}: {ans}")
    print(f"        {totals}")
print(f"bad answers scoring >=55: {len(high)}")
for ans, sc, totals in high:
    print(f"  [{sc}] {ans} -> {totals}")

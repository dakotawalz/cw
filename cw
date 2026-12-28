import random

# Your required list (at least 3 will be used)
REQUIRED_WORDS = {
    "KARA", "DAK", "LOVE", "NOME", "BRIDE", "GROOM", "BEER",
    "WALZ", "FARGO", "INDI", "DRESS", "TUX", "KNOT", "APRIL",
    "LASIK", "EYE", "EYES"
}

# Wedding, love, and clean filler words (3, 4, and 5 letters)
WEDDING_WORDS = {
    # 5-letter
    "AISLE", "ALTAR", "BELLS", "BLISS", "BOUQUET", "BRIDE", "CAKE", "CHARM",
    "CLOSE", "CUPID", "DANCE", "DATED", "DATES", "DEVOT", "DRESS", "ELOPE",
    "FLIRT", "GIFTS", "GLOWS", "GROOM", "HEART", "HONEY", "JEWEL", "LOVED",
    "LOVER", "LOVES", "MARRY", "MATES", "MUSIC", "OATHS", "PARTY", "PEARL",
    "RINGS", "ROBES", "ROSES", "SMILE", "SPARK", "SUITE", "SWEET", "TOAST",
    "UNITY", "USHER", "VOWED", "WHITE", "WINES", "YOUTH",
    # 4-letter
    "ARCH", "BAND", "BELL", "BOND", "CAKE", "CARD", "CHAT", "COUP", "DATE",
    "DEAR", "DOVE", "DUET", "EYES", "FETE", "GIFT", "GLOW", "GOWN", "HAND",
    "HOLD", "HUGS", "ISLE", "KISS", "KNOT", "LACE", "LIFE", "LIKE", "LOVE",
    "MATE", "NAME", "NOTE", "OATH", "PAIR", "PLAN", "RING", "ROBE", "ROOM",
    "ROSE", "SEAT", "SIGN", "SONG", "SOUL", "SUIT", "TIED", "TIES", "TUNE",
    "VEIL", "VOWS", "WEDS", "WIFE", "WINE", "WISH", "YEAR",
    # 3-letter
    "AIR", "ALL", "AND", "ARE", "ART", "AWE", "BAR", "BED", "BID", "BOW",
    "BOY", "BUD", "CAB", "CAR", "CUP", "DAY", "DEW", "DOT", "DUO", "EAR",
    "EAT", "ERA", "EVE", "EYE", "FAN", "FIT", "FUN", "GEM", "GET", "GUY",
    "HER", "HIM", "HUG", "ICE", "INK", "JAM", "JOY", "KEY", "KID", "KIN",
    "LAP", "LAW", "LET", "LID", "LIP", "LOT", "MAN", "MAP", "MAT", "MAY",
    "MEN", "MET", "MIX", "NAP", "NET", "NEW", "NOD", "NOT", "NOW", "OAK",
    "OAR", "OAT", "OLD", "ONE", "OUR", "OUT", "OWN", "PAD", "PAL", "PAN",
    "PAR", "PAT", "PAY", "PEN", "PET", "PIE", "PIN", "PIT", "POD", "POP",
    "POT", "PRO", "RAG", "RAN", "RAP", "RAT", "RAW", "RAY", "RED", "RIB",
    "RID", "RIG", "RIM", "RIP", "ROD", "ROT", "ROW", "RUB", "RUG", "RUN",
    "SAD", "SAT", "SAW", "SAY", "SEA", "SEE", "SET", "SEW", "SHE", "SHY",
    "SIN", "SIP", "SIR", "SIT", "SIX", "SKY", "SLY", "SOB", "SOD", "SON",
    "SOW", "SOY", "SPA", "SPY", "SUB", "SUM", "SUN", "TAB", "TAG", "TAN",
    "TAP", "TAR", "TAX", "TEA", "TEN", "THE", "TIE", "TIN", "TIP", "TOE",
    "TON", "TOO", "TOP", "TOW", "TOY", "TRY", "TUB", "TUG", "TWO", "USE",
    "VAN", "VAT", "VET", "VOW", "WAG", "WAR", "WAS", "WAX", "WAY", "WEB",
    "WED", "WET", "WHO", "WHY", "WIG", "WIN", "WIT", "WOE", "WON", "WOO",
    "WOW", "YAK", "YAM", "YAP", "YAW", "YEA", "YES", "YET", "YEW", "YIN",
    "YIP", "YOU", "ZAP", "ZEN", "ZIP", "ZOO"
}

ALL_WORDS = {w for w in (REQUIRED_WORDS | WEDDING_WORDS) if 3 <= len(w) <= 5}
BY_LEN = {L: [w for w in ALL_WORDS if len(w) == L] for L in (3, 4, 5)}

# Classic symmetric 5x5 pattern with EXACTLY 4 black squares ('#')
TEMPLATE = [
    ". . . . #",
    ". . . . .",
    ". . # # .",
    ". . . . .",
    "# . . . .",
]
# Wait: that splits a 2-letter across stub; use clean corner symmetry instead:
CLEAN_TEMPLATE = [
    "# . . . .",
    ". . . . .",
    ". . . . .",
    ". . . . .",
    ". . . . #",
]

def extract_slots(template):
    grid = [row.split() for row in template]
    slots = []
    # Across slots
    for r in range(5):
        c = 0
        while c < 5:
            if grid[r][c] == '#':
                c += 1
                continue
            start = c
            while c < 5 and grid[r][c] != '#':
                c += 1
            if c - start >= 3:
                slots.append(('A', [(r, i) for i in range(start, c)]))
    # Down slots
    for c in range(5):
        r = 0
        while r < 5:
            if grid[r][c] == '#':
                r += 1
                continue
            start = r
            while r < 5 and grid[r][c] != '#':
                r += 1
            if r - start >= 3:
                slots.append(('D', [(i, c) for i in range(start, r)]))
    return slots

def solve(template, min_required=3):
    slots = extract_slots(template)
    # Shuffle word lists so each run can find a different puzzle
    for L in BY_LEN:
        random.shuffle(BY_LEN[L])

    board = {}
    used = set()

    def matches(word, coords):
        for ch, pos in zip(word, coords):
            if pos in board and board[pos] != ch:
                return False
        return True

    def backtrack(idx, req_count):
        if idx == len(slots):
            return req_count >= min_required

        # Heuristic: fail fast if remaining slots can't hit min_required
        if req_count + (len(slots) - idx) < min_required:
            return False

        _, coords = slots[idx]
        length = len(coords)
        for word in BY_LEN[length]:
            if word in used or not matches(word, coords):
                continue
            added = []
            for ch, pos in zip(word, coords):
                if pos not in board:
                    board[pos] = ch
                    added.append(pos)
            used.add(word)
            is_req = 1 if word in REQUIRED_WORDS else 0
            if backtrack(idx + 1, req_count + is_req):
                return True
            used.remove(word)
            for pos in added:
                del board[pos]
        return False

    # Use a 4-black-square template with 2 opposite-corner blocks and 2 inner blocks
    if backtrack(0, 0):
        grid = [row.split() for row in template]
        for r in range(5):
            for c in range(5):
                if grid[r][c] != '#':
                    grid[r][c] = board[(r, c)]
        return grid, list(used)
    return None, None

# Two valid 4-black-square symmetric layouts to try
TEMPLATES = [
    [
        ". . . . #",
        ". . . . #",
        ". . . . .",
        "# . . . .",
        "# . . . .",
    ],
    [
        "# . . . .",
        "# . . . .",
        ". . . . .",
        ". . . . #",
        ". . . . #",
    ],
]

for t in TEMPLATES:
    grid, words = solve(t, min_required=3)
    if grid:
        print("=== VALID 5x5 MINI CROSSWORD ===")
        for row in grid:
            print(" ".join(row))
        req_used = sorted(w for w in words if w in REQUIRED_WORDS)
        print(f"\nWords from your list ({len(req_used)}): {', '.join(req_used)}")
        print(f"All words used: {', '.join(sorted(words))}")
        break
else:
    print("No solution found with this dictionary—try adding a few more 3- and 4-letter wedding words.")

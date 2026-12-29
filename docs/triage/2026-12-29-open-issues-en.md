---
issue: https://github.com/everettjf/PocketNT/issues/431
state: open
issues_open: 140
issues_closed: 154
date: 2026-12-29
---

# PocketNT open-issue digest — as of 2026-12-29

**Scope.** Every issue with `state=open` in `everettjf/PocketNT`, read through the GitHub API on 2026-12-29 (UTC): **140 open**, 154 closed. Issue numbers below are plain numbers, so no one gets pinged. Counts are a snapshot and will drift as issues are opened and closed.

## 1. Label distribution (an issue can carry several labels)

| label | issues |
| --- | --- |
| `device` | 79 |
| `needs info` | 58 |
| `program` | 29 |
| `graphics` | 20 |
| `ended by Android` | 10 |
| `setup` | 8 |
| `game` | 8 |
| `bug` | 8 |
| `help wanted` | 7 |
| `enhancement` | 6 |
| `desktop` | 3 |
| `input` | 2 |
| `language` | 1 |
| (no label at all) | 17 |

38 of the 140 have an empty or meaningless title (just `[Device]`, a phone model, `error`, `bug`, `67`).

## 2. Theme table (exclusive, sums to 140)

| theme | count | representative issues |
| --- | --- | --- |
| Missing the basics (no model, no version, no log, no repro) | 62 | 430, 429, 428, 413, 407, 403, 353, 347, 297, 1 |
| A program will not install or run | 25 | 416, 414, 302, 288, 209, 195, 152, 157, 342, 367 |
| GPU support and rendering | 12 | 405, 404, 382, 300, 294, 277, 245, 238, 148, 146 |
| Feature requests | 9 | 406, 379, 282, 247, 132, 131, 130, 124, 91 |
| Session killed by Android / phone reboots | 6 | 409, 390, 300, 99, 94, 79 |
| Games | 6 | 310, 250, 243, 229, 202, 158 |
| Boot and desktop start-up | 5 | 398, 330, 287, 103, 6 |
| 32-bit, .NET and JVM runtimes | 5 | 427, 392, 381, 258, 235 |
| Desktop UI, theme and layout details | 5 | 417, 408, 183, 176, 126 |
| Network and account sign-in | 3 | 307, 246, 230 |
| Input and pointer | 2 | 400, 129 |

## 3. Observations

1. **Device reports dominate and most are empty.** 79 of 140 carry `device`, but 62 issues overall contain no actionable detail. The tracker is being used as a first-contact form, not as a bug tracker.
2. **GPU is the technical centre of gravity.** 20 issues carry `graphics` and 15 carry both `device` and `graphics`; the failures are per-driver (Adreno 619, Mali-G610, Mali-G76, Maleoon 910), which matches the architecture: `pntgpu` already falls back to WARP when a driver does not fit, so the open question per device is *why* the probe failed, not whether a fallback exists.
3. **Office and installer failures repeat.** MSI-based Office (Error 1410), MetaTrader (0xDEADC0DE), and "no exe opens" point at the installer/WOW64 path rather than at individual programs.
4. **The Android-side kill is a distinct failure mode.** 10 issues carry `ended by Android`; this is memory pressure and process limits, not a Windows bug.
5. **17 issues have no label at all**, so any label-based query already under-reports.

## 4. Suggestions (cheap, in order)

1. Turn on an issue form with required fields: phone model, SoC, GPU, Android version, PocketNT version, Windows build, steps, and the in-app report bundle; then ask the 62 "missing basics" issues for exactly those fields with one canned reply.
2. Add a `gpu-probe` label plus a request for `pntgpu --probe` output on 405, 404, 382, 294, 146, 238, 148.
3. Group MSI/installer failures (414, 302, 280, 288, 195, 152) into one tracking issue with sub-issues.
4. Fold 132, 131, 130 into `docs/roadmap.md` and close them as "tracked there".
5. Write one "Android killed the session" page covering memory, `phantom process killer`, and the log to attach.

*Full prose lives in the live issue (#431); this file is the repo-side archive of the same counts.*

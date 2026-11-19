# Playxera — Official Scoring Rules Specification (32 Sports)

Status: WORK IN PROGRESS — NOT APPROVED FOR IMPLEMENTATION
Research baseline: 17 November 2026

## Purpose

Define versioned, source-backed scoring profiles for all 32 sports registered in Playxera. A sport must not be marked verified merely because its database scoringType is POINTS or matchFormat is STANDARD.

Each profile must record:
- Governing body and official rulebook URL
- Rulebook edition / effective date
- Discipline and competition format
- Scoring events and values
- Match periods, sets, innings, rounds or attempts
- Tie-break and result determination
- Penalties, deductions, disqualifications and corrections
- Whether the rules are universal or event-specific

No scoring implementation may use an unverified profile as an official ruleset.

## Global implementation principles

1. Keep match scoring separate from tournament standings points.
2. Store raw scoring events and derive totals from accepted events.
3. Preserve the source rulebook edition used by each match.
4. Never silently assume one format for a sport with multiple disciplines.
5. Organizer-configured formats must be labelled as local/event rules, not governing-body rules.
6. A tie-break must be applied only when the selected competition regulations require it.
7. Record penalties, deductions, disqualifications and overturned decisions as auditable events.
8. Do not treat time, distance, judge scores, goals, frames and rally points as interchangeable numeric scores.

## Sport profiles

| # | Sport | Scoring model / rule areas to specify | Official source | Status |
|---:|---|---|---|---|
| 1 | Archery | Target-ring values, arrows/end totals, ranking rounds, set-system matches and tie-breaks; discipline and target face matter. | https://www.worldarchery.sport/ and https://extranet.worldarchery.sport/documents/index.php/Rules/Rule_Book_versions/2026-08-15/EN/EN-Book_2_-_2026-08-15_Version.pdf | PARTIALLY VERIFIED |
| 2 | Athletics | Track: time/placing; field: distance/height; combined events: event points tables. Wind, fouls, attempts and ties are event-specific. | https://worldathletics.org/about-iaaf/documents/book-of-rules | SOURCE FOUND; FORMAT MATRIX PENDING |
| 3 | Badminton | Rally scoring, games and match format; singles/doubles; deciding-game and competition-specific variations. | https://bwfbadminton.com/ | RULEBOOK EDITION / CURRENT SCORING TO CONFIRM |
| 4 | Basketball | Field goals, three-point goals and free throws; periods, overtime, team fouls and competition format. | https://www.fiba.basketball/documents | SOURCE / FORMAT VERIFICATION PENDING |
| 5 | Boxing | Round-by-round judge scoring, knockdowns, fouls, deductions, count/stoppage and decision types. Amateur and professional rules differ. | https://worldboxing.org/ | RULESET / EDITION PENDING |
| 6 | Chess | Win, draw and loss; game result, clock/forfeit, match points and tournament tie-breaks must remain separate. Classical, rapid and blitz formats differ. | https://handbook.fide.com/chapter/E012023 | SOURCE FOUND; TOURNAMENT FORMATS PENDING |
| 7 | Cricket | Runs, wickets, legal balls, overs, extras, innings, target, DLS and result methods. Test, ODI, T20 and local formats must be distinct. | https://www.icc-cricket.com/about/cricket/rules-and-regulations/playing-conditions | T20I SOURCE FOUND; OTHER FORMATS PENDING |
| 8 | Cycling | Discipline-specific time, placing, points, laps, sprints, penalties and classification. Road, track, BMX and mountain bike are not one scoring model. | https://www.uci.org/regulations/ | DISCIPLINE MATRIX PENDING |
| 9 | Esports | Publisher/game-specific score, rounds, maps, objectives, kills, placements, match series and tournament tie-breaks. No universal esports scoring formula. | Official publisher and event rulebook required for each selected game. | EVENT/GAME PROFILE REQUIRED |
| 10 | Fitness | Workout-specific reps, time, load, distance, rounds, points and penalties. CrossFit-style event scoring cannot be assumed for every fitness competition. | https://games.crossfit.com/ | EVENT PROFILE REQUIRED |
| 11 | Football | Goals, own goals, penalties, cards, match periods, extra time and penalty shoot-outs. | https://www.theifab.com/laws/latest/ | LAW 10 SOURCE FOUND; COMPETITION RULES PENDING |
| 12 | Golf | Stroke play, match play, holes, strokes, handicap and playoff rules. Formats such as Stableford and team play need separate profiles. | https://www.randa.org/ and https://www.usga.org/ | FORMAT MATRIX PENDING |
| 13 | Gymnastics | Apparatus-specific difficulty, execution, neutral deductions and final score; artistic, rhythmic, trampoline and other disciplines differ. | https://www.worldgymnastics.sport/site/rules/ | MAG 2025–2028 SOURCE FOUND; OTHER DISCIPLINES PENDING |
| 14 | Handball | Goals, playing time, suspensions, extra time and 7-metre throws. Indoor and beach handball require separate profiles. | https://www.ihf.info/regulations-documents/ | INDOOR SOURCE FOUND; BEACH PENDING |
| 15 | Hockey | Goals, match periods, penalty corners, cards, shoot-outs and competition result rules. Field, indoor and other variants must be distinguished. | https://www.fih.hockey/ | RULEBOOK / FORMAT PENDING |
| 16 | Kabaddi | Raid points, tackle points, bonus, all-out, revival, technical points and match/league tie-breaks. Standard, circle and other variants differ. | https://www.kabaddi.org/ | OFFICIAL RULEBOOK VERIFICATION PENDING |
| 17 | Kho-Kho | Defender outs and applicable points, turns/innings, chase time, penalties and tie-break/minimum-chase rules. Competition edition matters. | https://khokhofederation.in/rules-regulations/ | OFFICIAL RULEBOOK LOCATED; EDITION DETAILS PENDING |
| 18 | MMA | Round-by-round judge scoring, 10-point-must, fouls/deductions, submission, knockout and decision. Amateur and professional rules differ. | https://immaf.org/ | IMMAF 10-POINT-MUST SOURCE FOUND; OTHER SANCTIONING BODIES PENDING |
| 19 | Multi-Sport | Event-combination profile: each constituent discipline has its own result unit; aggregation and tie-breaks come from that event's regulations. | Official organizer / governing body rulebook required per event. | EVENT PROFILE REQUIRED |
| 20 | Padel | Points, games, sets, tie-breaks and match format; alternative scoring systems only when competition regulations permit them. | https://www.padelfip.com/documents/ | 2025 FIP RULES SOURCE FOUND |
| 21 | Pickleball | Rally/side-out scoring, server/side, game target, win-by margin and match format; tournament rules determine format. | https://usapickleball.org/rules/ | 2026 USA RULEBOOK SOURCE FOUND; FORMAT DETAILS PENDING |
| 22 | Rugby | Scoring events and values, match clock, cards, extra time and competition result rules. Union, sevens and league must be separate profiles. | https://passport.world.rugby/laws-of-the-game/ | RUGBY UNION SCORING SOURCE FOUND; VARIANTS PENDING |
| 23 | Shooting | Target scoring zones, decimal/integer scoring, series, qualification, finals, inner tens and tie-breaks; event/rifle/pistol/shotgun rules differ. | https://www.issf-sports.org/ | OFFICIAL RULEBOOK / EVENT MATRIX PENDING |
| 24 | Skating | Discipline-specific time, placement, judged technical/artistic scores, penalties and race formats. Speed, artistic, skateboarding and other disciplines differ. | https://www.worldskate.org/about/documents.html | DISCIPLINE MATRIX PENDING |
| 25 | Snooker | Red and colour ball values, break totals, foul points, frame result and match frames. | https://www.worldsnooker.com/ | OFFICIAL RULEBOOK VERIFICATION PENDING |
| 26 | Squash | Rally points, game target, win-by margin, games per match and tie-break rules. | https://www.worldsquash.org/ | OFFICIAL RULEBOOK VERIFICATION PENDING |
| 27 | Swimming | Event time, lane/heat/final ranking, relay splits, disqualification and record handling. Pool and open-water formats differ. | https://www.worldaquatics.com/swimming/rules | SOURCE FOUND; EVENT MATRIX PENDING |
| 28 | Table Tennis | Rally points, games, match format, service changes, deuce and deciding-game rules; singles/doubles/team formats differ. | https://www.ittf.com/ | OFFICIAL HANDBOOK EDITION PENDING |
| 29 | Tennis | Point-game-set-match structure, advantage/no-ad, tie-break, match tie-break and event-specific best-of format. | https://www.world.tennis/en/about-us/governance/rules-and-regulations/?type=rules | 2026 RULES SOURCE FOUND; FORMAT MATRIX PENDING |
| 30 | Volleyball | Rally points, set targets, two-point margin, deciding set, rotations, sanctions and match result. Indoor, beach and other variants differ. | https://www.fivb.com/volleyball/the-game/official-volleyball-rules/ | 2025–2028 INDOOR RULES SOURCE FOUND; OTHER VARIANTS PENDING |
| 31 | Wrestling | Technical actions, exposure, takedowns, step-outs, cautions, passivity, technical superiority and period/result rules. Freestyle, Greco-Roman and other styles differ. | https://uww.org/ | OFFICIAL RULEBOOK / STYLE MATRIX PENDING |
| 32 | Yoga | Competition-specific judging rubric, asana/sequence criteria, deductions and tie-breaks. No single universal competition scoring system may be assumed. | Official event/federation rulebook required for the selected competition. | EVENT PROFILE REQUIRED |

## Verified source notes

- World Archery 2026 rulebook Book 2 includes target scoring values.
- World Athletics publishes its 2026 Competition and Technical Rules.
- ICC publishes separate Test, ODI and T20I playing conditions.
- FIDE Laws of Chess effective 1 January 2023 are available in the FIDE Handbook.
- IFAB Law 10 determines match outcome, extra time and penalty shoot-outs.
- FIG MAG Code of Points 2025–2028 defines D-score, E-score and final score.
- IHF Indoor Handball rules define playing time and overtime.
- IMMAF material describes the 10-point-must system for IMMAF-sanctioned bouts.
- FIP Rules of Padel 2025 include game scoring and alternative scoring methods.
- FIVB Official Volleyball Rules 2025–2028 define rally points and set targets.
- World Rugby Law 8 defines Rugby Union scoring values.
- World Aquatics publishes swimming rules and competition documents.

## Blocking items before Gap 1 can be marked DONE

1. Confirm the exact current official rulebook edition for every sport.
2. Complete the missing governing-body source links and rule references.
3. Define supported disciplines/formats for Athletics, Cycling, Gymnastics, Hockey, Kabaddi, Rugby, Shooting, Skating, Swimming, Wrestling and all other multi-format sports.
4. Obtain event/game-specific rule profiles for Esports, Fitness, Multi-Sport and Yoga.
5. Document scoring events, penalties, tie-breaks and result calculation for each selected profile.
6. Independently review the completed 32-profile specification for source accuracy and completeness.

## Completion gate

Gap 1 is DONE only when all 32 sport profiles have:
- A valid official governing-body or event-rulebook source;
- A specific edition/effective date;
- A complete scoring model and result/tie-break rules for the selected format;
- Explicitly documented format variants and unresolved exclusions;
- A review record confirming the profile is ready for implementation.

Until every completion-gate item passes, this document remains WORK IN PROGRESS and Gap 2 must not start.

## 1. Archery — Scoring Profile

**Profile scope:** Outdoor target: Recurve, Compound and Barebow.  
**Scoring model:** Arrow values 1–10; miss 0; arrow/end totals; recurve set points; compound cumulative totals; countback and shoot-offs; judge corrections and penalties.  
**Official source:** https://www.worldarchery.sport/  
**Edition / effective date:** Book 2 and Book 3, 2026-08-15; independent review pending.  

**Required implementation records:** Store raw scoring events, event sequence, actor/player, period/set/round/attempt, score value or result unit, penalties, corrections, adjudication and source rulebook version. Derive match totals and rankings from accepted events; do not store only a mutable aggregate score.

**Tie-break and result verification:** Must be checked against the selected official rulebook and competition regulations before implementation. No unverified tie-break may be assumed.

**Format variants / exclusions:** Only the scope stated above is covered. Other disciplines and organizer-specific formats require separately identified profiles and rule sources.

**Review record:** NOT YET INDEPENDENTLY REVIEWED — NOT APPROVED FOR IMPLEMENTATION.

## 2. Athletics — Scoring Profile

**Profile scope:** Track, road running, jumps, throws and combined events.  
**Scoring model:** Track/road: time and placing. Field: distance or height, attempts and fouls. Combined events: official points tables. Wind and tie rules are event-specific.  
**Official source:** https://worldathletics.org/about-iaaf/documents/book-of-rules  
**Edition / effective date:** 2026 rules edition and each event's technical rules require verification.  

**Required implementation records:** Store raw scoring events, event sequence, actor/player, period/set/round/attempt, score value or result unit, penalties, corrections, adjudication and source rulebook version. Derive match totals and rankings from accepted events; do not store only a mutable aggregate score.

**Tie-break and result verification:** Must be checked against the selected official rulebook and competition regulations before implementation. No unverified tie-break may be assumed.

**Format variants / exclusions:** Only the scope stated above is covered. Other disciplines and organizer-specific formats require separately identified profiles and rule sources.

**Review record:** NOT YET INDEPENDENTLY REVIEWED — NOT APPROVED FOR IMPLEMENTATION.

## 3. Badminton — Scoring Profile

**Profile scope:** Singles and doubles.  
**Scoring model:** Rally points; game target and win-by-two; match games; service faults, intervals, deciding-game ends and scoring corrections.  
**Official source:** https://bwfbadminton.com/  
**Edition / effective date:** Current Laws of Badminton edition and competition regulations require verification.  

**Required implementation records:** Store raw scoring events, event sequence, actor/player, period/set/round/attempt, score value or result unit, penalties, corrections, adjudication and source rulebook version. Derive match totals and rankings from accepted events; do not store only a mutable aggregate score.

**Tie-break and result verification:** Must be checked against the selected official rulebook and competition regulations before implementation. No unverified tie-break may be assumed.

**Format variants / exclusions:** Only the scope stated above is covered. Other disciplines and organizer-specific formats require separately identified profiles and rule sources.

**Review record:** NOT YET INDEPENDENTLY REVIEWED — NOT APPROVED FOR IMPLEMENTATION.

## 4. Basketball — Scoring Profile

**Profile scope:** FIBA 5x5; other formats separate.  
**Scoring model:** Free throw 1, field goal 2, three-point goal 3; quarters, overtime, fouls, team fouls, clock and forfeits.  
**Official source:** https://www.fiba.basketball/documents  
**Edition / effective date:** Current FIBA Official Basketball Rules edition and selected competition regulations require verification.  

**Required implementation records:** Store raw scoring events, event sequence, actor/player, period/set/round/attempt, score value or result unit, penalties, corrections, adjudication and source rulebook version. Derive match totals and rankings from accepted events; do not store only a mutable aggregate score.

**Tie-break and result verification:** Must be checked against the selected official rulebook and competition regulations before implementation. No unverified tie-break may be assumed.

**Format variants / exclusions:** Only the scope stated above is covered. Other disciplines and organizer-specific formats require separately identified profiles and rule sources.

**Review record:** NOT YET INDEPENDENTLY REVIEWED — NOT APPROVED FOR IMPLEMENTATION.

## 5. Boxing — Scoring Profile

**Profile scope:** Amateur / World Boxing competition profile.  
**Scoring model:** Round-by-round judge scores, 10-point-must where applicable, knockdowns, warnings, point deductions, stoppages and decision types.  
**Official source:** https://worldboxing.org/  
**Edition / effective date:** Exact current World Boxing rules edition and scoring procedure require verification.  

**Required implementation records:** Store raw scoring events, event sequence, actor/player, period/set/round/attempt, score value or result unit, penalties, corrections, adjudication and source rulebook version. Derive match totals and rankings from accepted events; do not store only a mutable aggregate score.

**Tie-break and result verification:** Must be checked against the selected official rulebook and competition regulations before implementation. No unverified tie-break may be assumed.

**Format variants / exclusions:** Only the scope stated above is covered. Other disciplines and organizer-specific formats require separately identified profiles and rule sources.

**Review record:** NOT YET INDEPENDENTLY REVIEWED — NOT APPROVED FOR IMPLEMENTATION.

## 6. Chess — Scoring Profile

**Profile scope:** Classical, rapid and blitz.  
**Scoring model:** Win 1, draw 0.5, loss 0; checkmate, resignation, timeout, illegal moves, forfeits and match/tournament tie-breaks.  
**Official source:** https://handbook.fide.com/  
**Edition / effective date:** FIDE Laws edition and separate rapid/blitz regulations require verification.  

**Required implementation records:** Store raw scoring events, event sequence, actor/player, period/set/round/attempt, score value or result unit, penalties, corrections, adjudication and source rulebook version. Derive match totals and rankings from accepted events; do not store only a mutable aggregate score.

**Tie-break and result verification:** Must be checked against the selected official rulebook and competition regulations before implementation. No unverified tie-break may be assumed.

**Format variants / exclusions:** Only the scope stated above is covered. Other disciplines and organizer-specific formats require separately identified profiles and rule sources.

**Review record:** NOT YET INDEPENDENTLY REVIEWED — NOT APPROVED FOR IMPLEMENTATION.

## 7. Cricket — Scoring Profile

**Profile scope:** Test, ODI, T20 and other formats.  
**Scoring model:** Runs, wickets, legal deliveries, overs, extras, innings, target, follow-on, DLS where applicable, super overs and result methods.  
**Official source:** https://www.icc-cricket.com/about/cricket/rules-and-regulations/playing-conditions  
**Edition / effective date:** Each format's current ICC playing conditions and effective dates require verification.  

**Required implementation records:** Store raw scoring events, event sequence, actor/player, period/set/round/attempt, score value or result unit, penalties, corrections, adjudication and source rulebook version. Derive match totals and rankings from accepted events; do not store only a mutable aggregate score.

**Tie-break and result verification:** Must be checked against the selected official rulebook and competition regulations before implementation. No unverified tie-break may be assumed.

**Format variants / exclusions:** Only the scope stated above is covered. Other disciplines and organizer-specific formats require separately identified profiles and rule sources.

**Review record:** NOT YET INDEPENDENTLY REVIEWED — NOT APPROVED FOR IMPLEMENTATION.

## 8. Cycling — Scoring Profile

**Profile scope:** Road, track, BMX Racing, MTB and other disciplines.  
**Scoring model:** Elapsed time, finish order, laps, sprint points, intermediate points, penalties and classification; each discipline has a separate model.  
**Official source:** https://www.uci.org/regulations/  
**Edition / effective date:** Current UCI discipline-specific regulations and event profile required.  

**Required implementation records:** Store raw scoring events, event sequence, actor/player, period/set/round/attempt, score value or result unit, penalties, corrections, adjudication and source rulebook version. Derive match totals and rankings from accepted events; do not store only a mutable aggregate score.

**Tie-break and result verification:** Must be checked against the selected official rulebook and competition regulations before implementation. No unverified tie-break may be assumed.

**Format variants / exclusions:** Only the scope stated above is covered. Other disciplines and organizer-specific formats require separately identified profiles and rule sources.

**Review record:** NOT YET INDEPENDENTLY REVIEWED — NOT APPROVED FOR IMPLEMENTATION.

## 9. Esports — Scoring Profile

**Profile scope:** Selected game and tournament only.  
**Scoring model:** Game-specific kills, objectives, rounds, maps, placements, match series, penalties and tournament tie-breaks; no universal formula.  
**Official source:** Official game publisher and event rulebook required.  
**Edition / effective date:** Game title, publisher, tournament and rulebook edition must be selected.  

**Required implementation records:** Store raw scoring events, event sequence, actor/player, period/set/round/attempt, score value or result unit, penalties, corrections, adjudication and source rulebook version. Derive match totals and rankings from accepted events; do not store only a mutable aggregate score.

**Tie-break and result verification:** Must be checked against the selected official rulebook and competition regulations before implementation. No unverified tie-break may be assumed.

**Format variants / exclusions:** Only the scope stated above is covered. Other disciplines and organizer-specific formats require separately identified profiles and rule sources.

**Review record:** NOT YET INDEPENDENTLY REVIEWED — NOT APPROVED FOR IMPLEMENTATION.

## 10. Fitness — Scoring Profile

**Profile scope:** Selected competition/workout only.  
**Scoring model:** Repetitions, time, load, distance, rounds, task completion, cap time, penalties and event-specific ranking.  
**Official source:** https://games.crossfit.com/  
**Edition / effective date:** Selected event's current rulebook and workout scoring standards required.  

**Required implementation records:** Store raw scoring events, event sequence, actor/player, period/set/round/attempt, score value or result unit, penalties, corrections, adjudication and source rulebook version. Derive match totals and rankings from accepted events; do not store only a mutable aggregate score.

**Tie-break and result verification:** Must be checked against the selected official rulebook and competition regulations before implementation. No unverified tie-break may be assumed.

**Format variants / exclusions:** Only the scope stated above is covered. Other disciplines and organizer-specific formats require separately identified profiles and rule sources.

**Review record:** NOT YET INDEPENDENTLY REVIEWED — NOT APPROVED FOR IMPLEMENTATION.

## 11. Football — Scoring Profile

**Profile scope:** Association football; indoor/futsal separate.  
**Scoring model:** Goals, own goals, match duration, extra time, penalty shoot-out, cautions, send-offs, substitutions and abandoned-match results.  
**Official source:** https://www.theifab.com/laws/latest/  
**Edition / effective date:** Current IFAB Laws and competition regulations/effective season require verification.  

**Required implementation records:** Store raw scoring events, event sequence, actor/player, period/set/round/attempt, score value or result unit, penalties, corrections, adjudication and source rulebook version. Derive match totals and rankings from accepted events; do not store only a mutable aggregate score.

**Tie-break and result verification:** Must be checked against the selected official rulebook and competition regulations before implementation. No unverified tie-break may be assumed.

**Format variants / exclusions:** Only the scope stated above is covered. Other disciplines and organizer-specific formats require separately identified profiles and rule sources.

**Review record:** NOT YET INDEPENDENTLY REVIEWED — NOT APPROVED FOR IMPLEMENTATION.

## 12. Golf — Scoring Profile

**Profile scope:** Stroke play and match play; other formats separate.  
**Scoring model:** Strokes, holes won, handicap where applicable, Stableford points, penalties, concessions, playoffs and countback.  
**Official source:** https://www.randa.org/Rules-of-Golf  
**Edition / effective date:** Current Rules of Golf edition and selected format/competition conditions require verification.  

**Required implementation records:** Store raw scoring events, event sequence, actor/player, period/set/round/attempt, score value or result unit, penalties, corrections, adjudication and source rulebook version. Derive match totals and rankings from accepted events; do not store only a mutable aggregate score.

**Tie-break and result verification:** Must be checked against the selected official rulebook and competition regulations before implementation. No unverified tie-break may be assumed.

**Format variants / exclusions:** Only the scope stated above is covered. Other disciplines and organizer-specific formats require separately identified profiles and rule sources.

**Review record:** NOT YET INDEPENDENTLY REVIEWED — NOT APPROVED FOR IMPLEMENTATION.

## 13. Gymnastics — Scoring Profile

**Profile scope:** Artistic MAG/WAG; rhythmic; trampoline and other disciplines.  
**Scoring model:** Discipline/apparatus-specific difficulty, execution, neutral deductions, time/line penalties and final score; code-specific tie rules.  
**Official source:** https://www.worldgymnastics.sport/site/rules/  
**Edition / effective date:** 2025–2028 code for each selected discipline/apparatus must be verified.  

**Required implementation records:** Store raw scoring events, event sequence, actor/player, period/set/round/attempt, score value or result unit, penalties, corrections, adjudication and source rulebook version. Derive match totals and rankings from accepted events; do not store only a mutable aggregate score.

**Tie-break and result verification:** Must be checked against the selected official rulebook and competition regulations before implementation. No unverified tie-break may be assumed.

**Format variants / exclusions:** Only the scope stated above is covered. Other disciplines and organizer-specific formats require separately identified profiles and rule sources.

**Review record:** NOT YET INDEPENDENTLY REVIEWED — NOT APPROVED FOR IMPLEMENTATION.

## 14. Handball — Scoring Profile

**Profile scope:** Indoor and beach handball separately.  
**Scoring model:** Goals, halves, suspensions, disqualification, passive play, extra time, 7-metre throws and beach points; formats differ.  
**Official source:** https://www.ihf.info/regulations-documents/  
**Edition / effective date:** Current indoor and beach rulebook editions and effective dates require verification.  

**Required implementation records:** Store raw scoring events, event sequence, actor/player, period/set/round/attempt, score value or result unit, penalties, corrections, adjudication and source rulebook version. Derive match totals and rankings from accepted events; do not store only a mutable aggregate score.

**Tie-break and result verification:** Must be checked against the selected official rulebook and competition regulations before implementation. No unverified tie-break may be assumed.

**Format variants / exclusions:** Only the scope stated above is covered. Other disciplines and organizer-specific formats require separately identified profiles and rule sources.

**Review record:** NOT YET INDEPENDENTLY REVIEWED — NOT APPROVED FOR IMPLEMENTATION.

## 15. Hockey — Scoring Profile

**Profile scope:** Outdoor field and indoor hockey separately.  
**Scoring model:** Goals, match periods, penalty corners, cards, suspensions, shoot-outs and competition result procedures.  
**Official source:** https://www.fih.hockey/  
**Edition / effective date:** Current FIH field/indoor rules and competition regulations require verification.  

**Required implementation records:** Store raw scoring events, event sequence, actor/player, period/set/round/attempt, score value or result unit, penalties, corrections, adjudication and source rulebook version. Derive match totals and rankings from accepted events; do not store only a mutable aggregate score.

**Tie-break and result verification:** Must be checked against the selected official rulebook and competition regulations before implementation. No unverified tie-break may be assumed.

**Format variants / exclusions:** Only the scope stated above is covered. Other disciplines and organizer-specific formats require separately identified profiles and rule sources.

**Review record:** NOT YET INDEPENDENTLY REVIEWED — NOT APPROVED FOR IMPLEMENTATION.

## 16. Kabaddi — Scoring Profile

**Profile scope:** Standard style; Circle style separately.  
**Scoring model:** Raid points, tackle points, bonus, all-out, revival, technical points, empty raids, penalties and match tie-breaks.  
**Official source:** https://www.kabaddi.org/  
**Edition / effective date:** Recognized governing-body rulebook, edition and selected style require verification.  

**Required implementation records:** Store raw scoring events, event sequence, actor/player, period/set/round/attempt, score value or result unit, penalties, corrections, adjudication and source rulebook version. Derive match totals and rankings from accepted events; do not store only a mutable aggregate score.

**Tie-break and result verification:** Must be checked against the selected official rulebook and competition regulations before implementation. No unverified tie-break may be assumed.

**Format variants / exclusions:** Only the scope stated above is covered. Other disciplines and organizer-specific formats require separately identified profiles and rule sources.

**Review record:** NOT YET INDEPENDENTLY REVIEWED — NOT APPROVED FOR IMPLEMENTATION.

## 17. Kho-Kho — Scoring Profile

**Profile scope:** Selected federation competition format.  
**Scoring model:** Defender outs, chase/turn points, innings, time, penalties, substitutions and tie-break/minimum-chase rules.  
**Official source:** https://khokhofederation.in/rules-regulations/  
**Edition / effective date:** Official rulebook edition and competition-specific scoring clauses require verification.  

**Required implementation records:** Store raw scoring events, event sequence, actor/player, period/set/round/attempt, score value or result unit, penalties, corrections, adjudication and source rulebook version. Derive match totals and rankings from accepted events; do not store only a mutable aggregate score.

**Tie-break and result verification:** Must be checked against the selected official rulebook and competition regulations before implementation. No unverified tie-break may be assumed.

**Format variants / exclusions:** Only the scope stated above is covered. Other disciplines and organizer-specific formats require separately identified profiles and rule sources.

**Review record:** NOT YET INDEPENDENTLY REVIEWED — NOT APPROVED FOR IMPLEMENTATION.

## 18. MMA — Scoring Profile

**Profile scope:** IMMAF amateur profile; professional rules separate.  
**Scoring model:** Round-by-round judge scoring, 10-point-must where applicable, fouls, deductions, submission, knockout, technical stoppage and decisions.  
**Official source:** https://immaf.org/  
**Edition / effective date:** Current IMMAF rules edition and selected weight/competition regulations require verification.  

**Required implementation records:** Store raw scoring events, event sequence, actor/player, period/set/round/attempt, score value or result unit, penalties, corrections, adjudication and source rulebook version. Derive match totals and rankings from accepted events; do not store only a mutable aggregate score.

**Tie-break and result verification:** Must be checked against the selected official rulebook and competition regulations before implementation. No unverified tie-break may be assumed.

**Format variants / exclusions:** Only the scope stated above is covered. Other disciplines and organizer-specific formats require separately identified profiles and rule sources.

**Review record:** NOT YET INDEPENDENTLY REVIEWED — NOT APPROVED FOR IMPLEMENTATION.

## 19. Multi-Sport — Scoring Profile

**Profile scope:** Named event and constituent disciplines required.  
**Scoring model:** Each discipline retains its own unit; event regulations define aggregation, points tables, penalties, dropped scores and tie-breaks.  
**Official source:** Official event organizer and governing-body regulations required.  
**Edition / effective date:** Event name, constituent sports and edition must be selected.  

**Required implementation records:** Store raw scoring events, event sequence, actor/player, period/set/round/attempt, score value or result unit, penalties, corrections, adjudication and source rulebook version. Derive match totals and rankings from accepted events; do not store only a mutable aggregate score.

**Tie-break and result verification:** Must be checked against the selected official rulebook and competition regulations before implementation. No unverified tie-break may be assumed.

**Format variants / exclusions:** Only the scope stated above is covered. Other disciplines and organizer-specific formats require separately identified profiles and rule sources.

**Review record:** NOT YET INDEPENDENTLY REVIEWED — NOT APPROVED FOR IMPLEMENTATION.

## 20. Padel — Scoring Profile

**Profile scope:** FIP competition profile.  
**Scoring model:** Points, games, sets, tie-breaks, match format and authorized alternative scoring methods; penalties and service faults.  
**Official source:** https://www.padelfip.com/documents/  
**Edition / effective date:** FIP Rules of Padel 2025 source identified; current applicability and clauses require review.  

**Required implementation records:** Store raw scoring events, event sequence, actor/player, period/set/round/attempt, score value or result unit, penalties, corrections, adjudication and source rulebook version. Derive match totals and rankings from accepted events; do not store only a mutable aggregate score.

**Tie-break and result verification:** Must be checked against the selected official rulebook and competition regulations before implementation. No unverified tie-break may be assumed.

**Format variants / exclusions:** Only the scope stated above is covered. Other disciplines and organizer-specific formats require separately identified profiles and rule sources.

**Review record:** NOT YET INDEPENDENTLY REVIEWED — NOT APPROVED FOR IMPLEMENTATION.

## 21. Pickleball — Scoring Profile

**Profile scope:** USA Pickleball profile; other federations separate.  
**Scoring model:** Side-out/rally scoring as permitted, server/side, game target, win-by margin, service faults, match format and tournament tie-breaks.  
**Official source:** https://usapickleball.org/rules/  
**Edition / effective date:** 2026 rulebook source identified; selected scoring format and clauses require review.  

**Required implementation records:** Store raw scoring events, event sequence, actor/player, period/set/round/attempt, score value or result unit, penalties, corrections, adjudication and source rulebook version. Derive match totals and rankings from accepted events; do not store only a mutable aggregate score.

**Tie-break and result verification:** Must be checked against the selected official rulebook and competition regulations before implementation. No unverified tie-break may be assumed.

**Format variants / exclusions:** Only the scope stated above is covered. Other disciplines and organizer-specific formats require separately identified profiles and rule sources.

**Review record:** NOT YET INDEPENDENTLY REVIEWED — NOT APPROVED FOR IMPLEMENTATION.

## 22. Rugby — Scoring Profile

**Profile scope:** Union, Sevens and League separately.  
**Scoring model:** Union: try 5, conversion 2, penalty goal 3, drop goal 3, penalty try 7; cards, match clock, extra time and competition rules.  
**Official source:** https://passport.world.rugby/laws-of-the-game/  
**Edition / effective date:** World Rugby Union Law 8 identified; Sevens and League require separate governing rules.  

**Required implementation records:** Store raw scoring events, event sequence, actor/player, period/set/round/attempt, score value or result unit, penalties, corrections, adjudication and source rulebook version. Derive match totals and rankings from accepted events; do not store only a mutable aggregate score.

**Tie-break and result verification:** Must be checked against the selected official rulebook and competition regulations before implementation. No unverified tie-break may be assumed.

**Format variants / exclusions:** Only the scope stated above is covered. Other disciplines and organizer-specific formats require separately identified profiles and rule sources.

**Review record:** NOT YET INDEPENDENTLY REVIEWED — NOT APPROVED FOR IMPLEMENTATION.

## 23. Shooting — Scoring Profile

**Profile scope:** ISSF rifle, pistol and shotgun event profiles.  
**Scoring model:** Target zones, integer/decimal scores, series, qualification, finals, inner tens, penalties, equipment violations and shoot-offs.  
**Official source:** https://www.issf-sports.org/  
**Edition / effective date:** Current ISSF General and event-specific rules/edition require verification.  

**Required implementation records:** Store raw scoring events, event sequence, actor/player, period/set/round/attempt, score value or result unit, penalties, corrections, adjudication and source rulebook version. Derive match totals and rankings from accepted events; do not store only a mutable aggregate score.

**Tie-break and result verification:** Must be checked against the selected official rulebook and competition regulations before implementation. No unverified tie-break may be assumed.

**Format variants / exclusions:** Only the scope stated above is covered. Other disciplines and organizer-specific formats require separately identified profiles and rule sources.

**Review record:** NOT YET INDEPENDENTLY REVIEWED — NOT APPROVED FOR IMPLEMENTATION.

## 24. Skating — Scoring Profile

**Profile scope:** Speed, artistic, skateboarding and other disciplines.  
**Scoring model:** Time, finish order, laps, technical/judged scores, difficulty, execution, penalties and discipline-specific ranking.  
**Official source:** https://www.worldskate.org/about/documents.html  
**Edition / effective date:** Current discipline-specific World Skate rulebooks and editions required.  

**Required implementation records:** Store raw scoring events, event sequence, actor/player, period/set/round/attempt, score value or result unit, penalties, corrections, adjudication and source rulebook version. Derive match totals and rankings from accepted events; do not store only a mutable aggregate score.

**Tie-break and result verification:** Must be checked against the selected official rulebook and competition regulations before implementation. No unverified tie-break may be assumed.

**Format variants / exclusions:** Only the scope stated above is covered. Other disciplines and organizer-specific formats require separately identified profiles and rule sources.

**Review record:** NOT YET INDEPENDENTLY REVIEWED — NOT APPROVED FOR IMPLEMENTATION.

## 25. Snooker — Scoring Profile

**Profile scope:** Standard snooker match.  
**Scoring model:** Red 1; yellow 2; green 3; brown 4; blue 5; pink 6; black 7; breaks, fouls, free ball, frame and match results.  
**Official source:** https://www.worldsnooker.com/  
**Edition / effective date:** Current official rules edition and exact foul/free-ball provisions require verification.  

**Required implementation records:** Store raw scoring events, event sequence, actor/player, period/set/round/attempt, score value or result unit, penalties, corrections, adjudication and source rulebook version. Derive match totals and rankings from accepted events; do not store only a mutable aggregate score.

**Tie-break and result verification:** Must be checked against the selected official rulebook and competition regulations before implementation. No unverified tie-break may be assumed.

**Format variants / exclusions:** Only the scope stated above is covered. Other disciplines and organizer-specific formats require separately identified profiles and rule sources.

**Review record:** NOT YET INDEPENDENTLY REVIEWED — NOT APPROVED FOR IMPLEMENTATION.

## 26. Squash — Scoring Profile

**Profile scope:** Singles; doubles separate.  
**Scoring model:** Rally points, game target, win-by-two, games per match, service, lets/strokes, conduct penalties and tie-breaks.  
**Official source:** https://www.worldsquash.org/  
**Edition / effective date:** Current World Squash rules edition and competition format require verification.  

**Required implementation records:** Store raw scoring events, event sequence, actor/player, period/set/round/attempt, score value or result unit, penalties, corrections, adjudication and source rulebook version. Derive match totals and rankings from accepted events; do not store only a mutable aggregate score.

**Tie-break and result verification:** Must be checked against the selected official rulebook and competition regulations before implementation. No unverified tie-break may be assumed.

**Format variants / exclusions:** Only the scope stated above is covered. Other disciplines and organizer-specific formats require separately identified profiles and rule sources.

**Review record:** NOT YET INDEPENDENTLY REVIEWED — NOT APPROVED FOR IMPLEMENTATION.

## 27. Swimming — Scoring Profile

**Profile scope:** Pool events and open water separately.  
**Scoring model:** Official time, heat/final placing, lane assignment, relay result, disqualification, timing precision, records and dead heats.  
**Official source:** https://www.worldaquatics.com/swimming/rules  
**Edition / effective date:** Current World Aquatics competition and swimming rule editions require verification.  

**Required implementation records:** Store raw scoring events, event sequence, actor/player, period/set/round/attempt, score value or result unit, penalties, corrections, adjudication and source rulebook version. Derive match totals and rankings from accepted events; do not store only a mutable aggregate score.

**Tie-break and result verification:** Must be checked against the selected official rulebook and competition regulations before implementation. No unverified tie-break may be assumed.

**Format variants / exclusions:** Only the scope stated above is covered. Other disciplines and organizer-specific formats require separately identified profiles and rule sources.

**Review record:** NOT YET INDEPENDENTLY REVIEWED — NOT APPROVED FOR IMPLEMENTATION.

## 28. Table Tennis — Scoring Profile

**Profile scope:** Singles, doubles and team events.  
**Scoring model:** Game points, win-by-two, games per match, service changes, deuce, deciding game, order of play and penalties.  
**Official source:** https://www.ittf.com/  
**Edition / effective date:** Current ITTF Handbook edition and selected event regulations require verification.  

**Required implementation records:** Store raw scoring events, event sequence, actor/player, period/set/round/attempt, score value or result unit, penalties, corrections, adjudication and source rulebook version. Derive match totals and rankings from accepted events; do not store only a mutable aggregate score.

**Tie-break and result verification:** Must be checked against the selected official rulebook and competition regulations before implementation. No unverified tie-break may be assumed.

**Format variants / exclusions:** Only the scope stated above is covered. Other disciplines and organizer-specific formats require separately identified profiles and rule sources.

**Review record:** NOT YET INDEPENDENTLY REVIEWED — NOT APPROVED FOR IMPLEMENTATION.

## 29. Tennis — Scoring Profile

**Profile scope:** Singles/doubles and competition formats.  
**Scoring model:** Points, games, sets, match; advantage/no-ad, tie-break, match tie-break, service faults, penalties and retirement/walkover.  
**Official source:** https://www.world.tennis/en/about-us/governance/rules-and-regulations/?type=rules  
**Edition / effective date:** 2026 rules source identified; competition-specific format and clauses require review.  

**Required implementation records:** Store raw scoring events, event sequence, actor/player, period/set/round/attempt, score value or result unit, penalties, corrections, adjudication and source rulebook version. Derive match totals and rankings from accepted events; do not store only a mutable aggregate score.

**Tie-break and result verification:** Must be checked against the selected official rulebook and competition regulations before implementation. No unverified tie-break may be assumed.

**Format variants / exclusions:** Only the scope stated above is covered. Other disciplines and organizer-specific formats require separately identified profiles and rule sources.

**Review record:** NOT YET INDEPENDENTLY REVIEWED — NOT APPROVED FOR IMPLEMENTATION.

## 30. Volleyball — Scoring Profile

**Profile scope:** Indoor; beach separately.  
**Scoring model:** Rally points, set target, two-point margin, deciding set, rotations, substitutions, sanctions and match result.  
**Official source:** https://www.fivb.com/volleyball/the-game/official-volleyball-rules/  
**Edition / effective date:** FIVB Indoor Rules 2025–2028 identified; Beach rules require separate profile.  

**Required implementation records:** Store raw scoring events, event sequence, actor/player, period/set/round/attempt, score value or result unit, penalties, corrections, adjudication and source rulebook version. Derive match totals and rankings from accepted events; do not store only a mutable aggregate score.

**Tie-break and result verification:** Must be checked against the selected official rulebook and competition regulations before implementation. No unverified tie-break may be assumed.

**Format variants / exclusions:** Only the scope stated above is covered. Other disciplines and organizer-specific formats require separately identified profiles and rule sources.

**Review record:** NOT YET INDEPENDENTLY REVIEWED — NOT APPROVED FOR IMPLEMENTATION.

## 31. Wrestling — Scoring Profile

**Profile scope:** Freestyle and Greco-Roman; other styles separate.  
**Scoring model:** Technical points, takedowns, exposure, step-outs, cautions, passivity, technical superiority, periods and fall result.  
**Official source:** https://uww.org/  
**Edition / effective date:** Current UWW rules edition and style-specific scoring provisions require verification.  

**Required implementation records:** Store raw scoring events, event sequence, actor/player, period/set/round/attempt, score value or result unit, penalties, corrections, adjudication and source rulebook version. Derive match totals and rankings from accepted events; do not store only a mutable aggregate score.

**Tie-break and result verification:** Must be checked against the selected official rulebook and competition regulations before implementation. No unverified tie-break may be assumed.

**Format variants / exclusions:** Only the scope stated above is covered. Other disciplines and organizer-specific formats require separately identified profiles and rule sources.

**Review record:** NOT YET INDEPENDENTLY REVIEWED — NOT APPROVED FOR IMPLEMENTATION.

## 32. Yoga — Scoring Profile

**Profile scope:** Named competition/federation profile only.  
**Scoring model:** Judge rubric, posture/sequence criteria, execution, difficulty, deductions, time limits and tie-breaks; no universal scoring model.  
**Official source:** Official event/federation rulebook required.  
**Edition / effective date:** Event, federation, judging rubric and edition must be selected.  

**Required implementation records:** Store raw scoring events, event sequence, actor/player, period/set/round/attempt, score value or result unit, penalties, corrections, adjudication and source rulebook version. Derive match totals and rankings from accepted events; do not store only a mutable aggregate score.

**Tie-break and result verification:** Must be checked against the selected official rulebook and competition regulations before implementation. No unverified tie-break may be assumed.

**Format variants / exclusions:** Only the scope stated above is covered. Other disciplines and organizer-specific formats require separately identified profiles and rule sources.

**Review record:** NOT YET INDEPENDENTLY REVIEWED — NOT APPROVED FOR IMPLEMENTATION.

## Research verification log — 17 November 2026

The following official-source findings were checked during the current research pass. These findings do not by themselves approve a complete sport profile.

| Sport | Verified edition / effective date | Finding and remaining work |
|---|---|---|
| Archery | World Archery Book 2 and Book 3, version 2026-08-15 | Outdoor target scoring source identified; clause-by-clause review remains pending. |
| Athletics | World Athletics Competition and Technical Rules, 2026 Edition; amendments include July 2026 | Official rule source confirmed; discipline and event matrix remains pending. |
| Badminton | 2025 Laws apply on 17 November 2026; amendments adopted 25 April 2026 take effect 4 January 2027 | Do not activate the 15-point system before its effective date. Confirm current 2025 scoring clauses and transition handling. |
| Basketball | FIBA Official Basketball Rules 2026 v1.1, as of 1 October 2026 | Current official edition identified; scoring, overtime and competition profile review pending. |
| Cricket | ICC Men's Test, ODI and T20I Playing Conditions, October 2026 | Separate format documents exist; each format needs its own verified profile. |
| Hockey | FIH Outdoor Rules 2027 effective internationally 1 November 2026; Indoor Rules 2027 effective same date | 2027 edition applies on research date; national implementation may differ. Hockey5s, Beach and Para require separate profiles. |
| Gymnastics | World Gymnastics Code of Points 2025–2028 for listed disciplines | Official source repository confirmed; each selected discipline/apparatus requires its own scoring review. |
| Volleyball | FIVB Official Volleyball Rules 2025–2028 | Current indoor edition confirmed; beach rules remain separate. |
| Wrestling | UWW International Wrestling Rules update notice dated 12 December 2025 | Official update and tie-break clarifications identified; full current rule text and style matrix require review. |

### Source URLs checked
- https://www.worldarchery.sport/
- https://worldathletics.org/about-iaaf/documents/book-of-rules
- https://www.worldbadminton.com/rules/
- https://about.fiba.basketball/en/services/resource-hub/downloads
- https://www.icc-cricket.com/about/cricket/rules-and-regulations/playing-conditions
- https://www.fih.hockey/about-fih/official-documents/rules-of-hockey
- https://www.gymnastics.sport/site/rules/
- https://www.fivb.com/volleyball/the-game/official-volleyball-rules/
- https://uww.org/

**Review outcome:** Partial source verification only. All 32 profile implementation reviews remain pending. Gap 1 remains WORK IN PROGRESS; Gap 2 remains blocked.

## Research verification log — Batch 2 (17 November 2026)

| Sport | Official source finding | Remaining verification |
|---|---|---|
| Shooting | ISSF Rule Book 2026, third print, effective 19 October 2026. https://www.issf-sports.org/rules | Extract event-specific qualification, finals, decimal scoring, penalties and tie-breaks. |
| Cycling | UCI Track rules version 01.09.2026; Mountain Bike rules version 01.01.2026. https://www.uci.org/regulations/ | Road, BMX Racing, BMX Freestyle, Trials, Cyclo-cross and Para require separate profiles. |
| Chess | FIDE Laws of Chess effective 01.01.2023. https://handbook.fide.com/chapter/E012023 | Rapid, Blitz, tournament regulations and tie-break profiles must be separately reviewed. |
| Table Tennis | ITTF Statutes 2026 contain Laws of Table Tennis. https://www.ittf.com/statutes/ | Confirm current scoring clauses, match format, service order and team-event regulations. |
| Swimming | World Aquatics Competition Regulations Version February 2026, updated 18.02.2026. https://www.worldaquatics.com/rules/competition-regulations | Extract swimming-specific rules; pool, open water and relay profiles must be separated. |
| MMA | IMMAF page says amateur competition rules are under review and reverts to 2021 editions; professional Unified Rules are a separate ruleset. https://immaf.org/about/what-is-mma/ | Do not use professional rules as amateur rules. Verify the applicable 2021 amateur edition and 2026 summaries before approval. |
| Kho-Kho | KKFI lists its Rules Book and National Championship Guidelines, including 2025 guidelines. https://khokhofederation.in/rules-regulations/ | Retrieve the actual rulebook and confirm its edition, scoring, penalties and tie-break clauses. |

### Important source-quality correction
A search result from World Boxing Federation is not sufficient proof of the World Boxing governing body's official amateur rules. It must not be used as the governing source for the Boxing profile.

### Review outcome
This batch confirms official source locations and some current editions, not complete scoring profiles. All 32 implementation reviews remain pending. Gap 1 remains WORK IN PROGRESS. Gap 2 remains BLOCKED.

## Research verification log — Batch 3 (17 November 2026)

| Sport | Official source and edition finding | Required profile work |
|---|---|---|
| Golf | R&A/USGA Rules of Golf effective January 2023; R&A Rules Hub lists additional clarifications dated 2 October 2026. https://www.randa.org/rules/rules-hub | Verify stroke play, match play, Stableford, handicaps, penalties, playoffs and committee procedures against current clarifications. |
| Gymnastics | World Gymnastics lists separate 2025–2028 Codes of Points for Rhythmic, Trampoline, Aerobic and Acrobatic, plus discipline-specific appendices. https://www.worldgymnastics.sport/site/rules/ | Artistic MAG/WAG and each other discipline/apparatus need separate scoring calculations, deductions and tie rules. |
| Handball | Indoor Rules edition 1 July 2025; Beach Rules edition 1 April 2026; Wheelchair editions 1 July 2026. https://www.ihf.info/regulations-documents/ | Do not combine indoor, beach and wheelchair scoring. Extract period, overtime, shoot-out and points rules separately. |
| Hockey | FIH Outdoor 2027 and Indoor 2027 rules effective internationally 1 November 2026; national associations may choose national implementation dates. https://www.fih.hockey/about-fih/official-documents/rules-of-hockey | Use the applicable jurisdiction and event date; Hockey5s, Beach and Para need separate profiles. |
| Snooker | WPBSA page identifies the current Rules of Snooker and English Billiards rulebook as 2024–25, released September 2024. https://www.wpbsa.com/rules/ | Extract frame scoring, foul values, free ball, re-spotted black and match-result rules from the rulebook. |
| Padel | FIP Rules of Padel PDF published December 2025 includes Advantage, Star Point and Golden Point options. https://www.padelfip.com/documents/ | FIP announced Star Point implementation on Premier Padel Tour from the 2026 season. Select the actual event scoring option; do not assume every FIP event uses Star Point. |
| Rugby | World Rugby Laws of the Game 2026: Law 8 scoring; Sevens has explicit Law 8 variations. https://passport.world.rugby/laws-of-the-game/ | Keep Union and Sevens separate. Rugby League requires a different governing-body source and profile. |
| Skating | World Skate Speed Technical Commission Rulebook Edition 2025, applicable from 1 January 2025; World Skate Europe lists 2026 speed competition documents and 2026/2027 artistic regional rulebooks. https://www.worldskate.org/speed/about/regulations.html | Do not treat European competition rulebooks as universal World Skate rules. Obtain current international rules for each discipline. |
| Swimming | World Aquatics Competition Regulations Version February 2026, updated 18 February 2026; separate swimming rules and official competition documents exist. https://www.worldaquatics.com/swimming/rules and https://www.worldaquatics.com/swimming/documents | Extract timing, heats, finals, relay, disqualification and dead-heat rules from the applicable swimming regulations. |
| Squash | Official World Squash source and current rulebook edition not yet verified in this research batch. https://www.worldsquash.org/ | Keep profile unapproved until the official current rules and scoring clauses are obtained. |

### Corrections and format warnings
- Padel's Star Point was approved for inclusion in the FIP Rules in November 2025 and implemented on the Premier Padel Tour from the 2026 season. It is not a universal default for all padel competitions.
- Rugby Union and Rugby Sevens use the 2026 Laws with Sevens-specific variations. Rugby League is not covered by World Rugby Union laws.
- FIH 2027 rules are effective internationally from 1 November 2026, but national implementation may differ.
- World Skate Europe regional rulebooks must not be represented as universal international rulebooks.

### Review outcome
This is source and edition research only. It does not constitute independent approval of complete scoring profiles. All 32 profile reviews remain pending. Gap 1 remains WORK IN PROGRESS. Gap 2 remains BLOCKED.

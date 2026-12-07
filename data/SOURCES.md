# Data Sources

## Raw file

`raw/nba_team_standings_1999_2026.csv`

- **Source:** Basketball Reference team franchise pages, `https://www.basketball-reference.com/teams/{TEAM_ID}/`. I downloaded each team's season table manually.
- **Assembly:** I stacked the 30 per-team downloads into one file in a spreadsheet and exported it as CSV. I did not edit, round or correct any values.
- **Aggregated:** 2026-12-07
- **SHA-256:** `d6cbd131a445ec9fd04ad72b4a6fa70fe5b0187148964a790a4b1b5400147b70`

This file is never edited. Every cleaned table is generated from it by the SQL in `sql/` and written to `processed/`.

## Coverage

27 regular seasons, 1999-00 through 2025-26, with 805 rows (one per team per season):

| Seasons | Teams per season | Rows |
|---|---|---|
| 1999-00 to 2003-04 (5 seasons) | 29 | 145 |
| 2004-05 to 2025-26 (22 seasons) | 30 | 660 |

The league had 29 teams until the Charlotte Bobcats joined in 2004-05. Charlotte had no team in 2002-03 or 2003-04.

The 1998-99 lockout season (50 games) is **not** in this file.

## Columns

| Column | Use |
|---|---|
| `Season` | Season name, e.g. `2025-26`. Seasons sort by their first year. |
| `Lg` | Always `NBA`. Dropped. |
| `Team` | Team name as it appeared that season. A trailing `*` marks a playoff team. The `*` is stripped in cleaning, and it agrees with `Playoffs` on all 805 rows. |
| `W`, `L` | Regular-season wins and losses. **Core.** |
| `W/L%` | Win % rounded to 3 decimals. Not used: win % is recomputed as `W / (W + L)`. |
| `Finish` | Rank within the division ("4th of 5"), not within the league. Not used. |
| `SRS`, `Pace`, `Rel Pace`, `ORtg`, `Rel ORtg`, `DRtg`, `Rel DRtg` | Team rating stats. Kept in raw only, not used in the core analysis. |
| `Playoffs` | Playoff result. Blank if the team missed the playoffs. |
| `Coaches` | Head coach(es) with their W-L that season, e.g. `D. Fizdale (4-18), M. Miller (17-27)`. 93 team-seasons list more than one coach. Parsed into one row per coach stint. |
| `Top WS` | The team's win-shares leader. Kept in raw only. |

## Games played

There is no games column. Games = `W + L`, computed per row and never hardcoded.

| Season | Games | Reason |
|---|---|---|
| 2011-12 | 66 | Lockout |
| 2012-13 | 81 for BOS and IND, 82 for everyone else | A BOS–IND game was cancelled after the Boston Marathon bombing and never made up |
| 2019-20 | 64–75, varies by team | Season suspended for COVID-19; 22 teams resumed in the bubble |
| 2020-21 | 72 | COVID-19 shortened schedule |

Every other season is 82 games for every team.

## Franchise crosswalk

Each team name maps to one franchise key, so rolling windows follow a franchise across relocations and renames. The Hornets history follows the NBA's 2014 ruling, which Basketball Reference also uses: the 1988–2002 Charlotte Hornets history belongs to the current Charlotte franchise, not to New Orleans.

| Franchise key | Team name(s) in file | Seasons | Event |
|---|---|---|---|
| BRK | New Jersey Nets → Brooklyn Nets | 1999-00 to 2011-12 → 2012-13 to 2025-26 | Relocation, 2012 |
| OKC | Seattle SuperSonics → Oklahoma City Thunder | 1999-00 to 2007-08 → 2008-09 to 2025-26 | Relocation, 2008 |
| MEM | Vancouver Grizzlies → Memphis Grizzlies | 1999-00 to 2000-01 → 2001-02 to 2025-26 | Relocation, 2001 |
| CHO | Charlotte Hornets → Charlotte Bobcats → Charlotte Hornets | 1999-00 to 2001-02 → 2004-05 to 2013-14 → 2014-15 to 2025-26 | **Two-season gap** (2002-03, 2003-04); renamed 2014 |
| NOP | New Orleans Hornets → New Orleans/Oklahoma City Hornets → New Orleans Hornets → New Orleans Pelicans | 2002-03 to 2004-05 → 2005-06 to 2006-07 → 2007-08 to 2012-13 → 2013-14 to 2025-26 | Founded 2002-03 (moved from Charlotte); played in Oklahoma City after Hurricane Katrina; renamed 2013 |

The other 25 franchises have one name across all 27 seasons.

This gives CHO 25 seasons, NOP 24 and MEM 27.

**Gap handling:** rolling windows are computed over the season's first year as a number, not over row position. This means the CHO window for 2004-05 does not reach back to 2001-02 as if the seasons were consecutive.

## Mapping events to seasons

A transaction is first reflected in the first season that **starts after** it.

| Team | Event | Date | First season reflected | First fully post-event 3-season window |
|---|---|---|---|---|
| NYK | Tom Thibodeau hired as head coach | July 2020 | 2020-21 | 2022-23 (covers 2020-21 to 2022-23) |
| NYK | Jalen Brunson signed | July 2022 | 2022-23 | 2024-25 (covers 2022-23 to 2024-25) |

A coaching change made during a season shows up in `Coaches` as more than one stint in that season's row.

## Corrections to earlier project notes

- The project brief listed 1999 as a shortened season. The 1998-99 lockout season is not in this dataset. The shortened seasons in it are 2011-12, 2019-20 and 2020-21.
- An earlier notebook gave the Knicks' 2025-26 record as 69-13. The source shows 53-29 (.646).

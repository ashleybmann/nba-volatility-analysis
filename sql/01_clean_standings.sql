-- Read in raw CSV
create table nba_data as
select * from read_csv('data/raw/nba_team_standings_1999_2026.csv');

-- Map team names to franchises
create or replace table mapping(
    team_name varchar(50),
    franchise varchar(50)
);

insert into mapping 
values
    ('Atlanta Hawks', 'ATL'),
    ('Boston Celtics', 'BOS'),
    ('Brooklyn Nets', 'BRK'),
    ('Charlotte Bobcats', 'CHO'),
    ('Charlotte Hornets', 'CHO'),
    ('Chicago Bulls', 'CHI'),
    ('Cleveland Cavaliers', 'CLE'),
    ('Dallas Mavericks', 'DAL'),
    ('Denver Nuggets', 'DEN'),
    ('Detroit Pistons', 'DET'),
    ('Golden State Warriors', 'GSW'),
    ('Houston Rockets', 'HOU'),
    ('Indiana Pacers', 'IND'),
    ('Los Angeles Clippers', 'LAC'),
    ('Los Angeles Lakers', 'LAL'),
    ('Memphis Grizzlies', 'MEM'),
    ('Miami Heat', 'MIA'),
    ('Milwaukee Bucks', 'MIL'),
    ('Minnesota Timberwolves', 'MIN'),
    ('New Jersey Nets', 'BRK'),
    ('New Orleans Hornets', 'NOP'),
    ('New Orleans Pelicans', 'NOP'),
    ('New Orleans/Oklahoma City Hornets', 'NOP'),
    ('New York Knicks', 'NYK'),
    ('Oklahoma City Thunder', 'OKC'),
    ('Orlando Magic', 'ORL'),
    ('Philadelphia 76ers', 'PHI'),
    ('Phoenix Suns', 'PHO'),
    ('Portland Trail Blazers', 'POR'),
    ('Sacramento Kings', 'SAC'),
    ('San Antonio Spurs', 'SAS'),
    ('Seattle SuperSonics', 'OKC'),
    ('Toronto Raptors', 'TOR'),
    ('Utah Jazz', 'UTA'),
    ('Vancouver Grizzlies', 'MEM'),
    ('Washington Wizards', 'WAS')
;

-- Build clean standings: strip '*' from team names, map each team to its
-- franchise, add season_year, games and win_pct, and rename columns
create or replace table standings as
select
    Franchise as franchise,
    Season as season,
    cast(left(Season, 4) as integer) as season_year,
    rtrim(Team, '*') as team_name,
    W as wins,
    L as losses,
    W + L as games,
    W / (W + L) as win_pct,
    Coaches as coaches
from nba_data
left join mapping on mapping.team_name = rtrim(Team, '*');

-- Split the coaches column
create or replace table coach_stints as
with split as(
    select franchise, season, season_year, unnest(string_split(coaches, ', ')) as stint
    from standings
)
select
    franchise,
    season,
    season_year,
    split_part(stint, ' (', 1) as coach,
    cast(split_part(split_part(stint, ' (', 2), '-', 1) as integer) as wins,
    cast(rtrim(split_part(split_part(stint, ' (', 2), '-', 2), ')') as integer) as losses
from split;

-- Check: standings has 805 rows
select error('check failed: standings should have 805 rows')
from standings
having count(*) <> 805;

-- Check: no missing franchise
select error('check failed: franchise should exist for each record')
from standings
where franchise is null;

-- Check: exactly 30 franchises
select error('check failed: only 30 franchises should exist')
from standings
having count(distinct franchise) <> 30;

-- Check: no franchise twice in a season
select error('check failed: each season should have each franchise appear once')
from standings
group by franchise, season
having count(*) > 1;

-- Check: every coach stint is parsed
select error('check failed: every coach stint should have a name, wins and losses')
from coach_stints
where coach is null or wins is null or losses is null;

-- Write outputs (only reached if every check passes)
copy coach_stints to 'data/processed/coach_stints_clean.csv' (header);
copy (select * exclude (coaches) from standings) to 'data/processed/standings_clean.csv' (header);
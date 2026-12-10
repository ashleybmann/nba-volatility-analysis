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

select count(*)
from mapping;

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
    W / (W + L) as win_pct
from nba_data
left join mapping on mapping.team_name = rtrim(Team, '*');

-- Peek at the result
select *
from standings
limit 5;
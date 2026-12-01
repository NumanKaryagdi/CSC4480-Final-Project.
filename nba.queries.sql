-- 1. LEAGUE LEADERBOARDS (2025-26 Season)
-- Top 10 Scorers (Points Per Game)
SELECT p.player_id AS "Player ID",
p.fname || ' ' || p.lname AS "Player Name",
t.abbreviation AS "Team",
d.conference  AS "Conference",
ps.season AS "Season",
ps.points_per_game AS "PPG"
FROM Player_Stat ps
JOIN Player p ON ps.player_id = p.player_id
JOIN Team t ON p.team_id = t.team_id
JOIN Division d ON t.division_id = d.division_id
WHERE ps.season = '2025-26'
ORDER BY ps.points_per_game DESC, p.lname ASC
FETCH FIRST 10 ROWS ONLY;


-- Top 10 Playmakers (Assists Per Game)
SELECT p.player_id                    AS "Player ID",
p.fname || ' ' || p.lname      AS "Player Name",
t.abbreviation                 AS "Team",
d.conference                   AS "Conference",
ps.season                      AS "Season",
ps.assists_per_game            AS "APG"
FROM Player_Stat ps
JOIN Player p   ON ps.player_id = p.player_id
JOIN Team t     ON p.team_id = t.team_id
JOIN Division d ON t.division_id = d.division_id
WHERE ps.season = '2025-26'
ORDER BY ps.assists_per_game DESC, p.lname ASC
FETCH FIRST 10 ROWS ONLY;

-- Top 10 Rebounders (Rebounds Per Game)
SELECT p.player_id                    AS "Player ID",
       p.fname || ' ' || p.lname      AS "Player Name",
       t.abbreviation                 AS "Team",
       d.conference                   AS "Conference",
       ps.season                      AS "Season",
       ps.rebounds_per_game           AS "RPG"
FROM Player_Stat ps
JOIN Player p   ON ps.player_id = p.player_id
JOIN Team t     ON p.team_id = t.team_id
JOIN Division d ON t.division_id = d.division_id
WHERE ps.season = '2025-26'
ORDER BY ps.rebounds_per_game DESC, p.lname ASC
FETCH FIRST 10 ROWS ONLY;


-- 2. TEAM ROSTER & SEASON AVERAGES
-- All recorded players and 2025-26 averages for a given team (example: 'LAL')
SELECT t.city || ' ' || t.name   AS "Full Team Name",
       t.abbreviation            AS "Team",
       d.name                    AS "Division",
       p.fname || ' ' || p.lname AS "Player Name",
       ps.points_per_game        AS "PPG",
       ps.assists_per_game       AS "APG",
       ps.rebounds_per_game      AS "RPG"
FROM Team t
JOIN Division d    ON t.division_id = d.division_id
JOIN Player p      ON t.team_id = p.team_id
JOIN Player_Stat ps ON p.player_id = ps.player_id
WHERE t.abbreviation = 'LAL'
  AND ps.season = '2025-26'
ORDER BY ps.points_per_game DESC;


-- 3. EAST VS. WEST CONFERENCE COMPARISON

SELECT d.conference                        AS "Conference",
COUNT(DISTINCT t.team_id)           AS "Total Teams",
COUNT(ps.player_id)                 AS "Players Recorded",
ROUND(AVG(ps.points_per_game), 2)   AS "Avg PPG",
ROUND(AVG(ps.assists_per_game), 2)  AS "Avg APG",
ROUND(AVG(ps.rebounds_per_game), 2) AS "Avg RPG",
MAX(ps.points_per_game)             AS "Highest PPG"
FROM Division d
JOIN Team t        ON d.division_id = t.division_id
JOIN Player p      ON t.team_id = p.team_id
JOIN Player_Stat ps ON p.player_id = ps.player_id
WHERE ps.season = '2025-26'
GROUP BY d.conference
ORDER BY d.conference;


-- 4. SEARCH / FILTER QUERY
-- Search players by partial first or last name (case-insensitive)
SELECT p.player_id          AS "Player ID",
       p.fname              AS "First Name",
       p.lname              AS "Last Name",
       t.abbreviation       AS "Team",
       ps.points_per_game   AS "PPG",
       ps.assists_per_game  AS "APG",
       ps.rebounds_per_game AS "RPG"
FROM Player p
JOIN Team t        ON p.team_id = t.team_id
JOIN Player_Stat ps ON p.player_id = ps.player_id
WHERE UPPER(p.lname) LIKE '%JOK%'
   OR UPPER(p.fname) LIKE '%JOK%';
   
   
   -- Test INSERT that should fail with an Oracle error because points_per_game must be >= 0
INSERT INTO Player_Stat ps (player_id, season, points_per_game, assists_per_game, rebounds_per_game)
VALUES (1629029, '2026-27', -5.0, 4.0, 3.0);

-- Retrieve rows to confirm invalid insert was not added
SELECT ps.player_id          AS "Player ID",
       ps.season            AS "Season",
       ps.points_per_game   AS "PPG",
       ps.assists_per_game  AS "APG",
       ps.rebounds_per_game AS "RPG"
FROM Player_Stat ps
WHERE ps.player_id = 1629029;

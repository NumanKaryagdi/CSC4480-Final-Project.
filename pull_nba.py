import pandas as pd
from nba_api.stats.static import teams
from nba_api.stats.endpoints import leaguedashplayerstats

SEASON = "2025-26"
TOP_N = 10      # players kept per team (by points per game)
MIN_GAMES = 20  # skip players with tiny samples

DIVISIONS = {
    "Atlantic":  ("East", ["BOS", "BKN", "NYK", "PHI", "TOR"]),
    "Central":   ("East", ["CHI", "CLE", "DET", "IND", "MIL"]),
    "Southeast": ("East", ["ATL", "CHA", "MIA", "ORL", "WAS"]),
    "Northwest": ("West", ["DEN", "MIN", "OKC", "POR", "UTA"]),
    "Pacific":   ("West", ["GSW", "LAC", "LAL", "PHX", "SAC"]),
    "Southwest": ("West", ["DAL", "HOU", "MEM", "NOP", "SAS"]),
}

rows, abbr_to_div = [], {}
for i, (name, (conf, abbrs)) in enumerate(DIVISIONS.items(), start=1):
    rows.append({"division_id": i, "name": name, "conference": conf})
    for a in abbrs:
        abbr_to_div[a] = i
division_out = pd.DataFrame(rows)

team_df = pd.DataFrame(teams.get_teams())
team_df["division_id"] = team_df["abbreviation"].map(abbr_to_div)
team_out = team_df.rename(columns={"id": "team_id", "nickname": "name"})[
    ["team_id", "division_id", "city", "name", "abbreviation"]
]

stats = leaguedashplayerstats.LeagueDashPlayerStats(
    season=SEASON, per_mode_detailed="PerGame", timeout=60
).get_data_frames()[0]
stats = stats[stats["GP"] >= MIN_GAMES]
stats = stats.sort_values("PTS", ascending=False).groupby("TEAM_ID").head(TOP_N)

names = stats["PLAYER_NAME"].str.split(" ", n=1, expand=True)
player_out = pd.DataFrame({
    "player_id": stats["PLAYER_ID"],
    "team_id": stats["TEAM_ID"],
    "fname": names[0],
    "lname": names[1].fillna(names[0]),
})
stat_out = pd.DataFrame({
    "player_id": stats["PLAYER_ID"],
    "season": SEASON,
    "points_per_game": stats["PTS"],
    "assists_per_game": stats["AST"],
    "rebounds_per_game": stats["REB"],
})

def q(v):
    if pd.isna(v):
        return "NULL"
    if isinstance(v, str):
        return "'" + v.replace("'", "''") + "'"
    return str(v)

def write_inserts(f, table, df):
    cols = ", ".join(df.columns)
    for row in df.itertuples(index=False):
        f.write(f"INSERT INTO {table} ({cols}) VALUES ({', '.join(q(v) for v in row)});\n")

with open("load_data.sql", "w", encoding="utf-8") as f:
    write_inserts(f, "Division", division_out)
    write_inserts(f, "Team", team_out)
    write_inserts(f, "Player", player_out)
    write_inserts(f, "Player_Stat", stat_out)
    f.write("COMMIT;\n")

print(len(team_out), "teams,", len(player_out), "players")

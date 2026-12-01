CREATE TABLE Division (
  division_id NUMBER(2) PRIMARY KEY,
  name        VARCHAR2(20) NOT NULL UNIQUE,
  conference  VARCHAR2(10) NOT NULL CHECK (conference IN ('East', 'West'))
);

CREATE TABLE Team (
  team_id      NUMBER(12) PRIMARY KEY,
  division_id  NUMBER(2) NOT NULL REFERENCES Division(division_id),
  city         VARCHAR2(30) NOT NULL,
  name         VARCHAR2(50) NOT NULL,
  abbreviation VARCHAR2(5) NOT NULL UNIQUE
);

CREATE TABLE Player (
  player_id NUMBER(10) PRIMARY KEY,
  team_id   NUMBER(12) NOT NULL REFERENCES Team(team_id),
  fname     VARCHAR2(40) NOT NULL,
  lname     VARCHAR2(40) NOT NULL
);

CREATE TABLE Player_Stat (
  player_id         NUMBER(10) NOT NULL REFERENCES Player(player_id),
  season            VARCHAR2(7) NOT NULL,
  points_per_game   NUMBER(4,1) NOT NULL CHECK (points_per_game >= 0),
  assists_per_game  NUMBER(4,1) NOT NULL CHECK (assists_per_game >= 0),
  rebounds_per_game NUMBER(4,1) NOT NULL CHECK (rebounds_per_game >= 0),
  PRIMARY KEY (player_id, season)
);

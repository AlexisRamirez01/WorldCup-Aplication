#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.
cat games.csv | grep -v "year,round,winner,opponent,winner_goals,opponent_goals" games.csv | while IFS=, read YEAR ROUND WINNER OPPONENT SCORE_W SCORE_P
do
  # First, insert the data for the teams

    # First, try to select any data of teams
    AVAILABLE_WTEAM=$($PSQL "SELECT team_id FROM teams WHERE name = '$WINNER'")
    AVAILABLE_OTEAM=$($PSQL "SELECT team_id FROM teams WHERE name = '$OPPONENT'")
    # If the data doesn't exist, insert the data
    if [[ -z $AVAILABLE_WTEAM ]]
    then
      RESULT_WINSERTION=$($PSQL "INSERT INTO teams(name) VALUES('$WINNER')")
      if [[ $RESULT_WINSERTION != 'INSERT 0 1' ]]
      then
        echo Algo salió terriblemente mal, debbugearme
        exit 1
      fi
    # Else, extract the team_id for database
    fi
    WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name = '$WINNER'")
    # Same but opponent data for don't create conflict in the insertions
    if [[ -z $AVAILABLE_OTEAM ]]
    then
      RESULT_OINSERTION=$($PSQL "INSERT INTO teams(name) VALUES('$OPPONENT')")
      if [[ $RESULT_OINSERTION != 'INSERT 0 1' ]]
      then
        echo Algo salió terriblemente mal, debbugearme paso 2
        exit 1
      fi
    fi
    OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name = '$OPPONENT'")

  
  # Last, insert the data for the games
  AVAILABLE_GAME=$($PSQL "SELECT year, round, winner_id, opponent_id, winner_goals, opponent_goals FROM games WHERE game_id IS NULL")
    # if the game data not exist
  if [[ -z $AVAILABLE_GAME ]]
  then
    # insert a new game data row
    RESULT_GINSERT=$($PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES($YEAR, '$ROUND', $WINNER_ID, $OPPONENT_ID, $SCORE_W, $SCORE_P)")
    if [[ $RESULT_GINSERT != 'INSERT 0 1' ]]
    then
      echo Algo salió terriblemente mal, debugearme 3
      exit 1
    fi
  fi
done
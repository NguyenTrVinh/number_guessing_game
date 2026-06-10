#!/bin/bash
PSQL="psql -X --username=freecodecamp --dbname=number_guess -t --no-align -c"
echo -e "\n~~Number guessing game~~\n"
SECRET_NUMBER=$((RANDOM % 1000 + 1))

echo "Enter your username:"
read USERNAME

PLAYER_ID=$($PSQL "SELECT player_id FROM players WHERE username='$USERNAME'")
if [[ -z $PLAYER_ID ]]
then
  INSERT_PLAYER=$($PSQL "INSERT INTO players(username) VALUES('$USERNAME')")
  echo Welcome, $USERNAME! It looks like this is your first time here.
else
  GAME_PLAYED=$($PSQL "SELECT COUNT(game_id) FROM games WHERE player_id=$PLAYER_ID")
  BEST_GAME=$($PSQL "SELECT MIN(number_of_guesses) FROM games WHERE player_id=$PLAYER_ID GROUP BY player_id")
  echo Welcome back, $USERNAME! You have played $GAME_PLAYED games, and your best game took $BEST_GAME guesses.
fi

echo "Guess the secret number between 1 and 1000:"
read NUMBER_GUESS
NUMBER_OF_GUESSES=0
PLAYER_ID=$($PSQL "SELECT player_id FROM players WHERE username='$USERNAME'")

GUESSING(){
NUMBER_OF_GUESSES=$((NUMBER_OF_GUESSES + 1))
if [[ ! $1 =~ ^[0-9]+$ ]]
then
  echo That is not an integer, guess again:
  read NUMBER_GUESS
  GUESSING $NUMBER_GUESS
elif [[ $1 -gt $SECRET_NUMBER ]]
then
  
  echo "It's lower than that, guess again:"
  read NUMBER_GUESS
  GUESSING $NUMBER_GUESS
elif [[ $1 -lt $SECRET_NUMBER ]]
then
  
  echo "It's higher than that, guess again:"
  read NUMBER_GUESS
  GUESSING $NUMBER_GUESS
elif [[ $1 == $SECRET_NUMBER ]]
then
  INSERT_INTO_GAMES=$($PSQL "INSERT INTO games (player_id, number_of_guesses) VALUES($PLAYER_ID, $NUMBER_OF_GUESSES)")
  echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"
fi
}


GUESSING $NUMBER_GUESS
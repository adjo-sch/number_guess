#!/bin/bash

# Database connection
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

# Ask for Username
echo "Enter your username:" 
read USERNAME

# Check if User exists, add to database if not
USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME'")
# new user
if [[ -z "$USER_ID" ]]
then 
  INSERT_USER=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME')")
  USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME'")
  echo "Welcome, $USERNAME! It looks like this is your first time here."
#returning user
else 
  GAMES_PLAYED=$($PSQL "SELECT COUNT(*) FROM games WHERE user_id='$USER_ID'")
  BEST_GAME=$($PSQL "SELECT MIN(guesses) FROM games WHERE user_id='$USER_ID' AND is_won = True")
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

# Main Game
SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))
GUESSES=0

echo "Guess the secret number between 1 and 1000:"

# Game Loop
while true
do
    read GUESS
    # check if GUESS is an Integer
    if ! [[ "$GUESS" =~ ^[0-9]+$ ]]
    then
      echo "That is not an integer, guess again:"
      continue
    fi
    ((GUESSES++))

    if [[ $GUESS -eq $SECRET_NUMBER ]]
    then
      # Spiel gewonnen
      INSERT_GAME=$($PSQL "INSERT INTO games(user_id, secret_number, guesses, is_won) VALUES($USER_ID, $SECRET_NUMBER, $GUESSES, TRUE)")
      echo "You guessed it in $GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"
      break
    elif [[ $GUESS -lt $SECRET_NUMBER ]]
    then
      echo "It's higher than that, guess again:"
    else
      echo "It's lower than that, guess again:"
    fi
done
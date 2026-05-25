#!/bin/bash

#PSQL connection db number_guess
PSQL="psql --username=freecodecamp --dbname=number_guess -t -A -q -c"

#Create tables in case don't exist
#$PSQL "CREATE TABLE IF NOT EXISTS users (
#       user_id SERIAL PRIMARY KEY,
#        username VARCHAR(22) NOT NULL
 #       );"
#
#$PSQL "CREATE TABLE IF NOT EXISTS games (
 #       game_id SERIAL PRIMARY KEY,
  #      user_id INT REFERENCES users(user_id),
   #     guesses INT NOT NULL
    #    )"

#Print text to terminal
echo "Enter your username:"
#Waits for user to enter info and store in USERNAME variable
read USERNAME

#Condition to check username 22 characters length
while [[ -z $USERNAME || ${#USERNAME} -gt 22 ]]
do
    echo "Enter your username:"
    read USERNAME
done
#Check if user exits in the database to return a response
USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME'")
#Check if variable is empty
if [[ -z $USER_ID ]]
then 
    #If user does not exists, then insert it to the table
    USER_ID=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME') RETURNING user_id")
    echo "Welcome, $USERNAME! It looks like this is your first time here."
else
    #If user exists, then query the information from that user
    USER_STATS=$($PSQL "
    SELECT u.username,
           COUNT(g.game_id),
           COALESCE(MIN(g.guesses), 0)
    FROM users u
    LEFT JOIN games g ON u.user_id = g.user_id
    WHERE u.user_id = $USER_ID
    GROUP BY u.username
  ")
IFS='|' read -r NAME GAMES BEST <<< "$USER_STATS"
echo "Welcome back, $NAME! You have played $GAMES games, and your best game took $BEST guesses."
fi

#Logic - Generate secret number
SECRET_NUMBER=$((1 + RANDOM % 1000))
TRIES=1
echo "Guess the secret number between 1 and 1000:"

#Condition Game Loop
while true
do
  read GUESS

  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
  elif [[ $GUESS -gt $SECRET_NUMBER ]]
  then
    echo "It's lower than that, guess again:"
    ((TRIES++))
  elif [[ $GUESS -lt $SECRET_NUMBER ]]
  then
    echo "It's higher than that, guess again:"
    ((TRIES++))
  else
    echo "You guessed it in $TRIES tries. The secret number was $SECRET_NUMBER. Nice job!"
    break
  fi
done

#Insert data / Save game to database
$PSQL "INSERT INTO games(user_id, guesses) VALUES($USER_ID, $TRIES)"

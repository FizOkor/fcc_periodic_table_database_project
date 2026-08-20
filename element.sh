#!/bin/bash

input="$1"

if [ -z "$input" ]; then
    echo "Please provide an element as an argument."
    exit 0
fi


PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"


if [[ "$input" =~ ^[0-9]+$ ]]; then
  # echo "Handling atomic number: $input"
  IFS='|' read -r SYMBOL NAME <<< $($PSQL "SELECT symbol, name FROM elements WHERE atomic_number=$input")
  if [[ -z $SYMBOL || -z $NAME ]]; then
    echo "I could not find that element in the database."
  else
    # echo -e "Symbol: $SYMBOL\nName: $NAME"
    TYPE=$($PSQL "SELECT t.type FROM types t INNER JOIN properties p ON t.type_id = p.type_id WHERE atomic_number=$input")
    IFS='|' read -r MASS BOILING_POINT MELTING_POINT <<< $($PSQL "SELECT atomic_mass, boiling_point_celsius, melting_point_celsius FROM properties WHERE atomic_number=$input")
    echo "The element with atomic number $input is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELTING_POINT celsius and a boiling point of $BOILING_POINT celsius."

  fi

elif [[ "$input" =~ ^[A-Z][a-z]?$ ]]; then
  # echo "Handling symbol: $input"
  IFS='|' read -r NUMBER NAME <<< $($PSQL "SELECT atomic_number, name FROM elements WHERE symbol='$input'")
  if [[ -z $NUMBER || -z $NAME ]]; then
    echo "I could not find that element in the database."
  else
    # echo -e "Number: $NUMBER\nName: $NAME"
    TYPE=$($PSQL "SELECT t.type FROM types t INNER JOIN properties p ON t.type_id = p.type_id WHERE atomic_number=$NUMBER")
    IFS='|' read -r MASS BOILING_POINT MELTING_POINT <<< $($PSQL "SELECT atomic_mass, boiling_point_celsius, melting_point_celsius FROM properties WHERE atomic_number=$NUMBER")
    echo "The element with atomic number $NUMBER is $NAME ($input). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELTING_POINT celsius and a boiling point of $BOILING_POINT celsius."
  fi

else
  # echo "Handling element name: $input"
  IFS='|' read -r NUMBER SYMBOL <<< $($PSQL "SELECT atomic_number, symbol FROM elements WHERE name='$input'")
  if [[ -z $NUMBER || -z $SYMBOL ]]; then
    echo "I could not find that element in the database."
  else
    IFS='|' read -r TYPE MASS BOILING_POINT MELTING_POINT <<< $($PSQL "SELECT t.type, p.atomic_mass, p.boiling_point_celsius, p.melting_point_celsius FROM types t INNER JOIN properties p ON t.type_id = p.type_id WHERE atomic_number=$NUMBER")
    echo "The element with atomic number $NUMBER is $input ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $input has a melting point of $MELTING_POINT celsius and a boiling point of $BOILING_POINT celsius."
  fi
fi
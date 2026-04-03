#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=salon --tuples-only --no-align -c"

echo -e "\n~~~~~ MY SALON ~~~~~\n"

SERVICE_MENU() {
  if [[ $1 ]]
  then
    echo -e "\n$1"
  else 
    echo Welcome to My Salon, how can I help you?
  fi

  echo -e "\n1) cut \n2) color \n3) perm \n4) style \n5) trim"

  # get option
  read SERVICE_ID_SELECTED
  SERVICE_OPTION=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED")

  #if option is not an available option
  if [[ -z $SERVICE_OPTION ]]
  then 
    SERVICE_MENU "I could not find that service. What would you like today?"
  else
    #if option is available ask for number
    echo -e "\nWhat's your phone number?"
    read CUSTOMER_PHONE

    CUSTOMER_QUERY=$($PSQL "SELECT * FROM customers WHERE phone = '$CUSTOMER_PHONE'")
    
    #check if number exists in database
    if [[ -z $CUSTOMER_QUERY ]]
    then
      # if not existing ask for name
      echo -e "\nI don't have a record for that phone number, what's your name?"
      read CUSTOMER_NAME

      # input name number in customers
      $PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME')"
    fi
    CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")
    CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE'")

    # if number existing in customers ask for time
    echo -e "\nWhat time would you like your $SERVICE_OPTION, $CUSTOMER_NAME?"
    read SERVICE_TIME

    # input name number service time in app table
    $PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')"

    # tell them you did 
    echo -e "\nI have put you down for a $SERVICE_OPTION at $SERVICE_TIME, $CUSTOMER_NAME."
  fi 
}

SERVICE_MENU

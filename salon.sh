#! /bin/bash

PSQL="psql --username=freecodecamp --dbname=salon -t --no-align -c"

MAIN_MENU() {
  echo -e "\n$1\n"
  echo -e "Which service would you like to appoint?:"

  # show services
  $PSQL "SELECT service_id, name FROM services" | while IFS="|" read SERVICE_ID SERVICE
  do
    echo "$SERVICE_ID) $SERVICE"
  done

  # read selection
  read SERVICE_ID_SELECTED

  # validate selection
  SERVICE_NAME="$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED")"
  if [[ -z $SERVICE_NAME ]]
  then
    MAIN_MENU "Please select one of our services"
  else
    # ask phone number
    echo -e "\nWhat's your phone number?"
    read CUSTOMER_PHONE

    # search customer by phone
    CUSTOMER_NAME="$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE'")"

    # if customer not found
    if [[ -z $CUSTOMER_NAME ]]
    then
      # ask customer name
      read CUSTOMER_NAME
      # insert new customer
      $PSQL "INSERT INTO customers(name, phone) VALUES('$CUSTOMER_NAME', '$CUSTOMER_PHONE')"
    fi

    # get existing customer_id
    CUSTOMER_ID="$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")"

    # ask service time
    echo -e "\nEnter appointment time:"
    read SERVICE_TIME
    
    # insert appointment
    $PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')"
    # show confirmation message
    echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
  fi
}

MAIN_MENU "~ Welcome to my salon! ~"
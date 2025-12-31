#!/bin/bash
#
# Simple Linux user management script
# Requires root privileges to run
#

# Check if the script is run as root
if [ "$EUID" -ne 0 ]; then
    echo "Please run as admin (root)"
    exit 0
fi

# Count the number of users who have bash as their shell
numberOfUsers=$( grep "bash" /etc/passwd | wc -l)
# Variable to store the max length for formatting output
standar=0

# Function to get specific field from the nth user line in /etc/passwd with bash shell
getAllUser(){
    local user=$( grep "bash" /etc/passwd | head -$1 | tail -1)
    local data=$(echo $user | cut -d ":" -f$2)
    echo $data
}

# Function to display users in a formatted table
showUsers(){

    # Determine the maximum length of usernames for formatting columns
    setLength(){
        for (( j=1 ; j <= numberOfUsers ; j++))
        do
            local a=$(getAllUser $j 1)
            if (( ${#a} > $standar )); then
                standar=${#a}
            fi
        done
    }

    # Function to pad a string with spaces to align with the max length
    setSpace(){
        local a=$1
        local length=${#a}
        local space=$(( standar - length ))

        for (( ii=0 ; ii < space ; ii++))
        do
            a="$a "
        done

        echo "$a"
    }

    # Print the header line of the table with column names
    firstLin(){
        name=$(setSpace "NAME")
        id=$(setSpace "ID")
        gid=$(setSpace "GID")
        printf "| $name | $id | $gid | \n"
        printLine
    }

    # Print a separator line made of dashes
    printLine(){
        line=""
        local numberOfline=$(( (standar + 2) * 3 + 4 ))
        for ((k=0 ; k < numberOfline ; k++))
        do
            line="-$line"
        done
        echo $line
    }

    setLength
    printLine
    firstLin

    # Loop through all users and print their info formatted
    for (( i=1 ; i <= $numberOfUsers ; i++ ))
    do
        local userName=$(getAllUser $i 1)
        local Full=$(setSpace $userName)
        local ID=$(getAllUser $i 3)
        local fID=$(setSpace $ID)
        local GID=$(getAllUser $i 4)
        local FGID=$(setSpace $GID)
        printf "| $Full | $fID | $FGID | \n"
    done
    printLine
}

# Main menu and functionality handler
main() {
    echo "Enter a number"
    echo "1: create a user"
    echo "2: delete a user"
    echo "3: show the users"
    echo "4: make a sudo user"
    echo "5: delete a user from sudo"
    echo "6: show the sudo users"
    echo "7: lock a user"
    echo "8: unlock a user"
    read num

    case $num in 
    1)
        # Create a new user with password
        echo "Enter the username"
        read username
        echo "Enter the password"
        read -s password

        if useradd -m -s "/bin/bash" "$username" && echo "$username:$password" | chpasswd &>/dev/null; then
            echo "The user created successfully"
        else
            echo "Error: the username might be already taken"
        fi
        ;;
    2)
        # Delete a user, optionally with home folder
        echo "Enter the username"
        read userDel
        
        echo "Do you want to delete the home folder of the user (Y/n)?"
        read typeOfDelete

        if [ "$typeOfDelete" = "y" ] || [ "$typeOfDelete" = "Y" ] || [ -z "$typeOfDelete" ]; then
            if userdel -r "$userDel" &>/dev/null; then
                echo "The user was deleted"
            else 
                echo "Error: the username not found"
            fi
        else
            if userdel "$userDel" &>/dev/null; then
                echo "The user $userDel was deleted without deleting the home folder"
            else 
                echo "Error: the username not found"
            fi
        fi
        ;;
    3)
        # Show users with bash shell in a formatted table
        showUsers
        ;;
    4)
        # Add user to sudo group
        echo "Enter the username"
        read UserAdd
        if gpasswd -a "$UserAdd" sudo &>/dev/null; then
            echo "The sudo list is updated"
        else 
            echo "Please check the username or if it was already in the sudo group"
        fi
        ;;
    5)
        # Remove user from sudo group
        echo "Enter the username"
        read UserDel
        if gpasswd -d "$UserDel" sudo &>/dev/null; then
            echo "The sudo list is updated"
        else 
            echo "Please check the username or if it was not in the sudo group"
        fi
        ;;
    6)
        # Show members of sudo group
        getent group sudo
        ;;
    7)
        # Lock a user account
        echo "Enter the username"
        read lockUser
        if passwd -l "$lockUser" &>/dev/null; then
            echo "The user $lockUser is locked"
        else
            echo "The user not found"
        fi
        ;;
    8)
        # Unlock a user account
        echo "Enter the username"
        read unLockUser
        if passwd -u "$unLockUser" &>/dev/null; then
            echo "The user $unLockUser is unlocked"
        else
            echo "The user not found"
        fi
        ;;
    *)
        # Invalid option
        echo "The number is not correct"
        ;;
    esac
}

# Run the main function to start the script
main
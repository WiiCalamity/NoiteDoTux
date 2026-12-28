#!/bin/bash
source ASCIIs.sh # Imports functions defined by ASCIIs.sh
# EVERYTHING IS A FUNCTION AAAAAAAAAAAAA
################################################
# __      __        _       _     _            #
# \ \    / /       (_)     | |   | |           #
#  \ \  / /_ _ _ __ _  __ _| |__ | | ___  ___  #
#   \ \/ / _` | '__| |/ _` | '_ \| |/ _ \/ __| #
#    \  / (_| | |  | | (_| | |_) | |  __/\__ \ #
#     \/ \__,_|_|  |_|\__,_|_.__/|_|\___||___/ #
#                                              #
################################################

declare -i charge=100
declare -i MAX_CHARGE=100
declare -i temperature=100
declare -i MAX_TEMPERATURE=100
declare -i currentCam=1
declare -i SECONDS
declare -i timeTick=1
declare -i LUCK_FACTOR=4
declare -i AI_TEST=20
declare -i MOVE_INTERVAL=5
declare    RED=$(tput setaf 1)
declare    NORMAL=$(tput sgr0)
declare -A room=(
        [0]="od" # Other door
        [1]="md" # Main Door
        [2]="wi" # Window
        [3]="ov" # Oven
        [4]="cm" # Camera
        [index]=2
        [value]="wi" # To keep track of em =)
)
declare -A freedo=(
        [path0]="31"
        [path1]="32"
        [path2]="33"
        [path3]="41"
        [path4]="42"
        [path5]="wi"
        [path6]="md"
        [pathIndex]=-1
        [pathValue]="00"
        [isQueuedToMove]=0
        [failNextMove]=0
        [aiLevel]=20
)
declare -A kiki=(
        [path0]="31"
        [path1]="32"
        [path2]="33"
        [path3]="41"
        [path4]="42"
        [path5]="wi"
        [path6]="md"
        [pathIndex]=-1
        [pathValue]="00"
        [isQueuedToMove]=0
        [failNextMove]=0
        [aiLevel]=20
)
declare -A botPosition=(
        [beastie]=00
        [duke]=00
        [freedo]=00
        [gnu]=00
        [kiki]=00
        [konqi]=00
        [replicant]=00
        [tux]=00
)

#################################################
#  ______                _   _                  #
# |  ____|              | | (_)                 #
# | |__ _   _ _ __   ___| |_ _  ___  _ __  ___  #
# |  __| | | | '_ \ / __| __| |/ _ \| '_ \/ __| #
# | |  | |_| | | | | (__| |_| | (_) | | | \__ \ #
# |_|   \__,_|_| |_|\___|\__|_|\___/|_| |_|___/ #
#                                               #
#################################################

################
# Bot Behavior #
################

shouldBotsMove() {  # More like "is it the appropriate time for the bots to move?"
        if [[ ${timeTick} -ne ${SECONDS} ]] && [[ $((timeTick%MOVE_INTERVAL)) -eq 0 ]]; then
                printf "True"
        fi
}

resetFreedo() {
        freedo[failNextMove]=1
        freedo[pathIndex]=0
        freedo[pathValue]="${freedo[path0]}"
        botPosition[freedo]=${freedo[pathValue]}
}

moveFreedo() {
        [[ ${freedo[pathValue]} = "md" ]] && endGame "freedo"

        freedo[pathIndex]=$((freedo[pathIndex]+1))
        local n=${freedo[pathIndex]}
        freedo[pathValue]="${freedo[path${n}]}"
        botPosition[freedo]=${freedo[pathValue]}
}

evaluateFreedo() {
        if [[ ${isMaindoorFlashed} -eq 1 ]] && [[ ${freedo[pathValue]} = "md" ]]; then
                resetFreedo
                return
        fi

        if [[ ${freedo[failNextMove]} -eq 1 ]] && [[ $(shouldBotsMove) ]]; then
                # This check prevents Freedo from zooming past the window if
                # the player looks away at an unlucky timing.
                freedo[failNextMove]=0
                return
        fi

        if [[ ${room[value]} = "wi" ]] && [[ ${freedo[pathIndex]} -ge 4 ]] \
        && [[ ${freedo[pathIndex]} -le 5 ]]; then # Bar Freedo if player is looking at window
                if [[ $((RANDOM%AI_TEST)) -le ${freedo[aiLevel]} ]] && [[ $(shouldBotsMove) ]]; then
                    freedo[isQueuedToMove]=1
                fi
                return
        fi

        if [[ $((RANDOM%AI_TEST)) -le ${freedo[aiLevel]} ]] && [[ $(shouldBotsMove) ]] \
        && [[ ${freedo[isQueuedToMove]} -eq 0 ]]; then
                moveFreedo
        elif [[ ${freedo[isQueuedToMove]} -eq 1 ]] && [[ ${room[value]} != "wi" ]]; then
                freedo[isQueuedToMove]=0
                freedo[failNextMove]=1
                moveFreedo
        fi
}

#####################
# General Mechanics #
#####################

controlCharge() {
        [[ ${charge} -lt ${MAX_CHARGE} ]] && [[ $((RANDOM%LUCK_FACTOR)) -ge 1 ]] && charge+=1
}

controlTemperature() {
        if [[ ${room[value]} = "ov" ]] && [[ ${temperature} -le ${MAX_TEMPERATURE} ]]; then
                [[ $((RANDOM%LUCK_FACTOR)) -ge 1 ]] && temperature+=3
        else
                [[ $((RANDOM%LUCK_FACTOR)) -ge 1 ]] && temperature+=-2
        fi
}

callMechanics() {
        # Calls the functions that control the mechanics.
        # It's a hub of functions! Awesumsaucez!
        if [[ ${timeTick} -ne ${SECONDS} ]]; then
                controlCharge
                #controlTemperature
        fi
            evaluateFreedo
            timeTick=${SECONDS}
            isMaindoorFlashed=0
}

endGame() {
        clear
        ascii_jumpscare_"${1}"
        clear
        printf "${RED}GAME OVER${NORMAL}\n"
        sleep 2
        read -p "Play again?? " input
        exec $0
}

getMask() {
        # Mask is a filtered version of botPosition to show
        # the correct ASCII art to the player.
        local mask
        for bot in ${!botPosition[@]}; do # For <bot> in the KEYS of botPosition
                if [[ "${botPosition[bot]}" = "${room[value]}" ]]; then
                        mask+="-${room[value]}"
                else
                        mask+="-00"
                fi
        done
        printf "%s" "${mask}"
}

getCamMask() {
        local camMask
        for position in ${botPosition[@]}; do
            if [[ ${position} -ge $((currentCam*10)) ]] \
            && [[ ${position} -le $((currentCam*10+9)) ]]; then
                    camMask+="-${position}"
            else
                    camMask+="-00"
            fi
        done
        printf "%s" "${camMask}"
}

###########################
# Office and visual stuff #
###########################

flashMaindoor() {
        if [[ ${charge} -ge 35 ]]; then
                ascii_maindoorFlash
                isMaindoorFlashed=1
                charge+=-35
                sleep 0.2
        fi
}

flashOtherdoor() {
        if [[ ${charge} -ge 35 ]]; then
                ascii_otherdoorFlash
                charge+=-35
                sleep 0.2
        fi
}


printInfo() {
        printf "Carga: %s%%\n" "${charge}"
        printf "Temperatura: %s%%\n" "${temperature}"
        echo keys: ${!freedo[@]}
        echo values: ${freedo[@]}
}

doCameraLoop() {
        room[index]=4
        room[value]="cm"
        input=
        while [[ ${input} != "s" ]]; do
                read -s -t 0.1 -n 1 input
                clear
                ascii_cam"${currentCam}""$(getCamMask)"
                [[ ${input} -ge 1 ]] && [[ ${input} -le 6 ]] && currentCam=${input}
                printInfo
                callMechanics
        done
        room[index]=2
}

doOfficeLoop() {
        while :; do
                read -s -t 0.1 -n 1 input
                clear
                ascii_"${room[value]}""$(getMask)"
                case ${input} in
                        a) [[ ${room[index]} -ge 1 ]] && room[index]=$((room[index]-1));;
                        s) [[ ${room[index]} -eq 2 ]] && doCameraLoop;;
                        d) [[ ${room[index]} -le 2 ]] && room[index]=$((room[index]+1));;
                        f) [[ ${room[index]} -eq 1 ]] && flashMaindoor
                        [[ ${room[index]} -eq 0 ]] && flashOtherdoor;;
                esac
                room[value]=${room[${room[index]}]} # Grabs the name of the room based on the index
                printInfo
                callMechanics
        done
}

####################################################
#  __  __       _         __  __                   #
# |  \/  | __ _(_)_ __   |  \/  | ___ _ __  _   _  #
# | |\/| |/ _` | | '_ \  | |\/| |/ _ \ '_ \| | | | #
# | |  | | (_| | | | | | | |  | |  __/ | | | |_| | #
# |_|  |_|\__,_|_|_| |_| |_|  |_|\___|_| |_|\__,_| #
#                                                  #
####################################################
# TBA


SECONDS=1
doOfficeLoop

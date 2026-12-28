#!/bin/bash
# NoiteDoTux.sh

# TODO
# [ ] navegacao
# [ ] cameras
# [ ] bots
# [ ] flashes
# [ ] temperatura
# [ ] tempo

MOVE_INTERVAL=5

ROOM_COUNT=4
currentRoom=1
MAIN_DOOR=0
GLASS_PANE=1
VENT=2
BACK_DOOR=3
FURNACE=4

CAM_COUNT=9
onCamera=0
currentCam=1
onFurnace=0
camera() {
        if [[ ${input} -ge 1 ]] && [[ ${input} -le ${CAM_COUNT} ]]; then
                currentCam=${input}
        elif [[ "${input}" = "s" ]]; then
                onCamera=0
        fi
        printf "Camera: ${currentCam}"
}

office() {
        case "${input}" in
                a) [[ ${currentRoom} -gt ${MAIN_DOOR} ]] && currentRoom=$((currentRoom-1))
                ;;
                s) [[ ${currentRoom} -eq ${GLASS_PANE} ]] && onCamera=1
                ;;
                d) [[ ${currentRoom} -lt ${FURNACE} ]] && currentRoom=$((currentRoom+1))
                ;;
                f)# [[ ${currentRoom} -eq ${MAIN_DOOR} ]] && flash TODO

                ;;
        esac
        printf "Office: ${currentRoom}"
}

main() {
        while :; do
                read -s -t 0.1 -n 1 input
                clear

                [[ ${onCamera} -eq 1 ]] && camera || office
                
                moveIntervalIsValid=0
                timePassed=0
                if [[ ${timeTick} -ne ${SECONDS} ]]; then
                        timePassed=1
                        if [[ $((timeTick%MOVE_INTERVAL)) -eq 0 ]]; then
                                moveIntervalIsValid=1
                        fi
                fi
                timeTick=${SECONDS}
        done
}

main

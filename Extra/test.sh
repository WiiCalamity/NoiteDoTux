#!/bin/bash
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
for bot in ${!botPosition[@]}; do
    printf "%s " "${bot}"
done
#declare -i i=0
#while :; do
#    read -s -t 0 -n 1 input
#    #clear
#
#    i+=1; echo "i: $i"
#    echo "SECONDS: $SECONDS"
#    sleep 0.1 # Use this method if I need an alternative way to count time
#    [[ -z $input ]] && echo "null"
#    echo "$input"
#done

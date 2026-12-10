#!/bin/bash

dns=8.8.8.8
fisier=/etc/hosts
if [ $# -ge 1 ]; then
    dns=$1
fi
if [ $# -ge 2 ]; then
    fisier=$2
fi

verifica() {
    gasite=0
    corect=0
    for cuv in `nslookup $1 $3 2>/dev/null | grep "^Address"`; do
        case $cuv in
            Address:|*#*) ;;
            *)
                gasite=1
                if [ "$cuv" = "$2" ]; then
                    corect=1
                fi
                ;;
        esac
    done
    if [ $gasite -eq 0 ]; then
        return 2
    elif [ $corect -eq 0 ]; then
        return 1
    fi
    return 0
}

cat $fisier | while read ip nume rest; do
    case $ip in
        ""|\#*|*:*|127.*) continue ;;
    esac

    for n in $nume $rest; do
        case $n in
            \#*) break ;;
        esac
        verifica $n $ip $dns
        rezultat=$?
        if [ $rezultat -eq 1 ]; then
            echo "Bogus IP for $n in $fisier!"
        elif [ $rezultat -eq 2 ]; then
            echo "Nu s-a putut rezolva $n (server $dns)"
        fi
    done
done

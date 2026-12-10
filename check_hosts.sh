#!/bin/bash

fisier=/etc/hosts
if [ $# -ge 1 ]; then
    fisier=$1
fi

cat $fisier | while read ip nume rest; do
    case $ip in
        ""|\#*|*:*|127.*) continue ;;
    esac

    for n in $nume $rest; do
        case $n in
            \#*) break ;;
        esac

        gasite=0
        corect=0
        for cuv in `nslookup $n 2>/dev/null | grep "^Address"`; do
            case $cuv in
                Address:|*#*) ;;
                *)
                    gasite=1
                    if [ "$cuv" = "$ip" ]; then
                        corect=1
                    fi
                    ;;
            esac
        done

        if [ $gasite -eq 0 ]; then
            echo "Nu s-a putut rezolva $n"
        elif [ $corect -eq 0 ]; then
            echo "Bogus IP for $n in /etc/hosts!"
        fi
    done
done

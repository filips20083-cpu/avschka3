#!/bin/bash
set -eu
cd /work/current
read -r red blue < <(python3 -c 'import json; p=json.load(open("status.json"))["printers"]; print(p["red"]["pid"],p["blue"]["pid"])')
count(){ find "$1" -name 'label_*.txt' | wc -l; }
show(){ ps -o pid,ppid,user,stat,ni,pcpu,time,args -p "$red,$blue"; }
measure(){ a=$(count red); b=$(count blue); sleep 15; echo "15 seconds: red=$(($(count red)-a)) blue=$(($(count blue)-b))"; }
set -x
show
ps -fp "$(ps -o ppid= -p "$red" | tr -d ' ')"
cat red/label_0001.txt
kill -STOP "$red"
show
count red; count blue
sleep 4
count red; count blue
kill -CONT "$red"
sleep 3
show
count red
kill -USR1 "$red"
sleep 2
tail -n 8 red.log
measure
renice 10 -p "$red"
show
measure
set +e
renice 0 -p "$red"
echo "renice exit=$?"
set -e
kill -TERM "$red"
kill -KILL "$blue"
sleep 2
ps -p "$red,$blue" || true
cat status.json
ls -l red/summary.json blue/printing.lock
ls -l blue/summary.json red/printing.lock || true
tail -n 4 red.log; tail -n 4 blue.log

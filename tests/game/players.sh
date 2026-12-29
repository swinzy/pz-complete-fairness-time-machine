#!/bin/bash
# Two real clients: joining, leaving, and an admin who applies sandbox options.
# Runs where pz-dev and a desktop for the clients are available.
set -e
mod=$(dirname "$(realpath "$0")")/../../Contents/mods/CompleteFairnessTimeMachine
trap 'pz-dev stop c2 || true; pz-dev stop c1 || true; pz-dev stop srv || true' EXIT

# expect INSTANCE MINUTES SECONDS: waits until this is the length of a day
expect() {
  local value end=$((SECONDS + $3))
  while :; do
    value=$(pz-dev run "$1" 'return math.floor(getGameTime():getMinutesPerDay() + 0.5)')
    [[ $value =~ (^|[^0-9.])$2(\.0)?($|[^0-9.]) ]] && { echo "ok: $1 has $2 minutes ($SECONDS s)"; return; }
    [ $SECONDS -lt $end ] || { echo "FAILED: $1 has $value, expected $2"; exit 1; }
    sleep 1
  done
}

pz-dev create server srv steam=off bridge=on
pz-dev create client c1 steam=off
pz-dev create client c2 steam=off
pz-dev mods install "$mod" -i srv -i c1 -i c2
pz-dev start srv --wait 5
pz-dev start c1 --join srv --wait 5
base=$(pz-dev run srv 'return getSandboxOptions():getDayLengthMinutes()' | grep -oE '[0-9]+' | head -1)
echo "base: $base minutes"
expect srv $((base * 4)) 10
expect c1 $((base * 4)) 15

echo "== c2 joins"
pz-dev start c2 --join srv --wait 5
expect srv $((base * 2)) 10
expect c1 $((base * 2)) 5
expect c2 $((base * 2)) 15

echo "== an admin applies other options"
name=$(pz-dev run c1 'return getPlayer():getUsername()' | tr -d '"' | tail -1)
pz-dev send srv "setaccesslevel \"$name\" admin"
sleep 2
pz-dev run c1 'local o = getSandboxOptions()
  o:getOptionByName("DayLength"):setValue(2)
  o:getOptionByName("CompleteFairnessTimeMachine.Curve"):setValue(2)
  o:sendToServer()'
for i in srv c1 c2; do expect $i 120 10; done

echo "== c2 leaves"
pz-dev stop c2
left=$SECONDS
expect srv 120 3
expect srv 480 80
[ $((SECONDS - left)) -ge 50 ] || { echo "FAILED: slower after only $((SECONDS - left)) s"; exit 1; }
expect c1 480 5
echo "all passed"

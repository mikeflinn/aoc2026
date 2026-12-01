#!/usr/bin/env bash
# Scaffold a new day: ./new.sh <day> [year]
# Creates src/dayNN.zig from the template and inputs/dayNN.txt.
# If AOC_SESSION is set (your adventofcode.com session cookie), the input is downloaded.
set -euo pipefail
cd "$(dirname "$0")"

day=${1:?usage: ./new.sh <day> [year]}
year=${2:-$(date +%Y)}
nn=$(printf '%02d' "$((10#$day))")
src="src/day$nn.zig"
inp="inputs/day$nn.txt"

if [[ -e $src ]]; then
  echo "$src already exists, leaving it alone"
else
  cp src/template.zig "$src"
  echo "created $src"
fi

if [[ -s $inp ]]; then
  echo "$inp already exists"
elif [[ -n ${AOC_SESSION:-} ]]; then
  curl -fsS -A "github.com/zig-aoc-scaffold via curl" \
    --cookie "session=$AOC_SESSION" \
    "https://adventofcode.com/$year/day/$((10#$day))/input" -o "$inp"
  echo "downloaded $inp"
else
  touch "$inp"
  echo "created empty $inp (set AOC_SESSION to auto-download)"
fi

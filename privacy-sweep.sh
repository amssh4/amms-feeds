#!/bin/sh
# Privacy sweep - one script, one owner (R&D), run by IT and by R&D on the same file.
# Usage: sh privacy-sweep.sh [urls-file]
# The urls file is one URL per line. Without it, the built-in list is used.
#
# Patterns are NOT stored in this repo. They come from the environment:
#   PRIVACY_PATS        an extended-regex alternation, e.g. 'one@x\.com|two@y\.com|\+201[0-9]+'
#   or PRIVACY_PATS_FILE  a file containing that same alternation on one line.
# If neither is set the sweep refuses to run and exits 2, because a sweep with no
# patterns reports "clean" for every surface and that is worse than no sweep.
TS=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

if [ -n "$PRIVACY_PATS" ]; then
  PATS="$PRIVACY_PATS"
  PATS_SRC="env"
elif [ -n "$PRIVACY_PATS_FILE" ] && [ -f "$PRIVACY_PATS_FILE" ]; then
  PATS=$(head -n 1 "$PRIVACY_PATS_FILE")
  PATS_SRC="file:$PRIVACY_PATS_FILE"
else
  echo "privacy-sweep: REFUSING TO RUN - no patterns." >&2
  echo "privacy-sweep: set PRIVACY_PATS (regex alternation) or PRIVACY_PATS_FILE (one line)." >&2
  echo "privacy-sweep: patterns are deliberately not kept in this repository." >&2
  exit 2
fi

if [ -z "$PATS" ]; then
  echo "privacy-sweep: REFUSING TO RUN - pattern source '$PATS_SRC' was empty." >&2
  exit 2
fi

LIST="$1"
if [ -n "$LIST" ] && [ -f "$LIST" ]; then
  URLS=$(grep -vE '^\s*(#|$)' "$LIST")
  SRC="file:$LIST"
else
  URLS="https://amms-holding.vercel.app/
https://amms-holding.vercel.app/companies.html
https://hg-lens.vercel.app/
https://hg-lens.vercel.app/proof.html
https://mdw-genz.vercel.app/
https://mdw-genz.vercel.app/products.html
https://payhip.com/GenSoluation
https://physioplaybook.wordpress.com/
https://physioplaybook.wordpress.com/free-one-page-clinical-references-for-physiotherapy-students/
https://raw.githubusercontent.com/amssh4/amms-feeds/HEAD/directory.json"
  SRC="builtin"
fi
echo "sweep $TS source=$SRC patterns=$PATS_SRC"
total=0; dirty=0
for u in $URLS; do
  body=$(curl -sL --max-time 25 "$u")
  code=$(printf '%s' "$body" | head -c 0; curl -sL -o /dev/null -w "%{http_code}" --max-time 25 "$u")
  hits=$(printf '%s' "$body" | grep -oiE "$PATS" | sort -u | tr '\n' ' ')
  n=$(printf '%s' "$body" | grep -oiE "$PATS" | wc -l | tr -d ' ')
  total=$((total+1))
  if [ "$n" != "0" ]; then dirty=$((dirty+1)); fi
  printf "%-95s http=%s hits=%s %s\n" "$u" "$code" "$n" "$hits"
done
echo "surfaces=$total with_hits=$dirty"

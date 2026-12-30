#!/bin/sh
# Privacy sweep - one script, one owner (R&D), run by IT and by R&D on the same file.
# Usage: sh privacy-sweep.sh [urls-file]
# The urls file is one URL per line. Without it, the built-in list is used.
# The built-in list is a floor, not an inventory: feed it the Vercel project list when that lands.
TS=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
PATS='ahmedmahmoudams@outlook\.com|ahmedmahmoudamms04@gmail\.com|ahmedmahmoudams\+|201018414369|Ahmed Mahmoud'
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
echo "sweep $TS source=$SRC"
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

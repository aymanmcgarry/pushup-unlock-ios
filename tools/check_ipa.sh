#!/bin/bash
# Reads the file that goes to Apple: tools/check_ipa.sh PalmsDown.ipa (or a built PalmsDown.app with --unsigned)
# Every program that links a Screen Time framework must carry the Family Controls permission, and only our four may link one.
set -euo pipefail
expected="Monitor PalmsDown ShieldAction ShieldFace"
if [[ $1 == *.ipa ]]; then
  folder=$(mktemp -d); trap 'rm -rf "$folder"' EXIT
  unzip -q "$1" -d "$folder"; app=$(ls -d "$folder"/Payload/*.app)
else app=$1; fi
found=()
while IFS= read -r file; do
  file -b "$file" | grep -q "Mach-O" || continue
  name=$(basename "$file")
  linked=$(otool -L "$file" | grep -oE "(FamilyControls|ManagedSettingsUI|ManagedSettings|DeviceActivity)\.framework" | sort -u | tr '\n' ' ' || true)
  [ -n "$linked" ] || { echo "$name: no Screen Time"; continue; }
  found+=("$name"); echo "$name: $linked"
  [ "${2:-}" = --unsigned ] && continue
  rights=$(codesign -d --entitlements - --xml "$file" 2>/dev/null | plutil -convert json -o - -)
  echo "  signed with: $rights"
  grep -q '"com.apple.developer.family-controls":true' <<< "$rights" || { echo "MISSING PERMISSION in $name"; exit 1; }
done < <(find "$app" -type f -perm -u+x)
list=$(printf '%s\n' "${found[@]}" | sort | tr '\n' ' ' | sed 's/ $//')
[ "$list" = "$expected" ] || { echo "UNEXPECTED PROGRAMS: $list"; exit 1; }
echo "SCREEN TIME PROGRAMS: $list"

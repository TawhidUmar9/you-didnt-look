#!/bin/bash
# Export every preset and pack each one for release:  tools/build.sh [preset name ...]
# Needs Godot 4.7.1 with its export templates, zip and tar. The results are in builds/.
set -eu
cd "$(dirname "$0")/.."
GODOT=${GODOT:-godot}
VERSION=$(sed -n 's/^config\/version="\(.*\)"/\1/p' project.godot)
OUT=$PWD/builds
mkdir -p "$OUT"
touch "$OUT/.gdignore"
"$GODOT" --headless --path . --import > /dev/null
"$GODOT" --headless --path . --script tools/licenses.gd -- "$OUT/LICENSES.txt" > /dev/null
cp LICENSE "$OUT/LICENSE.txt"

if [ $# -eq 0 ]; then
	mapfile -t presets < <(sed -n 's/^name="\(.*\)"/\1/p' export_presets.cfg)
else
	presets=("$@")
fi

for preset in "${presets[@]}"; do
	id=$(echo "$preset" | tr 'A-Z ' 'a-z-')
	pack="$OUT/YouDidntLook-$VERSION-$id"
	tmp=$(mktemp -d "$OUT/.$id.XXXX")
	case $id in
		windows*) file=YouDidntLook.exe ;;
		linux*) file=YouDidntLook.${id#linux-} ;;
		macos) file=YouDidntLook.zip ;;
		web) file=index.html ;;
	esac
	"$GODOT" --headless --path . --export-release "$preset" "$tmp/$file" > "$tmp.log" 2>&1 || { cat "$tmp.log"; exit 1; }
	[ -s "$tmp/$file" ] || { cat "$tmp.log"; exit 1; }
	rm -f "$tmp.log" "$pack.zip" "$pack.tar.gz"
	case $id in
		macos)      # Godot has already zipped and signed the app: only add the licences
			mv "$tmp/$file" "$pack.zip"
			(cd "$OUT" && zip -q "$pack.zip" LICENSE.txt LICENSES.txt) ;;
		linux*)
			cp "$OUT"/LICENSE*.txt "$tmp/"
			tar -C "$tmp" --owner=0 --group=0 -czf "$pack.tar.gz" "$file" LICENSE.txt LICENSES.txt ;;
		*)
			cp "$OUT"/LICENSE*.txt "$tmp/"
			(cd "$tmp" && zip -qr "$pack.zip" .) ;;
	esac
	rm -r "$tmp"
	ls -sh "$pack".*
done
rm "$OUT"/LICENSE*.txt
(cd "$OUT" && sha256sum YouDidntLook-"$VERSION"-* > SHA256SUMS.txt)

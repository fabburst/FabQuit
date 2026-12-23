#!/bin/sh
# Builds, signs and publishes a release: GitHub release + Sparkle appcast + Homebrew cask.
# The Sparkle private key lives outside the repo, in ~/.config/fabquit/sparkle_ed25519_private.
set -e
cd "$(dirname "$0")"
VERSION=$(sed -n 's/^VERSION=//p' build.sh)
KEY=~/.config/fabquit/sparkle_ed25519_private
ZIP="build/FabQuit-v$VERSION.zip"
URL="https://github.com/fabburst/FabQuit/releases/download/v$VERSION/FabQuit-v$VERSION.zip"

./scripts/test.sh
./build.sh
rm -f "$ZIP" && ditto -c -k --keepParent build/FabQuit.app "$ZIP"
SIG=$(vendor/Sparkle/bin/sign_update -f "$KEY" "$ZIP")   # sparkle:edSignature="…" length="…"
SHA=$(shasum -a 256 "$ZIP" | cut -d' ' -f1)

cat > appcast.xml <<XML
<?xml version="1.0" encoding="utf-8"?>
<rss version="2.0" xmlns:sparkle="http://www.andymatuschak.org/xml-namespaces/sparkle">
  <channel>
    <title>FabQuit</title>
    <item>
      <title>FabQuit $VERSION</title>
      <pubDate>$(LC_ALL=C date -u "+%a, %d %b %Y %H:%M:%S +0000")</pubDate>
      <sparkle:version>$VERSION</sparkle:version>
      <sparkle:shortVersionString>$VERSION</sparkle:shortVersionString>
      <sparkle:minimumSystemVersion>26.0</sparkle:minimumSystemVersion>
      <link>https://github.com/fabburst/FabQuit/releases/tag/v$VERSION</link>
      <enclosure url="$URL" $SIG type="application/octet-stream"/>
    </item>
  </channel>
</rss>
XML

sed "s/@VERSION@/$VERSION/; s/@SHA@/$SHA/" docs/release-notes.md > build/notes.md
gh release create "v$VERSION" "$ZIP" --title "FabQuit v$VERSION" --notes-file build/notes.md

git add appcast.xml && git commit -m "Appcast for v$VERSION" && git push

# Homebrew cask in fabburst/homebrew-tap
TAP=build/homebrew-tap
rm -rf "$TAP" && gh repo clone fabburst/homebrew-tap "$TAP" -- -q
sed "s/@VERSION@/$VERSION/; s/@SHA@/$SHA/" Casks/fabquit.rb > "$TAP/Casks/fabquit.rb"
git -C "$TAP" add Casks/fabquit.rb
git -C "$TAP" commit -m "fabquit $VERSION" && git -C "$TAP" push
echo "Released v$VERSION ($SHA)"

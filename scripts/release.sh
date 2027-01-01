#!/bin/sh
# Prepare a release: bump the version, refresh translations, commit and tag.
# Nothing is pushed; the commands to publish are printed at the end.
#
# Usage: scripts/release.sh VERSION   (for example 1.9.8)
set -e

version=$1
cd "$(dirname "$0")/.."

fail() { echo "release: $*" >&2; exit 1; }

[ -n "$version" ] || fail "usage: $0 VERSION"
[ "$(git rev-parse --abbrev-ref HEAD)" = master ] || fail "not on master"
[ -z "$(git status --porcelain)" ] || fail "the working tree is not clean"
git rev-parse -q --verify "refs/tags/$version" >/dev/null && fail "tag $version already exists"
grep -qxF "Version $version" NEWS || fail "NEWS has no 'Version $version' section"
# appstreamcli, run by the Meson build, cannot parse anything but a date
grep -A2 -xF "Version $version" NEWS | grep -qE '^Released: [0-9]{4}-[0-9]{2}-[0-9]{2}$' ||
    fail "the NEWS section for $version has no 'Released: YYYY-MM-DD' line"

sed -i "s/^\(    version: '\)[^']*'/\1$version'/" meson.build
sed -i "s/^\(enum APPLICATION_VERSION = \"\)[^\"]*\"/\1$version\"/" source/gx/tilix/constants.d
grep -q "version: '$version'" meson.build || fail "could not set the version in meson.build"
grep -q "APPLICATION_VERSION = \"$version\"" source/gx/tilix/constants.d || fail "could not set the version in constants.d"

./scripts/extract-strings.sh
git commit -a -m "Release version $version"

# Sign when a key is configured, otherwise make an annotated tag
if [ -n "$(git config user.signingkey)" ]; then
    git tag -s -m "Release $version" "$version"
else
    git tag -a -m "Release $version" "$version"
fi

cat <<EOF
Tagged $version. Check the commit, then publish with:
  git push origin master "$version"
  gh release create "$version" --draft --title "$version" --notes-from-tag
EOF

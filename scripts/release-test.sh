#!/bin/sh
# Tests scripts/release.sh against local bare repositories and a stub npm: sh scripts/release-test.sh [path/to/release.sh]
# A release pushes Codeberg first and then GitHub, and a refusal by the first must leave the second untouched.
set -u
script="$(cd "$(dirname "${1:-$(dirname "$0")/release.sh}")" && pwd)/$(basename "${1:-release.sh}")"
root="$(mktemp -d)"; trap 'rm -rf "$root"' EXIT
fail=0
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: wanted '$3', got '$2'"; fail=1; fi; }

# A stub npm: `view` finds nothing (the version is not published), `run` runs the package's script of that name, as npm does.
mkdir "$root/bin"
cat > "$root/bin/npm" <<'STUB'
#!/bin/sh
case "$1" in
  view) exit 1 ;;
  run) name="$2"; shift 2; [ "${1:-}" = "--if-present" ] && shift; sh -c "$(node -p "require('./package.json').scripts?.['$name'] ?? ''")" ;;
esac
STUB
chmod +x "$root/bin/npm"

# setup NAME [PRERELEASE]: a working repository on main with two push addresses, first and second, both bare.
setup() {
  w="$root/$1"; git init -q -b main "$w"; git init -q --bare "$w-first.git"; git init -q --bare "$w-second.git"
  cd "$w"; git config user.email t@t; git config user.name t
  git remote add origin "$w-first.git"; git remote set-url --add --push origin "$w-first.git"; git remote set-url --add --push origin "$w-second.git"
  printf '{"name":"@beltype/release-test","version":"9.9.9","scripts":{"prerelease":"%s"}}\n' "${2:-true}" > package.json
  printf '# Changelog\n\n## 9.9.9 — 2026-01-01\n' > CHANGELOG.md
  git add . && git commit -q -m first
}
refs() { git -C "$1" for-each-ref --format='%(refname:short)' | tr '\n' ' '; }
run() { PATH="$root/bin:$PATH" sh "$script" "$@" >"$root/out" 2>&1; echo $?; }

setup refused; printf '#!/bin/sh\necho refused by the first address >&2\nexit 1\n' > "$w-first.git/hooks/pre-receive"; chmod +x "$w-first.git/hooks/pre-receive"
check "the first address refuses: the release fails" "$(run | sed 's/^[1-9][0-9]*$/nonzero/')" nonzero
check "the first address refuses: the second receives nothing" "$(refs "$root/refused-second.git")" ""
check "the first address refuses: no tag is left behind" "$(git tag)" ""

setup late; printf '#!/bin/sh\nexit 1\n' > "$w-second.git/hooks/pre-receive"; chmod +x "$w-second.git/hooks/pre-receive"
check "the second address refuses: the release fails" "$(run | sed 's/^[1-9][0-9]*$/nonzero/')" nonzero
check "the second address refuses: the first keeps what it took, and the tag stays" "$(refs "$root/late-first.git")|$(git tag)|$(refs "$root/late-second.git")" "main v9.9.9 |v9.9.9|"

setup accepted
check "both accept: the release succeeds" "$(run)" 0
check "both accept: the first has main and the tag" "$(refs "$root/accepted-first.git")" "main v9.9.9 "
check "both accept: the second has main and the tag" "$(refs "$root/accepted-second.git")" "main v9.9.9 "

setup elsewhere; git checkout -q -b topic
check "HEAD is not main: the release fails" "$(run | sed 's/^[1-9][0-9]*$/nonzero/')" nonzero
check "HEAD is not main: nothing is pushed and no tag is made" "$(refs "$root/elsewhere-first.git")$(git tag)" ""

setup red false
check "the package's own checks fail: the release fails" "$(run | sed 's/^[1-9][0-9]*$/nonzero/')" nonzero
check "the package's own checks fail: no tag, nothing pushed" "$(refs "$root/red-first.git")$(git tag)" ""

exit $fail

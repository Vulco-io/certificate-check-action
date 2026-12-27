#!/usr/bin/env bash
# Asks vulco.io to look at each host from outside. A clear "no" fails the step. No clear answer is a warning, never a pass.
set -u
[[ ${REQUIRE:-} =~ ^[A-Za-z0-9]+(,[A-Za-z0-9]+)*$ ]] || { echo "::error::'require' can only hold names such as trust2027,cert30,pq"; exit 1; }
failed=0 checked=0
# GitHub reads "%" and line breaks in a message as its own codes. Written so that the old bash on Mac runners agrees.
percent='%' newline=$'\n' return=$'\r'
line() { local text=${1//"$percent"/%25}; text=${text//"$return"/}; text=${text//"$newline"/%0A}; printf '%s' "$text"; }
set -f
for host in ${HOSTS:-}; do
  [[ $host =~ ^[A-Za-z0-9]([A-Za-z0-9.-]*[A-Za-z0-9])?$ ]] || { echo "::error::Not a host name: $(line "$host")"; failed=1; continue; }
  checked=$((checked + 1))
  for try in 1 2 3; do
    answer=$(curl -sS -m 60 -A 'vulco-certificate-action' -H 'x-vulco-from: github-action /' -w '\n%{http_code}' "${SERVICE:-https://vulco.io/pq}/$host?require=$REQUIRE" 2>&1)
    code=${answer##*$'\n'} text=${answer%$'\n'*}
    # The service ends its sentence with a line break, which would show as %0A.
    while [[ $text == *[$'\r\n'] ]]; do text=${text%?}; done
    [[ $code == 429 && $try -lt 3 ]] || break
    sleep "${WAIT:-20}"
  done
  case $code in
    200) echo "$host: ok" ;;
    417) echo "::error title=$host::$(line "$text")"; failed=1 ;;
    400) echo "::error title=$host::$(line "$text")"; failed=1 ;;
    # The check itself is gone from this address. Saying "no clear answer" would keep this step green for ever.
    30[1278]|404|410) echo "::error title=$host::The check has moved, so nothing was checked. Update this action."; failed=1 ;;
    *) echo "::warning title=$host::No clear answer, so this is not a pass. $(line "$text")" ;;
  esac
done
[[ $checked -gt 0 ]] || { echo "::error::Add at least one host name to 'hosts'"; exit 1; }
if [[ $failed == 1 ]]; then echo "What to do with each provider: https://vulco.io/guides/p-256-certificate-authorities-march-2027?ref=github-action"; fi
exit $failed

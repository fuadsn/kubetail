# Exercise the real Zsh completion widget in an isolated, non-configured shell.
# ZDOTDIR and PATH are set by the caller; no user config or cluster is used.
zmodload zsh/zpty || exit 1
zpty -b shell zsh -i || exit 1
trap 'zpty -d shell 2>/dev/null' EXIT
local buffer=''
for i in {1..100}; do
    if zpty -r -t shell line; then buffer+=$line; fi
    [[ $buffer == *ZPROMPT\>* ]] && break
    sleep 0.05
done
[[ $buffer == *ZPROMPT\>* ]] || exit 2
zpty -w -n shell "$1"$'\t\x18\x10'
buffer=''
for i in {1..100}; do
    if zpty -r -t shell line; then buffer+=$line; fi
    if [[ $buffer == *'<BUFFER>'*'</BUFFER>'* ]]; then
        buffer=${buffer#*'<BUFFER>'}
        print -r -- "${buffer%%'</BUFFER>'*}"
        exit 0
    fi
    sleep 0.05
done
print -r -- "$buffer" >&2
exit 3

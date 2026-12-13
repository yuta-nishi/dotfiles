# zsh's precmd_functions/chpwd_functions are unknown to shellcheck.
# shellcheck disable=SC2154

if [[ -z ${REX_BLOCK:-} ]]; then
	return 0
fi

zmodload zsh/datetime 2>/dev/null

typeset -g _rex_session_label=""
typeset -g _rex_session_cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/rex-session"
typeset -g _rex_icon_branch=$'\xee\x9c\xa5'
typeset -g _rex_icon_pr=$'\xee\x9c\xa6'
command mkdir -p "$_rex_session_cache_dir"

_rex_session_cache_path() {
	local repo_root=$1 branch=$2
	printf '%s\n' "$_rex_session_cache_dir/${repo_root//\//_}_${branch//\//_}"
}

_rex_session_update() {
	local repo_root common repo branch cache now ts pr base label lock
	local ahead behind counts divergence

	repo_root=$(git rev-parse --show-toplevel 2>/dev/null) || return 0
	common=$(git -C "$repo_root" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)
	if [[ -n $common ]]; then
		repo=$(basename "$(dirname "$common")")
	else
		repo=$(basename "$repo_root")
	fi
	branch=$(git -C "$repo_root" branch --show-current 2>/dev/null)
	[[ -z $branch ]] && branch=detached

	cache=$(_rex_session_cache_path "$repo_root" "$branch")
	now=${EPOCHSECONDS:-$(date +%s)}
	ts=0
	pr=0
	base=""
	if [[ -f $cache ]]; then
		read -r ts pr base <"$cache" 2>/dev/null
		case $ts in
		'' | *[!0-9]*) ts=0 ;;
		esac
		case $pr in
		'' | *[!0-9]*) pr=0 ;;
		esac
	fi

	ahead=0
	behind=0
	if [[ -n $base ]]; then
		counts=$(git -C "$repo_root" rev-list --left-right --count "origin/$base...HEAD" 2>/dev/null)
	else
		counts=$(git -C "$repo_root" rev-list --left-right --count '@{upstream}...HEAD' 2>/dev/null)
	fi
	if [[ -n $counts ]]; then
		read -r behind ahead <<<"$counts"
		case $behind in
		'' | *[!0-9]*) behind=0 ;;
		esac
		case $ahead in
		'' | *[!0-9]*) ahead=0 ;;
		esac
	fi

	divergence=""
	((ahead > 0)) && divergence+="↑$ahead"
	((behind > 0)) && divergence+="↓$behind"

	label="$repo ${_rex_icon_branch}${branch}"
	if ((pr > 0)); then
		[[ -n $base ]] && label+="→${base}"
		label+=" ${_rex_icon_pr}#${pr}"
	fi
	[[ -n $divergence ]] && label+=" $divergence"

	if [[ $label != "$_rex_session_label" ]]; then
		if rex session rename "$label" >/dev/null 2>&1; then
			_rex_session_label=$label
		fi
	fi

	((now - ts < 60)) && return 0

	lock="$cache.lock"
	if [[ -d $lock ]]; then
		local lock_age=$((now - $(stat -f %m "$lock" 2>/dev/null || printf '0')))
		((lock_age > 60)) && rmdir "$lock" 2>/dev/null
	fi

	if mkdir "$lock" 2>/dev/null; then
		(
			cd "$repo_root" || exit
			local out number base
			out=$(gh pr view --json number,baseRefName --jq '[.number, .baseRefName] | @tsv' 2>/dev/null)
			number=${out%%$'\t'*}
			base=${out#*$'\t'}
			[[ $base == "$out" ]] && base=""
			case $number in
			'' | *[!0-9]*) number=0 ;;
			esac
			printf '%s %s %s\n' "$now" "$number" "$base" >|"$cache.tmp" && mv -f "$cache.tmp" "$cache"
			rmdir "$lock" 2>/dev/null
		) &
		disown $! 2>/dev/null
	fi
}

if [[ " ${precmd_functions[*]} " != *" _rex_session_update "* ]]; then
	precmd_functions+=(_rex_session_update)
fi
if [[ " ${chpwd_functions[*]} " != *" _rex_session_update "* ]]; then
	chpwd_functions+=(_rex_session_update)
fi

{ pkgs }:
pkgs.writeShellApplication {
  name = "antigravity-statusline";

  text = ''
    input=$(${pkgs.coreutils}/bin/cat)

    # Fall back to an empty object on unparseable input, so every field below
    # still reaches its jq default instead of coming back blank.
    printf '%s' "$input" | ${pkgs.jq}/bin/jq -e . >/dev/null 2>&1 || input='{}'

    # --- Colors ---
    esc=$(printf '\033')
    NORMAL="''${esc}[0m"
    BLUE="''${esc}[34m"
    CYAN="''${esc}[36m"
    GREEN="''${esc}[32m"
    YELLOW="''${esc}[33m"
    RED="''${esc}[31m"
    BRBLACK="''${esc}[90m"

    # --- Parse all fields ---
    # Numbers are floored here so the shell only ever does integer arithmetic.
    # `|| :` keeps a short read from tripping errexit: an empty trailing field
    # is dropped by the command substitution, so the last read can hit EOF.
    {
        IFS= read -r MODEL || :
        IFS= read -r EFFORT || :
        IFS= read -r VERSION || :
        IFS= read -r DIR || :
        IFS= read -r PCT_CTX || :
        IFS= read -r PCT_GEMINI || :
        IFS= read -r GEMINI_RESET || :
        IFS= read -r PLAN_TIER || :
    } <<EOF
    $(printf '%s' "$input" | ${pkgs.jq}/bin/jq -r '
        (.model.display_name // "unknown"),
        (.model.effort // ""),
        (.version // ""),
        (.workspace.current_dir // .cwd // "."),
        ((.context_window.used_percentage // 0) | floor),
        (((1 - (.quota."gemini-weekly".remaining_fraction // 1)) * 100) | floor),
        ((.quota."gemini-weekly".reset_in_seconds // 0) | floor),
        (.plan_tier // "")
    ')
    EOF

    # --- Derived values ---
    DIRNAME=$(${pkgs.coreutils}/bin/basename "$DIR")

    BAR_WIDTH=10

    # Usage: repeat_bar COUNT
    repeat_bar() {
        i=0
        while [ "$i" -lt "$1" ]; do
            printf "━"
            i=$((i + 1))
        done
    }

    # Usage: pct_color PERCENTAGE
    pct_color() {
        if [ "$1" -lt 50 ]; then
            printf "%s" "$GREEN"
        elif [ "$1" -lt 80 ]; then
            printf "%s" "$YELLOW"
        else
            printf "%s" "$RED"
        fi
    }

    # Usage: render_bar PERCENTAGE
    # Outputs a colored 10-char bar followed by the percentage
    render_bar() {
        pct=$1
        filled=$((pct * BAR_WIDTH / 100))
        empty=$((BAR_WIDTH - filled))
        color=$(pct_color "$pct")

        printf "%s" "$color"; repeat_bar "$filled"
        printf "%s" "$BRBLACK"; repeat_bar "$empty"
        printf "%s%3d%%%s" "$color" "$pct" "$NORMAL"
    }

    printf "%s📁 %s" "$BLUE" "$DIRNAME"
    printf "%s | " "$NORMAL"
    printf "%s🤖 %s" "$CYAN" "$MODEL"
    if [ -n "$EFFORT" ]; then
        printf "%s %s(%s)" "$NORMAL" "$BRBLACK" "$EFFORT"
    fi
    if [ -n "$VERSION" ]; then
        printf "%s %sv%s" "$NORMAL" "$BRBLACK" "$VERSION"
    fi
    printf "%s | " "$NORMAL"
    printf "%sCTX " "$BLUE"
    render_bar "$PCT_CTX"

    printf "%s   " "$NORMAL"
    printf "%s7D " "$BLUE"
    render_bar "$PCT_GEMINI"
    printf "%s" "$NORMAL"

    # The weekly quota's use by its reset, extrapolated from the pace since the last reset.
    # Hidden for the first day, when a few hours' pace swings the estimate wildly; in the
    # last day the countdown to the reset says more than an estimate does. This assumes
    # the quota resets on a fixed 7-day cycle: on a rolling window the estimate is wrong.
    WEEK=604800
    DAY=86400

    # Usage: estimate_trend ESTIMATE WEEK_START
    # Prints ↑ or ↓ for how the estimate moved since the latest earlier day with a record,
    # or nothing when it is unchanged or there is none. Each day keeps one record, the
    # last 7D% and time it saw, so the day before carries that day's own estimate; only
    # the latest earlier day is needed, so older ones are deleted, and a record from before
    # this week's reset belongs to another week's pace. Only days that showed an estimate
    # write one, so a record never holds a first day's wild pace. Writes go through a
    # rename, since sessions running side by side share the folder, and a failed write
    # only costs the arrow.
    estimate_trend() {
        dir="''${XDG_STATE_HOME:-$HOME/.local/state}/antigravity-statusline/seven-day"
        today=$(printf '%(%F)T' -1)
        prev=""
        for f in "$dir"/????-??-??; do
            [ -e "$f" ] || continue
            [[ "''${f##*/}" < "$today" ]] || continue
            [ -z "$prev" ] || ${pkgs.coreutils}/bin/rm -f "$prev" 2>/dev/null || :
            prev=$f
        done
        prev_at=0
        prev_pct=0
        if [ -n "$prev" ]; then
            read -r prev_at prev_pct <"$prev" 2>/dev/null || :
            if ! [[ "$prev_at" =~ ^[0-9]+$ && "$prev_pct" =~ ^[0-9]+$ ]] || [ "$prev_at" -le "$2" ]; then
                ${pkgs.coreutils}/bin/rm -f "$prev" 2>/dev/null || :
                prev_at=0
            fi
        fi
        if ${pkgs.coreutils}/bin/mkdir -p "$dir" 2>/dev/null; then
            printf '%d %d\n' "$EPOCHSECONDS" "$PCT_GEMINI" 2>/dev/null >"$dir/.$today.$$" \
                && ${pkgs.coreutils}/bin/mv -f "$dir/.$today.$$" "$dir/$today" 2>/dev/null || :
        fi
        [ "$prev_at" -gt "$2" ] || return 0
        before=$((prev_pct * WEEK / (prev_at - $2)))
        if [ "$1" -gt "$before" ]; then
            printf "↑"
        elif [ "$1" -lt "$before" ]; then
            printf "↓"
        fi
    }
    if [ "$GEMINI_RESET" -gt 0 ]; then
        remaining=$GEMINI_RESET
        elapsed=$((WEEK - remaining))
        if [ "$remaining" -le "$DAY" ]; then
            printf " | %sresets in %dh %02dm%s" "$BRBLACK" \
                $((remaining / 3600)) $((remaining % 3600 / 60)) "$NORMAL"
        elif [ "$elapsed" -ge "$DAY" ]; then
            estimate=$((PCT_GEMINI * WEEK / elapsed))
            arrow=$(estimate_trend "$estimate" $((EPOCHSECONDS + remaining - WEEK)))
            printf " %s(%d%%%s)%s" "$(pct_color "$estimate")" \
                "$estimate" "''${arrow:+ $arrow}" "$NORMAL"
        fi
    fi

    if [ -n "$PLAN_TIER" ]; then
        printf "%s | " "$NORMAL"
        printf "%s%s" "$BRBLACK" "$PLAN_TIER"
    fi

    printf "%s\n" "$NORMAL"
  '';
}

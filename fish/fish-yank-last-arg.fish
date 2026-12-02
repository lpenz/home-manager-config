# Like Bash's yank-last-arg: cycle through the last word of each history entry.
# With --previous-token or --next-token, move within the selected history entry.
set -l buffer "$(commandline --current-buffer)"
set -l cursor (commandline --cursor)

# Continue cycling only while the previous insertion is still at the cursor.
if not set -q __fish_yank_last_arg_index; or test "$buffer" != "$__fish_yank_last_arg_buffer"; or test "$cursor" != "$__fish_yank_last_arg_cursor"
    # Token navigation needs a selection; edits and cursor moves invalidate it.
    if contains -- --previous-token $argv; or contains -- --next-token $argv
        return
    end
    set -g __fish_yank_last_arg_index 0
    set -g __fish_yank_last_arg_before "$(string sub --length $cursor -- "$buffer")"
    set -g __fish_yank_last_arg_after "$(string sub --start (math $cursor + 1) -- "$buffer")"
end

set -l index $__fish_yank_last_arg_index
set -l token -1
if contains -- --previous-token $argv
    set token (math $__fish_yank_last_arg_token - 1)
else if contains -- --next-token $argv
    set token (math $__fish_yank_last_arg_token + 1)
    if test $token -eq 0
        return
    end
else
    set index (math $index + 1)
end
set -l entry $history[$index]
if not set -q entry[1]
    return
end

# Keep quotes and escapes, without expanding variables or running substitutions.
printf '%s\0' "$entry" | read --null --tokenize-raw --list words
if not set -q words[$token]
    return
end

set -l before "$__fish_yank_last_arg_before$words[$token]"
commandline --replace -- "$before$__fish_yank_last_arg_after"
commandline --cursor (string length -- "$before")
set -g __fish_yank_last_arg_index $index
set -g __fish_yank_last_arg_token $token
set -g __fish_yank_last_arg_buffer "$(commandline --current-buffer)"
set -g __fish_yank_last_arg_cursor (commandline --cursor)

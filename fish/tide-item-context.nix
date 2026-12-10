# tide's context prompt item renders "user@host". We want the hostname only,
# keeping "root@" for root as a safety cue.
#
# This is a small hand-written replacement for tide's item. It intentionally
# mirrors tide's visibility/color contract and hostname_parts handling, but
# prints only the hostname. Semantic guards below fail the build when the
# upstream item changes in ways this override should be reviewed against.
#
# Installed as fish/conf.d/zz-tide-context.fish, which sorts after
# home-manager's plugin-tide.fish, so it is defined at startup after tide's
# init and not pre-empted by tide eagerly sourcing its own item.
{ pkgs }:
pkgs.runCommandLocal "tide-context-item.fish" {
  nativeBuildInputs = [ pkgs.fish ];
} ''
  src=${pkgs.fishPlugins.tide.src}/functions/_tide_item_context.fish

  fail() {
    echo "tide context override: $1" >&2
    echo "review fish/tide-item-context.nix against $src" >&2
    exit 1
  }

  # Semantic guards: fail when upstream changes the contract we rely on or the
  # print shape we are intentionally replacing.
  grep -qF 'set -q SSH_TTY' "$src" || fail "SSH_TTY guard changed"
  grep -qF 'tide_context_color_root' "$src" || fail "root color branch changed"
  grep -qF 'tide_context_always_display' "$src" || fail "always-display branch changed"
  grep -qF 'tide_context_hostname_parts' "$src" || fail "hostname_parts handling changed"
  grep -qF '_tide_print_item context $USER$h' "$src" || fail "print contract changed"

  cat > $out <<'EOF'
function _tide_item_context
    # Mirrors tide's context visibility/color contract, but prints hostname
    # only (no username). "root@" is kept as a safety cue.
    if set -q SSH_TTY
        set -fx tide_context_color $tide_context_color_ssh
    else if fish_is_root_user
        set -fx tide_context_color $tide_context_color_root
    else if test "$tide_context_always_display" = true
        set -fx tide_context_color $tide_context_color_default
    else
        return
    end

    string match -qr "^(?<h>(\.?[^\.]*){0,$tide_context_hostname_parts})" @$hostname
    set -l hostpart (string replace -r '^@' "" -- $h)
    test -n "$hostpart" || return

    set -l prefix ""
    fish_is_root_user; and set prefix root@
    _tide_print_item context $prefix$hostpart
end
EOF

  grep -qF '$USER$h' $out && fail "username still printed"
  grep -qF 'fish_is_root_user' $out || fail "root detection missing"

  # Smoke test: non-root renders bare hostname; root renders root@hostname;
  # hostname_parts=0 hides the item; hostname_parts truncation is preserved.
  ${pkgs.fish}/bin/fish --no-config -c '
    function _tide_print_item -a item
        echo -n $argv[2..]
    end
    source $argv[1]

    set -g tide_context_always_display true
    set -g tide_context_hostname_parts 100

    set -l expected (string match -qr "^(?<h>(\.?[^\.]*){0,$tide_context_hostname_parts})" @$hostname; string replace -r "^@" "" -- $h)
    set -l got (_tide_item_context)
    test "$got" = "$expected"; or begin
        echo "smoke test failed (non-root): got [$got], expected [$expected]" >&2
        exit 1
    end

    functions -e fish_is_root_user
    function fish_is_root_user
        return 0
    end
    set got (_tide_item_context)
    test "$got" = "root@$expected"; or begin
        echo "smoke test failed (root): got [$got], expected [root@$expected]" >&2
        exit 1
    end

    functions -e fish_is_root_user
    function fish_is_root_user
        return 1
    end
    set -g tide_context_hostname_parts 0
    test -z (_tide_item_context); or begin
        echo "smoke test failed: expected empty item for hostname_parts=0" >&2
        exit 1
    end

    set -g tide_context_hostname_parts 1
    set expected (string match -qr "^(?<h>(\.?[^\.]*){0,$tide_context_hostname_parts})" @$hostname; string replace -r "^@" "" -- $h)
    set got (_tide_item_context)
    test "$got" = "$expected"; or begin
        echo "smoke test failed (hostname_parts=1): got [$got], expected [$expected]" >&2
        exit 1
    end
  ' "$out"
''

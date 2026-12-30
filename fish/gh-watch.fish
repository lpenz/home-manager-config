function __gh_watch_refs
    git for-each-ref --format='%(refname:short)' refs/heads refs/tags 2>/dev/null
end

function __gh_watch_workflows
    set -l dir .github/workflows
    if not test -d "$dir"
        return
    end
    for file in "$dir"/*.yml "$dir"/*.yaml
        test -f "$file"; and path basename "$file"
    end
end

function __gh_watch_has_push
    set -l cmd (commandline -opc)
    contains -- -p --push $cmd
end

complete -c gh-watch -f
complete -c gh-watch -s r -l run -d 'Trigger a workflow run before watching'
complete -c gh-watch -s p -l push -d 'Push the branch before triggering or watching'
complete -c gh-watch -s f -l force -n __gh_watch_has_push -d 'With --push, force-push the branch'
complete -c gh-watch -s t -l timeout -r -f -d 'How long to look for a run before giving up (seconds)'
complete -c gh-watch -s b -l branch -r -f -a '(__gh_watch_refs)' -d 'Branch or tag to look for runs on'
complete -c gh-watch -s w -l workflow -r -f -a '(__gh_watch_workflows)' -d 'Workflow file to trigger or filter by'
complete -c gh-watch -s h -l help -d 'Show help'

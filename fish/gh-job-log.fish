function __gh_job_log_refs
    git for-each-ref --format='%(refname:short)' refs/heads refs/tags 2>/dev/null
end

function __gh_job_log_workflows
    set -l dir .github/workflows
    if not test -d "$dir"
        return
    end
    for file in "$dir"/*.yml "$dir"/*.yaml
        test -f "$file"; and path basename "$file"
    end
end

function __gh_job_log_repos
    gh repo list --limit 100 --json nameWithOwner --jq '.[].nameWithOwner' 2>/dev/null
end

complete -c gh-job-log -f
complete -c gh-job-log -s b -l branch -r -f -a '(__gh_job_log_refs)' -d 'Filter runs by branch (default: current branch)'
complete -c gh-job-log -s w -l workflow -r -f -a '(__gh_job_log_workflows)' -d 'Filter runs by workflow name or filename'
complete -c gh-job-log -s R -l repo -r -f -a '(__gh_job_log_repos)' -d 'Use this repository instead of the origin remote'
complete -c gh-job-log -s h -l help -d 'Show help'

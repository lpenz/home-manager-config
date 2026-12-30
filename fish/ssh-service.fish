function __ssh_service_needs_command
    set -l cmd (commandline -opc)
    test (count $cmd) -eq 1
end

function __ssh_service_using_command
    set -l cmd (commandline -opc)
    if test (count $cmd) -ne 2
        return 1
    end
    contains -- $cmd[2] $argv
end

complete -c ssh-service -f
complete -c ssh-service -n __ssh_service_needs_command -a list -d 'List running ssh-master host instances'
complete -c ssh-service -n __ssh_service_needs_command -a start -d 'Start ssh-master for a host'
complete -c ssh-service -n __ssh_service_needs_command -a stop -d 'Stop ssh-master for a host'
complete -c ssh-service -n '__ssh_service_using_command start' -a '(__fish_print_hostnames)'
complete -c ssh-service -n '__ssh_service_using_command stop' -a '(ssh-service list 2>/dev/null)'

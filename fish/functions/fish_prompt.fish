function fish_prompt
    set -l last_status $status

    set_color 7aa2f7
    printf '%s' (prompt_pwd)

    set_color bb9af7
    printf '%s' (fish_git_prompt ' (%s)')

    if test $last_status -eq 0
        set_color 9ece6a
    else
        set_color f7768e
    end

    printf ' ❯ '
    set_color normal
end

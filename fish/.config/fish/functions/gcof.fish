function gcof --description 'Fuzzy checkout a git branch'
    set -l branch (git branch --all --sort=-committerdate \
        | grep -v HEAD \
        | fzf --preview 'git log --oneline --graph --color=always {1}' \
        | string trim \
        | string replace -r '^remotes/origin/' '')
    test -n "$branch" && git checkout "$branch"
end

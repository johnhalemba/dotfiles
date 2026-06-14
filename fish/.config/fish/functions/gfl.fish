function gfl --description 'Fuzzy search git log and copy commit hash to clipboard'
    git log --oneline --graph --color=always --all \
        | fzf --ansi --preview 'git show --color=always {2}' \
        | awk '{print $2}' \
        | tr -d '\n' \
        | pbcopy
    and echo "Commit hash copied to clipboard"
end

# A repository in $root with worktrees in $far, each at another point of its life. Sourced.
export GIT_AUTHOR_DATE="2026-01-02T10:00:00Z" GIT_COMMITTER_DATE="2026-01-02T10:00:00Z"
mkdir -p "$root" "$far"; cd "$root"
git init -q -b main .; printf '.env\nnode_modules\n' > .gitignore; seq 1 30 > a.txt; echo b > b.txt; git add -A; git commit -qm start
add() { git worktree add -q -b "$1" "$far/$1" main; }
add squashed; (cd "$far/squashed"; echo one >> a.txt; git commit -qam one; echo two >> a.txt; git commit -qam two)
git merge -q --squash squashed >/dev/null; git commit -qm "Squashed work (#211)"
add merged; (cd "$far/merged"; echo m > m.txt; git add .; git commit -qm "merged one"); git merge -q --no-ff -m "Merge pull request #198 from x/merged" merged
add secret; (cd "$far/secret"; echo n > n.txt; git add .; git commit -qm "secret one"; echo KEY=1 > .env); git merge -q --no-ff -m "Merge the secret one" secret
add busy; (cd "$far/busy"; echo x >> b.txt; echo n > new.txt; git add b.txt; git commit -qm "busy one"; echo y >> b.txt)
add quiet; (cd "$far/quiet"; echo q > q.txt; git add .; git commit -qm "quiet one")

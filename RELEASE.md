# Releasing tilix-next

1. Update `master` (`git pull`).
2. Write the `Version X.Y.Z` section, with its `Released: YYYY-MM-DD` line, at the top of `NEWS`, in the usual
   format (Notes, Features, Bugfixes, Miscellaneous, Contributors) and commit
   it. `git log --oneline LAST_TAG..` lists what changed.
3. Run `scripts/release.sh X.Y.Z`. It sets the version in `meson.build` and
   `source/gx/tilix/constants.d`, regenerates the translations, commits and
   tags. The tag is signed when `user.signingkey` is configured and annotated
   otherwise.
4. Publish with the two commands the script prints, then edit the draft
   release on GitHub.

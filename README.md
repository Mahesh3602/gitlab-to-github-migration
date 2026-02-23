
# Paste your token between the quotes
export GH_PAT="<GH_PAT>"
export GITHUB_TOKEN="<GH_PAT>"
export GITLAB_PAT="<GITLAB_PAT>"

# Verify it's set correctly
echo $GITHUB_TOKEN


gh gei migrate-repo \
  --gitlab-source-org "mahesh61076963-group" \
  --source-repo "gitlabmigrateproject" \
  --github-target-org "Gitlab-migration-test" \
  --target-repo "gitlabmigrateproject"
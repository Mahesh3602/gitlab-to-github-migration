#!/bin/bash

# --- Configuration ---
GITLAB_ORG="mahesh61076963-group"
GITHUB_ORG="Gitlab-migration-test"

echo " Fetching project list from GitLab group: $GITLAB_ORG..."

# 1. Fetch names and save to variable
# This avoids the 'repo_list.txt' middleman if you prefer, but we'll save it for logging.
curl --silent --header "PRIVATE-TOKEN: $GITLAB_PAT" \
"https://gitlab.com/api/v4/groups/$GITLAB_ORG/projects?per_page=100" \
| jq -r '.[].path' > repo_list.txt

# Count how many we found
REPO_COUNT=$(wc -l < repo_list.txt | xargs)

if [ "$REPO_COUNT" -eq "0" ]; then
    echo "❌ No repositories found. Check your GITLAB_PAT and group name."
    exit 1
fi

echo " Found $REPO_COUNT repositories. Starting migration..."

# 2. Migration Loop
while read -r REPO; do
    [ -z "$REPO" ] && continue # Skip empty lines
    
    echo "--------------------------------------------"
    echo " PROCESSING: $REPO"
    echo "--------------------------------------------"

    # Create the repo on GitHub (standard CLI)
    gh repo create "$GITHUB_ORG/$REPO" --private --confirm 2>/dev/null || echo "$REPO already exists on GitHub."

    # Mirror the data
    echo " Cloning from GitLab..."
    git clone --bare "https://oauth2:$GITLAB_PAT@gitlab.com/$GITLAB_ORG/$REPO.git" temp_$REPO.git
    
    cd temp_$REPO.git || { echo "❌ Failed to enter directory"; continue; }

    echo "Fetching LFS objects..."
    git lfs fetch --all

    echo " Mirroring to GitHub..."
    git push --mirror "https://github.com/$GITHUB_ORG/$REPO.git"
    git lfs push --all "https://github.com/$GITHUB_ORG/$REPO.git"

    # Cleanup
    cd ..
    rm -rf temp_$REPO.git
    echo "✅ Finished $REPO"

done < repo_list.txt

echo " All $REPO_COUNT repositories have been processed!"
#!/bin/bash

# --- Configuration ---
GITLAB_ORG="mahesh61076963-group"
GITHUB_ORG="Gitlab-migration-test"

# Check if the list exists
if [ ! -f repo_list.txt ]; then
    echo "❌ Error: repo_list.txt not found!"
    exit 1
fi

# --- Migration Loop ---
# Using a 'for' loop often handles Mac/ZSH text files more reliably
for REPO in $(cat repo_list.txt); do
    echo "--------------------------------------------"
    echo " MIGRATING: $REPO"
    echo "--------------------------------------------"

    # 1. Create the empty repo on GitHub (standard CLI)
    # We use '|| true' so the script continues if the repo already exists
    gh repo create "$GITHUB_ORG/$REPO" --private --confirm || echo "⚠️ Repo $REPO might already exist, continuing..."

    # 2. Bare Clone from GitLab (Using your PAT for auth)
    git clone --bare "https://oauth2:$GITLAB_PAT@gitlab.com/$GITLAB_ORG/$REPO.git"
    
    # Check if clone succeeded
    if [ ! -d "$REPO.git" ]; then
        echo "❌ Failed to clone $REPO"
        continue
    fi
    
    cd "$REPO.git" || exit

    # 3. Handle LFS Objects
    echo "Fetching LFS objects..."
    git lfs fetch --all

    # 4. Mirror Push to GitHub
    echo "Pushing history and LFS to GitHub..."
    git push --mirror "https://github.com/$GITHUB_ORG/$REPO.git"
    git lfs push --all "https://github.com/$GITHUB_ORG/$REPO.git"

    # 5. Cleanup
    cd ..
    rm -rf "$REPO.git"

    echo "✅ Successfully moved $REPO"
done

echo " ✅ All repositories in the list have been processed!"
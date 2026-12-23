#!/usr/bin/env bash

set -u

TEST_FILE="../test.metta"
TIME_LIMIT="10s"

# Make sure all requested commits and the latest main are available.
git fetch origin main --tags

return_to_latest_main() {
    echo
    echo "===== Returning to latest main ====="

    git switch main || {
        echo "ERROR: Could not switch back to main."
        return 1
    }

    git pull --ff-only origin main || {
        echo "ERROR: Could not fast-forward main."
        return 1
    }

    echo "Now on:"
    git log -1 --oneline
}

# Always try to return to the latest main, including Ctrl-C.
trap return_to_latest_main EXIT

commits=(
    # Before/around structural list and let translation changes
    97ee3c4641d5b0a86c95645c72cf8ad71f9c23f1
    467923db4c28d2d5388c83fb1169cef39ed2ca68

    # Runtime dispatch changes
    8e5a735d8bbb7a78941f0fc33e3cf66fdd7f86d9
    6e73be3caffc2a37ec311ccba991fd6efb95005f

    # Later translator changes
    c5738832006be0753fed303c2dd64276d4fc3edc
    7104a5aa42465119323fff95110154f29ede7f07
    8447ffc23137c3838308b793cd76443dd212817d

    # Later main-branch changes
    7fd60810b1a8b884da9a7fe2a6318a381290eb8a
    ab72e8c496b308b7e234ce51a9065387dd9dadb9
    73ef1100b11a1a1d4573728d4b8a8cc3daf2da3a
)

for commit in "${commits[@]}"; do
    echo
    echo "======================================================"
    echo "Testing commit: $commit"
    echo "======================================================"

    if ! git switch --detach "$commit"; then
        echo "RESULT: could not switch to commit"
        continue
    fi

    echo "Revision:"
    git log -1 --oneline

    echo
    echo "Running test with ${TIME_LIMIT} timeout..."

    timeout "$TIME_LIMIT" sh run.sh "$TEST_FILE"
    status=$?

    if [ "$status" -eq 124 ]; then
        echo "RESULT: timed out"
    elif [ "$status" -eq 0 ]; then
        echo "RESULT: completed successfully"
    else
        echo "RESULT: exited with status $status"
    fi
done
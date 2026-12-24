#!/bin/sh
# Saves an image while HiGHS works, and starts it again. Checks that the runs
# were stopped when the image quits, that they go on when it only saves itself
# and then say in the saved image that they were lost, that a solution is still
# there, and that a model is solved again. Then leaves an image during a run.
#
#     scripts/check_restart.sh <vm> <image>
#
# The image must hold the group Tests of the baseline. It must find HiGHS, or
# download it: set HIGHS_DOWNLOAD=1 for that. The check works on a copy of the
# image, beside it. Each process has a time limit, because a save or an end that
# waits for ever is what this looks for.
set -eu

vm=$1
directory=$(cd "$(dirname "$2")" && pwd)
name=$(basename "$2" .image)
copy=restart-check
seconds=60

if command -v timeout > /dev/null; then
	limit="timeout -k 5 $seconds"
else
	echo "There is no command 'timeout' here: the processes have no time limit."
	limit=
fi

pharo() {
	$limit "$vm" --headless "$copy.image" --no-default-preferences "$@"
}

fresh() {
	cp "$name.image" "$copy.image"
	cp "$name.changes" "$copy.changes"
}

cd "$directory"
trap 'rm -f "$copy.image" "$copy.changes"' EXIT

echo "== Save and quit during a run, then start again"
fresh
pharo eval "HiGHSRestartCheck saveAndQuit"
# The saved image goes on by itself, and ends before this does.
pharo eval "30 seconds wait. Smalltalk exit: 1"

echo "== Save during a run and go on, then start the saved image"
fresh
pharo eval "HiGHSRestartCheck saveAndGoOn"
pharo eval "30 seconds wait. Smalltalk exit: 1"

echo "== Leave during a run"
fresh
pharo eval "HiGHSRestartCheck leaveBy: [ Smalltalk snapshot: false andQuit: true ]"
pharo eval "HiGHSRestartCheck leaveBy: [ HiGHSWorkerPool stopAll. Smalltalk exit: 0 ]"

echo "The save, the restart and the end are as they must be."

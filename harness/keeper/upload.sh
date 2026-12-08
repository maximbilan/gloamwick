#!/bin/bash
# Copies a checkpoint (or everything, for "final") to the project bucket.
BUCKET=$(cat /opt/keeper/state/bucket)
label=$1
if [ "$label" = "final" ]; then
  tar -czf /tmp/game.tgz -C "$HOME" game logs
  aws s3 cp /tmp/game.tgz "s3://$BUCKET/final/game.tgz" --only-show-errors
  aws s3 sync "$HOME/checkpoints" "s3://$BUCKET/checkpoints" --only-show-errors
else
  aws s3 sync "$HOME/checkpoints/$label" "s3://$BUCKET/checkpoints/$label" --only-show-errors
  aws s3 sync "$HOME/logs" "s3://$BUCKET/logs" --only-show-errors
fi

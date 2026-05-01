#!/usr/bin/env bash
set -euo pipefail

required_files=(
  "project.godot"
  "scenes/Main.tscn"
  "scripts/main.gd"
)

for file in "${required_files[@]}"; do
  if [[ ! -f "$file" ]]; then
    echo "Missing required file: $file" >&2
    exit 1
  fi
done

grep -q 'run/main_scene="res://scenes/Main.tscn"' project.godot
grep -q 'path="res://scripts/main.gd"' scenes/Main.tscn
grep -q 'func start_game' scripts/main.gd
grep -q 'func _on_number_pressed' scripts/main.gd
grep -q 'func finish_game' scripts/main.gd

echo "Static project check passed"

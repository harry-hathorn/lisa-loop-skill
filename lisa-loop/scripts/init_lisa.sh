#!/bin/bash
# Initialize Lisa Loop in a project

set -e

if [ -z "$1" ]; then
    echo "Usage: init_lisa.sh /path/to/project"
    exit 1
fi

TARGET_DIR="$1"

if [ ! -d "$TARGET_DIR" ]; then
    echo "Error: Directory '$TARGET_DIR' does not exist"
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATES_DIR="$SCRIPT_DIR/../assets/templates"

# Create directories
mkdir -p "$TARGET_DIR/lessons"
mkdir -p "$TARGET_DIR/workspace"
mkdir -p "$TARGET_DIR/materials"

# Copy files to project root
cp "$TEMPLATES_DIR/loop.sh" "$TARGET_DIR/loop.sh" && chmod +x "$TARGET_DIR/loop.sh" && echo "Created loop.sh"
cp "$TEMPLATES_DIR/PROMPT_plan.md" "$TARGET_DIR/PROMPT_plan.md" && echo "Created PROMPT_plan.md"
cp "$TEMPLATES_DIR/PROMPT_teach.md" "$TARGET_DIR/PROMPT_teach.md" && echo "Created PROMPT_teach.md"
cp "$TEMPLATES_DIR/AGENTS.md" "$TARGET_DIR/AGENTS.md" && echo "Created AGENTS.md"

# Copy example lesson into lessons/
cp "$TEMPLATES_DIR/lesson.md" "$TARGET_DIR/lessons/lesson.md" && echo "Created lessons/lesson.md"

# Initialize git repo if not already one (git is used as memory between iterations)
if [ ! -d "$TARGET_DIR/.git" ]; then
    git -C "$TARGET_DIR" init && echo "Initialized git repository"
fi

# Add .loop-complete to .gitignore
if [ -f "$TARGET_DIR/.gitignore" ]; then
    if ! grep -q '.loop-complete' "$TARGET_DIR/.gitignore"; then
        echo '.loop-complete' >> "$TARGET_DIR/.gitignore" && echo "Added .loop-complete to .gitignore"
    fi
else
    echo '.loop-complete' > "$TARGET_DIR/.gitignore" && echo "Created .gitignore"
fi

# Create initial commit with scaffolding
git -C "$TARGET_DIR" add -A && git -C "$TARGET_DIR" commit -m "TASK 0 - complete: Initialize Lisa Loop scaffolding" && echo "Created initial commit"

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Lisa Loop — Learn by Doing"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "Project structure:"
echo "  loop.sh              - Lisa loop script (plan/teach modes)"
echo "  PROMPT_plan.md       - Planning prompt (edit [learning-specific goal])"
echo "  PROMPT_teach.md      - Teaching prompt"
echo "  AGENTS.md            - Learning environment (update compile/run commands)"
echo "  lessons/lesson.md    - Example lesson (one per topic)"
echo "  workspace/           - Where you write your code"
echo "  materials/           - Source material (books, docs, tutorials)"
echo ""
echo "Next steps:"
echo "  1. Edit PROMPT_plan.md — replace [learning-specific goal]"
echo "  2. Edit AGENTS.md — add your language/compile/run commands"
echo "  3. Write lessons in lessons/ (one per topic)"
echo "  4. Drop source material into materials/ (optional)"
echo "  5. Run: ./loop.sh plan    (generates LEARNING_PATH.md)"
echo "  6. Run: ./loop.sh         (starts teaching)"
echo ""
echo "Tip: Use the lisa-loop skill in Claude Code for a guided"
echo "     conversation that fills in all these files for you."

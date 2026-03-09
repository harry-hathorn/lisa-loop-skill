#!/bin/bash
# Usage: ./loop.sh [plan] [max_iterations] [--wait SECONDS] [--done]
# Examples:
#   ./loop.sh              # Teach mode, unlimited iterations
#   ./loop.sh 20           # Teach mode, max 20 iterations
#   ./loop.sh plan         # Plan mode, unlimited iterations
#   ./loop.sh plan 5       # Plan mode, max 5 iterations
#   ./loop.sh --wait 300   # Teach mode, 5 minute wait between iterations
#   ./loop.sh --done       # Skip wait, start next iteration immediately (user finished activity)

WAIT_SECONDS=120
SKIP_WAIT=false

# Parse arguments
ARGS=()
while [[ $# -gt 0 ]]; do
    case "$1" in
        --wait)
            WAIT_SECONDS="$2"
            shift 2
            ;;
        --done)
            SKIP_WAIT=true
            shift
            ;;
        *)
            ARGS+=("$1")
            shift
            ;;
    esac
done

if [ "${ARGS[0]}" = "plan" ]; then
    MODE="plan"
    PROMPT_FILE="PROMPT_plan.md"
    MAX_ITERATIONS=${ARGS[1]:-0}
elif [[ "${ARGS[0]}" =~ ^[0-9]+$ ]]; then
    MODE="teach"
    PROMPT_FILE="PROMPT_teach.md"
    MAX_ITERATIONS=${ARGS[0]}
else
    MODE="teach"
    PROMPT_FILE="PROMPT_teach.md"
    MAX_ITERATIONS=0
fi

ITERATION=0
MARKER_FILE=".loop-complete"
CLAUDE_PID=""

# Clean up on script exit (Ctrl+C or otherwise)
cleanup() {
    echo ""
    if [ -n "$CLAUDE_PID" ] && kill -0 "$CLAUDE_PID" 2>/dev/null; then
        echo "Stopping Claude (PID $CLAUDE_PID)..."
        kill "$CLAUDE_PID" 2>/dev/null || true
        wait "$CLAUDE_PID" 2>/dev/null || true
    fi
    rm -f "$MARKER_FILE"
    echo "Loop stopped."
    exit 0
}
trap cleanup SIGINT SIGTERM

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Lisa Loop — Learn by Doing"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Mode:   $MODE"
echo "Prompt: $PROMPT_FILE"
echo "Wait:   ${WAIT_SECONDS}s between teach iterations"
[ $MAX_ITERATIONS -gt 0 ] && echo "Max:    $MAX_ITERATIONS iterations"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Verify prompt file exists
if [ ! -f "$PROMPT_FILE" ]; then
    echo "Error: $PROMPT_FILE not found"
    exit 1
fi

# Clean up any stale marker
rm -f "$MARKER_FILE"

while true; do
    if [ $MAX_ITERATIONS -gt 0 ] && [ $ITERATION -ge $MAX_ITERATIONS ]; then
        echo "Reached max iterations: $MAX_ITERATIONS"
        break
    fi

    ITERATION=$((ITERATION + 1))
    echo -e "\n======================== LESSON $ITERATION ========================\n"

    # Run Claude in interactive mode (backgrounded so we can watch for the marker)
    # The user can interact with Claude directly — it's NOT run with -p
    # The user can also exit Claude manually (Ctrl+C, /exit) to signal they're done
    {
        echo "# ITERATION $ITERATION — You are one step in a teaching loop. Pick ONE activity, teach it, guide the learner, then EXIT."
        echo ""
        cat "$PROMPT_FILE"
    } | claude --dangerously-skip-permissions &
    CLAUDE_PID=$!

    CLAUDE_EXITED_NATURALLY=false

    # Poll for the marker file — this is how Claude signals it's done instructing
    while [ ! -f "$MARKER_FILE" ]; do
        if ! kill -0 "$CLAUDE_PID" 2>/dev/null; then
            # Claude exited on its own (user Ctrl+C'd, /exit, or error)
            CLAUDE_EXITED_NATURALLY=true
            break
        fi
        sleep 1
    done

    # Give Claude a moment to finish writing after creating the marker
    sleep 1

    # Terminate Claude if still running
    if kill -0 "$CLAUDE_PID" 2>/dev/null; then
        kill "$CLAUDE_PID" 2>/dev/null || true
        wait "$CLAUDE_PID" 2>/dev/null || true
    fi
    CLAUDE_PID=""

    # Check marker file to decide whether to continue or exit
    if [ -f "$MARKER_FILE" ]; then
        MARKER_CONTENT=$(cat "$MARKER_FILE")
        rm -f "$MARKER_FILE"

        if [ "$MARKER_CONTENT" = "exit" ]; then
            echo ""
            echo "All lessons complete. Congratulations!"
            break
        fi
    fi

    echo -e "\n"
    echo "─────────────────────────────────────────────────────────────"

    # Determine wait behavior:
    # - Plan mode: short pause, then continue (no learner wait needed)
    # - Teach mode with --done: skip wait, validate immediately
    # - Teach mode where user exited Claude manually: skip wait, start next iteration
    # - Teach mode normal: wait for learner to work on the activity
    if [ "$MODE" = "plan" ]; then
        echo "Iteration $ITERATION complete. Starting next iteration..."
        sleep 2
    elif [ "$SKIP_WAIT" = true ]; then
        echo "Iteration $ITERATION complete. Validating your progress..."
        SKIP_WAIT=false  # Reset for next iteration
        sleep 2
    elif [ "$CLAUDE_EXITED_NATURALLY" = true ]; then
        echo "Iteration $ITERATION complete. Starting next iteration..."
        sleep 2
    else
        echo "Iteration $ITERATION complete."
        echo ""
        echo "  Work on the activity now. Next check-in starts in ${WAIT_SECONDS}s."
        echo "  Save your files frequently — Lisa will read your progress."
        echo "  (Press Ctrl+C to stop the loop entirely)"
        echo ""

        # Countdown timer so the user can see progress
        REMAINING=$WAIT_SECONDS
        while [ $REMAINING -gt 0 ]; do
            printf "\r  Next iteration in %3ds... " "$REMAINING"
            sleep 1
            REMAINING=$((REMAINING - 1))
        done
        printf "\r                              \r"
        echo "  Time's up — checking your progress..."
    fi
    echo "─────────────────────────────────────────────────────────────"
done

#!/bin/bash
# VerifhaiDevOps - Check if score meets threshold (CI gate)
# Usage: ./check-threshold.sh <verifhai-dir> [threshold]
# Exit codes: 0 = pass, 1 = fail

set -e

VERIFHAI_DIR="${1:-.verifhai}"
THRESHOLD="${2:-}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Get threshold from config if not provided
if [[ -z "$THRESHOLD" ]]; then
    CONFIG_FILE="$VERIFHAI_DIR/config.yaml"
    if [[ -f "$CONFIG_FILE" ]] && command -v yq &> /dev/null; then
        THRESHOLD=$(yq '.settings.fail_threshold // 1.0' "$CONFIG_FILE" 2>/dev/null)
    else
        THRESHOLD="1.0"
    fi
fi

echo "========================================"
echo "VerifhaiDevOps - CI Security Gate"
echo "========================================"
echo ""

# Get scores
SCORES=$("$SCRIPT_DIR/score.sh" "$VERIFHAI_DIR" --json 2>/dev/null)

if [[ -z "$SCORES" ]]; then
    echo -e "${RED}Error: Could not calculate scores${NC}"
    exit 1
fi

# Parse score
if command -v yq &> /dev/null; then
    OVERALL_SCORE=$(echo "$SCORES" | yq -r '.overall_score')
    MATURITY_LEVEL=$(echo "$SCORES" | yq -r '.maturity_level')
    PROJECT_NAME=$(echo "$SCORES" | yq -r '.project')
else
    # Fallback: extract with grep/sed
    OVERALL_SCORE=$(echo "$SCORES" | grep -o '"overall_score": [0-9.]*' | grep -o '[0-9.]*')
    MATURITY_LEVEL=$(echo "$SCORES" | grep -o '"maturity_level": "[^"]*"' | sed 's/.*: "\([^"]*\)"/\1/')
    PROJECT_NAME=$(echo "$SCORES" | grep -o '"project": "[^"]*"' | sed 's/.*: "\([^"]*\)"/\1/')
fi

echo "Project: $PROJECT_NAME"
echo "Score: $OVERALL_SCORE / 3.0"
echo "Level: $MATURITY_LEVEL"
echo "Threshold: $THRESHOLD"
echo ""

# Check threshold
if (( $(echo "$OVERALL_SCORE >= $THRESHOLD" | bc -l) )); then
    echo "========================================"
    echo -e "${GREEN}✓ SECURITY GATE PASSED${NC}"
    echo "========================================"
    echo ""
    echo "Score $OVERALL_SCORE meets threshold $THRESHOLD"
    exit 0
else
    echo "========================================"
    echo -e "${RED}✗ SECURITY GATE FAILED${NC}"
    echo "========================================"
    echo ""
    echo "Score $OVERALL_SCORE is below threshold $THRESHOLD"
    echo ""
    echo "To fix:"
    echo "  1. Complete more assessment questions"
    echo "  2. Change 'no' responses to 'yes' or 'partial'"
    echo "  3. Or lower the threshold in config.yaml"
    exit 1
fi

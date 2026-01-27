#!/bin/bash
# VerifhaiDevOps - Calculate HAIAMM maturity scores
# Usage: ./score.sh <verifhai-dir> [--json]
# Compatible with bash 3.x

set -e

VERIFHAI_DIR="${1:-.verifhai}"
OUTPUT_FORMAT="${2:-text}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Check if yq is available
if ! command -v yq &> /dev/null; then
    echo "Error: 'yq' is required for scoring. Install with: brew install yq"
    exit 1
fi

# Get project info
CONFIG_FILE="$VERIFHAI_DIR/config.yaml"
if [[ -f "$CONFIG_FILE" ]]; then
    PROJECT_NAME=$(yq '.project.name // "Unknown"' "$CONFIG_FILE" 2>/dev/null)
    FAIL_THRESHOLD=$(yq '.settings.fail_threshold // 1.0' "$CONFIG_FILE" 2>/dev/null)
else
    PROJECT_NAME="Unknown"
    FAIL_THRESHOLD="1.0"
fi

# Process practice files and calculate scores
PRACTICES_DIR="$VERIFHAI_DIR/assessments/practices"
if [[ ! -d "$PRACTICES_DIR" ]]; then
    echo "Error: No practice assessments found"
    exit 1
fi

# Temporary files for calculations
PRACTICE_SCORES_FILE=$(mktemp)
DOMAIN_SCORES_FILE=$(mktemp)
trap "rm -f $PRACTICE_SCORES_FILE $DOMAIN_SCORES_FILE" EXIT

TOTAL_SUM=0
TOTAL_COUNT=0

for practice_file in "$PRACTICES_DIR"/*.yaml "$PRACTICES_DIR"/*.yml; do
    [[ -f "$practice_file" ]] || continue

    PRACTICE=$(yq '.practice // ""' "$practice_file" 2>/dev/null)
    DOMAIN=$(yq '.domain // ""' "$practice_file" 2>/dev/null)

    [[ -z "$PRACTICE" || "$PRACTICE" == "null" ]] && continue

    # Get all responses and calculate score
    practice_sum=0
    practice_count=0

    # Process each level
    for level in "level_1" "level_2" "level_3"; do
        responses=$(yq ".$level[].response // \"\"" "$practice_file" 2>/dev/null | grep -v '^$' || true)

        while IFS= read -r response; do
            [[ -z "$response" || "$response" == "null" ]] && continue

            case "$response" in
                "yes") score="1.0" ;;
                "partial") score="0.5" ;;
                "no") score="0.0" ;;
                "na"|"") continue ;;
                *) score="0.0" ;;
            esac

            practice_sum=$(echo "$practice_sum + $score" | bc)
            practice_count=$((practice_count + 1))
        done <<< "$responses"
    done

    # Store practice score
    if [[ $practice_count -gt 0 ]]; then
        practice_score=$(echo "scale=2; $practice_sum / $practice_count" | bc)
        echo "$PRACTICE $practice_score" >> "$PRACTICE_SCORES_FILE"
        echo "$DOMAIN $practice_sum $practice_count" >> "$DOMAIN_SCORES_FILE"

        TOTAL_SUM=$(echo "$TOTAL_SUM + $practice_sum" | bc)
        TOTAL_COUNT=$((TOTAL_COUNT + practice_count))
    fi
done

# Calculate overall score
if [[ $TOTAL_COUNT -gt 0 ]]; then
    OVERALL_SCORE=$(echo "scale=2; $TOTAL_SUM / $TOTAL_COUNT" | bc)
else
    OVERALL_SCORE="0.0"
fi

# Ensure score has leading zero
[[ "$OVERALL_SCORE" == .* ]] && OVERALL_SCORE="0$OVERALL_SCORE"

# Determine level
determine_level() {
    local score="$1"
    if (( $(echo "$score >= 2.5" | bc -l) )); then
        echo "L3 (Industry-Leading)"
    elif (( $(echo "$score >= 1.5" | bc -l) )); then
        echo "L2 (Comprehensive)"
    elif (( $(echo "$score >= 0.5" | bc -l) )); then
        echo "L1 (Foundational)"
    else
        echo "L0 (Pre-Foundational)"
    fi
}

MATURITY_LEVEL=$(determine_level "$OVERALL_SCORE")

# Check if passed
if (( $(echo "$OVERALL_SCORE >= $FAIL_THRESHOLD" | bc -l) )); then
    PASSED=1
else
    PASSED=0
fi

# Output based on format
if [[ "$OUTPUT_FORMAT" == "--json" ]]; then
    # JSON output
    echo "{"
    echo "  \"project\": \"$PROJECT_NAME\","
    echo "  \"timestamp\": \"$(date -u +%Y-%m-%dT%H:%M:%SZ)\","
    echo "  \"overall_score\": $OVERALL_SCORE,"
    echo "  \"maturity_level\": \"$MATURITY_LEVEL\","
    echo "  \"fail_threshold\": $FAIL_THRESHOLD,"
    echo "  \"passed\": $PASSED,"
    echo "  \"practices\": {"

    first=true
    while IFS=' ' read -r practice score; do
        [[ -z "$practice" ]] && continue
        [[ "$first" != true ]] && echo ","
        echo -n "    \"$practice\": $score"
        first=false
    done < "$PRACTICE_SCORES_FILE"

    echo ""
    echo "  },"
    echo "  \"domains\": {"

    # Aggregate domain scores
    first=true
    sort -u -k1,1 "$DOMAIN_SCORES_FILE" | while read -r domain; do
        [[ -z "$domain" ]] && continue
        domain_name=$(echo "$domain" | cut -d' ' -f1)
        domain_sum=$(grep "^$domain_name " "$DOMAIN_SCORES_FILE" | awk '{sum+=$2} END {print sum}')
        domain_count=$(grep "^$domain_name " "$DOMAIN_SCORES_FILE" | awk '{sum+=$3} END {print sum}')
        if [[ -n "$domain_count" && "$domain_count" -gt 0 ]]; then
            domain_score=$(echo "scale=2; $domain_sum / $domain_count" | bc)
            [[ "$domain_score" == .* ]] && domain_score="0$domain_score"
            [[ "$first" != true ]] && echo ","
            echo -n "    \"$domain_name\": $domain_score"
            first=false
        fi
    done

    echo ""
    echo "  }"
    echo "}"
else
    # Text output
    echo "========================================"
    echo "VerifhaiDevOps - HAIAMM Scores"
    echo "========================================"
    echo ""
    echo "Project: $PROJECT_NAME"
    echo "Date: $(date +%Y-%m-%d)"
    echo ""
    echo "----------------------------------------"
    echo "OVERALL SCORE: $OVERALL_SCORE / 3.0"
    echo "MATURITY LEVEL: $MATURITY_LEVEL"
    echo "----------------------------------------"
    echo ""

    # Practice scores
    echo "Practice Scores:"
    while IFS=' ' read -r practice score; do
        [[ -z "$practice" ]] && continue
        level=$(determine_level "$score")
        printf "  %-4s: %s (%s)\n" "$practice" "$score" "$level"
    done < "$PRACTICE_SCORES_FILE"
    echo ""

    # Threshold check
    echo "----------------------------------------"
    echo "Threshold: $FAIL_THRESHOLD"
    if [[ $PASSED -eq 1 ]]; then
        echo -e "Status: ${GREEN}PASSED${NC}"
    else
        echo -e "Status: ${RED}FAILED${NC}"
    fi
    echo "----------------------------------------"
fi

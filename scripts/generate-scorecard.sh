#!/bin/bash
# VerifhaiDevOps - Generate Markdown Scorecard
# Usage: ./generate-scorecard.sh <verifhai-dir>

set -e

VERIFHAI_DIR="${1:-.verifhai}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUTPUT_DIR="$VERIFHAI_DIR/scorecards"

# Create output directory
mkdir -p "$OUTPUT_DIR"

# Check for yq
if ! command -v yq &> /dev/null; then
    echo "Error: 'yq' is required. Install with: brew install yq"
    exit 1
fi

# Get scores as JSON
SCORES=$("$SCRIPT_DIR/score.sh" "$VERIFHAI_DIR" --json)

# Parse scores
PROJECT_NAME=$(echo "$SCORES" | yq -r '.project')
OVERALL_SCORE=$(echo "$SCORES" | yq -r '.overall_score')
MATURITY_LEVEL=$(echo "$SCORES" | yq -r '.maturity_level')
TIMESTAMP=$(echo "$SCORES" | yq -r '.timestamp')
PASSED=$(echo "$SCORES" | yq -r '.passed')

# Get config info
CONFIG_FILE="$VERIFHAI_DIR/config.yaml"
if [[ -f "$CONFIG_FILE" ]]; then
    PROJECT_TYPE=$(yq '.project.type' "$CONFIG_FILE" 2>/dev/null || echo "unknown")
    RISK_LEVEL=$(yq '.project.risk_level // "medium"' "$CONFIG_FILE" 2>/dev/null)
    TARGET_LEVEL=$(yq '.settings.target_level // 2' "$CONFIG_FILE" 2>/dev/null)
else
    PROJECT_TYPE="unknown"
    RISK_LEVEL="medium"
    TARGET_LEVEL="2"
fi

# Determine score emoji
score_emoji() {
    local score="$1"
    if (( $(echo "$score >= 2.5" | bc -l) )); then
        echo "🟢"
    elif (( $(echo "$score >= 1.5" | bc -l) )); then
        echo "🟡"
    elif (( $(echo "$score >= 0.5" | bc -l) )); then
        echo "🟠"
    else
        echo "🔴"
    fi
}

# Generate main scorecard
SCORECARD_FILE="$OUTPUT_DIR/latest.md"
DATE_STR=$(date +%Y-%m-%d)

cat > "$SCORECARD_FILE" << EOF
# HAIAMM Security Scorecard

## $PROJECT_NAME

**Generated:** $DATE_STR
**Framework:** HAIAMM v2.2
**Tool:** [VerifhaiDevOps](https://github.com/your-org/verifhaidevops)

---

## Executive Summary

| Metric | Value |
|--------|-------|
| **Overall Score** | $(score_emoji "$OVERALL_SCORE") **$OVERALL_SCORE** / 3.0 |
| **Maturity Level** | $MATURITY_LEVEL |
| **Project Type** | $PROJECT_TYPE |
| **Risk Level** | $RISK_LEVEL |
| **Target Level** | L$TARGET_LEVEL |
| **CI Status** | $([ "$PASSED" = "1" ] && echo "✅ Passed" || echo "❌ Failed") |

---

## Practice Scores

| Practice | Score | Level | Status |
|----------|-------|-------|--------|
EOF

# Add practice scores
echo "$SCORES" | yq -r '.practices | to_entries[] | "\(.key) \(.value)"' | while read practice score; do
    level=$(echo "$score" | awk '{
        if ($1 >= 2.5) print "L3"
        else if ($1 >= 1.5) print "L2"
        else if ($1 >= 0.5) print "L1"
        else print "L0"
    }')
    emoji=$(score_emoji "$score")
    printf "| **%s** | %s %s | %s | %s |\n" "$practice" "$emoji" "$score" "$level" "$([ $(echo "$score >= 1.0" | bc -l) -eq 1 ] && echo "✓" || echo "⚠")" >> "$SCORECARD_FILE"
done

cat >> "$SCORECARD_FILE" << 'EOF'

---

## Domain Coverage

EOF

# Add domain scores
echo "| Domain | Score | Status |" >> "$SCORECARD_FILE"
echo "|--------|-------|--------|" >> "$SCORECARD_FILE"

echo "$SCORES" | yq -r '.domains | to_entries[] | "\(.key) \(.value)"' | while read domain score; do
    emoji=$(score_emoji "$score")
    # Capitalize first letter (bash 3 compatible)
    domain_cap="$(echo "$domain" | awk '{print toupper(substr($0,1,1)) substr($0,2)}')"
    status="Needs Work"
    if [ $(echo "$score >= 1.0" | bc -l) -eq 1 ]; then
        status="Active"
    fi
    echo "| **$domain_cap** | $emoji $score | $status |" >> "$SCORECARD_FILE"
done

cat >> "$SCORECARD_FILE" << 'EOF'

---

## AI Threat Coverage

The following AI-specific threats from HAIAMM are tracked:

| Threat | Description | Mitigating Practices |
|--------|-------------|---------------------|
| **EA** | Excessive Agency | TA, SR, SA, ML |
| **AGH** | Agent Goal Hijacking | TA, SR, SA, IR, ST, ML |
| **TM** | Tool Misuse | TA, SR, IR, ST |
| **RA** | Rogue Agents | TA, SA, IM, ML |

---

## Maturity Level Definitions

| Level | Name | Score Range | Description |
|-------|------|-------------|-------------|
| L1 | Foundational | 0.5 - 1.4 | Essential security basics |
| L2 | Comprehensive | 1.5 - 2.4 | Structured security program |
| L3 | Industry-Leading | 2.5 - 3.0 | Optimized, measured, continuous |

---

## Next Steps

EOF

# Add recommendations based on score
if (( $(echo "$OVERALL_SCORE < 1.0" | bc -l) )); then
    cat >> "$SCORECARD_FILE" << 'EOF'
### Priority: Critical

Your score is below the foundational level. Focus on:

1. **Complete SR (Security Requirements)** - Define what your AI CAN/CANNOT do
2. **Complete TA (Threat Assessment)** - Identify AI-specific risks
3. **Complete SA (Secure Architecture)** - Implement basic security controls

EOF
elif (( $(echo "$OVERALL_SCORE < 1.5" | bc -l) )); then
    cat >> "$SCORECARD_FILE" << 'EOF'
### Priority: High

You've achieved foundational security. To reach L2:

1. **Strengthen existing practices** - Move from "partial" to "yes"
2. **Add verification practices** - IR, ST, DR
3. **Implement monitoring** - ML practice

EOF
elif (( $(echo "$OVERALL_SCORE < 2.5" | bc -l) )); then
    cat >> "$SCORECARD_FILE" << 'EOF'
### Priority: Medium

You've achieved comprehensive security. To reach L3:

1. **Complete Level 3 questions** in each practice
2. **Implement automated validation** of security requirements
3. **Establish continuous improvement** metrics

EOF
else
    cat >> "$SCORECARD_FILE" << 'EOF'
### Priority: Maintain

You've achieved industry-leading security!

1. **Maintain current practices** with regular reassessment
2. **Share learnings** with other teams
3. **Contribute back** to HAIAMM framework

EOF
fi

cat >> "$SCORECARD_FILE" << EOF

---

## Assessment History

| Date | Score | Level | Assessor |
|------|-------|-------|----------|
| $DATE_STR | $OVERALL_SCORE | $MATURITY_LEVEL | CI/CD |

---

*Generated by [VerifhaiDevOps](https://github.com/your-org/verifhaidevops)*
EOF

echo "Generated: $SCORECARD_FILE"

# Generate one-pager
ONE_PAGER_FILE="$OUTPUT_DIR/one-pager.md"

cat > "$ONE_PAGER_FILE" << EOF
# $PROJECT_NAME - Security One-Pager

**Date:** $DATE_STR | **Score:** $(score_emoji "$OVERALL_SCORE") $OVERALL_SCORE/3.0 | **Level:** $MATURITY_LEVEL

## Quick Stats

- **Type:** $PROJECT_TYPE
- **Risk:** $RISK_LEVEL
- **Target:** L$TARGET_LEVEL
- **Status:** $([ "$PASSED" = "1" ] && echo "✅ Passing" || echo "❌ Below threshold")

## Practices at a Glance

EOF

echo "$SCORES" | yq -r '.practices | to_entries[] | "\(.key):\(.value)"' | while IFS=: read practice score; do
    emoji=$(score_emoji "$score")
    echo "- $emoji **$practice**: $score" >> "$ONE_PAGER_FILE"
done

cat >> "$ONE_PAGER_FILE" << EOF

## Top Priority

$(if (( $(echo "$OVERALL_SCORE < 1.5" | bc -l) )); then
    echo "Complete foundational practices (SR, TA, SA) to establish baseline security."
else
    echo "Continue strengthening current practices and work toward next maturity level."
fi)

---
*[Full Scorecard](latest.md) | [VerifhaiDevOps](https://github.com/your-org/verifhaidevops)*
EOF

echo "Generated: $ONE_PAGER_FILE"

# Save JSON scores
echo "$SCORES" > "$OUTPUT_DIR/scores.json"
echo "Generated: $OUTPUT_DIR/scores.json"

echo ""
echo "Scorecard generation complete!"

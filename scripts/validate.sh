#!/bin/bash
# VerifhaiDevOps - Validate YAML files against schemas
# Usage: ./validate.sh <verifhai-dir>

set -e

VERIFHAI_DIR="${1:-.verifhai}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCHEMA_DIR="${SCRIPT_DIR}/../schemas"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "========================================"
echo "VerifhaiDevOps - YAML Validation"
echo "========================================"
echo ""

# Check if directory exists
if [[ ! -d "$VERIFHAI_DIR" ]]; then
    echo -e "${RED}Error: Directory '$VERIFHAI_DIR' not found${NC}"
    exit 1
fi

# Check for required tools
if ! command -v yq &> /dev/null; then
    echo -e "${RED}Error: 'yq' is required. Install with: brew install yq${NC}"
    exit 1
fi
YQ_AVAILABLE=true

ERRORS=0
WARNINGS=0
VALIDATED=0

# Validate config.yaml
CONFIG_FILE="$VERIFHAI_DIR/config.yaml"
if [[ -f "$CONFIG_FILE" ]]; then
    echo -n "Validating config.yaml... "

    # Basic YAML syntax check using yq
    if yq '.' "$CONFIG_FILE" > /dev/null 2>&1; then
        echo -e "${GREEN}OK${NC}"
        ((VALIDATED++))

        # Check required fields
        if $YQ_AVAILABLE; then
            VERSION=$(yq '.version' "$CONFIG_FILE" 2>/dev/null || echo "")
            PROJECT_NAME=$(yq '.project.name' "$CONFIG_FILE" 2>/dev/null || echo "")
            PROJECT_TYPE=$(yq '.project.type' "$CONFIG_FILE" 2>/dev/null || echo "")

            if [[ -z "$VERSION" || "$VERSION" == "null" ]]; then
                echo -e "  ${YELLOW}Warning: 'version' not set${NC}"
                ((WARNINGS++))
            fi
            if [[ -z "$PROJECT_NAME" || "$PROJECT_NAME" == "null" ]]; then
                echo -e "  ${RED}Error: 'project.name' required${NC}"
                ((ERRORS++))
            fi
            if [[ -z "$PROJECT_TYPE" || "$PROJECT_TYPE" == "null" ]]; then
                echo -e "  ${RED}Error: 'project.type' required${NC}"
                ((ERRORS++))
            fi
        fi
    else
        echo -e "${RED}INVALID YAML${NC}"
        ((ERRORS++))
    fi
else
    echo -e "${RED}Error: config.yaml not found${NC}"
    ((ERRORS++))
fi

# Validate practice files
PRACTICES_DIR="$VERIFHAI_DIR/assessments/practices"
if [[ -d "$PRACTICES_DIR" ]]; then
    echo ""
    echo "Validating practice assessments..."

    for practice_file in "$PRACTICES_DIR"/*.yaml "$PRACTICES_DIR"/*.yml; do
        [[ -f "$practice_file" ]] || continue

        filename=$(basename "$practice_file")
        echo -n "  $filename... "

        # Basic YAML syntax check using yq
        if yq '.' "$practice_file" > /dev/null 2>&1; then
            echo -e "${GREEN}OK${NC}"
            ((VALIDATED++))

            # Check required fields
            if $YQ_AVAILABLE; then
                PRACTICE=$(yq '.practice' "$practice_file" 2>/dev/null || echo "")
                DOMAIN=$(yq '.domain' "$practice_file" 2>/dev/null || echo "")
                ASSESSED_BY=$(yq '.assessed_by' "$practice_file" 2>/dev/null || echo "")
                ASSESSED_DATE=$(yq '.assessed_date' "$practice_file" 2>/dev/null || echo "")

                if [[ -z "$PRACTICE" || "$PRACTICE" == "null" ]]; then
                    echo -e "    ${RED}Error: 'practice' required${NC}"
                    ((ERRORS++))
                fi
                if [[ -z "$DOMAIN" || "$DOMAIN" == "null" ]]; then
                    echo -e "    ${RED}Error: 'domain' required${NC}"
                    ((ERRORS++))
                fi
                if [[ -z "$ASSESSED_BY" || "$ASSESSED_BY" == "null" || "$ASSESSED_BY" == "your.email@example.com" ]]; then
                    echo -e "    ${YELLOW}Warning: 'assessed_by' not set or is placeholder${NC}"
                    ((WARNINGS++))
                fi

                # Check for empty responses
                EMPTY_RESPONSES=$(yq '.. | select(. == "") | parent | .id' "$practice_file" 2>/dev/null | grep -c "L[1-3]" || echo "0")
                if [[ "$EMPTY_RESPONSES" -gt 0 ]]; then
                    echo -e "    ${YELLOW}Warning: $EMPTY_RESPONSES questions with empty responses${NC}"
                    ((WARNINGS++))
                fi
            fi
        else
            echo -e "${RED}INVALID YAML${NC}"
            ((ERRORS++))
        fi
    done
else
    echo -e "${YELLOW}Warning: No practice assessments found in $PRACTICES_DIR${NC}"
    ((WARNINGS++))
fi

# Summary
echo ""
echo "========================================"
echo "Validation Summary"
echo "========================================"
echo "Files validated: $VALIDATED"
echo -e "Errors: ${RED}$ERRORS${NC}"
echo -e "Warnings: ${YELLOW}$WARNINGS${NC}"
echo ""

if [[ $ERRORS -gt 0 ]]; then
    echo -e "${RED}Validation FAILED${NC}"
    exit 1
else
    echo -e "${GREEN}Validation PASSED${NC}"
    exit 0
fi

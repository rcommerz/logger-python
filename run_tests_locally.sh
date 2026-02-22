#!/bin/bash

# Local CI/CD Test Runner
# Runs all GitHub Actions checks locally before pushing

set -e  # Exit on first error

echo "🚀 Running Local CI/CD Tests"
echo "=============================="
echo ""

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Track overall status
FAILED=0

# Function to run a check
run_check() {
    local name=$1
    local command=$2

    echo -e "${YELLOW}▶ Running: $name${NC}"
    if eval "$command"; then
        echo -e "${GREEN}✅ PASSED: $name${NC}"
        echo ""
        return 0
    else
        echo -e "${RED}❌ FAILED: $name${NC}"
        echo ""
        FAILED=1
        return 1
    fi
}

# 1. Tests with Coverage
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📋 TEST SUITE"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
run_check "pytest with coverage" "pytest --cov=rcommerz_logger --cov-report=term --cov-report=xml -v" || true
run_check "100% coverage requirement" "coverage report --fail-under=100" || true

# 2. Code Quality
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🎨 CODE QUALITY"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
run_check "Black formatting" "black --check src/ tests/" || true
run_check "flake8 errors" "flake8 src/ tests/ --count --select=E9,F63,F7,F82 --show-source --statistics" || true
run_check "flake8 warnings" "flake8 src/ tests/ --count --exit-zero --max-complexity=10 --max-line-length=127 --statistics" || true
run_check "mypy type checking" "mypy src/ --ignore-missing-imports" || true

# 3. Security
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🔒 SECURITY SCANS"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
run_check "Safety vulnerability scan" "safety check" || true
run_check "Bandit security scan" "bandit -r src/ -ll" || true

# Final summary
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if [ $FAILED -eq 0 ]; then
    echo -e "${GREEN}✅ ALL CHECKS PASSED!${NC}"
    echo -e "${GREEN}✅ Ready to push to GitHub!${NC}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    exit 0
else
    echo -e "${RED}❌ SOME CHECKS FAILED!${NC}"
    echo -e "${RED}❌ Please fix the issues before pushing${NC}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    exit 1
fi

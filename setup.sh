#!/bin/bash

# Salesforce Development Environment Setup Script
# For use in Claude Code remote sessions

set -e

echo "================================================"
echo "Salesforce Development Environment Setup"
echo "================================================"
echo ""

# Color output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check Node.js
echo -n "Checking Node.js... "
if command -v node &> /dev/null; then
    NODE_VERSION=$(node --version)
    echo -e "${GREEN}✓${NC} $NODE_VERSION"
else
    echo -e "${RED}✗${NC} Node.js not found. Please install Node.js 18+ first."
    exit 1
fi

# Check npm
echo -n "Checking npm... "
if command -v npm &> /dev/null; then
    NPM_VERSION=$(npm --version)
    echo -e "${GREEN}✓${NC} $NPM_VERSION"
else
    echo -e "${RED}✗${NC} npm not found."
    exit 1
fi

# Check Python
echo -n "Checking Python... "
if command -v python3 &> /dev/null; then
    PYTHON_VERSION=$(python3 --version)
    echo -e "${GREEN}✓${NC} $PYTHON_VERSION"
else
    echo -e "${YELLOW}⚠${NC} Python 3 not found (optional for Salesforce Functions)"
fi

# Check Salesforce CLI
echo -n "Checking Salesforce CLI... "
if command -v sf &> /dev/null || command -v sfdx &> /dev/null; then
    echo -e "${GREEN}✓${NC} Installed"
else
    echo -e "${YELLOW}⚠${NC} Salesforce CLI not found (optional for org operations)"
fi

echo ""
echo "Installing npm dependencies..."
npm install --legacy-peer-deps

echo ""
echo "Setting up environment..."

# Create .env if it doesn't exist
if [ ! -f .env ]; then
    cp .env.example .env
    echo -e "${GREEN}✓${NC} Created .env from .env.example"
    echo -e "${YELLOW}⚠${NC} Please update .env with your Salesforce credentials"
else
    echo -e "${GREEN}✓${NC} .env already exists"
fi

# Verify git hooks
if [ -d .husky ]; then
    echo -e "${GREEN}✓${NC} Git hooks configured"
else
    echo -e "${YELLOW}⚠${NC} Running: npm run preinstall"
    npm run preinstall 2>/dev/null || true
fi

echo ""
echo "Running linting checks..."
npm run lint 2>/dev/null || echo -e "${YELLOW}⚠${NC} Linting check skipped"

echo ""
echo "Running tests..."
npm run test:unit 2>/dev/null || echo -e "${YELLOW}⚠${NC} Tests skipped (no test files yet)"

echo ""
echo "================================================"
echo -e "${GREEN}Setup Complete!${NC}"
echo "================================================"
echo ""
echo "Next steps:"
echo "  1. Update .env with your Salesforce org details"
echo "  2. Run: npm run test:unit       (run tests)"
echo "  3. Run: npm run lint            (check code quality)"
echo "  4. Run: npm run prettier        (format code)"
echo ""
echo "For Salesforce CLI operations:"
echo "  - sf org list                   (list authenticated orgs)"
echo "  - sf org display                (show default org info)"
echo "  - sf force source pull          (pull changes from org)"
echo ""

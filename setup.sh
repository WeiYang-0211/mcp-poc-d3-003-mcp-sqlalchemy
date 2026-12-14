#!/usr/bin/env bash
# D3-003: python -m mcp_sqlalchemy (PyPI package mcp-sqlalchemy 0.2.4)
set -euo pipefail
cd "$(dirname "$0")"
python3 -m venv .venv 2>/dev/null || true
. .venv/bin/activate
pip install -q "mcp-sqlalchemy==0.2.4"
echo "ready: . .venv/bin/activate && python poc.py"

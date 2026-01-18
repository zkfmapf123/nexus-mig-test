#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"
RESULT_FILE="$ROOT_DIR/.test-results"

# 결과 초기화
PYPI_UPLOAD="❌"
PYPI_DOWNLOAD="❌"

echo "========================================"
echo "  Python Nexus 테스트 스크립트"
echo "========================================"

# .env 로드
if [ ! -f "$ROOT_DIR/.env" ]; then
    echo "❌ .env 파일이 없습니다. env.example을 복사하세요:"
    echo "   cp env.example .env"
    exit 1
fi

source "$ROOT_DIR/.env"
export NEXUS_URL NEXUS_USERNAME NEXUS_PASSWORD

PYTHON_CMD=$(command -v python3 || command -v python)

if [ -z "$PYTHON_CMD" ]; then
    echo "❌ Python이 설치되어 있지 않습니다"
    exit 1
fi

echo ""
echo "📋 설정 정보:"
echo "   NEXUS_URL: $NEXUS_URL"
echo "   NEXUS_USERNAME: $NEXUS_USERNAME"
echo "   🐍 Python: $PYTHON_CMD"
echo ""

# ========================================
# 1. 패키지 업로드
# ========================================
echo "========================================"
echo "📤 Step 1: 패키지 업로드"
echo "========================================"

cd "$ROOT_DIR/packages/python-package"

echo "🧪 로컬 테스트..."
$PYTHON_CMD test.py

echo "🔧 빌드용 가상환경 생성..."
rm -rf .build-venv
$PYTHON_CMD -m venv .build-venv
source .build-venv/bin/activate

echo "🔧 빌드 도구 설치..."
pip install --upgrade pip -q
pip install build twine -q

echo "🏗️  패키지 빌드..."
rm -rf dist/ build/ *.egg-info/
python -m build

echo "🚀 twine upload..."
if twine upload \
  --repository-url "http://${NEXUS_URL}/repository/pypi-hosted/" \
  -u "${NEXUS_USERNAME}" \
  -p "${NEXUS_PASSWORD}" \
  dist/* 2>&1 | tee /tmp/twine-upload.log; then
    echo "✅ 패키지 업로드 완료!"
    PYPI_UPLOAD="✅"
else
    if grep -qi "already exists\|conflict\|400" /tmp/twine-upload.log; then
        echo "⚠️  이미있음 - 다음으로 넘어갑니다"
        PYPI_UPLOAD="✅"
    else
        echo "❌ 업로드 실패"
        cat /tmp/twine-upload.log
    fi
fi

deactivate
rm -rf .build-venv
echo ""

# ========================================
# 2. 앱에서 다운로드
# ========================================
echo "========================================"
echo "📥 Step 2: 앱에서 다운로드"
echo "========================================"

cd "$ROOT_DIR/apps/python-app"

echo "🔧 가상환경 생성..."
rm -rf venv
$PYTHON_CMD -m venv venv
source venv/bin/activate

echo "📦 pip install..."
if pip install \
  --index-url "http://${NEXUS_USERNAME}:${NEXUS_PASSWORD}@${NEXUS_URL}/repository/pypi-hosted/simple/" \
  --trusted-host "${NEXUS_URL}" \
  -r requirements.txt; then
    echo "🚀 앱 실행..."
    if python main.py; then
        PYPI_DOWNLOAD="✅"
    fi
    echo ""
    echo "========================================"
    echo "✅ Python 테스트 완료!"
    echo "========================================"
else
    echo "❌ pip install 실패"
fi

deactivate 2>/dev/null || true

# 결과 저장
echo "PYPI_UPLOAD=$PYPI_UPLOAD" >> "$RESULT_FILE"
echo "PYPI_DOWNLOAD=$PYPI_DOWNLOAD" >> "$RESULT_FILE"

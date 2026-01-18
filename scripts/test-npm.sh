#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"
RESULT_FILE="$ROOT_DIR/.test-results"

# 결과 초기화
NPM_UPLOAD="❌"
NPM_DOWNLOAD="❌"

echo "========================================"
echo "  NPM Nexus 테스트 스크립트"
echo "========================================"

# .env 로드
if [ ! -f "$ROOT_DIR/.env" ]; then
    echo "❌ .env 파일이 없습니다. env.example을 복사하세요:"
    echo "   cp env.example .env"
    exit 1
fi

source "$ROOT_DIR/.env"
export NEXUS_URL NEXUS_USERNAME NEXUS_PASSWORD

echo ""
echo "📋 설정 정보:"
echo "   NEXUS_URL: $NEXUS_URL"
echo "   NEXUS_USERNAME: $NEXUS_USERNAME"
echo ""

# ========================================
# 1. 패키지 업로드
# ========================================
echo "========================================" 
echo "📤 Step 1: 패키지 업로드"
echo "========================================"

cd "$ROOT_DIR/packages/npm-package"

echo "🔧 .npmrc 생성 중..."
cat > .npmrc << EOF
registry=http://${NEXUS_URL}/repository/npm-hosted/
//${NEXUS_URL}/repository/npm-hosted/:_auth=$(echo -n "${NEXUS_USERNAME}:${NEXUS_PASSWORD}" | base64)
EOF

echo "🧪 로컬 테스트..."
npm test

echo "🚀 npm publish..."
if npm publish 2>&1 | tee /tmp/npm-publish.log; then
    echo "✅ 패키지 업로드 완료!"
    NPM_UPLOAD="✅"
else
    if grep -q "does not allow updating" /tmp/npm-publish.log; then
        echo "⚠️  이미있음 - 다음으로 넘어갑니다"
        NPM_UPLOAD="✅"
    else
        echo "❌ 업로드 실패"
        cat /tmp/npm-publish.log
    fi
fi
echo ""

# ========================================
# 2. 앱에서 다운로드
# ========================================
echo "========================================"
echo "📥 Step 2: 앱에서 다운로드"
echo "========================================"

cd "$ROOT_DIR/apps/node-app"

echo "🔧 .npmrc 생성 중 (npm-hosted)..."
cat > .npmrc << EOF
registry=http://${NEXUS_URL}/repository/npm-hosted/
//${NEXUS_URL}/repository/npm-hosted/:_auth=$(echo -n "${NEXUS_USERNAME}:${NEXUS_PASSWORD}" | base64)
EOF

echo "📦 npm install..."
rm -rf node_modules package-lock.json
if npm install; then
    echo "🚀 앱 실행..."
    if npm start; then
        NPM_DOWNLOAD="✅"
    fi
    echo ""
    echo "========================================"
    echo "✅ NPM 테스트 완료!"
    echo "========================================"
else
    echo "❌ npm install 실패"
fi

# 결과 저장
echo "NPM_UPLOAD=$NPM_UPLOAD" >> "$RESULT_FILE"
echo "NPM_DOWNLOAD=$NPM_DOWNLOAD" >> "$RESULT_FILE"

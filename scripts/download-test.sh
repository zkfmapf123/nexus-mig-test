#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"
RESULT_FILE="$ROOT_DIR/.test-results"

# 결과 파일 초기화
rm -f "$RESULT_FILE"
touch "$RESULT_FILE"

echo "========================================"
echo "  Nexus 다운로드 테스트 (업로드 생략)"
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

# 결과 변수
NPM_DOWNLOAD="❌"
PYPI_DOWNLOAD="❌"
MAVEN_DOWNLOAD="❌"

# ========================================
# 1. NPM 다운로드 테스트
# ========================================
echo "🟢 [1/3] NPM 다운로드 테스트..."
echo "----------------------------------------"

cd "$ROOT_DIR/apps/node-app"

cat > .npmrc << EOF
registry=http://${NEXUS_URL}/repository/npm-hosted/
//${NEXUS_URL}/repository/npm-hosted/:_auth=$(echo -n "${NEXUS_USERNAME}:${NEXUS_PASSWORD}" | base64)
EOF

rm -rf node_modules package-lock.json
if npm install 2>/dev/null; then
    if npm start 2>/dev/null; then
        NPM_DOWNLOAD="✅"
        echo "✅ NPM 다운로드 성공!"
    else
        echo "❌ NPM 앱 실행 실패"
    fi
else
    echo "❌ NPM 다운로드 실패"
fi
echo ""

# ========================================
# 2. Python 다운로드 테스트
# ========================================
echo "🟡 [2/3] Python 다운로드 테스트..."
echo "----------------------------------------"

PYTHON_CMD=$(command -v python3 || command -v python)

if [ -z "$PYTHON_CMD" ]; then
    echo "❌ Python이 설치되어 있지 않습니다"
else
    cd "$ROOT_DIR/apps/python-app"
    
    rm -rf venv
    $PYTHON_CMD -m venv venv
    source venv/bin/activate
    
    if pip install \
      --index-url "http://${NEXUS_USERNAME}:${NEXUS_PASSWORD}@${NEXUS_URL}/repository/pypi-hosted/simple/" \
      --trusted-host "${NEXUS_URL}" \
      -r requirements.txt 2>/dev/null; then
        if python main.py 2>/dev/null; then
            PYPI_DOWNLOAD="✅"
            echo "✅ Python 다운로드 성공!"
        else
            echo "❌ Python 앱 실행 실패"
        fi
    else
        echo "❌ Python 다운로드 실패"
    fi
    
    deactivate 2>/dev/null || true
fi
echo ""

# ========================================
# 3. Maven 다운로드 테스트
# ========================================
echo "🔴 [3/3] Maven 다운로드 테스트..."
echo "----------------------------------------"

if ! command -v mvn &> /dev/null; then
    echo "❌ Maven이 설치되어 있지 않습니다"
else
    # Maven 설정
    mkdir -p ~/.m2
    cat > ~/.m2/settings.xml << EOF
<settings>
  <servers>
    <server>
      <id>nexus</id>
      <username>${NEXUS_USERNAME}</username>
      <password>${NEXUS_PASSWORD}</password>
    </server>
  </servers>
  <mirrors>
    <mirror>
      <id>maven-default-http-blocker</id>
      <mirrorOf>dummy</mirrorOf>
      <name>Dummy</name>
      <url>http://0.0.0.0/</url>
      <blocked>false</blocked>
    </mirror>
  </mirrors>
</settings>
EOF

    cd "$ROOT_DIR/apps/java-app"
    
    # 로컬 캐시 삭제 (정확한 다운로드 테스트를 위해)
    rm -rf ~/.m2/repository/com/testnexus
    
    mvn clean -q 2>/dev/null
    
    if mvn compile -q 2>/dev/null; then
        if mvn exec:java -q 2>/dev/null; then
            MAVEN_DOWNLOAD="✅"
            echo "✅ Maven 다운로드 성공!"
        else
            echo "❌ Maven 앱 실행 실패"
        fi
    else
        echo "❌ Maven 다운로드 실패"
    fi
fi
echo ""

# ========================================
# 결과 테이블 출력
# ========================================
echo "========================================"
echo "  📊 다운로드 테스트 결과"
echo "========================================"
echo ""
echo "┌──────────┬──────────┐"
echo "│  Type    │ Download │"
echo "├──────────┼──────────┤"
printf "│  npm     │    %s    │\n" "$NPM_DOWNLOAD"
echo "├──────────┼──────────┤"
printf "│  pypi    │    %s    │\n" "$PYPI_DOWNLOAD"
echo "├──────────┼──────────┤"
printf "│  maven   │    %s    │\n" "$MAVEN_DOWNLOAD"
echo "└──────────┴──────────┘"
echo ""

# 전체 결과 판정
ALL_PASS=true
for result in "$NPM_DOWNLOAD" "$PYPI_DOWNLOAD" "$MAVEN_DOWNLOAD"; do
    if [ "$result" = "❌" ]; then
        ALL_PASS=false
        break
    fi
done

if [ "$ALL_PASS" = true ]; then
    echo "🎉 모든 다운로드 테스트 통과!"
else
    echo "⚠️  일부 테스트 실패"
fi
echo "========================================"

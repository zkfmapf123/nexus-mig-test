#!/bin/bash

#############################################
# Nexus Repository Sync Script
# old_nexus -> new_nexus 패키지 동기화
#############################################

set -e

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 사용법 출력
usage() {
    echo "Usage: $0 --repo <repository> --old-url <old_nexus_url> --new-url <new_nexus_url> --username <username> --password <password>"
    echo ""
    echo "Arguments:"
    echo "  --repo       Repository name (e.g., npm-hosted, pypi-hosted, maven-hosted)"
    echo "  --old-url    Old Nexus URL (e.g., http://54.180.250.105)"
    echo "  --new-url    New Nexus URL (e.g., http://3.39.252.179)"
    echo "  --username   Nexus username"
    echo "  --password   Nexus password"
    echo ""
    echo "Example:"
    echo "  $0 --repo npm-hosted --old-url http://54.180.250.105 --new-url http://3.39.252.179 --username admin --password mypassword"
    exit 1
}

# 매개변수 파싱
while [[ $# -gt 0 ]]; do
    case $1 in
        --repo)
            REPO="$2"
            shift 2
            ;;
        --old-url)
            OLD_URL="$2"
            shift 2
            ;;
        --new-url)
            NEW_URL="$2"
            shift 2
            ;;
        --username)
            USERNAME="$2"
            shift 2
            ;;
        --password)
            PASSWORD="$2"
            shift 2
            ;;
        -h|--help)
            usage
            ;;
        *)
            echo "Unknown option: $1"
            usage
            ;;
    esac
done

# 필수 매개변수 확인
if [ -z "$REPO" ] || [ -z "$OLD_URL" ] || [ -z "$NEW_URL" ] || [ -z "$USERNAME" ] || [ -z "$PASSWORD" ]; then
    echo -e "${RED}Error: Missing required arguments${NC}"
    usage
fi

# Repository 타입 감지
detect_repo_type() {
    if [[ "$REPO" == *"npm"* ]]; then
        echo "npm"
    elif [[ "$REPO" == *"pypi"* ]]; then
        echo "pypi"
    elif [[ "$REPO" == *"maven"* ]]; then
        echo "maven"
    else
        echo "unknown"
    fi
}

REPO_TYPE=$(detect_repo_type)

echo "========================================"
echo -e "  ${BLUE}Nexus Repository Sync${NC}"
echo "========================================"
echo ""
echo -e "📦 Repository:  ${GREEN}$REPO${NC} (${REPO_TYPE})"
echo -e "📤 Old Nexus:   ${YELLOW}$OLD_URL${NC}"
echo -e "📥 New Nexus:   ${YELLOW}$NEW_URL${NC}"
echo -e "👤 Username:    $USERNAME"
echo ""

# 임시 디렉토리 생성
TEMP_DIR=$(mktemp -d)
trap "rm -rf $TEMP_DIR" EXIT

echo -e "${BLUE}[1/3] 패키지 목록 조회 중...${NC}"

# 컴포넌트 목록 조회 (페이징 처리)
fetch_components() {
    local continuation_token=""
    local all_components="[]"
    
    while true; do
        local url="$OLD_URL/service/rest/v1/components?repository=$REPO"
        if [ -n "$continuation_token" ]; then
            url="$url&continuationToken=$continuation_token"
        fi
        
        response=$(curl -s -u "$USERNAME:$PASSWORD" "$url")
        
        # 컴포넌트 추출
        items=$(echo "$response" | jq -c '.items // []')
        all_components=$(echo "$all_components $items" | jq -s 'add')
        
        # 다음 페이지 토큰
        continuation_token=$(echo "$response" | jq -r '.continuationToken // empty')
        
        if [ -z "$continuation_token" ]; then
            break
        fi
    done
    
    echo "$all_components"
}

COMPONENTS=$(fetch_components)
COMPONENT_COUNT=$(echo "$COMPONENTS" | jq 'length')

echo -e "   발견된 컴포넌트: ${GREEN}$COMPONENT_COUNT${NC}개"
echo ""

if [ "$COMPONENT_COUNT" -eq 0 ]; then
    echo -e "${YELLOW}동기화할 패키지가 없습니다.${NC}"
    exit 0
fi

echo -e "${BLUE}[2/3] 패키지 다운로드 및 업로드 중...${NC}"
echo ""

SUCCESS_COUNT=0
FAIL_COUNT=0

# NPM 패키지 동기화
sync_npm() {
    local component="$1"
    local name=$(echo "$component" | jq -r '.name')
    local version=$(echo "$component" | jq -r '.version')
    
    # group이 있으면 scoped 패키지 (@scope/name)
    local group=$(echo "$component" | jq -r '.group // empty')
    local full_name="$name"
    if [ -n "$group" ]; then
        full_name="@${group}/${name}"
    fi
    
    echo -e "  📦 ${full_name}@${version}"
    
    # 각 asset 처리
    echo "$component" | jq -c '.assets[]' | while read -r asset; do
        local download_url=$(echo "$asset" | jq -r '.downloadUrl')
        local path=$(echo "$asset" | jq -r '.path')
        local filename=$(basename "$path")
        
        # 다운로드
        curl -s -u "$USERNAME:$PASSWORD" -o "$TEMP_DIR/$filename" "$download_url"
        
        # 업로드 (npm은 Nexus Component API 사용)
        if [[ "$filename" == *.tgz ]]; then
            local http_code=$(curl -s -o /dev/null -w "%{http_code}" \
                -u "$USERNAME:$PASSWORD" \
                -X POST \
                -F "npm.asset=@$TEMP_DIR/$filename" \
                "$NEW_URL/service/rest/v1/components?repository=$REPO")
            
            if [ "$http_code" -eq 200 ] || [ "$http_code" -eq 201 ] || [ "$http_code" -eq 204 ]; then
                echo -e "     ${GREEN}✓${NC} $filename"
                return 0
            else
                echo -e "     ${RED}✗${NC} $filename (HTTP $http_code)"
                return 1
            fi
        fi
    done
}

# PyPI 패키지 동기화
sync_pypi() {
    local component="$1"
    local name=$(echo "$component" | jq -r '.name')
    local version=$(echo "$component" | jq -r '.version')
    
    echo -e "  📦 ${name}==${version}"
    
    local result=0
    
    # 각 asset 처리 (wheel, tar.gz)
    echo "$component" | jq -c '.assets[]' | while read -r asset; do
        local download_url=$(echo "$asset" | jq -r '.downloadUrl')
        local path=$(echo "$asset" | jq -r '.path')
        local filename=$(basename "$path")
        
        # 다운로드
        curl -s -u "$USERNAME:$PASSWORD" -o "$TEMP_DIR/$filename" "$download_url"
        
        # 업로드 (PyPI API)
        if [[ "$filename" == *.whl ]] || [[ "$filename" == *.tar.gz ]]; then
            local http_code=$(curl -s -o /dev/null -w "%{http_code}" \
                -u "$USERNAME:$PASSWORD" \
                -X POST \
                -F "pypi.asset=@$TEMP_DIR/$filename" \
                "$NEW_URL/service/rest/v1/components?repository=$REPO")
            
            if [ "$http_code" -eq 200 ] || [ "$http_code" -eq 201 ] || [ "$http_code" -eq 204 ]; then
                echo -e "     ${GREEN}✓${NC} $filename"
            else
                echo -e "     ${RED}✗${NC} $filename (HTTP $http_code)"
                result=1
            fi
        fi
    done
    
    return $result
}

# Maven 패키지 동기화
sync_maven() {
    local component="$1"
    local group=$(echo "$component" | jq -r '.group')
    local name=$(echo "$component" | jq -r '.name')
    local version=$(echo "$component" | jq -r '.version')
    
    echo -e "  📦 ${group}:${name}:${version}"
    
    local result=0
    
    # 각 asset 처리 (jar, pom)
    echo "$component" | jq -c '.assets[]' | while read -r asset; do
        local download_url=$(echo "$asset" | jq -r '.downloadUrl')
        local path=$(echo "$asset" | jq -r '.path')
        local filename=$(basename "$path")
        
        # 다운로드
        curl -s -u "$USERNAME:$PASSWORD" -o "$TEMP_DIR/$filename" "$download_url"
        
        # 업로드
        local upload_url="$NEW_URL/repository/$REPO/$path"
        local http_code=$(curl -s -o /dev/null -w "%{http_code}" \
            -u "$USERNAME:$PASSWORD" \
            -X PUT \
            --upload-file "$TEMP_DIR/$filename" \
            "$upload_url")
        
        if [ "$http_code" -eq 200 ] || [ "$http_code" -eq 201 ]; then
            echo -e "     ${GREEN}✓${NC} $filename"
        else
            echo -e "     ${RED}✗${NC} $filename (HTTP $http_code)"
            result=1
        fi
    done
    
    return $result
}

# 메인 동기화 루프
echo "$COMPONENTS" | jq -c '.[]' | while read -r component; do
    case $REPO_TYPE in
        npm)
            if sync_npm "$component"; then
                ((SUCCESS_COUNT++)) || true
            else
                ((FAIL_COUNT++)) || true
            fi
            ;;
        pypi)
            if sync_pypi "$component"; then
                ((SUCCESS_COUNT++)) || true
            else
                ((FAIL_COUNT++)) || true
            fi
            ;;
        maven)
            if sync_maven "$component"; then
                ((SUCCESS_COUNT++)) || true
            else
                ((FAIL_COUNT++)) || true
            fi
            ;;
        *)
            echo -e "${RED}Unknown repository type: $REPO_TYPE${NC}"
            exit 1
            ;;
    esac
done

echo ""
echo -e "${BLUE}[3/3] 완료${NC}"
echo ""
echo "========================================"
echo -e "  ${GREEN}📊 동기화 결과${NC}"
echo "========================================"
echo ""
echo -e "  총 컴포넌트:  $COMPONENT_COUNT"
echo ""
echo -e "${GREEN}✅ Sync 완료!${NC}"
echo "========================================"

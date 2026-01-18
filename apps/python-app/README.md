# Python App

Nexus에서 `test-nexus-hello-utils` 패키지를 다운받아 테스트하는 앱입니다.

## 사전 준비

1. `packages/python-package`가 Nexus에 업로드되어 있어야 합니다.
2. Nexus에 pypi-group (또는 pypi-hosted) repository가 설정되어 있어야 합니다.

## 설정

### 방법 1: 환경변수로 설정 (권장)

```bash
export PIP_INDEX_URL=http://NEXUS_URL/repository/pypi-group/simple/
export PIP_TRUSTED_HOST=NEXUS_URL
```

### 방법 2: pip.conf 설정

```bash
mkdir -p ~/.pip
cp pip.conf.example ~/.pip/pip.conf
```

그리고 `~/.pip/pip.conf`에서 `NEXUS_URL` 수정

## 실행

```bash
# 가상환경 생성 (권장)
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate

# 의존성 설치 (Nexus에서 다운로드)
pip install -r requirements.txt

# 앱 실행
python main.py
```

또는 직접 설치:

```bash
pip install --index-url http://NEXUS_URL/repository/pypi-group/simple/ \
    --trusted-host NEXUS_URL \
    test-nexus-hello-utils==1.0.0
```

## 예상 결과

```
========================================
  Python App - Nexus 다운로드 테스트
========================================

📦 test-nexus-hello-utils 패키지 테스트:

  say_hello('World'): Hello, World! from Nexus 🚀
  add(10, 20): 30
  get_timestamp(): 2024-01-01T00:00:00.000Z

✅ Nexus에서 패키지 다운로드 및 실행 성공!
```

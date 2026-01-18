# test-nexus-hello-utils

Nexus 테스트용 Python 패키지입니다.

## 로컬 테스트

```bash
python test.py
```

## Nexus에 업로드

### 1. 빌드 도구 설치

```bash
pip install build twine
```

### 2. 패키지 빌드

```bash
python -m build
```

### 3. Nexus에 업로드

```bash
twine upload --repository-url http://<NEXUS_URL>/repository/pypi-hosted/ dist/*
```

> username과 password를 입력하라는 프롬프트가 나옵니다.

또는 `~/.pypirc` 파일에 설정:

```ini
[distutils]
index-servers = nexus

[nexus]
repository = http://<NEXUS_URL>/repository/pypi-hosted/
username = <USERNAME>
password = <PASSWORD>
```

그 후:

```bash
twine upload -r nexus dist/*
```

## 제공 함수

- `say_hello(name)` - 인사 메시지 반환
- `add(a, b)` - 두 수의 합 반환
- `get_timestamp()` - 현재 시간 반환

"""
Nexus에서 패키지를 다운받아 테스트하는 Python 앱
"""

from hello_utils import say_hello, add, get_timestamp

print("========================================")
print("  Python App - Nexus 다운로드 테스트")
print("========================================\n")

print("📦 test-nexus-hello-utils 패키지 테스트:\n")
print(f"  say_hello('World'): {say_hello('World')}")
print(f"  add(10, 20): {add(10, 20)}")
print(f"  get_timestamp(): {get_timestamp()}")

print("\n✅ Nexus에서 패키지 다운로드 및 실행 성공!")

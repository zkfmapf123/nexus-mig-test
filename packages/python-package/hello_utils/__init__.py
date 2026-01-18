"""
Nexus 테스트용 유틸리티 패키지
"""

from datetime import datetime


def say_hello(name: str) -> str:
    """인사 메시지를 반환합니다."""
    return f"Hello, {name}! from Nexus 🚀"


def add(a: int, b: int) -> int:
    """두 수의 합을 반환합니다."""
    return a + b


def get_timestamp() -> str:
    """현재 시간을 ISO 형식으로 반환합니다."""
    return datetime.now().isoformat()

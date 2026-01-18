from setuptools import setup, find_packages

setup(
    name="test-nexus-hello-utils",
    version="1.0.0",
    description="Nexus 테스트용 Python 유틸리티 패키지",
    author="test",
    author_email="test@example.com",
    packages=find_packages(),
    python_requires=">=3.7",
    classifiers=[
        "Programming Language :: Python :: 3",
        "License :: OSI Approved :: MIT License",
        "Operating System :: OS Independent",
    ],
)

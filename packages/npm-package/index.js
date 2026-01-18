/**
 * Nexus 테스트용 유틸리티 패키지
 */

function sayHello(name) {
  return `Hello, ${name}! from Nexus 🚀`;
}

function add(a, b) {
  return a + b;
}

function getTimestamp() {
  return new Date().toISOString();
}

module.exports = {
  sayHello,
  add,
  getTimestamp
};

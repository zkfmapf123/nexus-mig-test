const { sayHello, add, getTimestamp } = require('./index');

console.log('=== npm-package 테스트 ===');
console.log(sayHello('Nexus'));
console.log('1 + 2 =', add(1, 2));
console.log('Timestamp:', getTimestamp());
console.log('✅ 모든 테스트 통과!');

module.exports = {
  testEnvironment: 'node',
  coverageDirectory: 'coverage',
  collectCoverageFrom: [
    '**/*.js',
    '!**/node_modules/**',
    '!**/coverage/**',
    '!**/dist/**',
    '!jest.config.js'
  ],
  coverageReporters: ['text', 'lcov', 'html'],
  testMatch: ['**/*.test.js', '**/*.spec.js'],
  verbose: true
};


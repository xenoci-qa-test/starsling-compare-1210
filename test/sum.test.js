import { describe, it, expect } from 'vitest';
import { sum, fib } from '../src/sum.js';
describe('sum', () => {
  it('adds', () => expect(sum(2, 3)).toBe(5));
  it('fib', () => expect(fib(25)).toBe(75025));
});

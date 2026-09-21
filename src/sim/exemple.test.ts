import { describe, expect, it } from 'vitest';

import { additionner } from './exemple';

describe('exemple (test de mise en route)', () => {
  it('additionne deux nombres', () => {
    expect(additionner(2, 3)).toBe(5);
  });

  it('gère les nombres négatifs', () => {
    expect(additionner(-4, 1)).toBe(-3);
  });
});

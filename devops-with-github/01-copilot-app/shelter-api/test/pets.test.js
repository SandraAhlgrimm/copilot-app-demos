import assert from 'node:assert/strict';
import { test } from 'node:test';
import { findPet, listAvailable, loadPets } from '../src/pets.js';

test('lists only available pets, longest-waiting first', () => {
  const ids = listAvailable(loadPets()).map((pet) => pet.id);
  assert.deepEqual(ids, ['p-104', 'p-102', 'p-101', 'p-103', 'p-106']);
});

test('finds a pet by id', () => {
  assert.equal(findPet(loadPets(), 'p-103').name, 'Pepper');
  assert.equal(findPet(loadPets(), 'nope'), undefined);
});

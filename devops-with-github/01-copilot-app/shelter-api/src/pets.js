import { readFileSync } from 'node:fs';

export function loadPets() {
  return JSON.parse(readFileSync(new URL('../data/pets.json', import.meta.url), 'utf8'));
}

/** Available pets, longest-waiting first. */
export function listAvailable(pets) {
  return pets
    .filter((pet) => pet.status === 'available')
    .sort((a, b) => a.intake.localeCompare(b.intake));
}

export function findPet(pets, id) {
  return pets.find((pet) => pet.id === id);
}

export const BASE_FEES = { dog: 150, cat: 90, rabbit: 45 };
export const SENIOR_AGE = 8;
export const SENIOR_DISCOUNT = 0.5;

export function ageInYears(born, today) {
  return new Date(today).getUTCFullYear() - new Date(born).getUTCFullYear();
}

/** Adoption fee in whole dollars. Seniors (8+ years) get half price. */
export function adoptionFee(pet, today = new Date().toISOString().slice(0, 10)) {
  const base = BASE_FEES[pet.species];
  if (base === undefined) throw new Error(`No fee defined for species "${pet.species}"`);
  return ageInYears(pet.born, today) >= SENIOR_AGE ? base * SENIOR_DISCOUNT : base;
}

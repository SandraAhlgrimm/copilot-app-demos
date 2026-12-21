import { readFileSync } from 'node:fs';

const events = JSON.parse(readFileSync(new URL('./activity.json', import.meta.url), 'utf8'));
const successful = events.filter(({ outcome }) => outcome === 'successful').length;
console.log(`Checkout activity: ${events.length} events (${successful} successful, ${events.length - successful} failed)`);

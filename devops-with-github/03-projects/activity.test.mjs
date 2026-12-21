import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { test } from 'node:test';

test('default summary includes the whole fixture', () => {
  const script = fileURLToPath(new URL('./activity.mjs', import.meta.url));
  const output = execFileSync(process.execPath, [script], { encoding: 'utf8' });
  assert.equal(output.trimEnd(), 'Checkout activity: 5 events (3 successful, 2 failed)');
});

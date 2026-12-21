import { lstatSync, readFileSync, rmSync } from 'node:fs';
import { join } from 'node:path';

if (process.argv.length !== 3 || process.argv[2] !== '--yes') {
  throw new Error('This deletes the local rehearsal and its contents. Run node reset.mjs --yes to confirm.');
}
const rehearsal = join(import.meta.dirname, '.rehearsal');
const directory = lstatSync(rehearsal, { throwIfNoEntry: false });
if (!directory) {
  console.log('No local rehearsal to reset.');
} else {
  const marker = join(rehearsal, '.ring-toss-fixture');
  if (!directory.isDirectory() || !lstatSync(marker, { throwIfNoEntry: false })?.isFile()
      || readFileSync(marker, 'utf8') !== 'ring-toss fixture v1\n') {
    throw new Error('Refusing to delete an unrecognized rehearsal directory.');
  }
  rmSync(rehearsal, { recursive: true });
  console.log('Local rehearsal removed. No remote resources changed.');
}

import { createServer } from 'node:http';
import { pathToFileURL } from 'node:url';
import { adoptionFee } from './fees.js';
import { findPet, listAvailable, loadPets } from './pets.js';

function send(res, status, body) {
  res.writeHead(status, { 'content-type': 'application/json' });
  res.end(JSON.stringify(body));
}

export function createApp(pets = loadPets()) {
  return createServer((req, res) => {
    const url = new URL(req.url, 'http://localhost');
    if (req.method !== 'GET') return send(res, 405, { error: 'Method not allowed' });
    if (url.pathname === '/pets') return send(res, 200, listAvailable(pets));
    const fee = url.pathname.match(/^\/pets\/([\w-]+)\/fee$/);
    if (fee) {
      const pet = findPet(pets, fee[1]);
      return pet ? send(res, 200, { id: pet.id, fee: adoptionFee(pet) }) : send(res, 404, { error: 'Pet not found' });
    }
    return send(res, 404, { error: 'Not found' });
  });
}

if (import.meta.url === pathToFileURL(process.argv[1]).href) {
  const port = Number(process.env.PORT ?? 3000);
  createApp().listen(port, () => console.log(`Tailspin Shelter API on http://localhost:${port}/pets`));
}

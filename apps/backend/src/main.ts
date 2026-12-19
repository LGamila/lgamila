const mode = process.argv[2];

if (mode === 'web') {
  await import('./index');
} else if (mode === 'worker') {
  await import('./worker');
} else {
  throw new Error(`Usage: lgamila <web|worker>, got "${mode}"`);
}

// Build step for the JARVIS dashboard page.
//
// Copies src/jarvis/jarvis.html -> public/jarvis/index.html, replacing the
// Supabase placeholders with the real project URL + anon key so the page can
// fetch the live jarvis_status snapshot at runtime.
//
// Values come from process.env (GitHub Actions passes VITE_SUPABASE_URL /
// VITE_SUPABASE_ANON_KEY as build env) or from the local .env file.
// The anon key is a public client key (the same one the React bundle ships);
// it is never printed here and never committed to git.
// If no values are found, the placeholders are emptied and the page falls
// back to its embedded snapshot — the build still succeeds.
import { readFileSync, writeFileSync, mkdirSync, existsSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

const root = join(dirname(fileURLToPath(import.meta.url)), '..')

function envFromFile() {
  const out = {}
  const p = join(root, '.env')
  if (!existsSync(p)) return out
  for (const line of readFileSync(p, 'utf8').split('\n')) {
    const m = line.match(/^\s*([A-Z0-9_]+)\s*=\s*(.*?)\s*$/)
    if (m) out[m[1]] = m[2]
  }
  return out
}

const fileEnv = envFromFile()
const url = process.env.VITE_SUPABASE_URL || fileEnv.VITE_SUPABASE_URL || ''
const key = process.env.VITE_SUPABASE_ANON_KEY || fileEnv.VITE_SUPABASE_ANON_KEY || ''

let html = readFileSync(join(root, 'src', 'jarvis', 'jarvis.html'), 'utf8')
const before = (html.match(/__JARVIS_SUPABASE_URL__/g) || []).length
  + (html.match(/__JARVIS_SUPABASE_ANON_KEY__/g) || []).length
html = html.split('__JARVIS_SUPABASE_URL__').join(url)
html = html.split('__JARVIS_SUPABASE_ANON_KEY__').join(key)

const outDir = join(root, 'public', 'jarvis')
mkdirSync(outDir, { recursive: true })
writeFileSync(join(outDir, 'index.html'), html)

if (!url || !key) {
  console.warn('[jarvis] WARNING: Supabase URL/key not found — built with embedded snapshot only (live fetch disabled).')
} else {
  console.log(`[jarvis] built public/jarvis/index.html (${before} placeholders replaced, Supabase live fetch enabled)`)
}

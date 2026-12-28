import type { Config } from 'tailwindcss';
export default { content: ['./app/**/*.{ts,tsx}', './components/**/*.{ts,tsx}'], theme: { extend: { colors: { brand: { 50:'#e9f7f4', 600:'#087f73', 700:'#076c62' } } } }, plugins: [] } satisfies Config;

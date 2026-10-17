/** @type {import('tailwindcss').Config} */
export default {
  content: ['./index.html', './src/**/*.{js,ts,jsx,tsx}'],
  theme: {
    extend: {
      colors: {
        forest: {
          50: '#f3f8f6',
          100: '#d1fae5',
          500: '#157a66',
          700: '#0f5c4c',
          900: '#083d33',
        },
        gold: {
          400: '#f3d27a',
          500: '#b8860b',
          600: '#92400e',
        },
        cream: '#F3F6F5',
      },
      fontFamily: {
        sans: ['Cairo', 'Segoe UI', 'Tahoma', 'sans-serif'],
      },
    },
  },
  plugins: [],
};

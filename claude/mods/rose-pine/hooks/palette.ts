import { makeColors } from './make-colors.js'

// Rosé Pine (rosepinetheme.com): main in dark mode, Dawn in light mode.
// The upstream "muted" is too faint for small text, so text-muted is main's
// "subtle" in dark mode and a deepened "subtle" in light mode.
export const { theme, problems } = makeColors({
  label: 'Rosé Pine',
  codeTheme: { light: 'rose-pine-dawn', dark: 'rose-pine' },
  dark: {
    gray: {
      anchors: {
        'surface-0': '#191724', // base
        'surface-1': '#1f1d2e', // surface
        'surface-2': '#26233a', // overlay
        'surface-3': '#26233a',
        'text-primary': '#e0def4', // text
        'text-secondary': '#b9b5d0',
        'text-muted': '#908caa', // subtle
      },
    },
    roles: {
      accent: '#c4a7e7', // iris
      danger: '#eb6f92', // love
      success: '#9ccfd8', // foam
      warning: '#f6c177', // gold
      pro: '#ebbcba', // rose
    },
    git: { added: '#9ccfd8', removed: '#eb6f92', modified: '#ebbcba', merged: '#c4a7e7' },
  },
  light: {
    gray: {
      anchors: {
        'surface-0': '#faf4ed', // base
        'surface-1': '#fffaf3', // surface
        'surface-2': '#fffaf3',
        'text-primary': '#575279', // text
        'text-secondary': '#625d82',
        'text-muted': '#6b6786',
      },
    },
    roles: {
      accent: '#907aa9', // iris
      danger: '#b4637a', // love
      success: '#56949f', // foam
      warning: '#ea9d34', // gold
      pro: '#d7827e', // rose
    },
    // foam, love, rose and iris, deepened to read on Dawn's paper
    git: { added: '#3f7681', removed: '#a04c65', modified: '#a8514d', merged: '#765f90' },
  },
})

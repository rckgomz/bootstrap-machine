import { makeColors } from './make-colors.js'

// macOS: Apple's system colors, the same palette as rex/themes/macOS and macOS Light
// (config.theme-macos.toml lists it). Dark mode: macOS dark window grays and the dark-mode
// system colors. Light mode: the light grays and the increased-contrast system colors, which
// read on white. Blue is the macOS accent.
export const { theme, problems } = makeColors({
  label: 'macOS',
  // Code blocks: GitHub's light/dark code themes, the closest built-in to Xcode's defaults.
  codeTheme: { light: 'github-light', dark: 'github-dark' },
  dark: {
    gray: {
      anchors: {
        'surface-0': '#1e1e1e', // window background
        'surface-1': '#252527',
        'surface-2': '#2c2c2e', // systemGray5
        'surface-3': '#2c2c2e', // same as surface-2, as in the Rosé Pine mod
        'text-primary': '#e5e5e5', // label
        'text-secondary': '#c7c7cc',
        'text-muted': '#98989d', // secondaryLabel
      },
    },
    roles: {
      accent: '#0a84ff', // blue
      danger: '#ff453a', // red
      success: '#32d74b', // green
      warning: '#ff9f0a', // orange
      pro: '#bf5af2', // purple
    },
    git: { added: '#32d74b', removed: '#ff453a', modified: '#ff9f0a', merged: '#bf5af2' },
  },
  light: {
    gray: {
      anchors: {
        'surface-0': '#f5f5f7', // window background
        'surface-1': '#ffffff', // content (text views, cards)
        'surface-2': '#ffffff', // the design system paints 2 and 3 with one gray in light mode
        'text-primary': '#1d1d1f', // label
        'text-secondary': '#3a3a3c',
        'text-muted': '#6c6c70', // secondaryLabel, increased contrast
      },
    },
    roles: {
      accent: '#0040dd', // blue, increased contrast
      danger: '#d70015', // red
      success: '#248a3d', // green
      warning: '#c93400', // orange
      pro: '#8944ab', // purple
    },
    git: { added: '#248a3d', removed: '#d70015', modified: '#c93400', merged: '#8944ab' },
  },
})

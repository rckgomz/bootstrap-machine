import { makeColors } from './make-colors.js'

// Apple's system colors (Human Interface Guidelines, Color, June 2025 values), the same palette as
// rex/themes/macOS System Dark and Light (config.theme-macos.toml): default dark colors, and the
// increased-contrast light ones, which keep 4.5:1 on white. Grays are the system grays.
export const { theme, problems } = makeColors({
  label: 'macOS System',
  // Code blocks: the app only offers built-in code themes; GitHub's are the closest.
  codeTheme: { light: 'github-light', dark: 'github-dark' },
  dark: {
    gray: {
      anchors: {
        'surface-0': '#1e1e1e', // text background
        'surface-1': '#242426',
        'surface-2': '#2c2c2e', // systemGray5
        'surface-3': '#2c2c2e',
        'text-primary': '#dbdbdb', // label
        'text-secondary': '#aeaeb2', // systemGray2 (increased contrast)
        'text-muted': '#98989d', // systemGray, a step lighter so placeholders keep 4.5:1 on panels
      },
    },
    roles: {
      accent: '#0091ff', // blue
      danger: '#ff6165', // red, increased contrast (the default red is 4.9:1 on text background only)
      success: '#30d158', // green
      warning: '#ff9230', // orange
      pro: '#ea8dff', // purple, increased contrast (default is 4.3:1 on panels)
    },
    git: { added: '#30d158', removed: '#ff6165', modified: '#ff9230', merged: '#ea8dff' },
  },
  light: {
    gray: {
      anchors: {
        'surface-0': '#f2f2f7', // systemGray6
        'surface-1': '#ffffff',
        'surface-2': '#ffffff',
        'text-primary': '#000000', // label
        'text-secondary': '#3c3c43', // secondary label
        'text-muted': '#6c6c70', // systemGray (increased contrast)
      },
    },
    roles: {
      accent: '#1e6ef4', // blue, increased contrast
      danger: '#e9152d', // red
      success: '#008932', // green
      warning: '#c55300', // orange
      pro: '#b02fc2', // purple
    },
    git: { added: '#008932', removed: '#e9152d', modified: '#c55300', merged: '#b02fc2' },
  },
})

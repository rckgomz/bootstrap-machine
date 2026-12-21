import { makeColors } from './make-colors.js'

// macOS Classic (huacnlee/zed-theme-macos-classic, MIT): the macOS default look, dark and light,
// the same palette as rex/themes/macOS Classic Dark and Light (config.theme-macos.toml).
export const { theme, problems } = makeColors({
  label: 'macOS Classic',
  // Code blocks: the app only offers built-in code themes; GitHub's are the closest.
  codeTheme: { light: 'github-light', dark: 'github-dark' },
  dark: {
    gray: {
      anchors: {
        'surface-0': '#131313', // editor background
        'surface-1': '#1e1d1e', // panels
        'surface-2': '#232323', // tab bar
        'surface-3': '#232323',
        'text-primary': '#caccca', // text
        'text-secondary': '#b4b4b4',
        'text-muted': '#9e9e9e', // muted, comments
      },
    },
    roles: {
      accent: '#72cffe', // cursor
      danger: '#c74028', // red
      success: '#62ba46', // strings
      warning: '#c28b12', // keywords
      pro: '#efb0c2',
    },
    git: { added: '#6d94e9', removed: '#c74028', modified: '#b0a878', merged: '#efb0c2' },
  },
  light: {
    gray: {
      anchors: {
        'surface-0': '#f9f9f9', // panels
        'surface-1': '#ffffff', // editor background
        'surface-2': '#ffffff',
        'text-primary': '#000000', // text
        'text-secondary': '#333333', // properties, variables
        'text-muted': '#505050', // muted
      },
    },
    roles: {
      accent: '#1f6ae2', // accent
      danger: '#d21f07', // red
      success: '#036a07', // strings
      warning: '#9e7008', // modified
      pro: '#6f42c1', // types
    },
    git: { added: '#1642ff', removed: '#d21f07', modified: '#9e7008', merged: '#6f42c1' },
  },
})

import { expect, test } from 'claude-code/testing'

import { problems, theme } from './palette'

test('Desktop paints both modes', async () => {
  expect(problems.filter(line => line.startsWith("Desktop won't paint"))).toEqual([])
  expect(Object.keys(theme.inputs ?? {}).sort()).toEqual(['dark', 'light'])
})

test('session.start sets the theme', async ($, on) => {
  let label: unknown
  on('theme.set', (_, e) => {
    label = (e as { colors?: { label?: string } }).colors?.label
    return { value: { isDrawn: true, requestId: 'test' } }
  })
  on('session.start', (_, e) => ({ cwd: e.cwd }))
  await $.session.start({ cwd: '/', surface: 'desktop', isInteractive: true })
  expect(label).toBe('macOS Classic')
})

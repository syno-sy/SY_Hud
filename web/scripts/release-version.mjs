// Run by .github/workflows/ci.yml: names the tag to release when a push to main raised the version.
import { execFileSync } from 'node:child_process'
import { appendFileSync } from 'node:fs'

const { BEFORE, GITHUB_OUTPUT } = process.env
const git = (...args) => execFileSync('git', args, { encoding: 'utf8' }).trim()

function versionAt(ref) {
  const matches = [...git('show', ref + ':fxmanifest.lua').matchAll(/^[ \t]*version[ \t]+(['"])(\d+\.\d+\.\d+)\1/gm)]
  if (matches.length !== 1) throw new Error('Expected one resource version at ' + ref)
  return matches[0][2]
}

if (!BEFORE || /^0+$/.test(BEFORE)) {
  console.log('No previous main revision to compare.')
} else {
  const previous = versionAt(BEFORE)
  const current = versionAt('HEAD')
  const tag = 'v' + current
  const firstRelease = !git('tag', '--list', 'v*')

  if (current !== previous) {
    const old = previous.split('.').map(Number)
    const difference = current.split('.').map((part, i) => Number(part) - old[i]).find(Boolean)
    if (!(difference > 0)) throw new Error('Resource version must increase.')
  }
  if (current !== previous || firstRelease) {
    if (git('tag', '--list', tag) && git('rev-parse', tag + '^{commit}') !== git('rev-parse', 'HEAD')) {
      throw new Error(tag + ' already points to a different commit.')
    }
    appendFileSync(GITHUB_OUTPUT, 'tag=' + tag + '\n')
    console.log('Releasing ' + tag)
  } else {
    console.log('Version unchanged, nothing to release.')
  }
}

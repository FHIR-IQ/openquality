// Fills in /account from the signed session and the public catalogue.
const at = (id) => document.getElementById(id)
const ERRORS = {
  denied: 'GitHub reports that the sign-in was cancelled. Nothing was changed.',
  state: 'That sign-in link expired or was started in another browser. Please try again.',
  github: 'GitHub did not confirm your account. Please try again in a minute.',
  unavailable: 'Sign-in is not switched on for this site yet.',
}

async function show() {
  const { configured, login } = await (await fetch('/api/auth/me')).json()
  const error = ERRORS[new URLSearchParams(location.search).get('error')]
  if (!login) {
    at('message').textContent = error ?? (configured ? 'You are not signed in.' : ERRORS.unavailable)
    at('in').hidden = !configured
    return
  }
  at('who').textContent = login
  at('message').textContent = 'Signed in with GitHub.'
  for (const id of ['issues', 'pulls']) at(id).href += `?q=${encodeURIComponent(`author:${login}`)}`
  at('yours').hidden = false
  const { knowledge } = await (await fetch('/index.json')).json()
  const mine = knowledge.filter((k) => k.reporter?.toLowerCase() === login.toLowerCase())
  const title = document.createElement('p')
  title.textContent = mine.length ? `Knowledge entries you recorded: ${mine.length}` : 'You have not recorded a knowledge entry yet.'
  const list = document.createElement('ul')
  for (const entry of mine) {
    const link = document.createElement('a')
    link.href = new URL(entry.page).pathname
    link.textContent = entry.title
    list.append(document.createElement('li'))
    list.lastChild.append(link)
  }
  at('entries').replaceChildren(title, list)
}
show().catch(() => { at('message').textContent = 'The account service did not answer. Please try again later.' })

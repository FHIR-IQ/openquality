// Shows who is signed in. The cookie read here is for display only; no server trusts it.
const account = document.getElementById('account')
const user = /(?:^|; )oq_user=([A-Za-z0-9_-]+)/.exec(document.cookie)?.[1]
if (account && user) {
  account.textContent = user
  account.href = '/account'
} else if (account) {
  account.href = `/api/auth/login?next=${encodeURIComponent(location.pathname + location.search)}`
}

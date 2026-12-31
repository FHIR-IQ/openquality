import { REPO, SITE, pageOpen } from './chrome.js'

/** /account. site/account.js fills in who is signed in and what they have recorded. */
export const accountPage = (): string => `${pageOpen({ title: 'Your account — Open Quality', description: 'Sign in with GitHub to see what you have contributed to Open Quality.', canonical: `${SITE}/account`, extraStyle: '.box{max-width:680px; padding:10px 0 30px} .box p{margin:0 0 14px} button.btn{font:inherit; font-weight:500; font-size:14px; cursor:pointer}' })}
<div class="wrap">
  <header><h1 id="who">Your account</h1></header>
  <div class="box">
    <p id="message" role="status">Checking whether you are signed in.</p>
    <p id="in" hidden><a class="btn" href="/api/auth/login">Sign in with GitHub</a></p>
    <div id="yours" hidden>
      <p><a href="${REPO}/issues" id="issues">Your issues</a> and <a href="${REPO}/pulls" id="pulls">pull requests</a> on GitHub.</p>
      <div id="entries"></div>
      <form method="post" action="/api/auth/logout"><button class="btn btn-ghost">Sign out</button></form>
    </div>
  </div>
  <section class="who"><h2>What signing in does</h2>
    <p>Nothing on this site needs an account. Signing in shows the knowledge entries recorded under your GitHub name and links to your issues and pull requests.</p>
    <p>GitHub tells us your public profile and nothing else. We keep your GitHub name in a cookie on your device for 30 days. We have no user database, and we ask GitHub to cancel the access token as soon as your name is read.</p></section>
</div>
<script src="/account.js" defer></script>
</body>
</html>
`

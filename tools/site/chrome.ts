/** What every generated page shares: escaping, styles, head and menu. */
export const SITE = 'https://openquality.us'
export const REPO = 'https://github.com/FHIR-IQ/openquality'

export function esc(s: string): string {
  return s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;')
}

/** Shared by every generated page, so they cannot drift apart visually. Written to site/site.css. */
export const STYLE = `  @font-face{font-family:"Inter Tight";font-style:normal;font-weight:300 600;font-display:swap;
    src:url(/fonts/inter-tight-latin.woff2) format("woff2");
    unicode-range:U+0000-00FF,U+0131,U+0152-0153,U+02BB-02BC,U+02C6,U+02DA,U+02DC,U+0304,U+0308,U+0329,U+2000-206F,U+20AC,U+2122,U+2191,U+2193,U+2212,U+2215,U+FEFF,U+FFFD;}
  @font-face{font-family:"Inter Tight";font-style:normal;font-weight:300 600;font-display:swap;
    src:url(/fonts/inter-tight-latin-ext.woff2) format("woff2");
    unicode-range:U+0100-02BA,U+02BD-02C5,U+02C7-02CC,U+02CE-02D7,U+02DD-02FF,U+0304,U+0308,U+0329,U+1D00-1DBF,U+1E00-1E9F,U+1EF2-1EFF,U+2020,U+20A0-20AB,U+20AD-20C0,U+2113,U+2C60-2C7F,U+A720-A7FF;}
  @font-face{font-family:"JetBrains Mono";font-style:normal;font-weight:400;font-display:swap;
    src:url(/fonts/jetbrains-mono-latin.woff2) format("woff2");
    unicode-range:U+0000-00FF,U+0131,U+0152-0153,U+02BB-02BC,U+02C6,U+02DA,U+02DC,U+0304,U+0308,U+0329,U+2000-206F,U+20AC,U+2122,U+2191,U+2193,U+2212,U+2215,U+FEFF,U+FFFD;}

  :root{
    --bg:#F8F8F8; --ink:#222222; --surface:#FFFFFF; --panel:#222222;
    --hairline:#E6E6E6; --accent:#FF6B35; --muted:#6B6B6B; --panel-ink:#EDEDED;
    --radius:8px;
  }
  @media (prefers-color-scheme: dark){
    :root{
      --bg:#111111; --ink:#F0F0F0; --surface:#1A1A1A; --panel:#000000;
      --hairline:#2E2E2E; --muted:#9A9A9A; --panel-ink:#EDEDED;
    }
  }
  *,*::before,*::after{box-sizing:border-box}
  body{
    margin:0; background:var(--bg); color:var(--ink);
    font-family:"Inter Tight",sans-serif; font-weight:300; font-size:15px; line-height:1.72;
    -webkit-font-smoothing:antialiased;
  }
  .wrap{max-width:1240px; margin:0 auto; padding:0 24px}
  a{color:inherit}
  code,.mono{font-family:"JetBrains Mono",monospace; font-size:13px}

  nav{position:sticky; top:0; z-index:20; background:var(--bg); border-bottom:1px solid var(--hairline)}
  .nav-in{display:flex; align-items:center; gap:28px; height:64px}
  .mark{font-weight:600; font-size:20px; letter-spacing:-.02em; text-decoration:none}
  .mark span{color:var(--accent)}
  .nav-links{margin-left:auto; display:flex; gap:22px; font-weight:500; font-size:14px}
  .nav-links a{text-decoration:none; color:var(--muted)}
  .nav-links a:hover{color:var(--ink)}
  .btn{display:inline-block; background:var(--ink); color:var(--bg); border-radius:var(--radius);
    padding:11px 18px; font-weight:500; font-size:14px; text-decoration:none; border:1px solid var(--ink)}
  .btn{white-space:nowrap} .btn:hover{opacity:.85}
  .btn-ghost{background:transparent; color:var(--ink); border:1px solid var(--hairline)}

  header{padding:52px 0 26px}
  h1{font-weight:600; font-size:40px; letter-spacing:-.03em; margin:0 0 12px; line-height:1.1}
  .lede{max-width:680px; font-size:17px; color:var(--ink); margin:0}
  .counts{display:flex; gap:26px; flex-wrap:wrap; margin-top:26px; font-size:14px; color:var(--muted)}
  .counts b{color:var(--ink); font-weight:600; font-size:20px; display:block; line-height:1.2}

  .controls{display:flex; gap:12px; flex-wrap:wrap; align-items:center; margin:30px 0 8px;
    position:sticky; top:64px; background:var(--bg); padding:14px 0; z-index:10; border-bottom:1px solid var(--hairline)}
  #q{flex:1; min-width:260px; font:inherit; font-size:15px; color:var(--ink); background:var(--surface);
    border:1px solid var(--hairline); border-radius:var(--radius); padding:11px 14px}
  #q:focus{outline:2px solid var(--accent); outline-offset:-1px}
  select{font:inherit; font-size:14px; color:var(--ink); background:var(--surface);
    border:1px solid var(--hairline); border-radius:var(--radius); padding:11px 12px}
  .hits{font-size:13px; color:var(--muted); margin-left:auto; white-space:nowrap}

  .row{border-bottom:1px solid var(--hairline); padding:18px 0}
  .row-head{display:flex; align-items:baseline; gap:14px; cursor:pointer; flex-wrap:wrap}
  .row-head:hover .t{color:var(--accent)}
  .t{font-size:17px; font-weight:500; letter-spacing:-.01em}
  .ids{color:var(--muted); font-size:13px}
  .tags{margin-left:auto; display:flex; gap:8px; align-items:center; flex-wrap:wrap}
  .tag{font-size:12px; font-weight:500; padding:3px 9px; border-radius:999px;
    border:1px solid var(--hairline); color:var(--muted); white-space:nowrap}
  .tag.k{border-color:var(--accent); color:var(--accent)}
  .tag.d{border-color:var(--muted)}
  .meta{display:flex; gap:22px; flex-wrap:wrap; margin-top:8px; font-size:13px; color:var(--muted)}

  .detail{display:none; padding:18px 0 4px}
  .row.open .detail{display:block}
  .detail h3{font-size:13px; font-weight:600; text-transform:uppercase; letter-spacing:.08em;
    color:var(--muted); margin:0 0 10px}
  .files{display:flex; flex-wrap:wrap; gap:8px; margin-bottom:22px}
  .file{font-family:"JetBrains Mono",monospace; font-size:12px; padding:5px 10px;
    background:var(--surface); border:1px solid var(--hairline); border-radius:6px}
  .entry{border-left:2px solid var(--accent); padding:2px 0 2px 16px; margin-bottom:16px}
  .entry .eh{display:flex; gap:10px; align-items:baseline; flex-wrap:wrap}
  .entry .et{font-size:12px; font-weight:600; color:var(--accent); text-transform:uppercase; letter-spacing:.06em}
  .entry .es{font-size:12px; color:var(--muted)}
  .entry p{margin:6px 0 0; font-size:14px; line-height:1.6}
  .entry .elink{font-weight:500; text-decoration:none; border-bottom:1px solid var(--hairline)}
  .entry .elink:hover{color:var(--accent); border-bottom-color:var(--accent)}

  .who{border-top:1px solid var(--hairline); margin-top:30px; padding:26px 0 0}
  .who h2{font-size:13px; font-weight:600; text-transform:uppercase; letter-spacing:.08em;
    color:var(--muted); margin:0 0 10px}
  .who p{margin:0 0 14px; max-width:680px; font-size:14px; color:var(--muted)}
  .people{display:flex; gap:8px; flex-wrap:wrap}
  .person{font-size:13px; padding:5px 12px; border-radius:999px; background:var(--surface);
    border:1px solid var(--hairline)}
  .person b{font-weight:600}
  .person span{color:var(--muted)}
  .none{font-size:14px; color:var(--muted); margin:0 0 20px}
  .acts{display:flex; gap:10px; flex-wrap:wrap; margin-top:6px}
  .acts a{font-size:13px; font-weight:500; text-decoration:none; padding:8px 13px;
    border:1px solid var(--hairline); border-radius:var(--radius)}
  .acts a:hover{border-color:var(--accent); color:var(--accent)}
  .acts a.primary{background:var(--ink); color:var(--bg); border-color:var(--ink)}
  .acts a.primary:hover{opacity:.85; color:var(--bg)}

  .cross{border-top:1px solid var(--hairline); padding:28px 0 6px; margin-top:8px}
  .cross-head h2{font-size:22px; font-weight:600; letter-spacing:-.02em; margin:0 0 8px}
  .cross-head p{margin:0 0 22px; max-width:680px; font-size:14px; color:var(--muted)}
  .scope{margin-bottom:22px}
  .scope-name{display:inline-block; font-size:12px; padding:3px 10px; border-radius:999px;
    border:1px solid var(--accent); color:var(--accent); margin-bottom:12px}

  .empty{padding:60px 0; text-align:center; color:var(--muted)}
  footer{border-top:1px solid var(--hairline); margin-top:40px; padding:34px 0 60px;
    font-size:13px; color:var(--muted)}
  footer a{color:var(--ink)}
  body{overflow-wrap:break-word} select{max-width:100%}
  @media(max-width:640px){.nav-in{gap:14px} .nav-links{gap:14px; font-size:13px} .nav-links a[href^="http"]{display:none} .nav-in .btn{padding:7px 11px; font-size:13px} .wrap{padding:0 18px} h1{font-size:32px}}
`

/**
 * Styles used only by an entry page. Kept separate from STYLE so the library
 * page does not carry rules for prose it never renders.
 */
export const ENTRY_STYLE = `
  .crumbs{font-size:13px; color:var(--muted); padding-top:34px}
  .crumbs a{color:var(--muted); text-decoration:none}
  .crumbs a:hover{color:var(--accent)}
  .entry-head{padding:10px 0 22px; border-bottom:1px solid var(--hairline)}
  .entry-head h1{font-size:34px; margin:0 0 14px; max-width:760px}
  .facts{display:flex; gap:8px; flex-wrap:wrap; align-items:center}
  .fact{font-size:12px; font-weight:500; padding:3px 9px; border-radius:999px;
    border:1px solid var(--hairline); color:var(--muted); white-space:nowrap}
  .fact.on{border-color:var(--accent); color:var(--accent)}
  .prose{max-width:760px; padding:30px 0 10px; font-size:16px}
  .prose h2{font-size:21px; font-weight:600; letter-spacing:-.02em; margin:34px 0 10px}
  .prose h3{font-size:16px; font-weight:600; margin:26px 0 8px}
  .prose p{margin:0 0 16px}
  .prose ul,.prose ol{margin:0 0 16px; padding-left:22px}
  .prose li{margin:0 0 6px}
  .prose a{color:var(--accent); text-decoration:none; border-bottom:1px solid var(--hairline)}
  .prose a:hover{border-bottom-color:var(--accent)}
  .prose code{background:var(--surface); border:1px solid var(--hairline);
    border-radius:4px; padding:1px 5px}
  .prose pre{background:var(--surface); border:1px solid var(--hairline);
    border-radius:var(--radius); padding:14px 16px; overflow-x:auto; margin:0 0 18px}
  .prose pre code{background:none; border:0; padding:0; font-size:12.5px; line-height:1.7}
  .prose blockquote{margin:0 0 18px; padding:2px 0 2px 18px; border-left:2px solid var(--accent);
    color:var(--ink)}
  .prose table{border-collapse:collapse; width:100%; margin:0 0 18px; font-size:14px; display:block;
    overflow-x:auto}
  .prose th,.prose td{border:1px solid var(--hairline); padding:7px 10px; text-align:left}
  .prose th{font-weight:600}
  .prose hr{border:0; border-top:1px solid var(--hairline); margin:26px 0}
  .prose strong{font-weight:600}
  .after{border-top:1px solid var(--hairline); margin-top:30px; padding-top:24px; max-width:760px}
  .after h2{font-size:13px; font-weight:600; text-transform:uppercase; letter-spacing:.08em;
    color:var(--muted); margin:0 0 12px}
  .after p{font-size:14px; color:var(--muted); margin:0 0 16px}
`

/** The head, style block and nav that every page on this site shares. */
export function pageOpen(opts: { title: string; description: string; canonical: string; extraStyle?: string; sheet?: string }): string {
  return `<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${esc(opts.title)}</title>
<meta name="description" content="${esc(opts.description)}">
<link rel="canonical" href="${esc(opts.canonical)}">
<meta name="theme-color" media="(prefers-color-scheme: light)" content="#F8F8F8">
<meta name="theme-color" media="(prefers-color-scheme: dark)" content="#111111">
<meta property="og:type" content="article">
<meta property="og:site_name" content="Open Quality">
<meta property="og:url" content="${esc(opts.canonical)}">
<meta property="og:title" content="${esc(opts.title)}">
<meta property="og:description" content="${esc(opts.description)}">
<meta property="og:image" content="https://openquality.us/og.png">
<link rel="icon" href="data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 32 32'><rect width='32' height='32' rx='6' fill='%23222'/><text x='16' y='23' font-family='Helvetica,Arial,sans-serif' font-size='17' font-weight='600' fill='%23fff' text-anchor='middle'>oq</text><circle cx='25' cy='23' r='2.4' fill='%23FF6B35'/></svg>">
<link rel="preload" href="/fonts/inter-tight-latin.woff2" as="font" type="font/woff2" crossorigin>
<link rel="preload" href="/fonts/jetbrains-mono-latin.woff2" as="font" type="font/woff2" crossorigin>
<link rel="stylesheet" href="/site.css">
${opts.extraStyle ? `<style>${opts.extraStyle}</style>` : ''}${opts.sheet ? `<link rel="stylesheet" href="${opts.sheet}">` : ''}
<script src="/site.js" defer></script>
</head>
<body>

<nav>
  <div class="wrap nav-in">
    <a class="mark" href="/">oq<span>.</span></a>
    <div class="nav-links">
      <a href="/explore">Explore</a>
      <a href="/library">Library</a>
      <a href="/learn">Learn</a>
      <a href="${REPO}">GitHub</a>
    </div>
    <a class="btn btn-ghost" id="account" href="/api/auth/login">Sign in</a>
  </div>
</nav>
`
}


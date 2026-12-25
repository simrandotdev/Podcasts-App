# On Air website

Plain HTML, CSS and JavaScript, with no build step or dependencies. Open `index.html` in a browser, or upload the folder to any static host.

| Page | Use in App Store Connect |
| --- | --- |
| `index.html` | Marketing URL |
| `support.html` | Support URL |
| `privacy.html` | Privacy Policy URL |
| `eula.html` | Custom license agreement (paste the text) |
| `terms.html`, `copyright.html`, `404.html` | |

**At launch:** paste the App Store link into `APP_STORE_URL` at the top of `site.js`. The "Coming soon" labels become download links.

**When the app changes what it stores or sends:** update `privacy.html` and its date.

The screens in `images/screens/` are from the app, at 660 px wide, with made-up shows. The Archivo font is under the SIL Open Font License (`fonts/archivo-LICENSE.txt`).

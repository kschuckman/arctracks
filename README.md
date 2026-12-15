# arcTracks: standalone web app

This folder is the complete arcTracks app. It's a single web page (`index.html`) that keeps its shared data in Supabase.

- **Testers** need no account. The app quietly gives each phone or browser an anonymous ID, so their answers count toward the community stats.
- **You (admin)** sign in with your email. Open the **Admin** link at the bottom of any page, and you'll get a one-time sign-in link by email.

## Files

| File | What it is |
|---|---|
| `index.html` | The app |
| `config.js` | Where your Supabase address and public key go |
| `setup.sql` | Creates the database tables and access rules |
| `README.md` | This guide |

## Setup (about 30–45 minutes, all in the browser)

### 1. Create the database (Supabase, free)
1. Go to supabase.com and sign up. Create a **New project** (name it `arctracks`, generate a database password and save it somewhere, and pick the US region closest to you).
2. When the project is ready, open **SQL Editor → New query**.
3. Open `setup.sql`, replace `YOUR_EMAIL_HERE` near the bottom with your email, paste everything into the editor and click **Run**. It should say "Success".
4. Go to **Authentication → Sign In / Providers** and turn on **Allow anonymous sign-ins**, then save.
5. Go to **Project Settings → API** (labelled "API Keys" or "Data API" in some versions). Copy the **Project URL** and the **anon public** key (or the **publishable** key, which starts with `sb_publishable_`).

### 2. Connect the app
Open `config.js` and paste the two values between the quotes:

```js
window.ARC_CONFIG = {
  url: "https://YOURPROJECT.supabase.co",
  anonKey: "eyJ... or sb_publishable_..."
};
```

Both values are meant to be public. The rules in `setup.sql` decide who can read and write.

### 3. Put it online (GitHub + Vercel, free)
1. Sign up at github.com. Create a **New repository** named `arctracks` (it can be private).
2. In the new repository, click **uploading an existing file** (or **Add file → Upload files**), drag in `index.html` and `config.js`, and click **Commit changes**. Leave out `setup.sql` and this README; they aren't needed online.
3. Sign up at vercel.com with your GitHub account. Click **Add New → Project**, import `arctracks`, leave **Framework Preset** on **Other**, and click **Deploy**.
4. Vercel gives you an address like `https://arctracks.vercel.app`. That's the link for testers.

### 4. Let admin sign-in links return to your site
In Supabase, go to **Authentication → URL Configuration**:
- Set **Site URL** to your Vercel address.
- Under **Redirect URLs**, add your Vercel address followed by `/**` (for example `https://arctracks.vercel.app/**`).

### 5. Check it
1. Open your Vercel link, click **Admin** at the bottom, enter your email and open the link you receive. You should see the Admin page with Community statistics.
2. Open the link on your phone and play an arc. Your run should show up in the admin statistics.

## Updating the app later
Upload the new `index.html` to the same GitHub repository. Vercel republishes automatically within a minute.

## Good to know
- Answers are anonymous. Testers' answers are linked to a random ID, not a name or email. Anyone using the app can technically read the anonymous answers, which is how the community stats work, so don't ask testers for personal details in free-text fields.
- If a tester clears their browser data, they get a new anonymous ID and lose their collection.
- Arcs 1–4 are built into `index.html`. Changes you make on the Admin page are saved in the database and apply for everyone.
- Free tiers: Supabase pauses a free project after about a week with no activity (you can unpause it from the dashboard), and Vercel's free Hobby plan is for non-commercial use. Both are fine for testing.

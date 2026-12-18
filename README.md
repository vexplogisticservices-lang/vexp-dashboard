# VEXP Dashboard (website version)

The VEXP operations dashboard as a standalone website: dispatch board, calendar, trip log, clients, partners, billing and cash, and the 2027 plan. Each team member signs in with their own email and password.

- **Website hosting:** GitHub Pages (free)
- **Database and logins:** Supabase (free tier)

## What's in this folder

| File | What it is | Put on GitHub? |
|---|---|---|
| `index.html` | The dashboard | Yes |
| `config.js` | Your Supabase address and public key | Yes |
| `logo.png`, `logo-light.png` | VEXP logos | Yes |
| `supabase/schema.sql` | Creates the database tables and access rules | Yes |
| `private/seed-2026.sql` | Your 2026 trips, partners, client and cash book | **No.** Keep it off GitHub |
| `.gitignore` | Stops `private/` from being uploaded | Yes |

## Setup (about 30 minutes)

### 1. Create the database
1. Sign up at supabase.com and create a new project. Pick the Singapore region (closest to the Philippines). Save the database password somewhere safe.
2. Open **SQL Editor**, paste the whole of `supabase/schema.sql`, and click **Run**.
3. In SQL Editor again, paste the whole of `private/seed-2026.sql` and click **Run**. This loads your 2026 data (343 records).
4. Add your team. In SQL Editor, run this with the real emails:

```sql
insert into public.team_members (email, role) values
  ('your-email@example.com', 'editor'),
  ('ernesto@example.com', 'editor'),
  ('tristan@example.com', 'editor'),
  ('lance@example.com', 'editor'),
  ('edzel@example.com', 'editor')
on conflict (email) do update set role = excluded.role;
```

Use `'viewer'` instead of `'editor'` for anyone who should only look (an accountant or investor). To remove someone, delete their row from `team_members` and their user under **Authentication > Users**.

### 2. Lock down sign-ups
1. **Authentication > Sign In / Providers:** keep **Email** on, and turn **off** "Allow new users to sign up". Only people you invite can get in.
2. **Authentication > URL Configuration:** set the **Site URL** to your website address from step 4, for example `https://your-username.github.io/vexp-dashboard/`, and add the same address under **Redirect URLs**.

### 3. Connect the website to the database
1. In Supabase go to **Project Settings > API**.
2. Copy the **Project URL** and the **anon public** key into `config.js`.
3. Never put the **service_role** key in any file. It bypasses every access rule.

### 4. Put the website on GitHub
1. Create a new repository on GitHub, for example `vexp-dashboard`.
2. Upload everything in this folder **except** the `private` folder.
3. Go to the repository's **Settings > Pages**, set **Source** to "Deploy from a branch", choose `main` and `/ (root)`, and save.
4. After a minute or two the site is live at `https://your-username.github.io/vexp-dashboard/`.

A public repository is fine: it holds only the page code. Your data lives in Supabase behind the logins and access rules.

### 5. Invite the team
1. In Supabase go to **Authentication > Users > Invite user** and enter each person's email (the same emails as in `team_members`).
2. They click the link in the email, the dashboard opens, and it asks them to choose a password.
3. From then on they sign in at the website with their email and password. "Forgot password?" on the sign-in screen sends a reset link.

Supabase's built-in email sender only allows a few emails per hour. If an invite doesn't arrive, wait an hour and resend, or use **Add user** with a temporary password and ask the person to change it with "Forgot password?".

## Notes
- Menu names in Supabase and GitHub sometimes change. Look for the closest match.
- Free Supabase projects can pause when unused for a while, and free-tier limits change. Check Supabase's current plan terms.
- Changes made by one person show up for the others within a few seconds.
- Each record stores who last changed it (`updated_by`) and when (`updated_at`), visible in Supabase's Table Editor.

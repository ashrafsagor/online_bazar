# Online Bazar — Minimal Web Admin Panel (Node.js)

Minimal web-based Admin Panel built with **Node.js + Express + Supabase** to monitor all Sellers & Customers, manage Marketplace Policies, and Block/Unblock policy violators.

---

## 1. One-Time Setup (2 Minutes)

1. **Run SQL Migration in Supabase:**
   Open **Supabase Dashboard → SQL Editor → New Query**, paste the contents of [`../supabase/admin_block_migration.sql`](../supabase/admin_block_migration.sql), and click **Run**.

2. **Add Supabase `service_role` Key:**
   Open `admin_panel/.env` and paste your Supabase **service_role** secret key (found at **Supabase Dashboard → Project Settings → API → `service_role`**):
   ```env
   SUPABASE_SERVICE_ROLE_KEY=your_service_role_key_here
   ```

---

## 2. Run Locally on Your PC (No Hosting Required)

Double-click `start-admin.bat` OR run in terminal:
```bash
cd admin_panel
node server.js
```
Then open **http://localhost:3000** in your browser.

* **Default Email:** `admin@onlinebazar.bd`
* **Default Password:** `admin123`
*(Changeable anytime inside `admin_panel/.env`)*

---

## 3. 24/7 Free Hosting on Cloudflare Pages (Recommended)

`functions/api/[[path]].js` and `wrangler.toml` are already configured for **Cloudflare Pages + Functions** (100% free, 24/7 live):

1. Push your project to GitHub.
2. Go to **Cloudflare Dashboard → Workers & Pages → Create → Pages → Connect to Git**.
3. Select your repository and set:
   - **Root directory:** `admin_panel`
   - **Build command:** *(leave empty)*
   - **Build output directory:** `public`
4. Under **Settings → Environment Variables**, add the keys from `.env`:
   - `SUPABASE_URL`
   - `SUPABASE_ANON_KEY`
   - `SUPABASE_SERVICE_ROLE_KEY`
   - `ADMIN_EMAIL`
   - `ADMIN_PASSWORD`
   - `ADMIN_SESSION_SECRET`
5. Click **Save and Deploy** — your Admin Panel will be live 24/7 at `https://online-bazar-admin.pages.dev`!

---

## 4. Alternative Free Hosting on Vercel

1. Push `admin_panel` to GitHub or import it on [vercel.com](https://vercel.com).
2. Add the environment variables from `.env.example` in Vercel Settings.
3. Click **Deploy** (`vercel.json` is already configured!).

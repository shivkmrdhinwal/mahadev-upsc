MAHADEV UPSC — CLOUDFLARE PAGES PACKAGE
======================================

This package adapts the existing Mahadev UPSC v2.3 website to Cloudflare Pages Functions. It preserves the existing bilingual UI, QR image, demo test, admin test creation, manual QR verification, autosave and question timing. It adds a read-only admin student list (first 100 accounts).

IMPORTANT: This is a deployment-ready starter, not an activated production service. Cloudflare deployment, Supabase project configuration, admin activation and Razorpay credentials must still be completed.

1. SUPABASE
- Create/select your Supabase project.
- Run supabase/schema.sql in SQL Editor.
- In Authentication settings, configure your allowed site URL and redirect URLs after Cloudflare gives you the Pages domain.
- Edit assets/config.js and enter the Supabase project URL, public anon key, and Razorpay public Key ID. Never place the service-role key or Razorpay secret in this file.
- Create your student account on the deployed site. In Supabase -> Authentication -> Users copy your user UUID, then run: insert into public.admin_users(user_id) values ('YOUR-UUID');
- Sign out and back in.

2. CLOUDFLARE PAGES
- Connect this project folder/repository to Cloudflare Pages using Git integration (recommended), or deploy with Wrangler. Direct drag-and-drop static upload does not run Pages Functions.
- Framework preset: None. Build command: npm install. Build output directory: / (project root).
- Ensure the functions/ directory is at the project root. Cloudflare Pages automatically builds it as Pages Functions.
- Use a Node-compatible build environment; Functions use Web APIs and @supabase/supabase-js.

3. CLOUDFLARE ENVIRONMENT VARIABLES / SECRETS
Set for Production (and Preview while testing):
SUPABASE_URL = https://YOUR_PROJECT.supabase.co
SUPABASE_ANON_KEY = your public anon key
SUPABASE_SERVICE_ROLE_KEY = secret service-role key (mark as Secret)
RAZORPAY_KEY_ID = Razorpay key ID
RAZORPAY_KEY_SECRET = Razorpay secret (mark as Secret)
After adding or changing variables, trigger a new deployment.

4. PAYMENT TESTING
- Start with Razorpay TEST keys and a test-mode checkout. Never use live credentials until the complete flow is tested.
- ₹9 is the default price in the admin form. Razorpay payments are verified server-side against the order, captured status, amount and INR currency.
- PhonePe QR submissions are manual: verify the UTR in your bank/UPI statement before clicking Verify & unlock. QR payment is not automatically bank-verified.

5. ADMIN / USER MANAGEMENT
- Admin test creation and QR approval use Supabase RLS plus admin_users.
- Student list endpoint is admin-only and displays at most 100 accounts. It does not expose passwords or allow arbitrary deletion.

6. IMPORTANT BEFORE PUBLIC LAUNCH
- Replace the illustrative 3-question demo with original or properly licensed question sets.
- The default 120-minute exam duration and +2 / -0.66 marking are configurable per test only as shown. Confirm your exam's actual marking scheme.
- Have the Supabase RLS policies and payment flow reviewed and test account isolation, duplicate payment callbacks, expired sessions and admin authorization.
- This package does not provision Supabase or Razorpay accounts, set secrets, publish a Cloudflare project, or make any payment until you complete those external dashboard steps.

API ROUTES: POST /api/create-order, POST /api/verify-payment, POST /api/get-test, POST /api/grade-test; GET /api/admin-users.

MAHADEV UPSC V2.2 — Prelims / English + Hindi
================================================

Included:
- Responsive bilingual Prelims website.
- Account sign-up/sign-in using Supabase Auth.
- Test library and individual ₹9 checkout flow using Razorpay Checkout.
- Netlify Functions for order creation and Razorpay signature verification.
- Timed test interface, question palette, answer selection, scoring, negative marking.
- Mistake diagnosis: factual clarity, revision gap, conceptual confusion, misreading, overthinking, guesswork.
- Personal attempt snapshot and revision guidance.
- Supabase SQL starter schema and a small bilingual demo test.

IMPORTANT — what is live vs setup:
This is the Mahadev UPSC deployable integration starter, not a fully activated commercial service. No real payment can be collected until you configure Razorpay and Supabase secrets in Netlify. No real student counts or peer performance are displayed; those must be computed from genuine attempts after launch. The included 3-question demo is illustrative, not a complete UPSC test.

SETUP:
1. Create/choose a Supabase project.
2. In Supabase SQL Editor, run supabase/schema.sql.
3. Copy assets/config.example.js to assets/config.js and set:
   - supabaseUrl
   - supabaseAnonKey (public anon key only)
   - razorpayKeyId (public key ID; use test key during testing)
4. In Netlify site settings -> Environment variables, add:
   SUPABASE_URL
   SUPABASE_ANON_KEY
   SUPABASE_SERVICE_ROLE_KEY (secret; never expose in browser)
   RAZORPAY_KEY_ID
   RAZORPAY_KEY_SECRET (secret; never expose in browser)
5. Deploy the folder/repository to Netlify. Netlify must install package.json dependencies and deploy netlify/functions.
6. Test using Razorpay test mode first. Verify success, failure, duplicate callback, amount mismatch and access control before going live.
7. Confirm the Netlify site name and custom domain separately in Netlify site settings; changing the ZIP name does not change the live URL.

SECURITY WARNING:
Paid question delivery and grading use Netlify Functions and the service-role key; answer keys are not returned to the browser before submission. Keep the question table without a browser SELECT policy. Before commercial launch, strengthen payment reconciliation by fetching the payment from Razorpay and confirming captured status, expected amount and currency, add rate limiting/idempotency, and audit RLS. The signature check is necessary but not sufficient as a full payment reconciliation process.

CONTENT:
Replace demo-test.json with professionally reviewed, original or properly licensed question sets. Do not copy proprietary coaching institute test questions. Add tests to the tests and test_questions tables; set is_published=true only after content review. Ensure question_count matches the actual rows. Difficulty and topic labels should be editorially reviewed.

PEER ANALYTICS:
Show attempt counts, correct counts and accuracy only from actual submitted attempts. Use aggregate SQL views/RPC with privacy thresholds; never fabricate student numbers. Consider showing "Not enough attempts yet" until a minimum cohort size is reached.

SCORING:
Starter uses +2 for correct and -0.66 for incorrect; skipped = 0. Verify the exact marking scheme per test before publication.


MAHADEV UPSC ADMIN + QR UPDATE (V2.2)
-----------------------------------
- Website, browser title, payment modal and QR artwork use Mahadev UPSC branding.
- Admin panel is inside the same website. No new Netlify deploy is needed to add tests after this version is deployed.
- Admin access requires adding your own Supabase Auth user UUID to public.admin_users. The browser cannot self-promote.
- Admin creates tests by pasting a JSON array of bilingual questions in the dashboard. RLS policies restrict test/question writes to admins.
- PhonePe QR image keeps the original QR code unchanged; the visible payee caption below it is Mahadev UPSC. QR payments require UTR submission and manual admin verification; they are NOT automatically verified. Razorpay checkout remains the automated payment route when configured.
- Student answer choices autosave to attempt_progress, and per-question time is stored while the test is running. This requires applying the updated schema.sql. Final attempt rows include question_times.
- Do not deploy before applying the updated SQL and configuring Supabase/Netlify secrets.
- Admin dashboard includes a pending QR payment request list with Verify & unlock / Reject actions. Verify the payment in your bank or PhonePe statement before approving; this is a manual review, not automatic bank verification.

FIRST ADMIN ACTIVATION (REQUIRED)
1. Deploy this version and configure Supabase as described above.
2. Create/sign in to your own student account on the website.
3. In Supabase Dashboard -> Authentication -> Users, copy that account's UUID.
4. In SQL Editor run: insert into public.admin_users(user_id) values ('PASTE-YOUR-UUID-HERE');
5. Sign out and sign in again. The Admin button will now open the control room.
6. Paste a JSON array of questions in the Questions JSON box and save the test.

QR NOTE
The displayed caption under the supplied QR is edited to MAHADEV UPSC. The encoded UPI QR payload and linked bank account are unchanged. Scan it yourself before launch and confirm the recipient shown by PhonePe is the account you intend to receive payments. Static QR payments are manually verified using the UTR; do not grant access until the money is visible in your bank/UPI statement.

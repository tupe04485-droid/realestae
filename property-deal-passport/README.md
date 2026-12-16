# Property Deal Passport — Functional MVP

## Included
- Marathi, Hindi and English language selector (saved in browser)
- Supabase email/password registration and login
- Owner, Broker and Buyer signup roles
- Property listings: Plot, Land, House, Flat, Shop, Commercial
- Search by title/location/Passport ID/description
- Filters by location, type and maximum budget
- Owner listing creation and listing-photo upload
- Buyer/Broker enquiry and requested site-visit date
- Owner can view and delete their own listings
- Responsive desktop/mobile interface
- Supabase Row Level Security policies

## Setup (required before the site works)
1. Install Node.js LTS: https://nodejs.org
2. Create a Supabase project: https://supabase.com
3. In Supabase -> SQL Editor, run the complete `supabase/schema.sql`.
4. In Supabase -> Project Settings -> API, copy the Project URL and publishable/anon key.
5. Copy `.env.example` to a new file named `.env` and enter:
   `VITE_SUPABASE_URL=https://YOUR_PROJECT_ID.supabase.co`
   `VITE_SUPABASE_ANON_KEY=YOUR_PUBLIC_ANON_OR_PUBLISHABLE_KEY`
6. In this project folder run:
   `npm install`
   `npm run dev`
7. Open the local URL shown by Vite, normally http://localhost:5173.

## GitHub + deployment
Upload all project files to a GitHub repository. Import that repository in Vercel, select Vite, add the two environment variables above, and deploy. GitHub Pages requires extra Vite base-path configuration; Vercel is simpler.

## Important limitations / safety
This is a functional first MVP, not a fully audited production real-estate platform. It does NOT yet implement secure legal-document uploads, verified ownership/title, broker authorization contracts, a complete multi-party Deal Room, commission agreements, payments, admin moderation, OTP, WhatsApp/SMS notifications, or government land-record integration.

Do not upload Aadhaar, PAN, sale deeds, 7/12 extracts, bank details or other sensitive identity/legal documents. The public `property-photos` bucket is only for ordinary property listing photos. Never put a Supabase `service_role` key in frontend code.

For production, review RLS policies with a security professional; add verified admin roles, identity checks, private document storage with signed URLs, audit logs, anti-spam controls, consent flows and legal review. A listing, Passport ID or uploaded document does not prove legal ownership. Review MahaRERA applicability, brokerage terms and DPDP/privacy obligations with a Maharashtra real-estate lawyer.

## Structure
- `src/App.jsx`: main website and user workflows
- `src/style.css`: responsive design
- `src/db.js`: Supabase client
- `supabase/schema.sql`: database, storage and security policies

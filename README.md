# HottestStudent.live

A mobile-first, consent-based campus recognition platform for Rivers State. Phase 1 launches at Ignatius Ajuru University of Education (IAUE); other Rivers State universities are shown as coming soon.

## Run locally

1. Install Node.js 20. Install dependencies with `npm install`.
2. Copy `.env.example` to `.env.local` and add your Supabase, Auth.js, Google OAuth, Resend, and Cloudinary credentials.
3. Apply `supabase/schema.sql` to a new Supabase project.
4. Run `npm run dev` and open http://localhost:3000.

## Safety and launch checklist

- This app is designed for adults (18+) only. The profile submission flow requires age, voluntary participation, and image ownership attestations. Never publish unreviewed submissions.
- Profiles are participant-submitted; there is no anonymous profile creation. Reports, account deletion, moderator review, and explicit consent records are included in the Phase 1 data model.
- Do not launch voting until email verification, moderation staffing, abuse controls, and privacy/legal review are complete. Configure the Supabase RLS policies and service credentials, enable Google OAuth in Auth.js, and set a verified Resend sender.
- Add production-grade rate limiting / bot protection at the edge, a retention policy for rejected media, a documented appeals process, and a privacy notice before public launch. Secrets must only be set in the hosting provider, never committed.

## Stack

Next.js 15 App Router, TypeScript, Tailwind CSS 4, Framer Motion, Auth.js v5, Supabase/PostgreSQL, and Cloudinary. The screens include Landing, Login, Signup, Submit Profile, Profile, Leaderboard, Admin Dashboard, and Moderation Queue. The demo leaderboard data is illustrative and must be replaced with moderated database records before launch.

## Environment

See `.env.example`. `AUTH_SECRET` can be generated with `npx auth secret`. Set Auth.js `AUTH_GOOGLE_ID` and `AUTH_GOOGLE_SECRET`, Resend API key, Supabase URL/keys, and Cloudinary credentials in your deployment environment.

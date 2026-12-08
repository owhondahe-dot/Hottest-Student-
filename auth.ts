import NextAuth from 'next-auth';
import Google from 'next-auth/providers/google';
import Resend from 'next-auth/providers/resend';
import { SupabaseAdapter } from '@auth/supabase-adapter';

export const { handlers, auth, signIn, signOut } = NextAuth({
  adapter: SupabaseAdapter({ url: process.env.NEXT_PUBLIC_SUPABASE_URL!, secret: process.env.SUPABASE_SERVICE_ROLE_KEY! }),
  providers: [Google, Resend],
  pages: { signIn: '/login', verifyRequest: '/login?checkEmail=1' },
  session: { strategy: 'database' },
  callbacks: { session: async ({ session, user }) => ({ ...session, user: { ...session.user, id: user.id } }) },
});

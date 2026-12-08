import type { NextAuthConfig } from 'next-auth';
export const authConfig = { pages: { signIn: '/login' }, providers: [], callbacks: { authorized: ({ auth, request }) => { const protectedRoutes = ['/admin', '/moderation']; const isProtected = protectedRoutes.some(path => request.nextUrl.pathname.startsWith(path)); return !isProtected || Boolean(auth?.user); } } } satisfies NextAuthConfig;

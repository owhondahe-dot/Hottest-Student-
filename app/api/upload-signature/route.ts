import { NextResponse } from 'next/server';
import { auth } from '@/auth';
import { cloudinary } from '@/lib/cloudinary';

export const POST = auth(async (request) => {
  if (!request.auth?.user?.id) return NextResponse.json({ error: 'Sign in required' }, { status: 401 });
  if (!process.env.CLOUDINARY_API_SECRET) return NextResponse.json({ error: 'Image uploads are not configured' }, { status: 503 });
  const timestamp = Math.floor(Date.now() / 1000);
  const folder = `hotteststudent/${request.auth.user.id}`;
  const signature = cloudinary.utils.api_sign_request({ timestamp, folder, upload_preset: 'student_profiles' }, process.env.CLOUDINARY_API_SECRET!);
  return NextResponse.json({ timestamp, folder, signature, cloudName: process.env.CLOUDINARY_CLOUD_NAME, apiKey: process.env.CLOUDINARY_API_KEY });
});

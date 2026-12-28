import { createClient } from './client';

export async function uploadPrivateFile(bucket: string, file: File, folder: string) {
  const allowedBuckets = ['purchase-attachments', 'goods-receipts', 'damage-reports', 'delivery-proofs', 'asset-photos'];
  const allowedTypes = ['application/pdf', 'image/jpeg', 'image/png', 'image/webp'];
  const maxBytes = 10 * 1024 * 1024;
  if (!allowedBuckets.includes(bucket)) throw new Error('Bucket upload tidak diizinkan');
  if (!allowedTypes.includes(file.type)) throw new Error('Format file harus PDF, JPG, PNG, atau WEBP');
  if (file.size > maxBytes) throw new Error('Ukuran file maksimal 10 MB');
  const client = createClient();
  const safeName = file.name.toLowerCase().replace(/[^a-z0-9._-]/g, '-');
  const path = `${folder}/${crypto.randomUUID()}-${safeName}`;
  const { error } = await client.storage.from(bucket).upload(path, file, { upsert: false, contentType: file.type });
  if (error) throw error;
  return path;
}

export async function getPrivateFileUrl(bucket: string, path: string, expiresIn = 300) {
  const { data, error } = await createClient().storage.from(bucket).createSignedUrl(path, expiresIn);
  if (error) throw error;
  return data.signedUrl;
}

-- ========================================================
-- GOEING BUS TICKETING - HAPUS CHECK CONSTRAINT STATUS
-- Jalankan ini di Supabase SQL Editor untuk mengatasi error:
-- "violates check constraint booking_status_pemesanan_check"
-- ========================================================

-- 1. HAPUS CHECK CONSTRAINT STATUS PADA TABEL BOOKING & PAYMENTS
-- Supaya sistem bisa menyimpan status 'PAID', 'PENDING', 'Refund Diproses', 'Refund Disetujui', 'SUCCESS', dll.
ALTER TABLE public.booking DROP CONSTRAINT IF EXISTS booking_status_pemesanan_check;
ALTER TABLE public.payments DROP CONSTRAINT IF EXISTS payments_status_bayar_check;

-- 2. PASTIKAN KOLOM nomor_kursi TERSEDIA
ALTER TABLE public.booking ADD COLUMN IF NOT EXISTS nomor_kursi TEXT;

-- 2.1. SIMPAN ALASAN & KANAL PENGAJUAN REFUND
ALTER TABLE public.booking ADD COLUMN IF NOT EXISTS refund_reason TEXT;
ALTER TABLE public.booking ADD COLUMN IF NOT EXISTS refund_channel TEXT;
NOTIFY pgrst, 'reload schema';

-- 3. JIKA RLS AKTIF, PASTIKAN POLICY MENGIZINKAN AKSES PENUH CRUD
ALTER TABLE public.booking ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payments ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Allow all for booking" ON public.booking;
CREATE POLICY "Allow all for booking" ON public.booking FOR ALL TO anon, authenticated USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "Allow all for payments" ON public.payments;
CREATE POLICY "Allow all for payments" ON public.payments FOR ALL TO anon, authenticated USING (true) WITH CHECK (true);

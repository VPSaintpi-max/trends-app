-- =============================================
-- Schema Update: add source + description_ru
-- Run in Supabase Dashboard → SQL Editor
-- =============================================

ALTER TABLE public.products
  ADD COLUMN IF NOT EXISTS source TEXT DEFAULT 'unknown'
    CHECK (source IN ('amazon','aliexpress','temu','wildberries','unknown')),
  ADD COLUMN IF NOT EXISTS description_ru TEXT,
  ADD COLUMN IF NOT EXISTS batch_date DATE DEFAULT CURRENT_DATE;

CREATE INDEX IF NOT EXISTS idx_products_batch_date ON public.products(batch_date DESC);
CREATE INDEX IF NOT EXISTS idx_products_scored_at  ON public.products(scored_at DESC);

BEGIN;
UPDATE public.permission SET title = 'ETF', updated_at = CURRENT_TIMESTAMP WHERE key = 'etf' AND title = 'common.etf';
UPDATE public.permission SET title = '指数数据', updated_at = CURRENT_TIMESTAMP WHERE key = 'index-data' AND title = 'common.index-data';
UPDATE public.permission SET title = '宏观经济', updated_at = CURRENT_TIMESTAMP WHERE key = 'macro-economy' AND title = 'common.macro-economy';
UPDATE public.permission SET title = '数据市场', updated_at = CURRENT_TIMESTAMP WHERE key = 'data-market' AND title = 'common.data-market';
COMMIT;

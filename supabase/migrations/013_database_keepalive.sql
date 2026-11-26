
CREATE TABLE IF NOT EXISTS public.keepalive_log (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    last_checked_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO public.keepalive_log (last_checked_at)
SELECT NOW()
WHERE NOT EXISTS (
    SELECT 1
    FROM public.keepalive_log
);

CREATE OR REPLACE FUNCTION public.keepalive_touch()
RETURNS VOID
LANGUAGE SQL
SECURITY DEFINER
SET search_path = ''
AS $$
    UPDATE public.keepalive_log
    SET last_checked_at = NOW()
    WHERE id = (
        SELECT id
        FROM public.keepalive_log
        ORDER BY id
        LIMIT 1
    );
$$;

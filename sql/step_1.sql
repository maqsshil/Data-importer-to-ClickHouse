-- 1. Анализ качества данных
SELECT
    count(*) AS total_rows,
    countIf(random_user_id IS NULL OR random_user_id = '' OR random_user_id = 'unk') AS bad_user_id,
    countIf(installed_at IS NULL) AS bad_installed_at,
    countIf(created_at IS NULL) AS bad_created_at,
    countIf(event_name IS NULL OR event_name = '') AS bad_event_name,
    countIf(reporting_revenue IS NULL) AS bad_revenue,
    countIf(event_name = 'ad_revenue' AND ad_mediation_platform IS NULL) AS bad_ad_platform
FROM my_events;

-- 2. Создаём очищенную таблицу
DROP TABLE IF EXISTS my_events_cleaned;

CREATE TABLE my_events_cleaned
ENGINE = MergeTree
ORDER BY (random_user_id, created_at) AS
SELECT
    random_user_id,
    installed_at,
    created_at,
    event_name,
    reporting_revenue,
    ad_mediation_platform,
    app_name_dashboard,
    store
FROM my_events
WHERE random_user_id IS NOT NULL
  AND random_user_id != ''
  AND random_user_id != 'unk'
  AND installed_at IS NOT NULL
  AND created_at IS NOT NULL
  AND event_name != '';

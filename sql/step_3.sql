WITH event_diffs AS (
    SELECT
        random_user_id AS user_id,
        dateDiff('second',
            lagInFrame(created_at) OVER (PARTITION BY random_user_id ORDER BY created_at),
            created_at
        ) AS diff_seconds,
        reporting_revenue,
        event_name,
        installed_at,
        created_at
    FROM my_events_cleaned
    WHERE random_user_id != 'unk'
        AND reporting_revenue < 1000
        AND event_name IN ('iap_revenue', 'ad_revenue')
),
user_metrics AS (
    SELECT
        user_id,
        sum(reporting_revenue) AS total_revenue,
        sumIf(reporting_revenue, event_name = 'ad_revenue') AS ad_revenue,
        sumIf(reporting_revenue, event_name = 'iap_revenue') AS iap_revenue,
        avgIf(diff_seconds, diff_seconds IS NOT NULL) AS avg_diff_between_events,
        max(dateDiff('day', installed_at, created_at)) AS max_days
    FROM event_diffs
    GROUP BY user_id
    HAVING total_revenue > 0
)
SELECT
    user_id,
    rank() OVER (ORDER BY total_revenue DESC) AS total_revenue_rank,
    rank() OVER (ORDER BY ad_revenue DESC) AS ad_revenue_rank,
    rank() OVER (ORDER BY iap_revenue DESC) AS iap_revenue_rank,
    rank() OVER (ORDER BY avg_diff_between_events ASC) AS diff_between_events_rank,
    rank() OVER (ORDER BY max_days DESC) AS max_days_rank
FROM user_metrics
ORDER BY user_id
LIMIT 20;

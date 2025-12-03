-- step_2.sql
SELECT
    app_name_dashboard,
    store,
    toDate(installed_at) AS install_date,

    -- IAP revenue
    sumIf(reporting_revenue, event_name = 'iap_revenue' AND dateDiff('second', installed_at, created_at) < 86400*1) AS iap_revenue_d0,
    sumIf(reporting_revenue, event_name = 'iap_revenue' AND dateDiff('second', installed_at, created_at) < 86400*2) AS iap_revenue_d1,
    sumIf(reporting_revenue, event_name = 'iap_revenue' AND dateDiff('second', installed_at, created_at) < 86400*4) AS iap_revenue_d3,
    sumIf(reporting_revenue, event_name = 'iap_revenue' AND dateDiff('second', installed_at, created_at) < 86400*8) AS iap_revenue_d7,
    sumIf(reporting_revenue, event_name = 'iap_revenue') AS iap_revenue_total,

    -- SDK Ad revenue
    sumIf(reporting_revenue, event_name = 'ad_revenue' AND ad_mediation_platform LIKE '%sdk%' AND dateDiff('second', installed_at, created_at) < 86400*1) AS sdk_ad_revenue_d0,
    sumIf(reporting_revenue, event_name = 'ad_revenue' AND ad_mediation_platform LIKE '%sdk%' AND dateDiff('second', installed_at, created_at) < 86400*2) AS sdk_ad_revenue_d1,
    sumIf(reporting_revenue, event_name = 'ad_revenue' AND ad_mediation_platform LIKE '%sdk%' AND dateDiff('second', installed_at, created_at) < 86400*4) AS sdk_ad_revenue_d3,
    sumIf(reporting_revenue, event_name = 'ad_revenue' AND ad_mediation_platform LIKE '%sdk%' AND dateDiff('second', installed_at, created_at) < 86400*8) AS sdk_ad_revenue_d7,
    sumIf(reporting_revenue, event_name = 'ad_revenue' AND ad_mediation_platform LIKE '%sdk%') AS sdk_ad_revenue_total,

    -- API Ad revenue (остальное)
    sumIf(reporting_revenue, event_name = 'ad_revenue' AND (ad_mediation_platform NOT LIKE '%sdk%' OR ad_mediation_platform = 'unk') AND dateDiff('second', installed_at, created_at) < 86400*1) AS api_ad_revenue_d0,
    sumIf(reporting_revenue, event_name = 'ad_revenue' AND (ad_mediation_platform NOT LIKE '%sdk%' OR ad_mediation_platform = 'unk') AND dateDiff('second', installed_at, created_at) < 86400*2) AS api_ad_revenue_d1,
    sumIf(reporting_revenue, event_name = 'ad_revenue' AND (ad_mediation_platform NOT LIKE '%sdk%' OR ad_mediation_platform = 'unk') AND dateDiff('second', installed_at, created_at) < 86400*4) AS api_ad_revenue_d3,
    sumIf(reporting_revenue, event_name = 'ad_revenue' AND (ad_mediation_platform NOT LIKE '%sdk%' OR ad_mediation_platform = 'unk') AND dateDiff('second', installed_at, created_at) < 86400*8) AS api_ad_revenue_d7,
    sumIf(reporting_revenue, event_name = 'ad_revenue' AND (ad_mediation_platform NOT LIKE '%sdk%' OR ad_mediation_platform = 'unk')) AS api_ad_revenue_total

FROM my_events
GROUP BY
    app_name_dashboard,
    store,
    install_date
ORDER BY
    app_name_dashboard,
    store,
    install_date;

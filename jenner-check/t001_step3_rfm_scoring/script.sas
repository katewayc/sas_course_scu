/* 1. 找出資料集中「最後一天」的時間，當作基準日 (Reference Date) */
proc sql noprint;
    select max(datepart(order_date)) + 1 into :max_date_sas from base_data;
quit;

/* 2. 聚合運算：計算每位顧客的 RFM 原始數值 */
proc sql;
    create table rfm_raw as
    select
        customer_unique_id,
        /* Recency: 基準日 - 該顧客最後一次購買日 (取天數) */
        &max_date_sas - max(datepart(order_date)) as Recency,
        /* Frequency: 該顧客的不重複訂單數 */
        count(distinct order_id) as Frequency,
        /* Monetary: 該顧客的消費總金額 */
        sum(price) as Monetary
    from
        base_data
    group by
        customer_unique_id;
quit;

/* 3. RFM 給分 (Scoring) */
/* 使用 PROC RANK 針對 R 和 M 進行四分位數分群 (1~4分) */
proc rank data=rfm_raw out=rfm_scored groups=4;
    var Recency Monetary;
    ranks R_Score M_Score;
run;

/* 4. 針對 Frequency 的特殊處理 */
/* 因為 97% 的人只買一次，用 PROC RANK 會失效，改用 Data Step 手動分 */
data rfm_final;
    set rfm_scored;

    /* 處理 R_Score: SAS 預設 0-3，我們把它改成 1-4，且 R 越小分越高(這需要反轉) */
    /* 這裡簡單處理：直接用原始 Rank+1 */
    R_Score_Final = 4 - R_Score; /* 反轉: 最近的人分數高 */

    M_Score_Final = M_Score + 1; /* 調整為 1-4 */

    /* 手動定義 F_Score */
    if Frequency = 1 then F_Score_Final = 1;
    else if Frequency = 2 then F_Score_Final = 2;
    else if Frequency = 3 then F_Score_Final = 3;
    else F_Score_Final = 4;

    /* 定義我們要的目標族群：回購客 (頻率 >= 2) */
    if Frequency >= 2 then Target_Segment = 1;
    else Target_Segment = 0;
run;

proc print data=rfm_final;
    title "RFM final scoring (mock sample)";
run;

/* 1. 撈出目標族群的詳細購買紀錄 */
proc sql;
    create table target_purchases as
    select 
        a.customer_unique_id,
        b.product_id,
        c.product_category_name,
        d.product_category_name_english
    from 
        rfm_final as a
    inner join 
        base_data as b on a.customer_unique_id = b.customer_unique_id
    inner join 
        products as c on b.product_id = c.product_id
    left join 
        translation as d on c.product_category_name = d.product_category_name
    where 
        a.Target_Segment = 1; /* 只看回購客 */
quit;

/* 2. 統計最熱門的商品類別 (Top Categories) */
title "高價值回購客 (Frequency >= 2) 最愛買的商品類別";
proc freq data=target_purchases order=freq;
    tables product_category_name_english / nocum nopercent out=top_categories;
run;

/* 3. 只印出前 10 名 */
proc print data=top_categories(obs=10);
    var product_category_name_english count;
run;
proc sql;
    /* 1. 建立基礎表：只取 Delivered 的訂單，並關聯出 Unique ID 和 金額 */
    create table base_data as
    select
        a.order_id,
        /* 修正點：既然 SAS 已經把它讀成數值，直接拿來用即可，不用 input 轉換 */
        a.order_purchase_timestamp as order_date format=datetime20.,
        b.customer_unique_id,
        c.product_id,
        c.price
    from
        orders as a
    inner join
        customers as b on a.customer_id = b.customer_id
    inner join
        items as c on a.order_id = c.order_id
    where
        a.order_status = 'delivered';
quit;

proc print data=base_data;
    title "Step2 base_data — delivered orders joined (mock sample)";
run;

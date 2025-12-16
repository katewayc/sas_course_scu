/* 定義檔案路徑 (請修改這裡) */
%let path = /home/u64358597/2025-12-17/olist_data/; 

/* 巨集: 快速匯入多個 CSV */
%macro import_csv(filename, dsn);
    proc import datafile="&path.&filename"
        out=&dsn
        dbms=csv
        replace;
        getnames=yes;
        guessingrows=1000; /* 掃描前1000行以判斷欄位格式 */
    run;
%mend;

/* 執行匯入 */
%import_csv(olist_orders_dataset.csv, orders);
%import_csv(olist_order_items_dataset.csv, items);
%import_csv(olist_customers_dataset.csv, customers);
%import_csv(olist_products_dataset.csv, products);
%import_csv(product_category_name_translation.csv, translation);

/* 檢查一下匯入結果 */
proc contents data=orders; run;
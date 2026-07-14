options obs=100;  /* cap input rows for the captured run */

/* Mock the four upstream tables Step4 joins: rfm_final (with
   Target_Segment), base_data (customer/product), products
   (product_category_name), translation (english name). Shapes match
   Step4's SELECT and join keys. */
data rfm_final;
    length customer_unique_id $12;
    input customer_unique_id $ Target_Segment;
    datalines;
cust_a 1
cust_b 1
cust_c 0
cust_e 1
;
run;

data base_data;
    length customer_unique_id $12 product_id $10;
    input customer_unique_id $ product_id $;
    datalines;
cust_a prod_x
cust_a prod_z
cust_b prod_w
cust_b prod_x
cust_c prod_y
cust_e prod_z
cust_e prod_w
;
run;

data products;
    length product_id $10 product_category_name $30;
    input product_id $ product_category_name $;
    datalines;
prod_x cama_mesa_banho
prod_y esporte_lazer
prod_z moveis_decoracao
prod_w cama_mesa_banho
;
run;

data translation;
    length product_category_name $30 product_category_name_english $30;
    input product_category_name $ product_category_name_english $;
    datalines;
cama_mesa_banho bed_bath_table
esporte_lazer sports_leisure
moveis_decoracao furniture_decor
;
run;

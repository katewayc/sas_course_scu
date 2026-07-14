options obs=100;  /* cap input rows for the captured run */

/* Mock the three CSVs that Step1 (Import_Data) imports, so Step2's
   inner-join / delivered-filter can run standalone. Column shapes match
   what the join reads: orders(order_id, customer_id, order_status,
   order_purchase_timestamp as datetime), customers(customer_id,
   customer_unique_id), items(order_id, product_id, price). */
data orders;
    length order_id $10 customer_id $10 order_status $12;
    format order_purchase_timestamp datetime20.;
    input order_id $ customer_id $ order_status $ order_purchase_timestamp :datetime20.;
    datalines;
ord_1001 tx_01 delivered 01JAN2018:10:00:00
ord_1002 tx_02 delivered 15MAR2018:09:30:00
ord_1003 tx_03 delivered 02JUL2018:14:20:00
ord_1004 tx_04 canceled  20FEB2018:11:00:00
ord_1005 tx_05 delivered 18AUG2018:16:45:00
ord_1006 tx_06 shipped   05JAN2018:08:15:00
ord_1007 tx_07 delivered 30JUN2018:19:05:00
;
run;

data customers;
    length customer_id $10 customer_unique_id $12;
    input customer_id $ customer_unique_id $;
    datalines;
tx_01 cust_a
tx_02 cust_a
tx_03 cust_b
tx_04 cust_c
tx_05 cust_b
tx_06 cust_d
tx_07 cust_e
;
run;

data items;
    length order_id $10 product_id $10;
    input order_id $ product_id $ price;
    datalines;
ord_1001 prod_x 120.50
ord_1002 prod_y 89.90
ord_1003 prod_z 260.00
ord_1004 prod_x 55.00
ord_1005 prod_w 310.75
ord_1006 prod_y 42.00
ord_1007 prod_z 137.00
;
run;

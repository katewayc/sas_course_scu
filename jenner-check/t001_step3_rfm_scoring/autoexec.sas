options obs=100;  /* cap input rows for the captured run */

/* Mock base_data standing in for the delivered-orders table that
   Step2 (Cleaning_And_Merging) hands to Step3. Same column shape the
   RFM code below reads: customer_unique_id, order_id, order_date
   (SAS datetime), price. Small hand-built sample. */
data base_data;
    length customer_unique_id $12 order_id $10;
    format order_date datetime20.;
    input customer_unique_id $ order_id $ order_date :datetime20. price;
    datalines;
cust_a ord_1001 01JAN2018:10:00:00 120.50
cust_a ord_1002 15MAR2018:09:30:00 89.90
cust_a ord_1003 02JUL2018:14:20:00 260.00
cust_b ord_1004 20FEB2018:11:00:00 55.00
cust_b ord_1005 18AUG2018:16:45:00 310.75
cust_c ord_1006 05JAN2018:08:15:00 42.00
cust_d ord_1007 30JUN2018:19:05:00 137.00
cust_e ord_1008 12APR2018:13:30:00 199.99
cust_e ord_1009 25SEP2018:10:10:00 74.50
cust_f ord_1010 01OCT2018:12:00:00 500.00
cust_g ord_1011 14JUL2018:07:45:00 63.20
cust_h ord_1012 22MAY2018:18:30:00 88.00
;
run;

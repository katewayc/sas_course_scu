# 巴西電商 (Olist) 資料集 - RFM 模型分析專案筆記

## 1. 專案目標 (Objective)
利用 **RFM 模型** (Recency, Frequency, Monetary) 對顧客進行分眾，鎖定「高價值回購客群」，並分析其商品偏好以提供精準推薦。

---

## 2. 資料準備與關鍵邏輯 (Data Preparation)

### A. 資料表關聯 (Table Joins)
資料散落在不同 CSV 中，需進行合併才能計算：
* **Orders Table**: 提供時間 (`order_purchase_timestamp`) 與狀態。
* **Customers Table**: 提供顧客識別 (`customer_unique_id`)。
* **Order Items Table**: 提供消費金額 (`price`) 與商品資訊。

### B. 關鍵注意事項 (Crucial Logic)
1.  **顧客 ID 的陷阱**:
    * `customer_id`: 僅代表單次交易 (Transaction ID)，無法用於計算回購。
    * `customer_unique_id`: 代表真實會員 (User ID)，**必須使用此欄位進行歸戶**。
2.  **有效訂單篩選**:
    * 僅保留 `order_status = 'delivered'` 的訂單，排除取消或未完成交易。

---

## 3. RFM 指標定義 (Definitions)

* **基準日 (Reference Date)**: 資料集中的最後一筆交易日期 + 1天。
* **R (Recency)**: `基準日 - 最後一次購買日` (天數越少越好)。
* **F (Frequency)**: 該顧客的「不重複訂單 ID」總數 (次數越多越好)。
* **M (Monetary)**: 該顧客所有歷史訂單的 `price` 加總 (金額越高越好)。

---

## 4. 數據發現與分群策略 (Segmentation)

### A. 數據分布特性
* **極度傾斜**: 分析發現 **97%** 的顧客僅有 1 次購買紀錄 (Frequency = 1)。
* **分群挑戰**: 使用傳統四分位數 (Quartile) 對 Frequency 評分會失效，因為絕大多數人都會擠在同一分區。

### B. 鎖定策略 (Targeting)
* **放棄全體評分**: 改採「門檻法」。
* **定義目標族群 (Target Segment)**: `Frequency >= 2` (曾回購過的顧客)。
* **族群價值**: 雖然人數僅佔 **3%** (約 2,801 人)，但平均客單價 ($260) 是一次客 ($137) 的 **1.9 倍**。

---

## 5. SAS 實作重點與除錯 (Technical Implementation)

### A. 流程設計
1.  `PROC IMPORT`: 匯入 CSV。
2.  `PROC SQL`: 執行 Inner Join 並過濾 Delivered 訂單。
3.  `PROC RANK`: 計算 R 與 M 的 1~4 分 (四分位數)。
4.  `DATA STEP`: 手動計算 F 分數 (解決數據傾斜問題)。
5.  `PROC FREQ`: 統計目標族群的商品偏好。

### B. 遇到的錯誤與修正 (Troubleshooting)
* **錯誤訊息**: `ERROR: INPUT function requires a character argument.`
* **原因**: SAS 在匯入 CSV 時，已自動將 `order_purchase_timestamp` 識別為數值格式 (Numeric Datetime)。
* **修正**: 移除 `input(..., anydtdtm.)` 轉換函數，直接讀取該欄位並套用 `format=datetime20.` 即可。

---

## 6. 分析結論與推薦 (Insights & Recommendation)

針對這群「高價值回購客」，數據顯示他們對**居家生活品質**有高度追求。

### Top 5 推薦商品類別：
1.  🛏️ **Bed Bath & Table (寢具衛浴)** - *熱銷 No.1*
2.  🛋️ **Furniture Decor (家具裝飾)**
3.  ⚽ **Sports Leisure (運動休閒)**
4.  💄 **Health Beauty (健康美容)**
5.  💻 **Computers Accessories (電腦周邊)**

### 行銷建議：
針對這 3% 的 VIP 客戶，設計以「居家質感升級」為主題的 EDM 或促銷活動，轉化率預期將遠高於對全體會員的廣撒網式行銷。

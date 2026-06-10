# TMDb Movie Investment Analytics

Dự án xây dựng pipeline phân tích đầu tư phim dựa trên bộ dữ liệu TMDb 11k movies có thông tin tài chính. Mục tiêu chính không phải là dự đoán doanh thu tương lai một cách tuyệt đối, mà là giúp nhà đầu tư nhìn lại dữ liệu lịch sử theo các góc nhìn như ngân sách, thể loại, đạo diễn và công ty sản xuất.

Kết quả cuối cùng là dashboard Power BI kết nối với các mart được xây dựng bằng dbt trên BigQuery. Dashboard tập trung vào các chỉ số dễ giải thích như lợi nhuận, ROI, success rate và outlier ratio để hỗ trợ so sánh các kịch bản đầu tư.

## Mục tiêu dự án

- Xây dựng pipeline dữ liệu sạch cho dữ liệu tài chính phim.
- Chuẩn hóa dữ liệu bằng dbt trên BigQuery theo các layer: staging, intermediate, fact/dimension và mart.
- Phát hiện các outlier có thể làm sai lệch phân tích đầu tư, đặc biệt là ROI cao do budget quá nhỏ hoặc rating cao nhưng ít vote.
- Tạo các mart phục vụ phân tích theo budget, genre, director, company và kịch bản kết hợp.
- Trực quan hóa kết quả cuối cùng bằng Power BI.

## Cấu trúc thư mục

```text
Project/
|-- data/
|   |-- Tmdb_11k.csv
|   `-- parsed_tmdb_11k_financial_raw/
|-- dbt_modeling/
|   |-- dbt_project.yml
|   `-- models/
|       |-- staging/
|       |-- intermediate/
|       `-- marts/
|-- src/
|   |-- parse_tmdb_financial_subset.py
|   |-- Investment_Outlier_EDA.ipynb
|   |-- Genre_EDA.ipynb
|   |-- Director_EDA.ipynb
|   `-- Company_EDA.ipynb
|-- Movie_Financial_Dashboard.pbix
|-- requirements.txt
`-- README.md
```

## Luồng xử lý dữ liệu

### 1. Dữ liệu gốc

File dữ liệu chính là `data/Tmdb_11k.csv`. Dataset này chứa metadata của phim, thông tin tài chính, rating, vote, genre, director, production company và top cast.

### 2. Parse dữ liệu raw

Script `src/parse_tmdb_financial_subset.py` chuyển file CSV ban đầu thành các bảng raw đã được tách theo thực thể:

- `raw_movies.csv`
- `raw_movie_genres.csv`
- `raw_movie_companies.csv`
- `raw_movie_cast.csv`
- `raw_movie_crew.csv`

Các file này nằm trong `data/parsed_tmdb_11k_financial_raw/` và được thiết kế để load lên BigQuery làm raw source cho dbt.

### 3. Modeling bằng dbt

dbt được dùng để biến dữ liệu raw thành mô hình phân tích có cấu trúc:

| Layer | Vai trò |
|---|---|
| Staging | Chuẩn hóa các bảng raw như movie, genre, company, cast và crew. |
| Intermediate | Tính profit, ROI, budget bucket, financial status và các outlier flag. |
| Fact/Dimension | Xây dựng star schema xoay quanh bảng `fact_movie_financials`. |
| Mart | Tổng hợp dữ liệu theo budget, genre, director, company và scenario để dùng trong Power BI. |

Các model quan trọng:

- `int_movie_financials`
- `int_movie_investment_quality`
- `fact_movie_financials`
- `mart_budget_strategy`
- `mart_genre_investment_performance`
- `mart_director_investment_performance`
- `mart_company_investment_performance`
- `mart_investor_scenario_recommendation`

### 4. Phân tích outlier

Notebook `src/Investment_Outlier_EDA.ipynb` dùng để kiểm tra và trực quan hóa các vùng outlier trước khi đưa logic vào dbt.

Các flag chính:

- `tiny_budget_flag`: phim có budget rất nhỏ, dễ làm ROI bị phóng đại.
- `extreme_roi_flag`: phim có ROI quá cao so với phần lớn dữ liệu.
- `low_vote_high_rating_flag`: phim có rating cao nhưng số vote thấp, chưa đủ ổn định để xem là tín hiệu mạnh.

### 5. Dashboard Power BI

File `Movie_Financial_Dashboard.pbix` kết nối với các mart từ BigQuery. Dashboard cho phép lọc theo budget bucket, genre, company và director để xem hiệu quả tài chính trong lịch sử.

## Star Schema

Bảng trung tâm là `fact_movie_financials`, chứa các chỉ số tài chính cấp phim như budget, revenue, profit, ROI và các flag chất lượng đầu tư.

Bảng fact được nối với:

- `dim_movie`
- `dim_genre`
- `dim_company`
- `dim_person`
- Các bridge table cho quan hệ movie-genre, movie-company, movie-crew và movie-cast.

Sơ đồ star schema có thể được tạo hoặc lưu riêng trong thư mục `docs/` khi cần trình bày báo cáo.

## Power BI Dashboard

Dashboard hiện tại được thiết kế đơn giản, tập trung vào phân tích tài chính thay vì tạo hệ thống recommendation phức tạp.

Các thành phần chính:

- KPI cards: Movies, Total Profit, Average ROI, Success Rate và Outlier Ratio.
- Top genres by profit.
- Top companies by profit.
- Top directors by profit.
- ROI trend by release year.
- Slicer theo budget bucket, genre, company và director.

Dashboard hỗ trợ người dùng đặt các câu hỏi như:

- Với một mức budget nhất định, nhóm genre nào có lịch sử lợi nhuận tốt?
- Công ty hoặc đạo diễn nào có tổng profit cao trong quá khứ?
- ROI trung bình có bị ảnh hưởng bởi outlier không?
- Một lựa chọn có lợi nhuận cao nhưng có đủ ổn định hay không?

## Cách chạy dự án

### 1. Cài đặt thư viện Python

```bash
pip install -r requirements.txt
```

### 2. Parse dữ liệu CSV thành raw tables

```bash
python src/parse_tmdb_financial_subset.py
```

Nếu muốn thu thập lại dữ liệu từ TMDb API, cần set API key trước khi chạy notebook `src/data-collection.ipynb`:

```bash
set TMDB_API_KEY=your_tmdb_api_key
```

### 3. Load raw tables lên BigQuery

Load các file CSV trong `data/parsed_tmdb_11k_financial_raw/` lên BigQuery theo source được khai báo trong `dbt_modeling/models/staging/source.yml`.

### 4. Chạy dbt

```bash
cd dbt_modeling
dbt run
```

Nếu chỉ muốn chạy phần investment pipeline:

```bash
dbt run --select int_movie_investment_quality+ mart_budget_strategy mart_genre_investment_performance mart_director_investment_performance mart_company_investment_performance mart_investor_scenario_recommendation
```

### 5. Mở Power BI

Mở file `Movie_Financial_Dashboard.pbix` và refresh kết nối BigQuery.

## Insight chính

- Average ROI thô dễ gây hiểu nhầm vì một số phim budget rất nhỏ có thể tạo ROI cực cao.
- Weighted ROI ổn định hơn average ROI khi dùng cho phân tích đầu tư.
- Low-budget movies có thể hấp dẫn về ROI nhưng cần kiểm tra outlier ratio.
- Blockbuster-budget movies thường có success rate ổn định hơn nhưng yêu cầu vốn rất lớn.
- Khi đánh giá một lựa chọn đầu tư, không nên chỉ nhìn ROI mà cần đọc cùng profit, success rate, số lượng phim và outlier ratio.

## Tech Stack

- Python, pandas, matplotlib, seaborn
- Jupyter Notebook
- dbt Core, dbt BigQuery
- Google BigQuery
- Power BI

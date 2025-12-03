# Data Importer to ClickHouse (RU версия ниже)

## Description
The importer is a Docker-based pipeline for automated loading of data from files (Parquet, CSV, JSON) located in the `input/` folder into the `my_events` table in ClickHouse. The pipeline (`import_data.py`) monitors the `input/` folder every 60 seconds, processes new files, and saves the names of processed files to the `processed_files` table to prevent duplicates. After loading the data, analytical SQL queries (`step_1.sql`, `step_2.sql`, `step_3.sql`) can be executed for data preprocessing, revenue metric calculation, and user ranking.

## Usage Instructions:
The repository should contain `docker-compose.yml`, `Dockerfile`, `import_data.py`, and the `input` folder.

In the terminal, launch the containers with:  
`docker-compose up -d --build`

Check that ClickHouse and the pipeline are in the UP state.

Next, execute:  
`docker exec -it clickhouse-1 clickhouse-client`

Now you can run queries against the `my_events` table.

If you add `step_{1|2|3}.sql` files to the repository, they can be executed using the following commands:

`docker cp step_{1|2|3}.sql clickhouse-1:/step_{1|2|3}.sql`  
`docker exec -it clickhouse-1 clickhouse-client --queries-file=/step_{1|2|3}.sql`

## Table Structure (`my_events`) for Storing Data:

`````
     Coloumn                Type	

random_user_id	            String

store	                    String	

adjust_token	            String	

app_name_dashboard	        String	

installed_at	            DateTime	

created_at	                DateTime	

event_name	                String	

country	                    String	

reporting_revenue	        Float64

ad_mediation_platform	    String
`````


## Импортер данных в ClickHouse

## Описание работы
Импортер — это Docker-based пайплайн для автоматической загрузки данных из файлов (Parquet, CSV, JSON) в папке input/ в таблицу my_events в ClickHouse. Пайплайн (import_data.py) отслеживает папку input/ каждые 60 секунд, обрабатывает новые файлы и сохраняет имена обработанных файлов в таблицу processed_files для исключения дубликатов. После загрузки данных можно выполнять аналитические SQL-запросы (step_1.sql, step_2.sql, step_3.sql) для предобработки, расчета метрик доходов и ранжирования пользователей.


## Инструкция использования:
В репозитории должен быть docker-compose.yml, dockerfile, import_data.py и папка input

В терминале запустить контейнеры `docker-compose: docker-compose up -d --build`

Проверить наличие clickhouse и pipeline, в состоянии UP

Далее выполнить `docker exec -it clickhouse-1 clickhouse-client `

Теперь можно выполнять запросы к таблице my_events

Если добавить в репозиторий файлы step_{1|2|3}.sql, их можно выполнить с помощью команд

`docker cp step_{1|2|3}.sql clickhouse-1:/step_{1|2|3}.sql`

`docker exec -it clickhouse-1 clickhouse-client --queries-file=/step_{1|2|3)}.sql`


Структура таблицы (my_events), в которой будут храниться данные:

`````
     Полe                    Тип	

random_user_id	            String

store	                    String	

adjust_token	            String	

app_name_dashboard	        String	

installed_at	            DateTime	

created_at	                DateTime	

event_name	                String	

country	                    String	

reporting_revenue	        Float64

ad_mediation_platform	    String
`````
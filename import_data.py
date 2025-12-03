import os
import pandas as pd
from clickhouse_driver import Client, errors
from datetime import datetime
import time

# --- Конфигурация ClickHouse ---
CLICKHOUSE_HOST = os.getenv('CLICKHOUSE_HOST', 'clickhouse')
CLICKHOUSE_PORT = int(os.getenv('CLICKHOUSE_PORT', 9000))
CLICKHOUSE_USER = os.getenv('CLICKHOUSE_USER', 'default')
CLICKHOUSE_PASSWORD = os.getenv('CLICKHOUSE_PASSWORD', '')
CLICKHOUSE_DB = os.getenv('CLICKHOUSE_DB', 'default')
CLICKHOUSE_TABLE = os.getenv('CLICKHOUSE_TABLE', 'my_events')
PROCESSED_TABLE = 'processed_files'

# --- Retry параметры ---
MAX_RETRIES = 10
RETRY_DELAY = 5  # секунд

def connect_to_clickhouse():
    for attempt in range(1, MAX_RETRIES + 1):
        try:
            client = Client(
                host=CLICKHOUSE_HOST,
                port=CLICKHOUSE_PORT,
                user=CLICKHOUSE_USER,
                password=CLICKHOUSE_PASSWORD,
                database=CLICKHOUSE_DB
            )
            client.execute('SELECT 1')
            print(f"[INFO] Connected to ClickHouse on attempt {attempt}")
            return client
        except (errors.NetworkError, ConnectionRefusedError) as e:
            print(f"[WARN] Attempt {attempt} failed: {e}")
            if attempt < MAX_RETRIES:
                time.sleep(RETRY_DELAY)
            else:
                raise RuntimeError(f"Cannot connect to ClickHouse after {MAX_RETRIES} attempts") from e

def create_tables(client):
    # Основная таблица
    ddl_main = f"""
    CREATE TABLE IF NOT EXISTS {CLICKHOUSE_TABLE} (
        random_user_id String,
        store String,
        adjust_token String,
        app_name_dashboard String,
        installed_at DateTime,
        created_at DateTime,
        event_name String,
        country String,
        reporting_revenue Float64,
        ad_mediation_platform String
    ) ENGINE = MergeTree()
    ORDER BY (created_at, random_user_id)
    """
    client.execute(ddl_main)

    # Таблица для отслеживания обработанных файлов
    ddl_files = f"""
    CREATE TABLE IF NOT EXISTS {PROCESSED_TABLE} (
        filename String,
        processed_at DateTime
    ) ENGINE = MergeTree()
    ORDER BY filename
    """
    client.execute(ddl_files)
    print("[INFO] Tables are ready.")

def get_input_dir_path():
    script_dir = os.path.dirname(os.path.abspath(__file__))
    input_dir = os.path.join(script_dir, 'input')
    if not os.path.isdir(input_dir):
        print(f"Warning: Input directory '{input_dir}' not found.")
    return input_dir

def get_processed_files(client):
    try:
        res = client.execute(f"SELECT filename FROM {PROCESSED_TABLE}")
        return set(r[0] for r in res)
    except:
        return set()

def mark_file_processed(client, filename):
    client.execute(f"""
        INSERT INTO {PROCESSED_TABLE} (filename, processed_at)
        VALUES
    """, [(filename, datetime.now())])

def process_file(filepath):
    print(f"[INFO] Processing file: {filepath}")
    _, ext = os.path.splitext(filepath)
    df = pd.DataFrame()
    try:
        if ext.lower() == '.csv':
            df = pd.read_csv(filepath)
        elif ext.lower() == '.json':
            df = pd.read_json(filepath, lines=True)
        elif ext.lower() == '.parquet':
            df = pd.read_parquet(filepath)
        else:
            print(f"[WARN] Skipping unsupported file type: {filepath}")
            return None

        df.columns = df.columns.str.lower()
        expected_columns = [
            'random_user_id', 'store', 'adjust_token', 'app_name_dashboard',
            'installed_at', 'created_at', 'event_name', 'country',
            'reporting_revenue', 'ad_mediation_platform'
        ]
        for col in expected_columns:
            if col not in df.columns:
                df[col] = None

        for col in ['installed_at', 'created_at']:
            df[col] = pd.to_datetime(df[col], errors='coerce').fillna(pd.Timestamp('1970-01-01'))

        df['reporting_revenue'] = pd.to_numeric(df['reporting_revenue'], errors='coerce').fillna(0.0)
        string_cols = [
            'random_user_id', 'store', 'adjust_token', 'app_name_dashboard',
            'event_name', 'country', 'ad_mediation_platform'
        ]
        for col in string_cols:
            df[col] = df[col].fillna('unk')

        df = df[expected_columns]
        return df
    except Exception as e:
        print(f"[ERROR] Failed to process file {filepath}: {e}")
        return None

def upload_to_clickhouse(client, dataframe):
    if dataframe.empty:
        print("[INFO] DataFrame is empty, skipping upload.")
        return
    data_to_insert = dataframe.values.tolist()
    columns_to_insert = dataframe.columns.tolist()
    try:
        client.execute(
            f'INSERT INTO {CLICKHOUSE_TABLE} ({", ".join(columns_to_insert)}) VALUES',
            data_to_insert
        )
        print(f"[INFO] Uploaded {len(dataframe)} rows to ClickHouse.")
    except Exception as e:
        print(f"[ERROR] Failed to upload data: {e}")

def main():
    client = connect_to_clickhouse()
    create_tables(client)

    input_dir = get_input_dir_path()
    processed_files = get_processed_files(client)

    for root, _, files in os.walk(input_dir):
        for filename in files:
            if filename in processed_files:
                print(f"[INFO] Skipping already processed file: {filename}")
                continue

            filepath = os.path.join(root, filename)
            df = process_file(filepath)
            if df is not None and not df.empty:
                upload_to_clickhouse(client, df)
                mark_file_processed(client, filename)

    client.disconnect()
    print("[INFO] Finished processing all new files.")

if __name__ == "__main__":
    main()
